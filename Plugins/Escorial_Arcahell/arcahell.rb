#===============================================================================
# Pokémon Escorial - Arcahell, el Pokémon alfa de la Casita del Príncipe
#
# Combate contra Arcahell: se puede derrotar, pero no capturar ni huir de él.
# Devuelve true solo si el jugador lo derrota.
#===============================================================================
module EscorialArcahell
  NIVEL       = 66
  BARRAS_VIDA = 2   # multiplica sus PS (1 = PS normales)
end

def pbCombateArcahell
  pkmn = Pokemon.new(:ARCAHELL, EscorialArcahell::NIVEL)
  GameData::Stat.each_main { |s| pkmn.iv[s.id] = Pokemon::IV_STAT_LIMIT }
  pkmn.shiny = false
  pkmn.hp_level = EscorialArcahell::BARRAS_VIDA
  pkmn.calc_stats
  pkmn.hp = pkmn.totalhp
  setBattleRule("disablePokeBalls")
  setBattleRule("cannotRun")
  setBattleRule("battleBGM", "Battle roaming")
  return WildBattle.start_core(pkmn) == Battle::Outcome::WIN
end
