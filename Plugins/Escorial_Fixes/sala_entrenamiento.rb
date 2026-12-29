#===============================================================================
# La sala de entrenamiento (87) se cierra con cada medalla y no vuelve a abrir
# hasta que entras en el siguiente gimnasio (Raúl, 29 dic 2026).
# Con las 8 medallas queda abierta. La puerta es el evento 18 del mapa 77.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_gimnasios_vistos
end

module EscorialSala
  # Medallas que llevas => mapas del siguiente gimnasio. El último es la sala del líder.
  GIMNASIOS = {
    0 => [80],                       # Edu
    1 => [88, 89],                   # Javi y Geral
    2 => [131],                      # Hernán
    3 => [232, 233, 234, 235, 236],  # Duna
    4 => [247, 248],                 # Jorge
    5 => [217, 218],                 # Mohsin
    6 => [257, 258],                 # Rober
    7 => [260, 261]                  # Lorena
  }
  NOTA = [
    "(Hay una nota de Gerardo en la puerta.)",
    "«CERRADO hasta que pises el siguiente gimnasio.»",
    "«Primero mira a qué te enfrentas. Luego vienes a llorar.»"
  ]

  module_function

  def vistos
    return $PokemonGlobal.escorial_gimnasios_vistos ||= {}
  end

  def apunta(mapa)
    n = $player.badge_count
    vistos[n] = true if GIMNASIOS[n]&.include?(mapa)
  end

  def abierta?
    n = $player.badge_count
    return true if !GIMNASIOS[n] || vistos[n]
    # Partidas de antes de esto: vale con haber estado ya en la sala del líder
    return $PokemonGlobal.visitedMaps[GIMNASIOS[n].last] == true
  end

  # La llama la puerta. true = no se pasa.
  def cerrada?
    return false if abierta?
    NOTA.each { |t| pbMessage(_INTL(t)) }
    pbMoveRoute($game_player, [PBMoveRoute::DOWN])
    return true
  end
end

EventHandlers.add(:on_enter_map, :escorial_gimnasio_visto, proc { |_old|
  EscorialSala.apunta($game_map.map_id) if $player && $game_map
})
