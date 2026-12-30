#===============================================================================
# Pokémon Escorial - Logros: el motor
# Mira cada dos segundos, andando por el mapa, si hay alguno nuevo; da las
# fichas y saca el aviso. Se guarda en $PokemonGlobal.escorial_logros.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_logros
end

module EscorialLogros
  LIDERES = [:GYMLEADEREDU, :LEADER_JAVI, :LEADER_GERAL, :LEADER_HERNAN, :LEADER_DUNA,
             :LEADER_JORGE, :MILFLOVER, :LEADER_ROBER, :LEADER_LORENA]
  JINETES = [:JINETE_FELIX, :JINETE_WAEL, :JINETE_HITA, :JINETE_MISTER]

  module_function

  def datos
    $PokemonGlobal.escorial_logros ||= { :hechos => {}, :cuentas => {}, :debe => {} }
    return $PokemonGlobal.escorial_logros
  end

  def sw(n);       return $game_switches[n] == true; end
  def medallas;    return $player.badge_count; end
  def st;          return $stats; end
  def c(k);        return datos[:cuentas][k] || 0; end
  def suma(k);     datos[:cuentas][k] = c(k) + 1; end
  def pon(k, n);   datos[:cuentas][k] = n; end

  def misiones_hechas
    return EscorialMisiones::SECUNDARIAS.count { |m| EscorialMisiones.cumple?(m[:hecha]) }
  end

  def charlas_de_noche
    v = $PokemonGlobal.escorial_vecinos || {}
    return v.sum { |k, n| (k.to_s.start_with?("nocturno_") && n.is_a?(Integer)) ? n : 0 }
  end

  def porcentaje
    g = st.trainer_battles_won + st.wild_battles_won
    t = g + st.trainer_battles_lost + st.wild_battles_lost
    return (t == 0) ? "-" : "#{(g * 100.0 / t).round} %"
  end

  def tiempo
    m = (st.play_time / 60).to_i
    return "#{m / 60} h #{m % 60} min"
  end

  # 12345 -> 12.345
  def puntos(n)
    return n.to_i.to_s.reverse.scan(/\d{1,3}/).join(".").reverse
  end

  # Si una condición falla (por algo que ya no exista), el logro sale sin hacer
  def valor(p, si_falla = 0)
    return module_exec(&p) || si_falla
  rescue StandardError
    return si_falla
  end

  # Los de números guardan hasta qué copa se ha llegado (1, 2 o 3)
  def nivel(l)
    n = datos[:hechos][l[:id]]
    return 0 if !n
    return (n == true) ? 1 : n
  end

  def tope(l);      return (l[:metas]) ? l[:metas].length : 1; end
  def completo?(l); return nivel(l) >= tope(l); end

  def grupo_completo?(lista); return lista.all? { |l| completo?(l) }; end

  # [conseguidos, total], contando cada copa
  def recuento(lista)
    return [lista.sum { |l| nivel(l) }, lista.sum { |l| tope(l) }]
  end

  #-----------------------------------------------------------------------------
  # Buscar nuevos
  #-----------------------------------------------------------------------------
  def revisa
    primera = !datos[:visto]
    nuevos = []
    GRUPOS.each do |clave, _nombre, lista|
      lista.each do |l|
        next if completo?(l)
        antes = nivel(l)
        if l[:metas]
          n = valor(l[:cuenta])
          ahora = l[:metas].count { |m| n >= m }
          next if ahora <= antes
          fichas = (antes...ahora).sum { |i| PREMIO_NUMEROS[i] }
          datos[:hechos][l[:id]] = ahora
          copa = [" (bronce)", " (plata)", " (oro)"][ahora - 1]
          nuevos.push([l[:nombre] + copa, fichas])
        else
          next if !valor(l[:hecho], false)
          datos[:hechos][l[:id]] = true
          fichas = { :historia => PREMIO_HISTORIA, :retos => PREMIO_RETO }[clave] || PREMIO_OCULTO
          nuevos.push([l[:nombre], fichas])
        end
        debe(:FICHA, nuevos.last[1])
      end
      if grupo_completo?(lista) && !datos[:hechos]["grupo_#{clave}".to_sym]
        datos[:hechos]["grupo_#{clave}".to_sym] = true
        debe(:FICHA_ORO, FICHAS_DORADAS)
        nuevos.push([:grupo, GRUPOS.find { |g| g[0] == clave }[1]])
      end
    end
    paga
    datos[:visto] = true
    return if nuevos.empty?
    # En una partida ya empezada saldrían muchos de golpe: un solo aviso
    if primera && nuevos.length > 3
      sueltos = nuevos.reject { |n| n[0] == :grupo }
      Aviso.pon(_INTL("{1} logros que ya tenías", sueltos.length), _INTL("+{1} Fichas", sueltos.sum { |n| n[1] }))
      return
    end
    nuevos.each do |nombre, premio|
      if nombre == :grupo
        Aviso.pon(_INTL("¡{1}, al completo!", premio), _INTL("+{1} Ficha dorada", FICHAS_DORADAS), true)
      else
        Aviso.pon(_INTL(nombre), (premio == 1) ? _INTL("+1 Ficha") : _INTL("+{1} Fichas", premio))
      end
    end
  end

  # Las fichas se apuntan y se dan cuando caben en la mochila
  def debe(objeto, n); datos[:debe][objeto] = (datos[:debe][objeto] || 0) + n; end

  def paga
    datos[:debe].each do |objeto, n|
      datos[:debe][objeto] = 0 if n > 0 && $bag.add(objeto, n)
    end
  end

  #-----------------------------------------------------------------------------
  # Lo que el juego no cuenta por su cuenta
  #-----------------------------------------------------------------------------
  def fin_de_combate(batalla, resultado)
    return if !$PokemonGlobal || !$player || !batalla.trainerBattle?
    tipos = batalla.opponent.map { |t| t.trainer_type }
    ganado = (resultado == Battle::Outcome::WIN)
    perdido = [Battle::Outcome::LOSE, Battle::Outcome::DRAW].include?(resultado)
    # Raúl en el búnker (versión 2 en trainers.txt): cuenta ganes o pierdas
    bunker = batalla.opponent.any? { |t| t.trainer_type == :HACKER && t.version == 2 }
    if bunker && (ganado || perdido)
      pon(:bunker_turnos, [c(:bunker_turnos), batalla.turnCount + 1].max)
      suma(:bunker_a_pelo) if ganado && !batalla.escorial_objetos
    end
    if tipos.include?(:POLICIA)
      suma(:policia_ganadas) if ganado
      suma(:policia_perdidas) if perdido
    end
    if perdido
      pon(:racha, 0)
      suma(:jinetes_perdidas) if (tipos & JINETES).any?
      tipos.each { |t| suma("contra_#{t}".to_sym) if LIDERES.include?(t) }
      pon(:cabezon, LIDERES.map { |t| c("contra_#{t}".to_sym) }.max)
    end
    return if !ganado
    suma(:racha)
    pon(:mejor_racha, [c(:mejor_racha), c(:racha)].max)
    suma(:jinetes) if (tipos & JINETES).any?
    mios = $player.party.reject { |p| p.egg? }
    vivos = mios.select { |p| p.hp > 0 }
    suma(:por_los_pelos) if mios.length > 1 && vivos.length == 1 && vivos[0].hp * 10 <= vivos[0].totalhp
    suma(:goliat) if batalla.pbParty(1).compact.map { |p| p.level }.max >= mios.map { |p| p.level }.max + 5
    return if (tipos & LIDERES).empty?
    suma(:a_pelo) if !batalla.escorial_objetos
    suma(:solo) if mios.length == 1
    suma(:todos_vivos) if vivos.length == mios.length
    comunes = mios.map { |p| p.types }.reduce(:&)
    suma(:monotipo) if mios.length >= 4 && comunes.any?
  end
