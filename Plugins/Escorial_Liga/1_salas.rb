#===============================================================================
# Pokémon Escorial - Salas del Alto Mando (mapas 360 a 364)
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_liga
end

module EscorialLiga
  ENTRADA = "Liga entrada"   # eventos que hacen andar al jugador al entrar

  module_function

  # Cuenta las veces que se habla con alguien. true a partir de la vez "n".
  def toque(quien, n)
    $PokemonGlobal.escorial_liga ||= {}
    v = ($PokemonGlobal.escorial_liga[quien] || 0) + 1
    $PokemonGlobal.escorial_liga[quien] = [v, n].min
    return v >= n
  end

  # Sonido del mensaje de Mister: Audio/SE/MensajeMister.ogg si está; si no, el del móvil.
  def mensaje
    if pbResolveAudioSE("MensajeMister")
      pbSEPlay("MensajeMister")
    else
      pbSEPlay("Itemfinder")
    end
  end

  # Cambia el dibujo de un personaje por una serie de dibujos, uno detrás de otro.
  def serie(id, nombres, tiempo = 0.08)
    ev = $game_map.events[id]
    return if !ev
    nombres.each do |n|
      ev.character_name = n
      t0 = System.uptime
      while System.uptime - t0 < tiempo
        Graphics.update
        Input.update
        pbUpdateSceneMap
      end
    end
  end

  def revela(id)
    serie(id, (1..7).map { |i| "ChatGPT_r#{i}" } + ["ChatGPT"])
  end

  # Lleva la cámara a una casilla y la devuelve. Con la cámara suave activada
  # (opción del juego) hay que fijarla, o se vuelve sola con el jugador.
  def mira(x, y)
    if $game_switches[Settings::CAMERA_FANCY]
      pbCameraScrollTo(x, y, 1)
      pbWait(1.2)
    else
      pbCamaraA(x, y, 4)
    end
  end

  def vuelve
    ($game_switches[Settings::CAMERA_FANCY]) ? pbCameraReset : pbCamaraVuelve(3)
  end

  # Dice que no con la cabeza, con los ojos cerrados.
  def niega(id)
    serie(id, %w[ChatGPT_no2 ChatGPT_no2 ChatGPT_no1 ChatGPT_no2 ChatGPT_no3 ChatGPT_no2
                 ChatGPT_no1 ChatGPT_no2 ChatGPT_no3 ChatGPT_no2 ChatGPT_no2 ChatGPT], 0.12)
  end

  def deshace(id)
    serie(id, (1..8).map { |i| "ChatGPT_d#{i}" } + [""], 0.1)
  end
end

# Al volver a entrar en la sala, el paseo automático se repite.
EventHandlers.add(:on_enter_map, :escorial_liga_entrada, proc { |_old|
  next if ![361, 363].include?($game_map.map_id)
  $game_map.events.each_value do |ev|
    next if !ev.name.include?(EscorialLiga::ENTRADA)
    $game_self_switches[[$game_map.map_id, ev.id, "A"]] = false
    $game_map.need_refresh = true
  end
})

#===============================================================================
# El muñeco de ChatGPT: cada par de segundos le da un fallo y vuelve.
#===============================================================================
class Game_Event
  GPT_NORMAL = "ChatGPT"
  GPT_FALLO  = ["ChatGPT_g1", "ChatGPT_g2", "ChatGPT_g3", "ChatGPT_g2", "ChatGPT_g4"]

  alias escorial_gpt_update update unless method_defined?(:escorial_gpt_update)
  def update
    escorial_gpt_update
    return if @character_name != GPT_NORMAL && !GPT_FALLO.include?(@character_name)
    ahora = System.uptime
    @gpt_t0 = ahora if !@gpt_t0 || ahora < @gpt_t0
    t = ahora - @gpt_t0
    if t < 2.2
      nuevo = GPT_NORMAL
    elsif t < 2.2 + (GPT_FALLO.length * 0.075)
      nuevo = GPT_FALLO[((t - 2.2) / 0.075).floor] || GPT_NORMAL
    else
      nuevo = GPT_NORMAL
      @gpt_t0 = ahora
    end
    self.character_name = nuevo if nuevo != @character_name
  end
end
