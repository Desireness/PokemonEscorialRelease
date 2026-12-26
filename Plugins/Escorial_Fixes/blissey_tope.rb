# encoding: utf-8
# Sala de entrenamiento: las Blissey de Gerardo van siempre al level cap del momento.
EventHandlers.add(:on_trainer_load, :escorial_blissey_al_tope,
  proc { |trainer|
    next if !trainer || trainer.trainer_type != :GENTLEMAN || trainer.name != "Gerardo"
    nivel = EscorialLevelCap.tope
    trainer.party.each do |pkmn|
      pkmn.level = nivel
      pkmn.calc_stats
      pkmn.heal
    end
  }
)
