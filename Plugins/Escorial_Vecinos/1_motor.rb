#===============================================================================
# Pokémon Escorial - Vecinos: funcionamiento
#
# Pone gente en las casas SIN TOCAR NINGÚN MAPA: los personajes se añaden al
# entrar. Para quitar a alguien, se borra (o se pone # delante de) su "v".
#
#   v MAPA, X, Y, MIRA, "Gráfico", "Nombre", ["Frase.", "Frase."], opciones
#     MIRA: 2 abajo, 4 izquierda, 6 derecha, 8 arriba. Gráfico "" = invisible
#   Opciones:
#     :otra  => [..]            lo que dice las siguientes veces
#     :luego => { 5 => [..] }   lo que dice a partir de esas medallas
#     :hace  => :funcion        misión o servicio (si devuelve true, ya ha hablado)
#     :si    => proc { }        solo está si se cumple (se mira al entrar)
#     :vivo  => true            se mueve en el sitio (Pokémon)
#     :id    => :nombre         para hablar de él desde otras partes
#
# Textos: máximo unas 70 letras por frase. "> " delante es que habla el
# jugador, y entre paréntesis no habla nadie.
# Se guarda todo en $PokemonGlobal.escorial_vecinos. No usa interruptores.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_vecinos
end

module EscorialVecinos
  FICHAS   = {}     # clave => ficha
  PRIMERA  = 700    # Número del primer personaje añadido en cada mapa

  # Fuerza de los rivales según tus medallas (un poco por debajo del level cap)
  NIVELES = [12, 21, 28, 35, 42, 49, 57, 65, 70]

  module_function

  def v(mapa, x, y, mira, grafico, nombre, frases = [], ops = {})
    clave = ops[:id]
    if !clave
      n = 1
      n += 1 while FICHAS["#{mapa}_#{n}".to_sym]
      clave = "#{mapa}_#{n}".to_sym
    end
    FICHAS[clave] = { :clave => clave, :mapa => mapa, :x => x, :y => y, :mira => mira,
                      :grafico => grafico, :nombre => nombre, :frases => frases }.merge(ops)
  end

  #-----------------------------------------------------------------------------
  # Atajos
  #-----------------------------------------------------------------------------
  def datos;             return $PokemonGlobal.escorial_vecinos ||= {}; end
  def e(k);              return datos[k]; end
  def e!(k, valor = true); datos[k] = valor; end
  def cuenta(k);         return datos[k] || 0; end
  def suma(k, n = 1);    datos[k] = cuenta(k) + n; end
  def medallas;          return $player.badge_count; end
  def nivel(mas = 0);    return [NIVELES[[medallas, 8].min] + mas, 2].max; end
  def hoy;               t = pbGetTimeNow; return (t.year * 400) + t.yday; end
  def noche?;            return PBDayNight.isNight?; end

  # Una vez al día
  def hoy?(k);  return datos[k] == hoy; end
  def hoy!(k);  datos[k] = hoy; end

  def dice(nombre, *frases)
    frases.flatten.each do |t|
      if t.start_with?("(")
        pbMessage(_INTL(t))
        next
      end
      NameBox.load((t.start_with?("> ")) ? $player.name : nombre)
      pbMessage(_INTL(t.delete_prefix("> ")))
      NameBox.dispose
    end
    return true
  end

  # Pregunta con opciones. Al cancelar devuelve la última
  def elige(nombre, texto, opciones)
    NameBox.load(nombre) if nombre
    r = pbMessage(_INTL(texto), opciones.map { |o| _INTL(o) }, opciones.length)
    NameBox.dispose if nombre
    return r
  end

  def si?(nombre, texto); return elige(nombre, texto, ["Sí", "No"]) == 0; end

  def da(objeto, n = 1); return pbReceiveItem(objeto, n); end

  def dinero(n)
    $player.money += n
    pbMessage(_INTL("\\me[Item get]¡Has recibido {1} ₽!", n.to_s_formatted))
  end

  def paga(n)
    return false if $player.money < n
    $player.money -= n
    pbSEPlay("Mart buy item")
    return true
  end

  # Elige un Pokémon del equipo. Devuelve el Pokémon o nil
  def del_equipo(&cond)
    i = del_equipo_i(&cond)
    return (i) ? $player.party[i] : nil
  end

  def del_equipo_i(&cond)
    cond ||= proc { |p| !p.egg? }
    pbChoosePokemon(1, 3, cond)
    i = pbGet(1)
    return (i.is_a?(Integer) && i >= 0) ? i : nil
  end

  # Combate contra alguien que no está en trainers.txt. No pierdes la partida
  # ni el dinero: si pierdes, sigues donde estabas y con el equipo curado.
  # equipo: [[:ESPECIE, nivel], ...]
  def combate(tipo, nombre, equipo, al_perder, musica = true)
    rival = NPCTrainer.new(nombre, tipo)
    rival.id        = $player.make_foreign_ID
    rival.lose_text = al_perder
    rival.party     = equipo.map { |sp, nv| Pokemon.new(sp, nv, rival) }
    setBattleRule("canLose")
    return TrainerBattle.start(rival)
  end

  # Pokémon salvaje. Devuelve el resultado (1 ganas, 2 pierdes, 3 huyes, 4 capturas)
  def salvaje(especie, nv)
    setBattleRule("canLose")
    return WildBattle.start_core(especie, nv)
  end

  #-----------------------------------------------------------------------------
  # Hablar con alguien
  #-----------------------------------------------------------------------------
  def habla(clave)
    f = FICHAS[clave]
    return if !f
    return if f[:hace] && send(f[:hace], f)
    charla(f)
  end

  def charla(f)
    vez = "visto_#{f[:clave]}".to_sym
    luego = (f[:luego] || {}).select { |m, _t| medallas >= m }.max_by { |m, _t| m }
    if luego
      dice(f[:nombre], luego[1])
    elsif e(vez) && f[:otra]
      dice(f[:nombre], f[:otra])
    else
      dice(f[:nombre], f[:frases])
    end
    e!(vez)
    return true
  end

  # El personaje desaparece de donde está (se ha ido)
  def se_va(clave)
    f  = FICHAS[clave]
    ev = $game_map.events.values.find { |x| x.name == "Vecino #{clave}" }
    return if !f || !ev
    pbFadeOutIn { ev.erase }
  end

  #-----------------------------------------------------------------------------
  # Colocarlos en el mapa
  #-----------------------------------------------------------------------------
  def crea(f, id)
    ev = RPG::Event.new(f[:x], f[:y])
    ev.id   = id
    ev.name = "Vecino #{f[:clave]}"
    pag = ev.pages[0]
    pag.graphic.character_name = f[:grafico]
    pag.graphic.direction      = f[:mira]
    pag.step_anime = (f[:vivo] == true)
    pag.trigger    = 0
    pag.list = [RPG::EventCommand.new(355, 0, ["EscorialVecinos.habla(:\"#{f[:clave]}\")"]),
                RPG::EventCommand.new(0, 0, [])]
    return ev
  end

  def de_mapa(mapa)
    @por_mapa ||= FICHAS.values.group_by { |f| f[:mapa] }
    return @por_mapa[mapa] || []
  end

  # Los que tocan ahora en ese mapa: [[número, evento], ...]
  def eventos(mapa)
    ret = []
    de_mapa(mapa).each_with_index do |f, i|
      next if f[:si] && !f[:si].call
      ret.push([PRIMERA + i, crea(f, PRIMERA + i)])
    end
    return ret
  end
end

class Game_Map
  alias escorial_vecinos_setup setup unless method_defined?(:escorial_vecinos_setup)
  def setup(map_id)
    escorial_vecinos_setup(map_id)
    return if !$PokemonGlobal || !$player
    EscorialVecinos.eventos(map_id).each do |id, ev|
      @map.events[id] = ev
      @events[id]     = Game_Event.new(@map_id, ev, self)
    end
  end
end