end

class Battle
  attr_accessor :escorial_objetos

  alias escorial_logros_objeto pbConsumeItemInBag unless method_defined?(:escorial_logros_objeto)
  def pbConsumeItemInBag(item, idxBattler)
    @escorial_objetos = true if pbOwnedByPlayer?(idxBattler)
    escorial_logros_objeto(item, idxBattler)
  end

  alias escorial_logros_combate pbStartBattle unless method_defined?(:escorial_logros_combate)
  def pbStartBattle
    ret = escorial_logros_combate
    EscorialLogros.fin_de_combate(self, ret || @decision)
    return ret
  end
end

module Battle::CatchAndStoreMixin
  alias escorial_logros_guarda pbStorePokemon unless method_defined?(:escorial_logros_guarda)
  def pbStorePokemon(pkmn)
    EscorialLogros.suma(:capturas)
    EscorialLogros.suma(:shinies) if pkmn.shiny?
    escorial_logros_guarda(pkmn)
  end
end

module Gacha
  class << self
    alias escorial_logros_give give unless method_defined?(:escorial_logros_give)
    def give(reward)
      EscorialLogros.suma(:gacha)
      return escorial_logros_give(reward)
    end
  end
end

EventHandlers.add(:on_wild_pokemon_created, :escorial_logros_karp, proc { |pkmn|
  EscorialLogros.suma(:karp) if pkmn.isSpecies?(:MAGIKARP) && pkmn.level == 100
})

