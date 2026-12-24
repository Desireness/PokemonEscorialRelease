#===============================================================================
# Pokémon Escorial - Segunda tanda (24 dic 2026)
#   Personajes: Sergio/Reser (Bellibolt), Charlie (Blaziken), Ralf/Raúl (Typhlosion)
#   Araterrand
#   Alfas: Arcahell, Rapidash, Furret y Ceruledge
#===============================================================================
module EscorialCustoms
  DJ_MULT             = 1.3   # Hora del DJ: movimientos especiales y de sonido
  LOTO_QUEMAR         = 10    # % de quemar de Loto Azul
  LOTO_CONGELAR       = 10    # % de congelar de Loto Azul
  ESPECTRAL_FANTASMA  = 1.5   # Alzamiento Espectral: sus ataques Fantasma
  ESPECTRAL_SINIESTRO = 0.5   # Alzamiento Espectral: daño Siniestro que recibe
  OSARIO_TURNOS       = 2     # Caminante del Osario: turnos con más defensa
  OSARIO_MULT         = 2.0
  HURTO_VECES         = 3     # Furret: objetos de la mochila que roba por combate
  HURTO_VIDA          = 0.5   # Furret: roba para curarse con esta vida o menos

  # Lo que Furret puede sacar de la mochila => PS que cura (nil = todo)
  HURTO_CURAS = {
    :ORANBERRY => 10, :POTION => 20, :BERRYJUICE => 20, :FRESHWATER => 30, :SODAPOP => 50,
    :SUPERPOTION => 60, :LEMONADE => 70, :MOOMOOMILK => 100, :HYPERPOTION => 120,
    :MAXPOTION => nil, :FULLRESTORE => nil
  }
end

class Battle::Battler
  attr_accessor :escorial_opium        # rivales que ya le han subido el Ataque
  attr_accessor :escorial_hurtos       # objetos robados de la mochila

  alias escorial_tanda2_pbInitEffects pbInitEffects
  def pbInitEffects(batonPass)
    escorial_tanda2_pbInitEffects(batonPass)
    @escorial_opium = []
  end
end

#===============================================================================
# Sergio (Reser) - Hora del DJ
#===============================================================================
Battle::AbilityEffects::DamageCalcFromUser.add(:HORADELDJ,
  proc { |ability, user, target, move, mults, power, type|
    mults[:power_multiplier] *= EscorialCustoms::DJ_MULT if move.specialMove? || move.soundMove?
  }
)

# 808: confunde; el doble de potencia si el rival tiene algún estado o está confuso
class Battle::Move::Escorial808 < Battle::Move::ConfuseTarget
  def pbBasePower(base_power, user, target)
    return base_power * 2 if target.pbHasAnyStatus? || target.effects[PBEffects::Confusion] > 0
    return base_power
  end
end

#===============================================================================
# Charlie - Cadena de Opium: el rival no puede cambiar; si es del mismo género,
# sube el Ataque
#===============================================================================
Battle::AbilityEffects::TrappingByTarget.add(:CADENADEOPIUM,
  proc { |ability, switcher, bearer, battle|
    next true
  }
)

module EscorialCustoms
  module_function

  def opium(battle, battler)
    return if battler.fainted? || !battler.hasActiveAbility?(:CADENADEOPIUM)
    battler.escorial_opium ||= []
    nuevos = battle.allOtherSideBattlers(battler.index).select do |b|
      !b.fainted? && !battler.escorial_opium.include?(b.pokemon)
    end
    return if nuevos.empty?
    nuevos.each { |b| battler.escorial_opium.push(b.pokemon) }
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("¡{1} encadena al rival! ¡No hay escapatoria!", battler.pbThis))
    iguales = nuevos.count { |b| [0, 1].include?(b.gender) && b.gender == battler.gender }
    if iguales > 0 && battler.pbCanRaiseStatStage?(:ATTACK, battler)
      battler.pbRaiseStatStage(:ATTACK, iguales, battler)
    end
    battle.pbHideAbilitySplash(battler)
  end
end

class Battle
  alias escorial_tanda2_pbOnBattlerEnteringBattle pbOnBattlerEnteringBattle
  def pbOnBattlerEnteringBattle(battler_index, skip_event_reset = false)
    escorial_tanda2_pbOnBattlerEnteringBattle(battler_index, skip_event_reset)
    return if decided?
    pbPriority(true).each { |b| EscorialCustoms.opium(self, b) }
  end
end

