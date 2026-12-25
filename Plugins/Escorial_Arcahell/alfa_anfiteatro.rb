#===============================================================================
# Pokémon Escorial - Combates contra Pokémon alfa que no son especie propia
#
# Se puede derrotar, pero no capturar ni huir de él. Devuelve true solo si el
# jugador lo derrota. Para cambiar el Pokémon del anfiteatro, tocar ESPECIE.
#===============================================================================
module EscorialAlfaAnfiteatro
  ESPECIE     = :RAPIDASH   # provisional, hasta tener el definitivo
  FORMA       = 2           # Rapidash alfa (Fuego/Fantasma); sprite provisional
  HABILIDAD   = :ALZAMIENTOESPECTRAL
  NIVEL       = 49
  BARRAS_VIDA = 2           # multiplica sus PS (1 = PS normales)
  ATAQUES     = [:ESTAMPIDAFUNESTA, :FLAREBLITZ, :HIGHHORSEPOWER, :MEGAHORN]
end

def pbCombateAlfaAnfiteatro
  pkmn = Pokemon.new(EscorialAlfaAnfiteatro::ESPECIE, EscorialAlfaAnfiteatro::NIVEL)
  pkmn.form_simple = EscorialAlfaAnfiteatro::FORMA
  pkmn.ability = EscorialAlfaAnfiteatro::HABILIDAD
  GameData::Stat.each_main { |s| pkmn.iv[s.id] = Pokemon::IV_STAT_LIMIT }
  pkmn.shiny = false
  pkmn.forget_all_moves
  EscorialAlfaAnfiteatro::ATAQUES.each { |m| pkmn.learn_move(m) }
  pkmn.hp_level = EscorialAlfaAnfiteatro::BARRAS_VIDA
  pkmn.calc_stats
  pkmn.hp = pkmn.totalhp
  setBattleRule("disablePokeBalls")
  setBattleRule("cannotRun")
  setBattleRule("battleBGM", "Battle roaming")
  return WildBattle.start_core(pkmn) == Battle::Outcome::WIN
end
