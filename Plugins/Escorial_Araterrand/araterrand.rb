#===============================================================================
# Fortuna Peluda (Araterrand): +1 al índice de golpe crítico (como Afortunado).
# Cambia el "+ 1" por "+ 2" si quieres que sea aún más bestia.
#===============================================================================
Battle::AbilityEffects::CriticalCalcFromUser.add(:FORTUNAPELUDA,
  proc { |ability, user, target, c|
    next c + 1
  }
)
