#===============================================================================
# Pokémon Escorial - Habilidades de los Pokémon custom de cada personaje
#
# Los números que se pueden tocar están arriba, en EscorialCustoms.
# Estado Pernicioso (el Dugtrio de Mister) está en Escorial_Mister/mister.rb.
#===============================================================================
module EscorialCustoms
  TINTA_TURNOS        = 3    # turnos de éxtasis de Tinta Alocada (Duna)
  PELMAZO_PROB        = 100  # % de dormir al que toca a Ursaring (Hita)
  CORTINA_PROB        = 30   # % de quemar de Cortina de Humo (Sceptile)
  TITIRITERO_FRACCION = 8    # al repetir pierde 1/8 de su vida (Lorena)

  module_function

  def anunciar(battle, battler, texto)
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(texto)
    battle.pbHideAbilitySplash(battler)
  end
end

class Battle::Battler
  attr_accessor :escorial_extasis      # turnos que le quedan de Tinta Alocada
  attr_accessor :escorial_repite       # ha repetido gracias a Hilos del Titiritero

  alias escorial_customs_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    escorial_customs_pbInitEffects(batonPass)
    @escorial_extasis = 0
    @escorial_repite  = false
  end

  # Alzamiento del Bastión cuenta como Presión a todos los efectos
  alias escorial_customs_hasActiveAbility? hasActiveAbility?
  def hasActiveAbility?(check_ability, ignore_fainted = false)
    return true if check_ability == :PRESSURE &&
                   escorial_customs_hasActiveAbility?(:ALZAMIENTOBASTION, ignore_fainted)
    return escorial_customs_hasActiveAbility?(check_ability, ignore_fainted)
  end

  # Entrada del Borracho: el rival no puede usar movimientos de estado ni repetir
  alias escorial_customs_pbCanChooseMove? pbCanChooseMove?
  def pbCanChooseMove?(move, commandPhase, showMessages = true, specialUsage = false)
    if !specialUsage && move.id != @battle.struggle.id
      borracho = @battle.allOtherSideBattlers(@index).find { |b| b.hasActiveAbility?(:ENTRADABORRACHO) }
      if borracho
        msg = nil
        if move.statusMove?
          msg = _INTL("¡{1} no deja que {2} use movimientos de estado!", borracho.pbThis, pbThis(true))
        elsif @lastMoveUsed && move.id == @lastMoveUsed
          msg = _INTL("¡{1} no deja que {2} repita movimiento!", borracho.pbThis, pbThis(true))
        end
        if msg
          (commandPhase) ? @battle.pbDisplayPaused(msg) : @battle.pbDisplay(msg) if showMessages
          return false
        end
      end
    end
    return escorial_customs_pbCanChooseMove?(move, commandPhase, showMessages, specialUsage)
  end
end

#===============================================================================
# Edu - Chute de Trembo: como Mar Llamas, pero con el Ataque
#===============================================================================
Battle::AbilityEffects::DamageCalcFromUser.add(:CHUTEDETREMBO,
  proc { |ability, user, target, move, mults, power, type|
    mults[:attack_multiplier] *= 1.5 if user.hp <= user.totalhp / 3 && move.physicalMove?
  }
)

#===============================================================================
# Hernán - Última Parada: sube Ataque y Velocidad cada turno
#===============================================================================
Battle::AbilityEffects::EndOfRoundEffect.add(:ULTIMAPARADA,
  proc { |ability, battler, battle|
    next if battler.turnCount <= 0 || battle.choices[battler.index][0] == :Run
    stats = [:ATTACK, :SPEED].select { |s| battler.pbCanRaiseStatStage?(s, battler) }
    next if stats.empty?
    battle.pbShowAbilitySplash(battler)
    anim = true
    stats.each { |s| anim = false if battler.pbRaiseStatStage(s, 1, battler, anim) }
    battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# Duna - Tinta Alocada: tres turnos con más Velocidad y Precisión
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:TINTAALOCADA,
  proc { |ability, battler, battle, switch_in|
    next if battler.escorial_extasis.to_i > 0
    battler.escorial_extasis = EscorialCustoms::TINTA_TURNOS
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("¡La tinta pone a {1} en éxtasis!", battler.pbThis(true)))
    anim = true
    [:SPEED, :ACCURACY].each do |s|
      next if !battler.pbCanRaiseStatStage?(s, battler)
      anim = false if battler.pbRaiseStatStage(s, 1, battler, anim)
    end
    battle.pbHideAbilitySplash(battler)
  }
)

