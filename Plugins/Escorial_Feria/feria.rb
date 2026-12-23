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
