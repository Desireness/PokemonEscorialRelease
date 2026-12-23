#===============================================================================
# Pokémon Escorial - Estudio de tatuajes (gimnasio de Duna): sala de la tinta
#-------------------------------------------------------------------------------
# La sala son tres mapas iguales; en cada uno está vacío un canal distinto.
# Abrir un depósito lleva al mapa donde ese color está vacío, a la misma casilla.
# Los tres comparten los interruptores locales de los eventos (los del 233).
#===============================================================================
module EscorialEstudio
  AZUL_VACIO = 233
  MAPAS = { :azul => 233, :rosa => 234, :morado => 235 }

  # Canales de tinta: [x, y, ancho, alto, color]
  CANALES = [
    [8, 5, 2, 4, :azul], [2, 9, 6, 2, :azul], [16, 5, 2, 4, :azul], [10, 9, 6, 2, :azul],
    [18, 9, 6, 2, :rosa], [8, 11, 2, 4, :rosa], [2, 15, 6, 2, :morado], [16, 11, 2, 4, :azul],
    [10, 15, 6, 2, :rosa], [18, 15, 6, 2, :morado], [8, 17, 2, 4, :azul], [16, 17, 2, 4, :rosa]
  ]
  NOMBRES = { :azul => "azul", :rosa => "rosa", :morado => "morada" }

  # Color del canal que tiene delante el jugador, si está lleno
  def self.canal_delante
    return nil if !MAPAS.value?($game_map.map_id)
    x = $game_player.x + { 4 => -1, 6 => 1 }.fetch($game_player.direction, 0)
    y = $game_player.y + { 8 => -1, 2 => 1 }.fetch($game_player.direction, 0)
    canal = CANALES.find { |cx, cy, w, h, _c| x >= cx && x < cx + w && y >= cy && y < cy + h }
    return nil if !canal || MAPAS[canal[4]] == $game_map.map_id
    return canal[4]
  end

  def self.vaciar(color)
    pbSEPlay("Elevator end")
    Graphics.freeze
    $game_temp.transition_processing = true
    $game_temp.transition_name       = ""
    $game_temp.player_new_map_id    = MAPAS[color]
    $game_temp.player_new_x         = $game_player.x
    $game_temp.player_new_y         = $game_player.y
    $game_temp.player_new_direction = $game_player.direction
    $game_temp.player_transferring  = true
  end

  module Interruptores
    def clave_estudio(key)
      return key if !key.is_a?(Array) || !MAPAS.value?(key[0])
      return [AZUL_VACIO, *key[1..-1]]
    end

    def [](key)
      super(clave_estudio(key))
    end

    def []=(key, value)
      super(clave_estudio(key), value)
    end
  end
end

Game_SelfSwitches.prepend(EscorialEstudio::Interruptores)

# Al mirar un canal lleno, se explica cómo se vacía
EventHandlers.add(:on_player_interact, :escorial_canal_de_tinta,
  proc {
    color = EscorialEstudio.canal_delante
    next if !color
    pbMessage(_INTL("El canal está lleno de tinta {1}.", EscorialEstudio::NOMBRES[color]))
    pbMessage(_INTL("Se vacía desde un depósito de ese color."))
  }
)
