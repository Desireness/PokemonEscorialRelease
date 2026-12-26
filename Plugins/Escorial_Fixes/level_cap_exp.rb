#===============================================================================
# Pokémon Escorial - El level cap tampoco se puede saltar con un combate
#
# El script de combate solo cortaba la experiencia a quien YA estaba en el tope:
# uno que estuviera un nivel por debajo podía pasarse varios de golpe. Aquí la
# experiencia se recorta justo en el nivel del tope (ver level_cap.rb).
#===============================================================================
module GameData
  class GrowthRate
    alias escorial_cap_add_exp add_exp unless method_defined?(:escorial_cap_add_exp)

    def add_exp(exp1, exp2)
      total = escorial_cap_add_exp(exp1, exp2)
      return total if !$escorial_cap_combate
      limite = minimum_exp_for_level(EscorialLevelCap.tope)
      return [total, [limite, exp1].max].min
    end
  end
end

class Battle
  alias escorial_cap_pbGainExpOne pbGainExpOne unless method_defined?(:escorial_cap_pbGainExpOne)

  def pbGainExpOne(*args)
    $escorial_cap_combate = true
    escorial_cap_pbGainExpOne(*args)
    # El aviso del script solo conoce las medallas; con las 8 se da aquí.
    pkmn = pbParty(0)[args[0]]
    if args[5] != false && $player.badge_count >= 8 && pkmn && pkmn.level >= EscorialLevelCap.tope &&
       pkmn.level < GameData::GrowthRate.max_level
      pbDisplayPaused(_INTL("¡{1} ha alcanzado el límite de nivel y no puede ganar más experiencia!", pkmn.name))
    end
  ensure
    $escorial_cap_combate = false
  end
end
