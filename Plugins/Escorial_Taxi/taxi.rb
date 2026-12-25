#===============================================================================
# Pokémon Escorial - Taxi de Fermín
#
# Con su número, se viaja a sitios ya pisados: desde el Mapa del Pokégear
# (ACCIÓN) o llamándole desde el Teléfono. Instantáneo: fundido y ya estás.
# Frases de Fermín: provisionales, de Claude.
#===============================================================================
class Game_Temp
  attr_accessor :escorial_taxi, :escorial_taxi_mapa, :escorial_taxi_directo
end

module EscorialTaxi
  PRECIO = 300
  # Mapas de fuera desde los que no puede recogerte (safari, escenas, túnel)
  SIN_TAXI = [92, 171, 173, 174, 242, 243, 244, 245, 252, 256] + (93..119).to_a

  module_function

  def tiene?
    return $player && $player.has_pokegear && EscorialTelefono.tiene?(:fermin)
  end

  def disponible?
    return false if !tiene? || pbInSafari?
    return false if !$game_map.metadata&.outdoor_map
    id = $game_map.map_id
    return !SIN_TAXI.include?(id) && !EscorialTelefono::MAPAS_SIN_LLAMADAS.include?(id)
  end

  def dice(*textos)
    EscorialTelefono.dice("viviendoenlacalle", textos)
  end

  # Desde la puerta del gimnasio, la primera vez
  def presentacion
    if tiene?
      dice("Cuando quieras, campeón.", "Me llamas o me buscas en el mapa.")
      return
    end
    dice("¡Eh, campeón! viviendoenlacalle, taxista de toda la vida.")
    if $player.has_pokegear
      EscorialTelefono.apunta(:fermin)
    end
    dice("Si quieres que te lleve a algún sitio,", "me llamas o me buscas en el mapa.")
    NameBox.load("viviendoenlacalle")
    ir = pbConfirmMessage(_INTL("¿Te bajo a La Plaza? La primera es gratis."))
    NameBox.dispose
    viaja([48, 5, 9], true) if ir
  end

  # Llamada desde el Pokégear
  def llamada
    if !disponible?
      dice("Desde ahí no puedo recogerte.", "Sal a la calle y me llamas.")
      return
    end
    NameBox.load("viviendoenlacalle")
    cmd = pbMessage(_INTL("¿Un taxi, campeón?"), [_INTL("Pedir taxi"), _INTL("No, nada")], 2)
    NameBox.dispose
    if cmd != 0
      dice("Pues no me marees, que tengo el contador puesto.")
      return
    end
    destino = nil
    $game_temp.escorial_taxi_directo = true
    pbFadeOutIn do
      escena = PokemonRegionMap_Scene.new(-1, false)
      destino = PokemonRegionMapScreen.new(escena).pbStartScreen
    end
    $game_temp.escorial_taxi_directo = false
    return if !destino
    $game_temp.escorial_taxi = true
    $game_temp.fly_destination = destino
  end

  # [mapa, x, y]
  def viaja(destino, gratis = false)
    $game_temp.escorial_taxi = false
    $game_temp.fly_destination = nil
    if !gratis
      nombre = pbGetMapNameFromId(destino[0])
      NameBox.load("viviendoenlacalle")
      ok = pbConfirmMessage(_INTL("¿Te llevo a {1}? Son ${2}.", nombre, PRECIO))
      NameBox.dispose
      return true if !ok   # true: el menú ya está cerrado
      if $player.money >= PRECIO
        $player.money -= PRECIO
      else
        dice("No te llega. Va, hoy te fío.")
      end
    end
    pbFadeOutIn do
      pbSEPlay("Fly")
      $game_temp.player_new_map_id    = destino[0]
      $game_temp.player_new_x         = destino[1]
      $game_temp.player_new_y         = destino[2]
      $game_temp.player_new_direction = 2
      pbCancelVehicles
      $scene.transfer_player
      $game_map.autoplay
      $game_map.refresh
      pbWait(0.25)
    end
    pbEraseEscapePoint
    return true
  end
end

#-------------------------------------------------------------------------------
# Contacto del teléfono
#-------------------------------------------------------------------------------
EscorialTelefono::AGENDA[:fermin] = {
  :nombre => "viviendoenlacalle", :art => "viviendoenlacalle, el taxista", :grafico => "trainer_ENGINEER", :donde => 130,
  :cuando => proc { $game_switches[7] },   # Partidas que ya pasaron de largo
  :telefono => ["¿Sí? Soy viviendoenlacalle, el taxista.",
                "Me ha pasado tu número Charlie.",
                "Si quieres ir a algún sitio, me llamas."],
  :llamar => []
}

