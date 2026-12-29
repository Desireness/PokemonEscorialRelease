# encoding: utf-8
#===============================================================================
# Pokémon Escorial - Los retos de Raúl: al nivel 30 y, en el búnker, al 68
#
# En el combate contra Raúl de nivel 30, los Pokémon del jugador que pasen de 30
# (en el búnker, de 68) luchan como si fueran de ese nivel y al acabar vuelven a su nivel. No se tocan sus
# ataques, IV, EV, naturaleza, habilidad ni objeto. Los de 30 o menos van igual.
# Los que han bajado no ganan experiencia en ese combate.
# El de la Cima de Abantos (versión 1) no cambia.
#===============================================================================
module EscorialRetoRaul
  NIVELES = { 0 => 30, 2 => 68 }   # versión en trainers.txt => nivel
  @nivel = 30
  @bajados = []

  module_function

  def es_el_reto?(args)
    return false if args.length > 3 || args[0] != :HACKER || args[1] != "Raul"
    return false if !NIVELES[args[2] || 0]
    @nivel = NIVELES[args[2] || 0]
    return true
  end

  def nivel; return @nivel; end

  # Cambia el nivel conservando el porcentaje de PS
  def con_ps(pkmn)
    ps, total = pkmn.hp, pkmn.totalhp
    yield
    pkmn.calc_stats
    if ps <= 0
      pkmn.hp = 0
    elsif ps >= total
      pkmn.hp = pkmn.totalhp
    else
      pkmn.hp = (pkmn.totalhp * ps / total.to_f).round.clamp(1, pkmn.totalhp)
    end
  end

  def bajar
    @bajados = []
    $player.party.each do |pkmn|
      next if pkmn.egg? || pkmn.level <= @nivel
      @bajados.push([pkmn, pkmn.exp])
      con_ps(pkmn) { pkmn.level = @nivel }
    end
    return !@bajados.empty?
  end

  def devolver
    lista = @bajados
    @bajados = []
    lista.each do |pkmn, exp|
      con_ps(pkmn) { pkmn.exp = exp }
      # Para que al volver a su nivel no parezca que ha subido y quiera evolucionar
      i = $player.party.index { |p| p.equal?(pkmn) }
      niveles = $game_temp.party_levels_before_battle
      niveles[i] = pkmn.level if i && niveles
    end
  end

  def bajado?(pkmn)
    return @bajados.any? { |p, _| p.equal?(pkmn) }
  end
end

class TrainerBattle
  class << self
    alias escorial_reto_start_core start_core unless method_defined?(:escorial_reto_start_core)
    def start_core(*args)
      return escorial_reto_start_core(*args) if !EscorialRetoRaul.es_el_reto?(args)
      begin
        if EscorialRetoRaul.bajar
          pbMessage(_INTL("Este combate es al nivel {1}.\nTu equipo baja solo mientras dura.", EscorialRetoRaul.nivel))
        end
        return escorial_reto_start_core(*args)
      ensure
        EscorialRetoRaul.devolver   # Por si no se ha hecho ya al acabar
      end
    end
  end
end

# Se devuelve el nivel nada más acabar, antes de evoluciones, derrota y autoguardado
module BattleCreationHelperMethods
  class << self
    alias escorial_reto_after_battle after_battle unless method_defined?(:escorial_reto_after_battle)
    def after_battle(*args)
      EscorialRetoRaul.devolver
      return escorial_reto_after_battle(*args)
    end
  end
end

class Battle
  alias escorial_reto_pbGainExpOne pbGainExpOne unless method_defined?(:escorial_reto_pbGainExpOne)
  def pbGainExpOne(*args)
    return if EscorialRetoRaul.bajado?(pbParty(0)[args[0]])
    return escorial_reto_pbGainExpOne(*args)
  end
end
