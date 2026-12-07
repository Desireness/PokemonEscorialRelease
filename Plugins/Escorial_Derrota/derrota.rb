#===============================================================================
# Pokémon Escorial - Derrota al principio del juego
#-------------------------------------------------------------------------------
# Si el jugador pierde un combate antes de que Charlie le lleve a la plaza (y se
# vayan los Rattata de Wael, interruptor 80 "Adios rattatas"), no se le manda al
# Centro Pokémon (que está al otro lado del bloqueo): reaparece en La Manguilla,
# en el punto de inicio (mapa 32, 7,11), con el equipo curado. No se repite la
# escena de la iglesia ni se vuelve a pedir el nombre.
# Después del interruptor 80, la derrota funciona como siempre: al último
# Centro Pokémon visitado o, si no hay ninguno, al Home de metadata.txt.
#===============================================================================
module EscorialDerrota
  SWITCH_RATTATAS_FUERA = 80
  MAPA_INICIO = 32
  X_INICIO    = 7
  Y_INICIO    = 11

  def self.al_principio?
    return false if !$game_switches
    return !$game_switches[SWITCH_RATTATAS_FUERA]
  end
end

alias escorial_pbStartOver pbStartOver unless defined?(escorial_pbStartOver)

def pbStartOver(game_over = false)
  if EscorialDerrota.al_principio? && !pbInBugContest?
    $stats.blacked_out_count += 1
    $player.heal_party
    pbMessage("\\w[]\\wm\\c[12]\\l[3]" +
              _INTL("Todo se vuelve negro... y vuelves a aparecer en La Manguilla."))
    $game_switches[119] = false              # por si acaso: escena de la iglesia
    EscorialHora.soltar if defined?(EscorialHora)
    pbCancelVehicles
    Followers.clear
    $game_temp.player_new_map_id    = EscorialDerrota::MAPA_INICIO
    $game_temp.player_new_x         = EscorialDerrota::X_INICIO
    $game_temp.player_new_y         = EscorialDerrota::Y_INICIO
    $game_temp.player_new_direction = 2
    pbDismountBike
    $scene.transfer_player if $scene.is_a?(Scene_Map)
    $game_map.refresh
    return
  end
  escorial_pbStartOver(game_over)
end
