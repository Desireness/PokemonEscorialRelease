#===============================================================================
# Pokémon Escorial - Ayuda al que se atasca: funcionamiento (textos en 1_jefes.rb)
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_ayuda
end

module EscorialAyuda
  PASOS_LLAMADA = 15
  @prestado = nil   # [pokémon, el que se ha quedado fuera, dónde estaba]

  module_function

  def datos;    return $PokemonGlobal.escorial_ayuda ||= { :derrotas => {}, :llamar => [], :pasos => 0 }; end
  def activa?;  return !(defined?(EscorialDificultad) && EscorialDificultad.dificil?); end

  def jefe_de(args)
    return nil if !args[0].is_a?(Symbol)
    version = (args[2].is_a?(Integer)) ? args[2] : 0
    return JEFES.keys.find { |k| JEFES[k][:rival][0] == args[0] && JEFES[k][:rival][1].include?(version) }
  end

  def pon(texto, *cosas); return _INTL(texto, *cosas); end
  def nombre_prestado(j); return GameData::Species.get(PRESTADOS[j[:presta]][:especie]).name; end

  #-----------------------------------------------------------------------------
  # Al acabar el combate
  #-----------------------------------------------------------------------------
  def apunta(id, resultado)
    if resultado == Battle::Outcome::WIN
      datos[:derrotas].delete(id)
      datos[:llamar].delete_if { |k, _| k == id }
      return
    end
    return if ![Battle::Outcome::LOSE, Battle::Outcome::DRAW].include?(resultado) || !activa?
    n = datos[:derrotas][id] = (datos[:derrotas][id] || 0) + 1
    datos[:pasos] = 0
    datos[:llamar].push([id, :pista]) if n == DERROTAS_PISTA
    datos[:llamar].push([id, :prestamo]) if n == DERROTAS_PRESTAMO
  end

  #-----------------------------------------------------------------------------
  # La llamada: andando por la calle, un poco después de perder
  #-----------------------------------------------------------------------------
  def cada_paso
    return if !$PokemonGlobal || !$player || datos[:llamar].empty?
    datos[:pasos] += 1
    return if datos[:pasos] < PASOS_LLAMADA || !$player.has_pokegear || !EscorialTelefono.se_puede_llamar?
    id, que = datos[:llamar].shift
    datos[:pasos] = 0
    j = JEFES[id]
    return if !j || !activa?
    EscorialTelefono.suena(j[:amigo])
    if que == :pista
      habla(j, LLAMADA_PISTA)
      habla(j, j[:pista])
      habla(j, LLAMADA_REGALO)
    else
      habla(j, LLAMADA_PRESTAMO)
    end
    EscorialTelefono.cuelga
    curas if que == :pista
  end

  def habla(j, frases)
    EscorialTelefono.dice(j[:amigo], frases.map { |t| pon(t, j[:llama], nombre_prestado(j)) })
  end

  def curas
    lista = (CURAS.find { |c| $player.badge_count <= c[0] } || CURAS.last)
    lista.drop(1).each { |objeto, n| pbReceiveItem(objeto, n) }
  end

  #-----------------------------------------------------------------------------
  # El préstamo
  #-----------------------------------------------------------------------------
  def ofrece(id)
    return if !activa? || (datos[:derrotas][id] || 0) < DERROTAS_PRESTAMO
    j = JEFES[id]
    return if !pbConfirmMessage(pon(OFERTA, j[:amigo], nombre_prestado(j)))
    sitio = nil
    if $player.party_full?
      pbMessage(pon(QUIEN_SE_QUEDA))
      pbChoosePokemon(1, 3)
      sitio = pbGet(1)
      return if !sitio.is_a?(Integer) || sitio < 0
    end
    pkmn = crea(PRESTADOS[j[:presta]])
    if sitio
      @prestado = [pkmn, $player.party[sitio], sitio, j]
      $player.party[sitio] = pkmn
    else
      @prestado = [pkmn, nil, nil, j]
      $player.party.push(pkmn)
    end
  end

  def crea(d)
    pkmn = Pokemon.new(d[:especie], EscorialLevelCap.tope)
    pkmn.form = d[:forma] if d[:forma]
    pkmn.ability = d[:habilidad] if d[:habilidad]
    pkmn.nature = d[:naturaleza]
    pkmn.item = d[:objeto]
    pkmn.moves.clear
    d[:ataques].each { |m| pkmn.moves.push(Pokemon::Move.new(m)) }
    GameData::Stat.each_main { |s| pkmn.iv[s.id] = Pokemon::IV_STAT_LIMIT }
    tope_ev = [pkmn.level * 5, Pokemon::EV_STAT_LIMIT].min
    d[:evs].each { |s| pkmn.ev[s] = tope_ev }
    pkmn.calc_stats
    pkmn.heal
    return pkmn
  end

  def devuelve
    return if !@prestado
    pkmn, fuera, _sitio, j = @prestado
    @prestado = nil
    i = $player.party.index { |p| p.equal?(pkmn) }
    niveles = $game_temp.party_levels_before_battle
    if fuera
      i ||= $player.party.length
      $player.party[i] = fuera
      niveles[i] = fuera.level if niveles   # para que no parezca que ha subido
    elsif i
      $player.party.delete_at(i)
      niveles.delete_at(i) if niveles.is_a?(Array)
    end
    @avisa = j
  end

  def despide(resultado)
    j = @avisa
    @avisa = nil
    pbMessage(pon(DEVUELTO, j[:amigo], nombre_prestado(j))) if j && resultado == Battle::Outcome::WIN
  end

  def prestado?(pkmn); return !@prestado.nil? && @prestado[0].equal?(pkmn); end
end

class TrainerBattle
  class << self
    alias escorial_ayuda_start_core start_core unless method_defined?(:escorial_ayuda_start_core)
    def start_core(*args)
      id = EscorialAyuda.jefe_de(args)
      return escorial_ayuda_start_core(*args) if !id
      begin
        EscorialAyuda.ofrece(id)
        ret = escorial_ayuda_start_core(*args)
      ensure
        EscorialAyuda.devuelve   # Por si no se ha hecho ya al acabar
      end
      EscorialAyuda.despide(ret)
      EscorialAyuda.apunta(id, ret)
      return ret
    end
  end
end

# Se devuelve nada más acabar, antes de evoluciones, derrota y autoguardado
module BattleCreationHelperMethods
  class << self
    alias escorial_ayuda_after_battle after_battle unless method_defined?(:escorial_ayuda_after_battle)
    def after_battle(*args)
      EscorialAyuda.devuelve
      return escorial_ayuda_after_battle(*args)
    end
  end
end

# El prestado no gana experiencia
class Battle
  alias escorial_ayuda_pbGainExpOne pbGainExpOne unless method_defined?(:escorial_ayuda_pbGainExpOne)
  def pbGainExpOne(*args)
    return if EscorialAyuda.prestado?(pbParty(0)[args[0]])
    return escorial_ayuda_pbGainExpOne(*args)
  end
end

EventHandlers.add(:on_player_step_taken, :escorial_ayuda, proc { EscorialAyuda.cada_paso })