Battle::AbilityEffects::EndOfRoundEffect.add(:TINTAALOCADA,
  proc { |ability, battler, battle|
    next if battler.escorial_extasis.to_i <= 0
    battler.escorial_extasis -= 1
    next if battler.escorial_extasis > 0
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("¡{1} se ha calmado!", battler.pbThis))
    anim = true
    [:SPEED, :ACCURACY].each do |s|
      next if !battler.pbCanLowerStatStage?(s, battler)
      anim = false if battler.pbLowerStatStage(s, 1, battler, anim)
    end
    battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# Jorge - Entrada Fulminante: campo eléctrico al entrar
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.copy(:ELECTRICSURGE, :ENTRADAFULMINANTE)

#===============================================================================
# Mohsin - Migración Bajo Cero: lo de tipo Volador es también de tipo Hielo
#===============================================================================
class Battle::Move
  alias escorial_customs_pbCalcTypeMod pbCalcTypeMod
  def pbCalcTypeMod(moveType, user, target)
    ret = escorial_customs_pbCalcTypeMod(moveType, user, target)
    if moveType == :FLYING && user.hasActiveAbility?(:MIGRACIONBAJOCERO)
      ret *= escorial_customs_pbCalcTypeMod(:ICE, user, target)
    end
    return ret
  end
end

#===============================================================================
# Rober - Alzamiento del Bastión: Presión y púas al entrar
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:ALZAMIENTOBASTION,
  proc { |ability, battler, battle, switch_in|
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("¡{1} ejerce presión!", battler.pbThis))
    if battler.pbOpposingSide.effects[PBEffects::Spikes] < 3
      battler.pbOpposingSide.effects[PBEffects::Spikes] += 1
      battle.scene.pbUpdateHazardSprites if battle.scene.respond_to?(:pbUpdateHazardSprites)
      battle.pbDisplay(_INTL("¡{1} está rodeado de púas!", battler.pbOpposingTeam))
    end
    battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# Cachundra - Entrada del Borracho (el bloqueo está arriba, en Battle::Battler)
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:ENTRADABORRACHO,
  proc { |ability, battler, battle, switch_in|
    EscorialCustoms.anunciar(battle, battler,
      _INTL("¡{1} entra dando tumbos y no deja pensar a nadie!", battler.pbThis))
  }
)

#===============================================================================
# Lorena - Hilos del Titiritero: repite movimientos que no se pueden repetir,
# a cambio de vida
#===============================================================================
class Battle::Move::CannotUseConsecutively
  alias escorial_customs_pbCanChooseMove? pbCanChooseMove?
  def pbCanChooseMove?(user, commandPhase, showMessages)
    return true if user.hasActiveAbility?(:HILOSDELTITIRITERO)
    return escorial_customs_pbCanChooseMove?(user, commandPhase, showMessages)
  end

  alias escorial_customs_pbMoveFailed? pbMoveFailed?
  def pbMoveFailed?(user, targets)
    if user.hasActiveAbility?(:HILOSDELTITIRITERO)
      user.escorial_repite = user.effects[PBEffects::GigatonHammer] ? true : false
      return false
    end
    return escorial_customs_pbMoveFailed?(user, targets)
  end
end

Battle::AbilityEffects::OnEndOfUsingMove.add(:HILOSDELTITIRITERO,
  proc { |ability, user, targets, move, battle|
    next if !user.escorial_repite
    user.escorial_repite = false
    next if user.fainted? || !user.takesIndirectDamage?
    battle.pbShowAbilitySplash(user)
    user.pbReduceHP([user.totalhp / EscorialCustoms::TITIRITERO_FRACCION, 1].max, false)
    battle.pbDisplay(_INTL("¡Los hilos tiran de {1} y le hacen daño!", user.pbThis(true)))
    battle.pbHideAbilitySplash(user)
    user.pbItemHPHealCheck
    user.pbFaint if user.fainted?
  }
)

