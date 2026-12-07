#===============================================================================
# Pokémon Escorial - Cámara de la tienda
# La tienda de Essentials mueve la cámara 5 casillas a la derecha al abrirse y
# 5 a la izquierda al cerrarse. Si el dependiente está pegado al borde derecho
# del mapa (Centro Pokémon de La Plaza), la ida no se puede hacer pero la vuelta
# sí, y la cámara acaba desplazada hacia la enfermera.
# Aquí se guarda la posición de la cámara al abrir y se vuelve a ella al cerrar.
#===============================================================================
class PokemonMart_Scene
  def pbScrollMap(direction, distance, speed = 4)
    if !@escorial_cam
      @escorial_cam = [$game_map.display_x, $game_map.display_y]
      super
    else
      escorial_restaurar_camara(speed)
    end
  end

  def escorial_restaurar_camara(speed)
    cam = @escorial_cam
    @escorial_cam = nil
    dx = (cam[0] - $game_map.display_x).to_f / Game_Map::REAL_RES_X
    dy = (cam[1] - $game_map.display_y).to_f / Game_Map::REAL_RES_Y
    if dx != 0 || dy != 0
      $game_map.start_scroll_custom(dx, dy, speed)
      inicio = System.uptime
      loop do
        Graphics.update
        Input.update
        pbUpdateSceneMap
        break if !$game_map.scrolling? || System.uptime - inicio > 3
      end
    end
    # Por si el scroll no terminara exacto, se da por acabado
    $game_map.instance_variable_set(:@scroll_distance_x, 0)
    $game_map.instance_variable_set(:@scroll_distance_y, 0)
    $game_map.display_x = cam[0]
    $game_map.display_y = cam[1]
  end
end
