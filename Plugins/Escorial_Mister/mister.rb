#===============================================================================
# Pokémon Escorial - Revancha de Mister (al salir de casa de Charlie)
#
#   Estado Pernicioso: al salir levanta una tormenta de arena que quema, envenena
#   o paraliza a los demás Pokémon del campo. A los que salgan después, mientras
#   dure la tormenta, les llega al final del turno. A cada Pokémon solo le afecta
#   UNA vez por combate: si se cura, no se le vuelve a poner. Dugtrio es inmune.
#   Mientras dure la tormenta, todas las características de Dugtrio se
#   multiplican por TORMENTA_MULT.
#
#   El equipo de Mister va al nivel del equipo del jugador, con tope NIVEL_MAX.
#===============================================================================
module EscorialMister
  TIPO    = :DISCORDLEGEND
  NOMBRE  = "Mister"
  VERSION = 1
  TORMENTA_MULT = 1.5   # características de Dugtrio durante la tormenta
  NIVEL_MAX = 52   # level cap con 5 medallas: nunca pasa de aquí

  module_function

  def estado_pernicioso(battle, battler)
    victimas = battle.allBattlers.select do |b|
      b.index != battler.index && !b.fainted? && b.status == :NONE &&
        !battle.escorial_arenados.include?(b.pokemon) && !estados_posibles(b, battler).empty?
    end
    return if victimas.empty?
    battle.pbShowAbilitySplash(battler)
    victimas.each do |b|
      opciones = estados_posibles(b, battler)
      next if opciones.empty?
      battle.escorial_arenados.push(b.pokemon)
      case opciones[battle.pbRandom(opciones.length)]
      when :quemadura
        b.pbBurn(battler, _INTL("¡La arena ha quemado a {1}!", b.pbThis(true)))
      when :veneno
        b.pbPoison(battler, _INTL("¡La arena ha envenenado a {1}!", b.pbThis(true)))
      else
        b.pbParalyze(battler, _INTL("¡La arena ha paralizado a {1}!", b.pbThis(true)))
      end
    end
    battle.pbHideAbilitySplash(battler)
  end

  def estados_posibles(b, battler)
    ret = []
    ret.push(:quemadura) if b.pbCanBurn?(battler, false)
    ret.push(:veneno)    if b.pbCanPoison?(battler, false)
    ret.push(:paralisis) if b.pbCanParalyze?(battler, false)
    return ret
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

class Battle
  # Pokémon a los que Estado Pernicioso ya ha afectado en este combate
  def escorial_arenados
    @escorial_arenados ||= []
    return @escorial_arenados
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

# Mientras dure la tormenta, sube todas sus características
Battle::AbilityEffects::SpeedCalc.add(:ESTADOPERNICIOSO,
  proc { |ability, battler, mult|
    next mult * EscorialMister::TORMENTA_MULT if battler.effectiveWeather == :Sandstorm
  }
)

Battle::AbilityEffects::DamageCalcFromUser.add(:ESTADOPERNICIOSO,
  proc { |ability, user, target, move, mults, power, type|
    mults[:attack_multiplier] *= EscorialMister::TORMENTA_MULT if user.effectiveWeather == :Sandstorm
  }
)

Battle::AbilityEffects::DamageCalcFromTarget.add(:ESTADOPERNICIOSO,
  proc { |ability, user, target, move, mults, power, type|
    mults[:defense_multiplier] *= EscorialMister::TORMENTA_MULT if target.effectiveWeather == :Sandstorm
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
