#===============================================================================
# Pokémon Escorial - Habilidades propias y combate de Javi & Geral
#
#   Impulso Scovillain: si hay un Scovillain en el campo (de cualquier bando),
#                       +1 Ataque, At. Esp., Velocidad y Precisión.
#   Impulso Totodile:   igual, pero con un Totodile en el campo.
#   Mentoría Mínima:    si hay un rival evolucionado en el campo, +2 Ataque.
#
# Cada habilidad se activa una sola vez cada vez que el Pokémon sale al campo:
# al entrar, o en cuanto se cumpla la condición (p. ej. cuando entra el
# compañero o un rival nuevo).
#===============================================================================
module EscorialAbilities
  IMPULSOS = {
    :IMPULSOSCOVILLAIN => :SCOVILLAIN,
    :IMPULSOTOTODILE   => :TOTODILE
  }
  STATS_IMPULSO = [:ATTACK, :SPECIAL_ATTACK, :SPEED, :ACCURACY]

  module_function

  def evolved?(battler)
    sp = battler.pokemon.species_data
    return sp.get_previous_species != sp.species
  end

  def condicion?(battle, battler, ability)
    if IMPULSOS[ability]
      return battle.allBattlers.any? { |b| b.index != battler.index && b.isSpecies?(IMPULSOS[ability]) }
    elsif ability == :MENTORIAMINIMA
      return battle.allOtherSideBattlers(battler.index).any? { |b| evolved?(b) }
    end
    return false
  end

  def subir(battle, battler, stat, cantidad)
    return false if !battler.pbCanRaiseStatStage?(stat, battler)
    if Battle::Scene::USE_ABILITY_SPLASH
      return battler.pbRaiseStatStage(stat, cantidad, battler)
    end
    return battler.pbRaiseStatStageByCause(stat, cantidad, battler, battler.abilityName)
  end

  def activar(battle, battler)
    ability = battler.ability_id
    return if !IMPULSOS[ability] && ability != :MENTORIAMINIMA
    return if battler.fainted? || !battler.hasActiveAbility?(ability)
    return if battler.escorial_habilidad_usada
    return if !condicion?(battle, battler, ability)
    battler.escorial_habilidad_usada = true
    battle.pbShowAbilitySplash(battler)
    if IMPULSOS[ability]
      STATS_IMPULSO.each { |s| subir(battle, battler, s, 1) }
    else
      subir(battle, battler, :ATTACK, 2)
    end
    battle.pbHideAbilitySplash(battler)
  end
end

class Battle::Battler
  attr_accessor :escorial_habilidad_usada

  alias escorial_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    escorial_pbInitEffects(batonPass)
    @escorial_habilidad_usada = false
  end
end

class Battle
  alias escorial_pbOnBattlerEnteringBattle pbOnBattlerEnteringBattle
  def pbOnBattlerEnteringBattle(battler_index, skip_event_reset = false)
    escorial_pbOnBattlerEnteringBattle(battler_index, skip_event_reset)
    return if decided?
    pbPriority(true).each { |b| EscorialAbilities.activar(self, b) }
  end
end

#===============================================================================
# Pantalla VS conjunta para el combate contra Javi y Geral (dos entrenadores).
# La animación normal solo sale contra un único entrenador.
#===============================================================================
SpecialBattleIntroAnimations.register("vs_javi_geral", 61,
  proc { |battle_type, foe, location|
    next false if battle_type.even? || foe.length != 2
    next foe[0].trainer_type == :LEADER_JAVI &&
         pbResolveBitmap("Graphics/Transitions/hgss_vs_LEADERJAVIERANDGERAL") &&
         pbResolveBitmap("Graphics/Transitions/hgss_vsBar_LEADERJAVIERANDGERAL")
  },
  proc { |viewport, battle_type, foe, location|
    $game_temp.transition_animation_data = [:LEADERJAVIERANDGERAL, "Javi & Geral"]
    pbBattleAnimationCore("VSTrainer", viewport, location, 1)
    $game_temp.transition_animation_data = nil
  }
)
