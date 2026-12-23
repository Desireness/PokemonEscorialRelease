#===============================================================================
# Pokémon Escorial - Revancha de Mister (al salir de casa de Charlie)
#
#   Estado Pernicioso: al salir levanta una tormenta de arena. Al salir, y al
#   final de cada turno mientras dure la tormenta, envenena o paraliza a los
#   demás Pokémon del campo que no tengan ya un problema de estado.
#
#   El equipo de Mister va al nivel del equipo del jugador, con tope NIVEL_MAX.
#===============================================================================
module EscorialMister
  TIPO    = :DISCORDLEGEND
  NOMBRE  = "Mister"
  VERSION = 1
  NIVEL_MAX = 52   # level cap con 5 medallas: nunca pasa de aquí

  module_function

  def estado_pernicioso(battle, battler)
    victimas = battle.allBattlers.select do |b|
      b.index != battler.index && !b.fainted? && b.status == :NONE &&
        (b.pbCanPoison?(battler, false) || b.pbCanParalyze?(battler, false))
    end
    return if victimas.empty?
    battle.pbShowAbilitySplash(battler)
    victimas.each do |b|
      opciones = []
      opciones.push(:veneno) if b.pbCanPoison?(battler, false)
      opciones.push(:paralisis) if b.pbCanParalyze?(battler, false)
      next if opciones.empty?
      if opciones[battle.pbRandom(opciones.length)] == :veneno
        b.pbPoison(battler, _INTL("¡La arena ha envenenado a {1}!", b.pbThis(true)))
      else
        b.pbParalyze(battler, _INTL("¡La arena ha paralizado a {1}!", b.pbThis(true)))
      end
    end
    battle.pbHideAbilitySplash(battler)
  end

  # Reparte los niveles del jugador, de menor a mayor; el último lleva el más alto
  def igualar_niveles(trainer)
    niveles = $player.party.reject { |p| p.egg? }.map { |p| [p.level, NIVEL_MAX].min }.sort
    return if niveles.empty? || trainer.party.empty?
    n = trainer.party.length
    niveles = niveles.last(n)
    niveles.unshift(niveles.first) while niveles.length < n
    trainer.party.each_with_index do |pkmn, i|
      pkmn.level = niveles[i]
      pkmn.calc_stats
      pkmn.heal
    end
  end
end

Battle::AbilityEffects::OnSwitchIn.add(:ESTADOPERNICIOSO,
  proc { |ability, battler, battle, switch_in|
    battle.pbStartWeatherAbility(:Sandstorm, battler)
    EscorialMister.estado_pernicioso(battle, battler)
  }
)

Battle::AbilityEffects::EndOfRoundEffect.add(:ESTADOPERNICIOSO,
  proc { |ability, battler, battle|
    next if battle.pbWeather != :Sandstorm
    EscorialMister.estado_pernicioso(battle, battler)
  }
)

alias escorial_mister_pbLoadTrainer pbLoadTrainer unless defined?(escorial_mister_pbLoadTrainer)
def pbLoadTrainer(tr_type, tr_name, tr_version = 0)
  trainer = escorial_mister_pbLoadTrainer(tr_type, tr_name, tr_version)
  if trainer && tr_type.to_sym == EscorialMister::TIPO && tr_name == EscorialMister::NOMBRE &&
     tr_version == EscorialMister::VERSION
    EscorialMister.igualar_niveles(trainer)
  end
  return trainer
end
