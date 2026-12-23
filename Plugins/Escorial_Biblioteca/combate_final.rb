#===============================================================================
# Pokémon Escorial - Final de la toma de la biblioteca
#===============================================================================

# La trampa de Osama: envenena a todo el equipo. Como en cualquier combate, los
# de tipo Veneno o Acero y los que tienen Inmunidad no se envenenan.
def pbTrampaDeVeneno
  $game_screen.start_flash(Color.new(168, 72, 200, 220), 16)
  pbSEPlay("Poison step")
  $player.able_party.each do |pkmn|
    next if pkmn.hasType?(:POISON) || pkmn.hasType?(:STEEL)
    next if pkmn.hasAbility?(:IMMUNITY) || pkmn.hasAbility?(:PASTELVEIL)
    pkmn.status = :POISON
    pkmn.statusCount = 0
  end
  pbWait(0.8)
end

# Combate doble: el jugador y Edu contra Osama y Wael. Devuelve true si se gana.
# Al haber dos rivales no sale la animación VS de Wael.
def pbCombateWaelOsama
  pbRegisterPartner(:GYMLEADEREDU, "Eduardo", 1)
  setBattleRule("double")
  ganado = TrainerBattle.start(:OSAMA, "Osama", :SEGARRO, "Wael", 2)
  pbDeregisterPartner
  return ganado
end