#===============================================================================
# Ralf (Raúl) - Loto Azul: sus ataques pueden quemar o congelar
#===============================================================================
Battle::AbilityEffects::OnDealingHit.add(:LOTOAZUL,
  proc { |ability, user, target, move, battle|
    next if !move.damagingMove? || target.fainted?
    next if !target.affectedByAdditionalEffects?
    next if target.hasActiveAbility?(:SHIELDDUST) && !target.beingMoldBroken?
    r = battle.pbRandom(100)
    if r < EscorialCustoms::LOTO_QUEMAR
      next if !target.pbCanBurn?(user, false)
      battle.pbShowAbilitySplash(user)
      target.pbBurn(user)
      battle.pbHideAbilitySplash(user)
    elsif r < EscorialCustoms::LOTO_QUEMAR + EscorialCustoms::LOTO_CONGELAR
      next if !target.pbCanFreeze?(user, false)
      battle.pbShowAbilitySplash(user)
      target.pbFreeze(user)
      battle.pbHideAbilitySplash(user)
    end
  }
)

# Erupción Celeste: como Erupción, pero al revés (20 con toda la vida, 150 sin ella)
class Battle::Move::EscorialErupcionCeleste < Battle::Move
  def pbBasePower(base_power, user, target)
    return 150 - (130 * user.hp / user.totalhp)
  end
end
Battle::AI::Handlers::MoveBasePower.copy("PowerHigherWithUserHP", "EscorialErupcionCeleste")

#===============================================================================
# Araterrand - Pelo Trampa: evita el primer movimiento supereficaz del combate
# (Hilo Negro usa el efecto de Persecución y está solo en PBS/moves.txt)
#===============================================================================
Battle::AbilityEffects::MoveImmunity.add(:PELOTRAMPA,
  proc { |ability, user, target, move, type, battle, show_message|
    next false if !move.damagingMove? || !type || target.abilityUsedOnce?
    next false if !Effectiveness.super_effective?(target.damageState.typeMod)
    if show_message
      target.markAbilityUsedOnce
      battle.pbShowAbilitySplash(target)
      battle.pbDisplay(_INTL("¡{1} se ha enredado en los pelos de {2}!", move.name, target.pbThis(true)))
      battle.pbHideAbilitySplash(target)
    end
    next true
  }
)

#===============================================================================
# Arcahell - Mirada del Inframundo: igual que Intimidación
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.copy(:INTIMIDATE, :MIRADAINFRAMUNDO)

#===============================================================================
# Rapidash alfa - Alzamiento Espectral: niebla propia. No es el campo de niebla
# normal, porque ese también protegería al rival y Estampida Funesta no quemaría.
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:ALZAMIENTOESPECTRAL,
  proc { |ability, battler, battle, switch_in|
    EscorialCustoms.anunciar(battle, battler,
      _INTL("¡Una niebla espectral envuelve a {1}!", battler.pbThis(true)))
  }
)
Battle::AbilityEffects::StatusImmunity.add(:ALZAMIENTOESPECTRAL,
  proc { |ability, battler, status|
    next true
  }
)
Battle::AbilityEffects::DamageCalcFromUser.add(:ALZAMIENTOESPECTRAL,
  proc { |ability, user, target, move, mults, power, type|
    mults[:power_multiplier] *= EscorialCustoms::ESPECTRAL_FANTASMA if type == :GHOST
  }
)
Battle::AbilityEffects::DamageCalcFromTarget.add(:ALZAMIENTOESPECTRAL,
  proc { |ability, user, target, move, mults, power, type|
    mults[:power_multiplier] *= EscorialCustoms::ESPECTRAL_SINIESTRO if type == :DARK
  }
)

# Estampida Funesta: quema y quita 5 PP al último movimiento del rival
class Battle::Move::EscorialEstampida < Battle::Move::BurnTarget
  PP = 5

  def pbAdditionalEffect(user, target)
    super
    return if target.fainted? || target.damageState.substitute
    ultimo = target.pbGetMoveWithID(target.lastRegularMoveUsed)
    return if !ultimo || ultimo.pp == 0 || ultimo.total_pp <= 0
    quita = [PP, ultimo.pp].min
    target.pbSetPP(ultimo, ultimo.pp - quita)
    @battle.pbDisplay(_INTL("¡El movimiento {2} de {1} ha perdido {3} PP!",
                            target.pbThis(true), ultimo.name, quita))
  end
end

