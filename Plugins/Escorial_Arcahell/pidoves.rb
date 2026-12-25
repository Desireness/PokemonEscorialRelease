#===============================================================================
# Pokémon Escorial - Los Jardines (mapa 79): al acercarte a la bandada, dos
# Pidoves entran volando desde fuera de la pantalla y van a por ti.
# Los textos y los combates están en el evento 49 del mapa.
#===============================================================================
module EscorialPidoves
  MAPA     = 79
  PIDOVES  = [49, 50]
  ALFA_X   = 32   # Unfezant
  ALFA_Y   = 30
end

def pbEscorialPidovesCerca?
  return ($game_player.x - EscorialPidoves::ALFA_X).abs <= 10 &&
         ($game_player.y - EscorialPidoves::ALFA_Y).abs <= 9
end

def pbEscorialPidovesLlegan
  px = $game_player.x
  py = $game_player.y
  lado = (px > EscorialPidoves::ALFA_X) ? -1 : 1   # vienen desde la bandada
  aves = []
  EscorialPidoves::PIDOVES.each_with_index do |id, i|
    ave = $game_map.events[id]
    next if !ave
    fila = (i == 0) ? 0 : -1
    ave.through = true
    # siempre fuera de la pantalla, aunque la cámara esté pegada a un borde
    izq = ($game_map.display_x / Game_Map::REAL_RES_X).floor - 2 - i
    der = (($game_map.display_x / Game_Map::REAL_RES_X).ceil +
           (Graphics.width / Game_Map::TILE_WIDTH) + 1 + i)
    ave.moveto((lado < 0) ? izq : der, py + fila)
    ave.character_name = "Followers/PIDOVE"
    ave.move_speed = 4
    paso = (lado > 0) ? PBMoveRoute::LEFT : PBMoveRoute::RIGHT
    cuantos = (ave.x - (px + lado)).abs
    ruta = [PBMoveRoute::STEP_ANIME_ON, PBMoveRoute::ALWAYS_ON_TOP_ON] + Array.new(cuantos, paso) +
           [PBMoveRoute::TURN_TOWARD_PLAYER, PBMoveRoute::ALWAYS_ON_TOP_OFF]
    pbMoveRoute(ave, ruta)
    aves.push(ave)
  end
  while aves.any? { |a| a.move_route_forcing }
    Graphics.update
    Input.update
    pbUpdateSceneMap
  end
  aves.each { |a| a.through = false }
  $game_player.turn_generic((lado > 0) ? 6 : 4)
end

def pbEscorialPidoveFuera(id)
  ave = $game_map.events[id]
  return if !ave
  ave.character_name = ""
  ave.through = true
end
