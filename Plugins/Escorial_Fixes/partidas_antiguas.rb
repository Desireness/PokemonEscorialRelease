#===============================================================================
# Pokémon Escorial - Partidas de antes de que existiera el aviso de la plaza
#
# Al salir del gimnasio de Hernán (mapa 130, evento 34) el prota dice "Debería
# acercarme a la plaza" y se enciende el 124, que lanza la escena del partido en
# La Plaza (48). Quien ganó a Hernán antes de que se añadiera, o no llegó a verlo,
# se quedaba sin escena. Con esto, al entrar en La Plaza con la 3ª medalla y sin
# haber avanzado más, la escena salta igual. En partidas normales no hace nada.
#===============================================================================
EventHandlers.add(:on_enter_map, :escorial_partidas_antiguas,
  proc { |_old_map_id|
    next if !$player || !$game_switches || !$game_map
    next if !$player.badges[2]
    # La medalla ya está: que la historia también lo sepa
    if !$game_switches[6]
      $game_switches[6] = true
      $game_map.need_refresh = true
    end
    next if $game_map.map_id != 48
    # 124: aviso dado. 125: escena vista. Los demás son de más adelante.
    next if [124, 125, 126, 127, 131, 139, 142, 7].any? { |s| $game_switches[s] }
    $game_switches[124] = true
    $game_map.need_refresh = true
  }
)
