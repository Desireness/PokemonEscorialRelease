#===============================================================================
# Pokémon Escorial - Movimientos de los Pokémon custom
# (los que usan un efecto que ya existía solo están en PBS/moves.txt)
#===============================================================================

# Edu - Puño Testosterona: sube su Ataque y baja el del rival
class Battle::Move::EscorialTestosterona < Battle::Move
  def pbAdditionalEffect(user, target)
    if user.pbCanRaiseStatStage?(:ATTACK, user, self)
      user.pbRaiseStatStage(:ATTACK, 1, user)
    end
    return if target.fainted? || target.damageState.substitute
    return if !target.affectedByAdditionalEffects?
    return if !target.pbCanLowerStatStage?(:ATTACK, user, self)
    target.pbLowerStatStage(:ATTACK, 1, user)
  end
end

# Wael - Mordida de Muslo: el doble contra tipo Hada
class Battle::Move::EscorialMordidaMuslo < Battle::Move
  def pbBasePower(base_power, user, target)
    return target.pbHasType?(:FAIRY) ? base_power * 2 : base_power
  end
end

# Mister - Triple Dopamina: x1,5 si el rival está quemado, paralizado o envenenado
class Battle::Move::EscorialTripleDopamina < Battle::Move
  def pbBasePower(base_power, user, target)
    return (base_power * 1.5).round if target.burned? || target.paralyzed? || target.poisoned?
    return base_power
  end
end

# Duna - Garra Furtiva: roba el objeto y baja la Velocidad
class Battle::Move::EscorialGarraFurtiva < Battle::Move::UserTakesTargetItem
  def pbAdditionalEffect(user, target)
    return if target.fainted? || target.damageState.substitute
    return if !target.affectedByAdditionalEffects?
    return if !target.pbCanLowerStatStage?(:SPEED, user, self)
    target.pbLowerStatStage(:SPEED, 1, user)
  end
end

# Jorge - Guitarrazo Guionista: si debilita al rival, sube su Ataque
class Battle::Move::EscorialGuitarrazo < Battle::Move
  def pbEffectAfterAllHits(user, target)
    return if !target.damageState.fainted
    return if !user.pbCanRaiseStatStage?(:ATTACK, user, self)
    user.pbRaiseStatStage(:ATTACK, 1, user)
  end
end

# Mohsin - Aullido del moro: de las cinco características, tres al azar suben
# dos niveles y las otras dos bajan uno
class Battle::Move::EscorialAullido < Battle::Move
  SUBE = 2
  BAJA = 1
  STATS = [:ATTACK, :DEFENSE, :SPECIAL_ATTACK, :SPECIAL_DEFENSE, :SPEED]

  def canSnatch?; return true; end
  def statUp;     return [:ATTACK, SUBE]; end   # para la IA

  def pbMoveFailed?(user, targets)
    if STATS.none? { |s| user.pbCanRaiseStatStage?(s, user, self) }
      @battle.pbDisplay(_INTL("¡Las características de {1} no pueden subir más!", user.pbThis(true)))
      return true
    end
    return false
  end

  def pbEffectGeneral(user)
    orden = STATS.sort_by { @battle.pbRandom(10_000) }
    anim = true
    orden.first(3).each do |s|
      next if !user.pbCanRaiseStatStage?(s, user, self)
      anim = false if user.pbRaiseStatStage(s, SUBE, user, anim)
    end
    anim = true
    orden.last(2).each do |s|
      next if !user.pbCanLowerStatStage?(s, user, self)
      anim = false if user.pbLowerStatStage(s, BAJA, user, anim)
    end
  end
end
Battle::AI::Handlers::MoveFailureCheck.copy("RaiseUserAttack2", "EscorialAullido")
Battle::AI::Handlers::MoveEffectScore.copy("RaiseUserAttack2", "EscorialAullido")

# Cachundra - Puño Ludópata: potencia al azar de 10 a 250
class Battle::Move::EscorialLudopata < Battle::Move
  MINIMO = 10
  MAXIMO = 250

  def pbOnStartUse(user, targets)
    @premio = MINIMO + @battle.pbRandom(MAXIMO - MINIMO + 1)
    if @premio >= 200
      @battle.pbDisplay(_INTL("¡JACKPOT! ¡Potencia {1}!", @premio))
    else
      @battle.pbDisplay(_INTL("La ruleta gira... ¡Potencia {1}!", @premio))
    end
  end

  def pbBasePower(base_power, user, target)
    return @premio || 130
  end
end
Battle::AI::Handlers::MoveBasePower.add("EscorialLudopata",
  proc { |power, move, user, target, ai, battle|
    next 130   # la media, para que la IA no haga trampas
  }
)

# Lorena - Hilos del Averno: no se puede repetir y se hace daño
class Battle::Move::EscorialHilosAverno < Battle::Move::CannotUseConsecutively
  def recoilMove?; return true; end

  def pbEffectAfterAllHits(user, target)
    return if target.damageState.unaffected || !user.takesIndirectDamage?
    return if user.hasActiveAbility?(:ROCKHEAD)
    user.pbReduceHP([(target.damageState.totalHPLost / 4.0).round, 1].max, false)
    @battle.pbDisplay(_INTL("¡{1} también se ha hecho daño!", user.pbThis))
    user.pbItemHPHealCheck
  end
end
Battle::AI::Handlers::MoveFailureCheck.add("EscorialHilosAverno",
  proc { |move, user, ai, battle|
    next user.effects[PBEffects::GigatonHammer] &&
         !user.battler.hasActiveAbility?(:HILOSDELTITIRITERO)
  }
)

# Infernape - Navajazo magrebí: cambia los objetos; si no lleva, te lo quita
class Battle::Move::EscorialNavajazo < Battle::Move
  def pbEffectAfterAllHits(user, target)
    return if user.wild? || user.fainted?
    return if target.damageState.unaffected || target.damageState.substitute
    return if !target.item
    [user.item, target.item].compact.each do |i|
      return if user.unlosableItem?(i) || target.unlosableItem?(i)
    end
    return if target.hasActiveAbility?(:STICKYHOLD) && !target.beingMoldBroken?
    robo = !user.item
    @battle.swapHeldItems(user, target)
    if robo
      @battle.pbDisplay(_INTL("¡{1} robó {3} de {2}!", user.pbThis, target.pbThis(true), user.itemName))
    else
      @battle.pbDisplay(_INTL("¡{1} cambió objetos con su oponente!", user.pbThis))
      @battle.pbDisplay(_INTL("{1} obtuvo {2}.", user.pbThis, user.itemName))
      @battle.pbDisplay(_INTL("{1} obtuvo {2}.", target.pbThis, target.itemName))
    end
    user.pbHeldItemTriggerCheck
    target.pbHeldItemTriggerCheck
  end
end
