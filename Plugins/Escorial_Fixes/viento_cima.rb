# El viento de la Cima de Abantos es un sonido de fondo (BGS). Los demás mapas
# no tienen ninguno puesto, así que al salir de allí hay que apagarlo.
EventHandlers.add(:on_enter_map, :escorial_viento_cima,
  proc { |_viejo|
    suena = $game_system.playing_bgs
    next if !suena || suena.name != "Viento cima"
    mapa = $game_map.instance_variable_get(:@map)
    pbBGSFade(0.8) if !mapa.autoplay_bgs
  }
)
