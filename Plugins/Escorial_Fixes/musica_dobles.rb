# En los dobles suena el tema del ultimo entrenador. Si Mister va con Hita, manda el de Mister.
alias escorial_dobles_pbGetTrainerBattleBGM pbGetTrainerBattleBGM unless defined?(escorial_dobles_pbGetTrainerBattleBGM)
def pbGetTrainerBattleBGM(trainer)
  if trainer.is_a?(Array) && trainer.any? { |t| t.trainer_type == :HITA }
    mister = trainer.find { |t| t.trainer_type == :DISCORDLEGEND }
    return escorial_dobles_pbGetTrainerBattleBGM(mister) if mister
  end
  return escorial_dobles_pbGetTrainerBattleBGM(trainer)
end