EventHandlers.add(:on_frame_update, :escorial_logros, proc {
  next if !$player || !$stats || !$PokemonGlobal
  next if $game_temp.in_menu || $game_temp.in_battle || $game_temp.message_window_showing || pbMapInterpreterRunning?
  $game_temp.escorial_logros_hora ||= System.uptime
  next if System.uptime - $game_temp.escorial_logros_hora < 2
  $game_temp.escorial_logros_hora = System.uptime
  EscorialLogros.revisa
})

class Game_Temp
  attr_accessor :escorial_logros_hora
end

#===============================================================================
# El aviso: baja por arriba a la derecha, espera y se va. No para el juego.
#===============================================================================
module EscorialLogros
  module Aviso
    ANCHO  = 372
    ALTO   = 60
    DURA   = 3.2
    MUEVE  = 0.3

    module_function

    def pon(titulo, premio, dorada = false)
      (@cola ||= []).push([titulo, premio, dorada])
    end

    def dibuja(titulo, premio, dorada)
      @vista = Viewport.new(0, 0, Graphics.width, Graphics.height)
      @vista.z = 99_990
      @panel = Sprite.new(@vista)
      b = Bitmap.new(ANCHO, ALTO)
      b.fill_rect(0, 0, ANCHO, ALTO, Color.new(248, 208, 88))
      b.fill_rect(2, 2, ANCHO - 4, ALTO - 4, Color.new(16, 24, 40))
      b.fill_rect(2, 2, 54, ALTO - 4, Color.new(40, 56, 88))
      ficha = Bitmap.new("Graphics/Items/#{(dorada) ? 'FICHA_ORO' : 'FICHA'}")
      b.blt(2 + ((54 - ficha.width) / 2), (ALTO - ficha.height) / 2, ficha, ficha.rect)
      ficha.dispose
      pbSetSmallFont(b)
      sombra = Color.new(40, 40, 40)
      pbDrawTextPositions(b, [
        [_INTL("¡Logro!"), 64, 8, :left, Color.new(248, 208, 88), sombra],
        [premio, ANCHO - 10, 8, :right, Color.new(136, 224, 136), sombra],
        [titulo, 64, 33, :left, Color.new(248, 248, 248), sombra]
      ])
      @panel.bitmap = b
      @panel.x = Graphics.width - ANCHO - 6
      @panel.y = -ALTO
      @empieza = System.uptime
      pbSEPlay("Mining item get")
    end

    def quita
      @panel.bitmap.dispose
      @panel.dispose
      @vista.dispose
      @panel = nil
    end

    def update
      if @panel
        t = System.uptime - @empieza
        return quita if t >= DURA + (2 * MUEVE)
        dentro = [t / MUEVE, 1.0, (DURA + (2 * MUEVE) - t) / MUEVE].min
        @panel.y = -ALTO + ((ALTO + 6) * dentro).round
      elsif @cola && !@cola.empty?
        dibuja(*@cola.shift)
      end
    end
  end
end

module Graphics
  class << self
    alias escorial_logros_update update unless method_defined?(:escorial_logros_update)
    def update(*args)   # el multijugador le pasa un dato
      escorial_logros_update(*args)
      EscorialLogros::Aviso.update
    end
  end
end
