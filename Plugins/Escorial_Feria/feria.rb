# encoding: utf-8
#===============================================================================
# Pokémon Escorial - Feria medieval (temporal)
#-------------------------------------------------------------------------------
# Mientras la feria está puesta, todo lo que lleve a La Plaza, Los Jardines o la
# calle que los une lleva a su versión decorada. Los mapas normales no se tocan:
# al terminar la feria vuelven solos.
#   Empieza: interruptor 139 "Feria medieval: puesta" (al acabar la escena de los
#            frikis, mapa 226).
#   Termina: al encenderse el interruptor 7 (4ª medalla) o al apagar el 139.
# Los eventos copiados comparten sus interruptores locales con el mapa normal
# (un entrenador vencido o un objeto cogido cuentan en los dos).
#===============================================================================
module EscorialFeria
  PUESTA = 139
  FIN    = 7
  MAPAS  = { 48 => 229, 79 => 230, 81 => 231 }   # normal => con feria
  NORMAL = MAPAS.invert
  PRIMER_EVENTO_PROPIO = 200    # los eventos de la feria van del 200 en adelante

  # Llegadas que en la feria caen dentro de un puesto (el jugador se quedaba
  # encerrado). [mapa de la feria] => { donde caía => donde se le pone }
  LLEGADAS = {
    229 => { [5, 9] => [4, 8] },
    231 => { [4, 14] => [8, 14], [5, 14] => [8, 14], [6, 14] => [8, 14], [7, 14] => [8, 14],
             [16, 14] => [19, 14], [17, 14] => [19, 14], [18, 14] => [19, 14],
             [16, 12] => [15, 12], [12, 12] => [12, 13], [27, 11] => [28, 11] }
  }

  def self.llegada(mapa, x, y)
    return (LLEGADAS[mapa] || {})[[x, y]] || [x, y]
  end

  # Partida guardada ya encerrado: se le saca al cargar
  def self.rescata
    return if !$game_map || !$game_player || !LLEGADAS[$game_map.map_id]
    x, y = $game_player.x, $game_player.y
    if $game_map.map_id == 231 && y == 14
      x = 7 if x < 7
    end
    nuevo = llegada($game_map.map_id, x, y)
    $game_player.moveto(nuevo[0], nuevo[1]) if nuevo != [x, y]
  end

  def self.activa?
    return false if !$game_switches
    return $game_switches[PUESTA] && !$game_switches[FIN]
  end

  def self.destino(mapa)
    return MAPAS[mapa] || mapa if activa?
    return NORMAL[mapa] || mapa
  end

  def self.clave(key)
    return key if !key.is_a?(Array) || !NORMAL[key[0]] || key[1].to_i >= PRIMER_EVENTO_PROPIO
    return [NORMAL[key[0]], *key[1..-1]]
  end
end

module EscorialFeria::Traslado
  def transfer_player(*args)
    antes = $game_map.map_id
    $game_temp.player_new_map_id = EscorialFeria.destino($game_temp.player_new_map_id)
    $game_temp.player_new_x, $game_temp.player_new_y =
      EscorialFeria.llegada($game_temp.player_new_map_id, $game_temp.player_new_x, $game_temp.player_new_y)
    super
    # Al salir de la feria a una calle sin música propia, que no siga sonando
    if EscorialFeria::NORMAL[antes] && !EscorialFeria::NORMAL[$game_map.map_id]
      mapa = $game_map.instance_variable_get(:@map)
      pbBGMPlay("Mapa Caelestis", 70) if mapa && !mapa.autoplay_bgm
    end
  end
end

module EscorialFeria::Interruptores
  def [](key)
    super(EscorialFeria.clave(key))
  end

  def []=(key, value)
    super(EscorialFeria.clave(key), value)
  end
end

Scene_Map.prepend(EscorialFeria::Traslado)
Game_SelfSwitches.prepend(EscorialFeria::Interruptores)

EventHandlers.add(:on_game_load, :escorial_feria_rescate, proc { EscorialFeria.rescata })
