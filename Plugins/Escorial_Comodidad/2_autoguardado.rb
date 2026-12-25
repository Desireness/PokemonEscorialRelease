#===============================================================================
# Pokémon Escorial - Autoguardado
#
# Guarda solo cada 10 minutos, al ganar una medalla y cuando la historia avanza.
# NUNCA toca la partida que guarda el jugador (Game.rxdata): va a otro archivo,
# Auto.rxdata, en la misma carpeta. Al abrir el juego, si el autoguardado es más
# reciente que la partida, pregunta cuál se quiere cargar.
# Se quita en Opciones.
#===============================================================================
class PokemonSystem
  attr_writer :autoguardado
  def autoguardado; return @autoguardado || 0; end   # 0 = Sí, 1 = No
end

MenuHandlers.add(:options_menu, :autoguardado, {
  "name"        => _INTL("Autoguardado"),
  "order"       => 85,
  "page"        => :gameplay,
  "type"        => :toggle,
  "parameters"  => [_INTL("Sí"), _INTL("No")],
  "description" => _INTL("Guarda la partida sola cada 10 minutos. No toca la que guardas tú."),
  "get_proc"    => proc { next $PokemonSystem.autoguardado },
  "set_proc"    => proc { |value, _scene| $PokemonSystem.autoguardado = value }
})

module EscorialAutoguardado
  MINUTOS = 10
  ARCHIVO = File.join(File.dirname(SaveData::FILE_PATH), "Auto.rxdata")
  REVISAR = 20    # Fotogramas quieto antes de mirar si toca

  module_function

  #-----------------------------------------------------------------------------
  # Cuándo
  #-----------------------------------------------------------------------------
  def tranquilo?
    return false if !$player || !$game_map || !$game_player || !$PokemonGlobal
    return false if $game_temp.in_menu || $game_temp.in_battle || $game_temp.message_window_showing
    return false if $game_temp.player_transferring || $game_temp.transition_processing
    return false if pbMapInterpreterRunning? || $game_player.move_route_forcing || $game_player.moving?
    t = $game_screen.tone
    return t.red + t.green + t.blue > -360    # Pantalla en negro: hay una escena
  end

  # Las mismas normas que el botón Guardar del menú
  def se_puede?
    return false if $PokemonSystem.autoguardado == 1 || $player.party.empty?
    return false if $game_system.save_disabled || pbInSafari? || pbInBugContest?
    return tranquilo?
  end

  # Cambia cuando pasa algo que merece guardarse
  def punto
    paso = nil
    if defined?(EscorialMisiones)
      paso = EscorialMisiones::HISTORIA.index(EscorialMisiones.paso_historia) || -1
    end
    return [$player.badge_count, paso]
  end

  # Al cargar o empezar partida: se cuenta desde ahora
  def empieza
    @punto  = nil
    @cuando = Time.now
    @quieto = 0
  end

  def cada_fotograma
    mueve_aviso
    if !se_puede?
      @quieto = 0
      return
    end
    @quieto = (@quieto || 0) + 1
    return if @quieto < REVISAR
    @quieto = 0
    ahora = punto
    @punto  ||= ahora
    @cuando ||= Time.now
    return if ahora == @punto && Time.now - @cuando < MINUTOS * 60
    @punto  = ahora
    @cuando = Time.now
    ensena_aviso if guarda
  end

  #-----------------------------------------------------------------------------
  # Guardar. Se escribe aparte y se cambia al final: si el juego se cierra a
  # mitad, el autoguardado anterior sigue entero.
  #-----------------------------------------------------------------------------
  def guarda
    nuevo = ARCHIVO + ".tmp"
    return false if !Game.save(nuevo)
    File.rename(nuevo, ARCHIVO)
    return true
  rescue StandardError
    return false
  end

  #-----------------------------------------------------------------------------
  # Aviso pequeño abajo a la derecha
  #-----------------------------------------------------------------------------
  def ensena_aviso
    quita_aviso
    @vista = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @vista.z = 500    # Por encima del mapa y por debajo de los menús
    @aviso = BitmapSprite.new(160, 32, @vista)
    @aviso.x = Graphics.width - 168
    @aviso.y = Graphics.height - 36
    pbSetSmallFont(@aviso.bitmap)
    pbDrawTextPositions(@aviso.bitmap, [[_INTL("Autoguardado"), 156, 6, :right,
                                         Color.new(248, 248, 248), Color.new(40, 40, 40), :outline]])
    @desde = Time.now
  end

  def mueve_aviso
    return if !@aviso
    t = Time.now - @desde
    return quita_aviso if t > 2
    @aviso.opacity = (t > 1.5) ? (255 * (2 - t) * 2).to_i : 255
  end

  def quita_aviso
    @aviso&.dispose
    @vista&.dispose
    @aviso = @vista = nil
  end

  #-----------------------------------------------------------------------------
  # Cargar
  #-----------------------------------------------------------------------------
  # Datos del autoguardado, o nil si no hay o no vale
  def datos
    return nil if !File.file?(ARCHIVO)
    d = SaveData.read_from_file(ARCHIVO)
    return (SaveData.valid?(d)) ? d : nil
  rescue StandardError
    return nil
  end

  def mas_reciente?
    return false if !File.file?(ARCHIVO) || !SaveData.exists?
    return File.mtime(ARCHIVO) > File.mtime(SaveData::FILE_PATH)
  end

  def hace(archivo)
    min = ((Time.now - File.mtime(archivo)) / 60).to_i
    return _INTL("ahora mismo") if min < 1
    return _INTL("hace {1} min", min) if min < 60
    return _INTL("hace {1} h", min / 60) if min < 60 * 24
    dias = min / (60 * 24)
    return (dias == 1) ? _INTL("hace 1 día") : _INTL("hace {1} días", dias)
  end

  # Devuelve los datos elegidos (o los de siempre si no hay nada que preguntar)
  def pregunta(de_siempre)
    @otra_partida = false
    @cargado = SaveData::FILE_PATH
    return de_siempre if de_siempre.empty? || !mas_reciente?
    auto = datos
    return de_siempre if !auto
    otra  = auto[:player].id != de_siempre[:player].id
    lugar = pbGetMapNameFromId(auto[:map_factory].map.map_id)
    pbMessage(_INTL("Hay un autoguardado más reciente que tu partida."))
    texto = (otra) ? _INTL("Es de {1}, {2}, en {3}. ¿Qué cargas?", auto[:player].name, hace(ARCHIVO), lugar) :
                     _INTL("Es de {1}, en {2}. ¿Qué cargas?", hace(ARCHIVO), lugar)
    elige = pbMessage(texto, [_INTL("El autoguardado"), _INTL("Mi partida")], 2)
    return de_siempre if elige != 0
    @otra_partida = otra
    @cargado = ARCHIVO
    return auto
  end

  # Archivo que se ha cargado y si es de otra partida que la guardada
  def cargado;       return @cargado || SaveData::FILE_PATH; end
  def otra_partida?; return @otra_partida == true;           end
