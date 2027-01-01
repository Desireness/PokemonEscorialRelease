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
  EscorialAlfaFuerza.dar(pkmn, EscorialAlfaAnfiteatro::BARRAS_VIDA)
  setBattleRule("disablePokeBalls")
  setBattleRule("cannotRun")
  setBattleRule("battleBGM", "Battle roaming")
  return WildBattle.start_core(pkmn) == Battle::Outcome::WIN
end

# Pausa entre los combates seguidos del anfiteatro (Raúl, 30 dic 2026).
# Cura con el Curaportátil sin gastar carga, así siempre sirve en las dos pausas.
def pbDescansoAnfiteatro
  pbDescansoCombate(_INTL("Tienes un momento de respiro.\n¿Usas el Curaportátil?"))
end

# Igual, para cualquier pausa entre dos combates. Sin nombrar el Curaportátil,
# que puede no tenerse (jardín, mapa 171: entre los esbirros y Hita).
def pbDescansoCombate(pregunta = _INTL("Tienes un momento de respiro.\n¿Curas a tu equipo?"))
  return if $player.party.all? { |p| p.egg? || (p.hp == p.totalhp && p.status == :NONE && p.moves.all? { |m| m.pp == m.total_pp }) }
  return if !pbConfirmMessage(pregunta)
  $player.heal_party
  pbMEPlay("Pkmn healing")
  pbMessage(_INTL("¡Tu equipo Pokémon se ha curado al completo!"))
end