#===============================================================================
# Hita - Contacto Pelmazo: duerme a quien le toca
#===============================================================================
Battle::AbilityEffects::OnBeingHit.add(:CONTACTOPELMAZO,
  proc { |ability, user, target, move, battle|
    next if user.fainted?
    next if !move.pbContactMove?(user) || !user.affectedByContactEffect?
    next if user.asleep? || !user.pbCanSleep?(target, false)
    next if battle.pbRandom(100) >= EscorialCustoms::PELMAZO_PROB
    battle.pbShowAbilitySplash(target)
    user.pbSleep(target, _INTL("¡{1} es tan pelmazo que ha dormido a {2}!", target.pbThis, user.pbThis(true)))
    battle.pbHideAbilitySplash(target)
  }
)

#===============================================================================
# Charlie - Calentón: sube su Ataque cuando le pegan
#===============================================================================
Battle::AbilityEffects::OnBeingHit.add(:CALENTON,
  proc { |ability, user, target, move, battle|
    next if !target.pbCanRaiseStatStage?(:ATTACK, target)
    target.pbRaiseStatStageByAbility(:ATTACK, 1, target)
  }
)

#===============================================================================
# Raúl - Copia de Seguridad: con poca vida, recupera un cuarto (una vez)
#===============================================================================
Battle::AbilityEffects::AfterMoveUseFromTarget.add(:COPIADESEGURIDAD,
  proc { |ability, target, user, move, switched_battlers, battle|
    next if !move.damagingMove? || target.fainted? || target.abilityUsedOnce?
    next if target.hp > target.totalhp / 4 || !target.canHeal?
    target.markAbilityUsedOnce
    battle.pbShowAbilitySplash(target)
    target.pbRecoverHP(target.totalhp / 4)
    battle.pbDisplay(_INTL("¡{1} ha restaurado su copia de seguridad!", target.pbThis))
    battle.pbHideAbilitySplash(target)
  }
)

#===============================================================================
# Reser - Subidón: cada movimiento de sonido le sube el At. Esp.
#===============================================================================
Battle::AbilityEffects::OnEndOfUsingMove.add(:SUBIDON,
  proc { |ability, user, targets, move, battle|
    next if !move.soundMove? || user.fainted?
    next if battle.pbAllFainted?(user.idxOpposingSide)
    next if !user.pbCanRaiseStatStage?(:SPECIAL_ATTACK, user)
    user.pbRaiseStatStageByAbility(:SPECIAL_ATTACK, 1, user)
  }
)

#===============================================================================
# Sceptile - Cortina de Humo: sus movimientos especiales pueden quemar
#===============================================================================
Battle::AbilityEffects::OnDealingHit.add(:CORTINADEHUMO,
  proc { |ability, user, target, move, battle|
    next if !move.specialMove? || target.fainted?
    next if !target.affectedByAdditionalEffects?
    next if target.hasActiveAbility?(:SHIELDDUST) && !target.beingMoldBroken?
    next if !target.pbCanBurn?(user, false)
    next if battle.pbRandom(100) >= EscorialCustoms::CORTINA_PROB
    battle.pbShowAbilitySplash(user)
    target.pbBurn(user)
    battle.pbHideAbilitySplash(user)
  }
)

#===============================================================================
# Infernape - Derrape Ígneo: cada ataque le sube la Velocidad
#===============================================================================
Battle::AbilityEffects::OnEndOfUsingMove.add(:DERRAPEIGNEO,
  proc { |ability, user, targets, move, battle|
    next if !move.damagingMove? || user.fainted?
    next if battle.pbAllFainted?(user.idxOpposingSide)
    next if targets.all? { |b| b.damageState.unaffected }
    next if !user.pbCanRaiseStatStage?(:SPEED, user)
    user.pbRaiseStatStageByAbility(:SPEED, 1, user)
  }
)

#===============================================================================
# Inteleon - Aviador Preciso: sus movimientos no fallan
#===============================================================================
Battle::AbilityEffects::AccuracyCalcFromUser.add(:AVIADORPRECISO,
  proc { |ability, mods, user, target, move, type|
    mods[:base_accuracy] = 0
  }
)