end

#===============================================================================
# Enganches con el guardado de la base
#===============================================================================
module SaveData
  class << self
    alias escorial_read_from_file read_from_file unless method_defined?(:escorial_read_from_file)
    # Si la partida está rota, se usa el autoguardado
    def read_from_file(archivo)
      return escorial_read_from_file(archivo) if archivo != FILE_PATH
      begin
        d = escorial_read_from_file(archivo)
        return d if valid?(d) || File.file?(archivo + ".bak")
      rescue StandardError
        raise if !(auto = EscorialAutoguardado.datos)
        return auto
      end
      return EscorialAutoguardado.datos || d
    end

    alias escorial_delete_file delete_file unless method_defined?(:escorial_delete_file)
    def delete_file
      escorial_delete_file
      File.delete(EscorialAutoguardado::ARCHIVO) if File.file?(EscorialAutoguardado::ARCHIVO)
    end
  end
end

module Game
  class << self
    alias escorial_set_up_system set_up_system unless method_defined?(:escorial_set_up_system)
    # Si nunca se llegó a guardar a mano, el autoguardado pasa a ser la partida
    def set_up_system
      if !SaveData.exists? && EscorialAutoguardado.datos
        File.binwrite(SaveData::FILE_PATH, File.binread(EscorialAutoguardado::ARCHIVO))
      end
      escorial_set_up_system
    end
  end
end

class PokemonLoadScreen
  alias escorial_auto_start pbStartLoadScreen unless method_defined?(:escorial_auto_start)
  def pbStartLoadScreen
    @save_data = EscorialAutoguardado.pregunta(@save_data)
    escorial_auto_start
  end
end

EventHandlers.add(:on_frame_update, :escorial_autoguardado,
  proc { EscorialAutoguardado.cada_fotograma })

EventHandlers.add(:on_new_game, :escorial_autoguardado,
  proc { EscorialAutoguardado.empieza })

EventHandlers.add(:on_game_load, :escorial_autoguardado,
  proc {
    EscorialAutoguardado.empieza
    # Al guardar a mano, el juego avisará de que hay otra partida distinta
    $game_temp.begun_new_game = EscorialAutoguardado.otra_partida?
  })
