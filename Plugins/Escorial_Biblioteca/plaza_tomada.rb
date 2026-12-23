#===============================================================================
# Pokémon Escorial - La toma de la biblioteca
#
# Mientras el Team Magreb tiene tomada la biblioteca (interruptor 161), todo lo
# que lleve a La Plaza (48) lleva a su versión tomada (246). El mapa normal no se
# toca. Termina al encender el interruptor 163 "Biblioteca liberada".
#===============================================================================
module EscorialPlazaTomada
  TOMADA   = 161
  LIBERADA = 163
  NORMAL   = 48
  CON_LIO  = 246

  def self.activa?
    return false if !$game_switches
    return $game_switches[TOMADA] && !$game_switches[LIBERADA]
  end

  def self.destino(mapa)
    return CON_LIO if mapa == NORMAL && activa?
    return NORMAL if mapa == CON_LIO && !activa?
    return mapa
  end
end

module EscorialPlazaTomada::Traslado
  def transfer_player(*args)
    antes = $game_map.map_id
    $game_temp.player_new_map_id = EscorialPlazaTomada.destino($game_temp.player_new_map_id)
    super
    # Al salir a un sitio sin música propia, que no siga sonando la de la banda
    if antes == EscorialPlazaTomada::CON_LIO && $game_map.map_id != antes
      mapa = $game_map.instance_variable_get(:@map)
      pbBGMPlay("Mapa Caelestis", 70) if mapa && !mapa.autoplay_bgm && $game_map.metadata&.outdoor_map
    end
  end
end

Scene_Map.prepend(EscorialPlazaTomada::Traslado)
