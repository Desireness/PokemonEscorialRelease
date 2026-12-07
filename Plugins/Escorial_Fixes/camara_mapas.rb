#===============================================================================
# Pokémon Escorial - Encuadre de mapas
# Con SnapEdges la cámara no enseña negro más allá del borde del mapa.
# Si el mapa es más pequeño que la pantalla (casas, gimnasio de Hernán...),
# Essentials lo pegaba a la esquina superior izquierda; aquí se centra.
#===============================================================================
class Game_Map
  def display_x=(value)
    return if @display_x == value
    @display_x = value
    if metadata&.snap_edges
      max_x = (self.width - (Graphics.width.to_f / TILE_WIDTH)) * REAL_RES_X
      @display_x = (max_x < 0) ? (max_x / 2).round : [0, [@display_x, max_x].min].max
    end
    $map_factory&.setMapsInRange
  end

  def display_y=(value)
    return if @display_y == value
    @display_y = value
    if metadata&.snap_edges
      max_y = (self.height - (Graphics.height.to_f / TILE_HEIGHT)) * REAL_RES_Y
      @display_y = (max_y < 0) ? (max_y / 2).round : [0, [@display_y, max_y].min].max
    end
    $map_factory&.setMapsInRange
  end
end