module EscorialTelefono
  class << self
    alias escorial_taxi_llama_a llama_a unless method_defined?(:escorial_taxi_llama_a)
    def llama_a(contacto)
      return escorial_taxi_llama_a(contacto) if contacto.name != "viviendoenlacalle"
      Phone::Call.start_message(contacto)
      EscorialTaxi.llamada
      Phone::Call.end_message(contacto) if !$game_temp.fly_destination
      return true
    end
  end
end

#-------------------------------------------------------------------------------
# Al elegir destino se cierran el teléfono, el Pokégear y el menú, y se viaja
#-------------------------------------------------------------------------------
class PokemonPhone_Scene
  alias escorial_taxi_elige pbChooseContact unless method_defined?(:escorial_taxi_elige)
  def pbChooseContact(*args)
    return nil if $game_temp.escorial_taxi && $game_temp.fly_destination
    return escorial_taxi_elige(*args)
  end
end

class PokemonPokegear_Scene
  alias escorial_taxi_scene pbScene unless method_defined?(:escorial_taxi_scene)
  def pbScene(*args)
    return -1 if $game_temp.escorial_taxi && $game_temp.fly_destination
    return escorial_taxi_scene(*args)
  end
end

alias escorial_taxi_vuelo pbFlyToNewLocation unless defined?(escorial_taxi_vuelo)
def pbFlyToNewLocation(pkmn = nil, move = :FLY)
  return EscorialTaxi.viaja($game_temp.fly_destination) if $game_temp.escorial_taxi && $game_temp.fly_destination
  return escorial_taxi_vuelo(pkmn, move)
end

# Por si el teléfono se abrió sin pasar por el menú
EventHandlers.add(:on_frame_update, :escorial_taxi,
  proc {
    next if !$game_temp.escorial_taxi || !$game_temp.fly_destination
    next if !EscorialTelefono.tranquilo?
    EscorialTaxi.viaja($game_temp.fly_destination)
  })

#-------------------------------------------------------------------------------
# Mapa: ACCIÓN pide el taxi
#-------------------------------------------------------------------------------
alias escorial_taxi_puede_volar pbCanFly? unless defined?(escorial_taxi_puede_volar)
def pbCanFly?(pkmn = nil, show_messages = false)
  return true if $game_temp.escorial_taxi_mapa
  return escorial_taxi_puede_volar(pkmn, show_messages)
end

class PokemonRegionMap_Scene
  alias escorial_taxi_start pbStartScene unless method_defined?(:escorial_taxi_start)
  def pbStartScene(as_editor = false, fly_map = false)
    $game_temp.escorial_taxi_mapa = !@wallmap && !fly_map && EscorialTaxi.disponible?
    # el mapa normal no entra en modo editor aunque se juegue desde RPG Maker
    as_editor = false if $game_temp.escorial_taxi_mapa
    ret = escorial_taxi_start(as_editor, fly_map)
    if $game_temp.escorial_taxi_mapa && $game_temp.escorial_taxi_directo
      @mode = 1
      refresh_fly_screen
    end
    return ret
  end

  # Sin el "¿Quieres usar Vuelo?": pregunta Fermín, con el precio
  def pbConfirmMessage(*args, &block)
    return true if $game_temp.escorial_taxi_mapa && @mode == 1
    super
  end

  alias escorial_taxi_loop pbMapScene unless method_defined?(:escorial_taxi_loop)
  def pbMapScene
    ret = escorial_taxi_loop
    $game_temp.escorial_taxi = true if ret && $game_temp.escorial_taxi_mapa
    return ret
  end

  alias escorial_taxi_end pbEndScene unless method_defined?(:escorial_taxi_end)
  def pbEndScene
    $game_temp.escorial_taxi_mapa = false
    escorial_taxi_end
  end

  alias escorial_taxi_refresh refresh_fly_screen unless method_defined?(:escorial_taxi_refresh)
  def refresh_fly_screen
    escorial_taxi_refresh
    return if !$game_temp.escorial_taxi_mapa
    @sprites["help"].bitmap.clear
    texto = (@mode == 0) ? _INTL("ACCIÓN: Taxi") : _INTL("Elige destino (ACCIÓN: cancelar)")
    pbDrawTextPositions(@sprites["help"].bitmap,
      [[texto, Graphics.width - 16, 4, :right, Color.new(248, 248, 248), Color.black]])
  end
end
