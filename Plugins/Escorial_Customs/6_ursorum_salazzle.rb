#===============================================================================
# Pokémon Escorial - Ursorum y el Salazzle de Félix (Raúl, 28 dic 2026)
#   Ursorum:  Protector de la Corona (habilidad) y Zarpazo Madroño
#   Salazzle: Huida Hábil (habilidad) y Lengua Viperina, que usa el efecto de
#             Veneno X y está solo en PBS/moves.txt
#===============================================================================

# Ursorum - Protector de la Corona: +1 Defensa al entrar, solo la primera vez de
# cada combate (30 dic: Raúl pidió bajarla; antes subía también la Velocidad)
Battle::AbilityEffects::OnSwitchIn.add(:PROTECTORCORONA,
  proc { |ability, battler, battle, switch_in|
    next if battler.abilityUsedOnce?
    battler.markAbilityUsedOnce
    stats = [:DEFENSE].select { |s| battler.pbCanRaiseStatStage?(s, battler) }
    next if stats.empty?
    battle.pbShowAbilitySplash(battler)
    anim = true
    stats.each { |s| anim = false if battler.pbRaiseStatStage(s, 1, battler, anim) }
    battle.pbHideAbilitySplash(battler)
  }
)

# Ursorum - Zarpazo Madroño: 30 % de confundir o de bajar la Velocidad (al azar;
# si una de las dos cosas no se puede, hace la otra)
class Battle::Move::EscorialZarpazoMadrono < Battle::Move
  def pbAdditionalEffect(user, target)
    return if target.fainted? || target.damageState.substitute
    return if !target.affectedByAdditionalEffects?
    confunde = target.pbCanConfuse?(user, false, self)
    frena    = target.pbCanLowerStatStage?(:SPEED, user, self)
    if confunde && (!frena || @battle.pbRandom(2) == 0)
      target.pbConfuse
    elsif frena
      target.pbLowerStatStage(:SPEED, 1, user)
    end
  end
end
Battle::AI::Handlers::MoveEffectAgainstTargetScore.copy("ConfuseTarget", "EscorialZarpazoMadrono")

#===============================================================================
# Salazzle - Huida Hábil: al cambiarla, el que entra puede atacar ese mismo turno
#===============================================================================
class Battle
  alias escorial_huida_pbAttackPhaseSwitch pbAttackPhaseSwitch
  def pbAttackPhaseSwitch
    huyen = []
    if !escorial_combate_online?
      pbPriority.each do |b|
        next if b.fainted? || @choices[b.index][0] != :SwitchOut
        next if !b.hasActiveAbility?(:HUIDAHABIL)
        huyen.push([b.index, b.pokemon])
        EscorialCustoms.anunciar(self, b, _INTL("¡{1} se escabulle sin perder el turno!", b.pbThis))
      end
    end
    escorial_huida_pbAttackPhaseSwitch
    return if decided?
    huyen.each do |idx, huida|
      # Si la han debilitado mientras huía (Persecución), no hay turno extra
      next if huida.fainted? || @battlers[idx].fainted? || @battlers[idx].pokemon == huida
      escorial_elegir_ataque(idx)
      return if decided?
    end
  end

  # Contra otra persona por internet los turnos ya están enviados: ahí no se usa
  def escorial_combate_online?
    return false if !defined?(VMS) || !VMS.is_connected? || @internalBattle
    return !$game_temp.vms[:battle_player].nil? || $game_temp.vms[:mb_in_battle] ? true : false
  end

  def escorial_elegir_ataque(idx)
    pbClearChoice(idx)
    if @controlPlayer || !pbOwnedByPlayer?(idx)
      @battleAI.escorial_elegir_ataque(idx)
    else
      loop { break if pbFightMenu(idx) || decided? }
      @scene.pbBeginAttackPhase
    end
    pbCalculatePriority(false, [idx])
  end
end

class Battle::AI
  # Como pbDefaultChooseEnemyCommand, pero solo puede elegir movimiento
  def escorial_elegir_ataque(idx)
    set_up(idx)
    return if @battle.pbAutoFightMenu(idx)
    @escorial_solo_ataque = true
    pbRegisterEnemySpecialAction(idx)
    pbChooseMove(pbGetMoveScores)
    pbRegisterEnemySpecialAction2(idx)
  ensure
    @escorial_solo_ataque = false
  end

  # Con todos los movimientos malos la IA intenta cambiar otra vez: aquí no puede
  alias escorial_huida_pbChooseToSwitchOut pbChooseToSwitchOut
  def pbChooseToSwitchOut(terrible_moves = false)
    return false if @escorial_solo_ataque
    return escorial_huida_pbChooseToSwitchOut(terrible_moves)
  end
end

# La IA se escabulle si el rival tiene un ataque supereficaz contra ella
Battle::AI::Handlers::ShouldSwitch.add(:huida_habil,
  proc { |battler, reserves, ai, battle|
    next false if !battler.has_active_ability?(:HUIDAHABIL)
    peligro = false
    ai.each_foe_battler(battler.side) do |b, i|
      b.battler.eachMove do |m|
        next if !m.damagingMove? || (m.pp == 0 && m.total_pp > 0)
        eff = battler.effectiveness_of_type_against_battler(m.type, b, m)
        peligro = true if Effectiveness.super_effective?(eff)
      end
    end
    next peligro
  }
)
