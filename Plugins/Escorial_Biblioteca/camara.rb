#===============================================================================
# Pokémon Escorial - Cámara de las escenas
# pbCamaraA(x, y) lleva la cámara a una casilla sin salirse del mapa y espera a
# que llegue. pbCamaraVuelve la devuelve al jugador.
#===============================================================================
def pbCamaraA(x, y, velocidad = 5)
  ancho = Graphics.width / Game_Map::TILE_WIDTH
  alto  = Graphics.height / Game_Map::TILE_HEIGHT
  dest_x = (x - (ancho / 2) + 0.5).clamp(0, [$game_map.width - ancho, 0].max)
  dest_y = (y - (alto / 2) + 0.5).clamp(0, [$game_map.height - alto, 0].max)
  dx = dest_x - ($game_map.display_x.to_f / Game_Map::REAL_RES_X)
  dy = dest_y - ($game_map.display_y.to_f / Game_Map::REAL_RES_Y)
  return if dx.abs < 0.05 && dy.abs < 0.05
  $game_map.start_scroll_custom(dx, dy, velocidad)
  inicio = System.uptime
  while $game_map.scrolling? && System.uptime - inicio < 5
    Graphics.update
    Input.update
    pbUpdateSceneMap
  end
  # Por si el movimiento no terminara exacto, se da por acabado
  $game_map.instance_variable_set(:@scroll_distance_x, 0)
  $game_map.instance_variable_set(:@scroll_distance_y, 0)
end

def pbCamaraVuelve(velocidad = 5)
  pbCamaraA($game_player.x, $game_player.y, velocidad)
  $game_player.center($game_player.x, $game_player.y)
end
