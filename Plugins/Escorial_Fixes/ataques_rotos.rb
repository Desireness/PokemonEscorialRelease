#===============================================================================
# Ataques que cerraban el juego, lo dejaban colgado o no hacían nada.
# Son fallos de la base y del Deluxe Battle Kit; aquí se corrigen sin tocarlos.
#===============================================================================

# Zona Mágica: al terminarse a los 5 turnos se cerraba el juego.
class Battle::Battler
  def pbItemTerrainStatBoostCheck
    pbItemOnWeatherChange(@battle.field.weather)
    pbItemOnTerrainChange(@battle.field.terrain)
  end
end

# Cambio de Banda: se cerraba el juego en cualquier combate doble.
class Battle::Move::UserSwapsPositionsWithAlly
  def pbEffectGeneral(user)
    user.effects[PBEffects::AllySwitchRate] *= (Settings::MECHANICS_GENERATION >= 6) ? 3 : 2
    a, b = user.index, @idxAlly
    return if !@battle.pbSwapBattlers(a, b)
    if @battle.battlers[b].effects[PBEffects::Commanding] >= 0
      @battle.pbDisplay(_INTL("¡{1} se ha movido!", @battle.battlers[a].pbThis))
    else
      @battle.pbDisplay(_INTL("¡{1} y {2} han intercambiado sus posiciones!",
                              @battle.battlers[b].pbThis, @battle.battlers[a].pbThis(true)))
    end
    [a, b].each { |i| @battle.pbEffectsOnBattlerEnteringPosition(@battle.battlers[i]) }
  end
end

# Plegaria Vital: se abría el equipo sin poder elegir ni salir (colgado).
class Battle::Scene
  alias escorial_plegaria_pbPartyScreen pbPartyScreen
  def pbPartyScreen(idxBattler, canCancel = false, mode = 0, &block)
    mode = 2 if mode == 3
    escorial_plegaria_pbPartyScreen(idxBattler, canCancel, mode, &block)
  end
end

class PokemonPartyScreen
  def show_message(text); pbDisplay(text); end if !method_defined?(:show_message)
end

class Battle::AI   # y si la usaba un rival, se cerraba el juego
  def self.choose_pokemon_to_revive(user)
    ret = nil
    user.battle.eachInTeamFromBattlerIndex(user.index) { |pkmn, _i| ret = pkmn if pkmn.fainted? }
    return ret
  end
end

# Palma Rauda: se cerraba el juego al usarla.
class Battle::Move::FlinchTargetFailsIfTargetNotUsingPriorityMove
  def pbMoveFailed?(user, targets)
    vale = targets.any? { |t| !t.movedThisRound? && (@battle.choices[t.index][4] || 0) > 0 }
    @battle.pbDisplay(_INTL("¡Pero ha fallado!")) if !vale
    return !vale
  end
end

# Decalcomanía: se cerraba el juego si la usaba un entrenador rival.
class Battle::Move::SetUserAndAlliesAbilityToTargetAbility
  alias escorial_pbFailsAgainstTarget? pbFailsAgainstTarget?
  def pbFailsAgainstTarget?(user, target, show_message)
    @valid_targets ||= ([user] + user.allAllies).reject { |b| b.unlosableAbility? }
    escorial_pbFailsAgainstTarget?(user, target, show_message)
  end
end

# Yo Primero: se cerraba el juego casi siempre.
class Battle::Move
  def function; return @function_code; end if !method_defined?(:function)
end

# Psicohojas con Campo Eléctrico: se cerraba el juego si la llevaba un rival.
class Battle::AI::AIMove
  def user_battler; return @ai.user.battler; end if !method_defined?(:user_battler)
end

#-------------------------------------------------------------------------------
# Ataques que no hacían su efecto porque la base los busca con otro nombre.
#-------------------------------------------------------------------------------
# Autotomía (fallaba siempre)
class Battle::Move::UserMakeSubstituteSwitchOut < Battle::Move::UserMakeSubstituteSwitchOutUser; end
# Nitrochoque (más daño si es supereficaz)
class Battle::Move::IncreasePowerSuperEffective < Battle::Move::IncreasePowerIfSuperEffective; end
# Triple Inmersión (solo pegaba una vez)
class Battle::Move::HitThreeTimes < Battle::Move
  def multiHitMove?;            return true; end
  def pbNumHits(user, targets); return 3;    end
end
# Psicorruido (el rival no puede curarse 2 turnos)
class Battle::Move::DisableTargetHealingMoves2Turns < Battle::Move::StartTargetCannotHeal; end
