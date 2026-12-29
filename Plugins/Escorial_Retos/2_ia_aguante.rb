#===============================================================================
# Pokémon Escorial - La IA de Raúl en el búnker
#
# Solo en ese combate: mira cuánto le puede hacer el rival a cada uno de los
# suyos y saca al que mejor lo aguanta. Typhlosion se queda para el final.
#===============================================================================
module EscorialAguante
  MARCA     = "EscorialAguante"
  AMENAZA   = 0.20   # si el rival puede quitarle más de esto, se plantea cambiar
  MEJORA    = 0.90   # el que entra tiene que recibir como mucho este tanto
  PROB      = 90     # % de cambiar cuando le conviene
  PROB_SEGUIDO = 60  # % si acaba de entrar (freno para no cambiar todos los turnos)

  module_function

  # Parte de los PS totales que puede quitar el mejor ataque del rival
  def amenaza(ai, pkmn, battler = nil)
    peor = 0.0
    ai.each_foe_battler(ai.user.side) do |b, _i|
      b.battler.eachMove do |m|
        next if m.statusMove? || (m.pp == 0 && m.total_pp > 0)
        tipo = m.pbCalcType(b.battler)
        next if ai.pokemon_can_absorb_move?(battler || pkmn, m, tipo)
        eff = Effectiveness.calculate(tipo, *pkmn.types)
        next if eff <= 0
        poder = m.power
        poder = 80 if poder <= 1
        fisico = m.physicalMove?(tipo)
        at = (fisico) ? b.rough_stat(:ATTACK) : b.rough_stat(:SPECIAL_ATTACK)
        df = (fisico) ? pkmn.defense : pkmn.spdef
        df = df * 3 / 2 if pkmn.hasItem?(:EVIOLITE)
        if pkmn.hasAbility?(:UNAWARE)
          at = (fisico) ? b.battler.attack : b.battler.spatk
        end
        d = ((((2.0 * b.level / 5) + 2) * poder * at / df) / 50) + 2
        d *= 1.5 if b.has_type?(tipo)
        d *= eff / Effectiveness::NORMAL_EFFECTIVE_MULTIPLIER
        peor = [peor, d / pkmn.totalhp].max
      end
    end
    return peor
  end

  def activa?(ai); return ai.trainer && ai.trainer.has_skill_flag?(MARCA); end

  # Lo que le quedaría a uno del banquillo tras entrar y comerse el golpe
  def vida_al_entrar(ai, pkmn)
    trampas = ai.calculate_entry_hazard_damage(pkmn, ai.user.index & 1)
    return ((pkmn.hp - trampas) / pkmn.totalhp.to_f) - amenaza(ai, pkmn)
  end
end

class Battle::AI::AITrainer
  alias escorial_aguante_set_up_skill_flags set_up_skill_flags unless method_defined?(:escorial_aguante_set_up_skill_flags)
  def set_up_skill_flags
    escorial_aguante_set_up_skill_flags
    return if !@trainer.is_a?(NPCTrainer) || @trainer.trainer_type != :HACKER || @trainer.version != 2
    @skill_flags.push(EscorialAguante::MARCA)
    @skill_flags.push("ReserveLastPokemon") if !@skill_flags.include?("ReserveLastPokemon")
  end
end

Battle::AI::Handlers::ShouldSwitch.add(:escorial_aguante,
  proc { |battler, reserves, ai, battle|
    next false if !EscorialAguante.activa?(ai)
    pkmn = battler.battler.pokemon
    ahora = EscorialAguante.amenaza(ai, pkmn, battler)
    next false if ahora < EscorialAguante::AMENAZA
    # El último no cuenta: se guarda
    ultimo = battle.pbParty(battler.index).last
    mejor = reserves.reject { |r| r.equal?(ultimo) }.select { |r| EscorialAguante.vida_al_entrar(ai, r) > 0.15 }
                    .map { |r| EscorialAguante.amenaza(ai, r) }.min
    next false if !mejor || mejor > ahora * EscorialAguante::MEJORA
    prob = (battler.battler.turnCount <= 1) ? EscorialAguante::PROB_SEGUIDO : EscorialAguante::PROB
    next ai.pbAIRandom(100) < prob
  }
)

# Si el que está ya aguanta bien, no se va (salvo que salga a curarse)
Battle::AI::Handlers::ShouldNotSwitch.add(:escorial_aguante,
  proc { |battler, reserves, ai, battle|
    next false if !EscorialAguante.activa?(ai)
    next false if battler.effects[PBEffects::PerishSong] == 1
    pkmn = battler.battler.pokemon
    if battler.hp < battler.totalhp / 2
      next false if battler.ability_id == :REGENERATOR
      next false if battler.ability_id == :NATURALCURE && battler.status != :NONE
    end
    aqui = EscorialAguante.amenaza(ai, pkmn, battler)
    ultimo = battle.pbParty(battler.index).last
    otros = reserves.reject { |r| r.equal?(ultimo) }
    next true if otros.empty?
    # Ni si el que entraría quedaría peor que quedándose
    next true if aqui < EscorialAguante::AMENAZA
    fuera = otros.map { |r| EscorialAguante.vida_al_entrar(ai, r) }.max
    next fuera < (battler.hp / battler.totalhp.to_f) - aqui
  }
)

class Battle::AI
  alias escorial_aguante_choose_best choose_best_replacement_pokemon unless method_defined?(:escorial_aguante_choose_best)
  def choose_best_replacement_pokemon(idxBattler, terrible_moves = false)
    return escorial_aguante_choose_best(idxBattler, terrible_moves) if !EscorialAguante.activa?(self)
    party = @battle.pbParty(idxBattler)
    quien = party.each_index.select { |i| @battle.pbCanSwitchIn?(idxBattler, i) }
    return -1 if quien.empty?
    sin_ultimo = quien.reject { |i| i == party.length - 1 }
    if sin_ultimo.empty?
      return (terrible_moves) ? quien[0] : -1
    end
    return sin_ultimo.max_by { |i| EscorialAguante.vida_al_entrar(self, party[i]) }
  end
end