#===============================================================================
# Furret alfa - Hurto Especializado: se lleva el objeto del rival al pegarle y,
# si va mal de vida, le roba una cura al jugador de la mochila (y se la bebe)
#===============================================================================
Battle::AbilityEffects::OnEndOfUsingMove.add(:HURTOESPECIALIZADO,
  proc { |ability, user, targets, move, battle|
    next if !move.damagingMove? || user.fainted? || user.item
    victima = targets.find do |b|
      b.item && !b.damageState.unaffected && !b.damageState.substitute &&
        !b.unlosableItem?(b.item) && !user.unlosableItem?(b.item) &&
        !(b.hasActiveAbility?(:STICKYHOLD) && !b.beingMoldBroken?)
    end
    next if !victima
    # Si es salvaje no se tocan los objetos iniciales: al jugador se le devuelve
    # el suyo al acabar el combate
    battle.pbShowAbilitySplash(user)
    if user.wild?
      user.item    = victima.item_id
      victima.item = nil
      victima.effects[PBEffects::ChoiceBand] = nil
    else
      battle.swapHeldItems(user, victima)
    end
    battle.pbDisplay(_INTL("¡{1} robó {3} de {2}!", user.pbThis, victima.pbThis(true), user.itemName))
    battle.pbHideAbilitySplash(user)
    user.pbHeldItemTriggerCheck
  }
)

Battle::AbilityEffects::EndOfRoundEffect.add(:HURTOESPECIALIZADO,
  proc { |ability, battler, battle|
    next if !battle.internalBattle || !battler.opposes? || !battler.canHeal?
    next if battler.hp > battler.totalhp * EscorialCustoms::HURTO_VIDA
    battler.escorial_hurtos ||= 0
    next if battler.escorial_hurtos >= EscorialCustoms::HURTO_VECES
    curas = EscorialCustoms::HURTO_CURAS.keys.select { |i| GameData::Item.exists?(i) && $bag.has?(i) }
    next if curas.empty?
    cura = curas[battle.pbRandom(curas.length)]
    next if !$bag.remove(cura)
    battler.escorial_hurtos += 1
    battle.pbShowAbilitySplash(battler)
    battle.pbDisplay(_INTL("¡{1} te ha robado {2} de la mochila y se lo ha tomado!",
                           battler.pbThis, GameData::Item.get(cura).name))
    battler.pbRecoverHP(EscorialCustoms::HURTO_CURAS[cura] || battler.totalhp)
    battle.pbDisplay(_INTL("¡{1} ha recuperado PS!", battler.pbThis))
    battle.pbHideAbilitySplash(battler)
  }
)

#===============================================================================
# Ceruledge alfa - Caminante del Osario: los dos primeros turnos, mucha defensa
#===============================================================================
Battle::AbilityEffects::OnSwitchIn.add(:CAMINANTEDELOSARIO,
  proc { |ability, battler, battle, switch_in|
    EscorialCustoms.anunciar(battle, battler,
      _INTL("¡{1} se cubre con una armadura de huesos!", battler.pbThis))
  }
)
Battle::AbilityEffects::DamageCalcFromTarget.add(:CAMINANTEDELOSARIO,
  proc { |ability, user, target, move, mults, power, type|
    mults[:defense_multiplier] *= EscorialCustoms::OSARIO_MULT if target.turnCount <= EscorialCustoms::OSARIO_TURNOS
  }
)
Battle::AbilityEffects::EndOfRoundEffect.add(:CAMINANTEDELOSARIO,
  proc { |ability, battler, battle|
    next if battler.turnCount != EscorialCustoms::OSARIO_TURNOS
    EscorialCustoms.anunciar(battle, battler,
      _INTL("¡La armadura de huesos de {1} se ha caído a trozos!", battler.pbThis(true)))
  }
)

# Lanza del Osario: arroja su arma y deja de ser de tipo Acero
class Battle::Move::EscorialLanzaOsario < Battle::Move
  def pbMoveFailed?(user, targets)
    if !user.pbHasType?(:STEEL)
      @battle.pbDisplay(_INTL("¡{1} ya no tiene su lanza!", user.pbThis))
      return true
    end
    return false
  end

  def pbEffectAfterAllHits(user, target)
    return if target.damageState.unaffected || !user.pbHasType?(:STEEL)
    user.types = user.types.reject { |t| t == :STEEL }
    user.effects[PBEffects::ExtraType] = nil if user.effects[PBEffects::ExtraType] == :STEEL
    @battle.pbDisplay(_INTL("¡{1} ha perdido su lanza y ya no es de tipo Acero!", user.pbThis))
    @battle.scene.pbRefreshOne(user.index)
  end
end
Battle::AI::Handlers::MoveFailureCheck.add("EscorialLanzaOsario",
  proc { |move, user, ai, battle|
    next !user.has_active_type?(:STEEL) if user.respond_to?(:has_active_type?)
    next !user.battler.pbHasType?(:STEEL)
  }
)
