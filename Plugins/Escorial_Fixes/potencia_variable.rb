#===============================================================================
# Pokémon Escorial - Movimientos de potencia variable
#
# El Deluxe Battle Kit pide la potencia con "pbBaseDamage", pero en esta base los
# movimientos la cambian en "pbBasePower". Por eso todos los que tienen potencia
# variable (Patada Baja, Giro Bola, Acróbata, Erupción, Puño Ludópata...) hacían
# siempre el daño de su potencia fija. Esto une los dos nombres.
#===============================================================================
class Battle::Move
  def pbBaseDamage(base_power, user, target)
    return pbBasePower(base_power, user, target)
  end

  def pbBaseDamageMultiplier(damageMult, user, target)
    return pbBasePowerMultiplier(damageMult, user, target)
  end
end
