#===============================================================================
# Pokémon Escorial - Derrota antes de hablar con Mister
#-------------------------------------------------------------------------------
# Si el jugador pierde un combate antes de terminar su primera conversación con
# Mister (interruptor local A del evento 1 de La Manguilla, mapa 32), vuelve al
# punto de inicio del juego y la Intro se repite desde el principio.
# Después de hablar con Mister, la derrota funciona como siempre: al último
# Centro Pokémon visitado o, si no hay ninguno, al Home de metadata.txt
# (Centro Pokémon Plaza).
#===============================================================================
module EscorialDerrota
  MAPA_MISTER   = 32
  EVENTO_MISTER = 1

  def self.antes_de_mister?
    return false if !$game_self_switches
    return !$game_self_switches[[MAPA_MISTER, EVENTO_MISTER, "A"]]
  end
end

alias escorial_pbStartOver pbStartOver unless defined?(escorial_pbStartOver)

def pbStartOver(game_over = false)
  if EscorialDerrota.antes_de_mister? && !pbInBugContest?
    $stats.blacked_out_count += 1
    $player.heal_party
    pbMessage("\\w[]\\wm\\c[12]\\l[3]" +
              _INTL("Todo se vuelve negro... y vuelves a empezar desde el principio."))
    pbCancelVehicles
    Followers.clear
    $game_temp.player_new_map_id    = $data_system.start_map_id
    $game_temp.player_new_x         = $data_system.start_x
    $game_temp.player_new_y         = $data_system.start_y
    $game_temp.player_new_direction = 2
    pbDismountBike
    $scene.transfer_player if $scene.is_a?(Scene_Map)
    $game_map.refresh
    return
  end
  escorial_pbStartOver(game_over)
end
