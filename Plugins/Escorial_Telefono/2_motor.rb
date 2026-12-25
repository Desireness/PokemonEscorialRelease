#===============================================================================
# Pokémon Escorial - Teléfono: funcionamiento
#
# - Los del grupo (AGENDA) te dan el número: en persona si están al lado, y si
#   ya se han ido, te llaman para dártelo.
# - Los vecinos (VECINOS) te lo piden al hablar con ellos.
# - Las llamadas (LLAMADAS) llegan andando por la calle, de una en una.
# - Los contactos salen en el botón Teléfono del Pokégear y se les puede llamar.
#
# No usa interruptores: se guarda todo en $PokemonGlobal.escorial_telefono.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_telefono
end

class Game_Temp
  attr_accessor :escorial_hablado, :escorial_quieto
end

# Con quién acabas de hablar
class Game_Event
  alias escorial_telefono_start start unless method_defined?(:escorial_telefono_start)
  def start(*args)
    escorial_telefono_start(*args)
    $game_temp.escorial_hablado = [@map_id, @id] if @starting && @trigger == 0
  end
end

module EscorialTelefono
  PAUSA        = 100    # Pasos entre una llamada y otra
  PAUSA_CHARLA = 1500   # Pasos sin llamadas antes de una chorrada
  ESPERA_ALTA  = 40     # Pasos antes de que te llamen para darte el número

  module_function

  def estado
    $PokemonGlobal.escorial_telefono ||= { :numeros => [], :hechas => [], :desde => {}, :pasos => 0, :ultima => 0 }
    return $PokemonGlobal.escorial_telefono
  end

  def ficha(id);   return AGENDA[id] || VECINOS[id]; end
  def tiene?(id);  return estado[:numeros].include?(id); end
  def lee(algo);   return (algo.is_a?(Proc)) ? algo.call : algo; end

  # "Charlie" o "el capataz"; con "a" delante, "a Charlie" o "al capataz"
  def en_frase(f);  return f[:art] || f[:nombre]; end
  def a_quien(f);   return "a #{en_frase(f)}".sub(/\Aa el /, "al "); end

  def ficha_de(nombre)
    return (AGENDA.values + VECINOS.values).find { |f| f[:nombre] == nombre }
  end

  #-----------------------------------------------------------------------------
  # Hablar
  #-----------------------------------------------------------------------------
  def dice(nombre, textos)
    Array(lee(textos)).each do |t|
      if t.start_with?("(")
        pbMessage(_INTL(t))
        next
      end
      NameBox.load((t.start_with?("> ")) ? $player.name : nombre)
      pbMessage(_INTL(t.delete_prefix("> ")))
      NameBox.dispose
    end
  end

  def suena(nombre = nil)
    2.times do
      pbSEPlay("Itemfinder")
      pbWait(0.8)
    end
    if nombre
      pbMessage(_INTL("¡Te están llamando al móvil! Es {1}.", nombre))
    else
      pbMessage(_INTL("¡Te están llamando al móvil! No conoces el número."))
    end
  end

  def cuelga
    pbSEPlay("GUI save choice")
    estado[:ultima] = estado[:pasos]
  end

  #-----------------------------------------------------------------------------
  # Guardar números
  #-----------------------------------------------------------------------------
  def apunta(id, callado = false)
    return if tiene?(id)
    f = ficha(id)
    estado[:numeros].push(id)
    (callado) ? Phone.add_silent(f[:donde], f[:nombre]) : Phone.add(f[:donde], f[:nombre])
  end

  def por_apuntar
    return [] if !$player.has_pokegear
    return AGENDA.keys.select { |id| !tiene?(id) && AGENDA[id][:cuando].call }
  end

  # Partidas ya empezadas: se guardan todos de golpe para que no te llamen a la vez
  def apunta_de_golpe(ids)
    ids.each { |id| apunta(id, true) }
    pbMessage(_INTL("\\me[Register phone]¡Se han guardado {1} números en el Pokégear!", ids.length) + "\\wtnp[60]")
    pbMessage(_INTL("Mira en Teléfono para llamar a quien quieras."))
    estado[:ultima] = estado[:pasos]
  end

  def al_lado?(f)
    return $game_map.events.values.any? { |e|
      e.character_name == f[:grafico] && e.opacity > 0 &&
        (e.x - $game_player.x).abs + (e.y - $game_player.y).abs <= 6
    }
  end

  # Después de hablar con un vecino que te ha dicho que vuelvas
  def tras_hablar(quien)
    id, f = VECINOS.find { |_k, v| v[:eventos].include?(quien) }
    return false if !id || tiene?(id) || !$player.has_pokegear || !f[:si].call
    dice(f[:nombre], f[:pide])
    apunta(id) if pbConfirmMessage(_INTL("¿Quieres darle tu número {1}?", a_quien(f)))
    return true
  end

  # El guarda del Safari, al decirte que vuelvas con más medallas (guardas.rb)
  def guarda_safari
    return if tiene?(:guarda) || !$player.has_pokegear
    dice(AGENDA[:guarda][:nombre], ["Déjame tu número y te avisamos cuando abra."])
    apunta(:guarda)
  end

  #-----------------------------------------------------------------------------
  # Momento tranquilo: ni escenas, ni menús, ni mensajes, ni pantalla en negro
  #-----------------------------------------------------------------------------
  def tranquilo?
    return false if !$player || !$game_map || !$game_player || !$PokemonGlobal
    return false if $game_temp.in_menu || $game_temp.in_battle || $game_temp.message_window_showing
    return false if $game_temp.player_transferring || $game_temp.transition_processing
    return false if pbMapInterpreterRunning? || $game_player.move_route_forcing
    return false if $PokemonGlobal.surfing || $PokemonGlobal.diving
    t = $game_screen.tone
    return t.red + t.green + t.blue > -360
  end

  def cada_fotograma
    if !tranquilo? || $game_player.moving?
      $game_temp.escorial_quieto = 0
      return
    end
    $game_temp.escorial_quieto = ($game_temp.escorial_quieto || 0) + 1
    return if $game_temp.escorial_quieto < 12
    $game_temp.escorial_quieto = 0
    if $game_temp.escorial_hablado
      quien = $game_temp.escorial_hablado
      $game_temp.escorial_hablado = nil
      return if tras_hablar(quien)
    end
    ids = por_apuntar
    return if ids.empty?
    return apunta_de_golpe(ids) if ids.length >= 4
    ids.each do |id|
      f = AGENDA[id]
      if !f[:telefono]          # Ya te ha llamado él: solo se guarda
        apunta(id)
        return
      end
      next if !f[:persona] || !al_lado?((f[:habla]) ? ficha_de(f[:habla]) : f)
      dice(f[:habla] || f[:nombre], f[:persona])
      apunta(id)
      return
    end
  end

  #-----------------------------------------------------------------------------
  # Llamadas
  #-----------------------------------------------------------------------------
  # Pasos que lleva cumpliéndose una condición (nil si no se cumple)
  def espera(clave, cumple)
    if !cumple
      estado[:desde].delete(clave)
      return nil
    end
    estado[:desde][clave] ||= estado[:pasos]
    return estado[:pasos] - estado[:desde][clave]
  end

  def otra_llamada_pendiente?
    return EscorialOmanyte.toca_llamar? || !EscorialSafari.llamada_pendiente.nil?
  end

  def se_puede_llamar?
    return false if !tranquilo? || pbInSafari?
    return false if !$game_map.metadata&.outdoor_map
    return false if MAPAS_SIN_LLAMADAS.include?($game_map.map_id)
    return Phone::Call.can_make?
  end

  # La llamada que toca: [:alta, id], [:llamada, l] o nil
  def toca
    return nil if !$player.has_pokegear
    altas = por_apuntar.select { |id|
      t = espera([:alta, id], true)
      AGENDA[id][:telefono] && t >= (AGENDA[id][:pasos] || ESPERA_ALTA)
    }
    listas = LLAMADAS.select { |l|
      next false if estado[:hechas].include?(l[:id]) || !tiene?(l[:quien])
      t = espera(l[:id], l[:cuando].call && !l[:caduca].call)
      t && t >= (l[:pasos] || 0)
    }
    hace = estado[:pasos] - estado[:ultima]
    return nil if hace < PAUSA
    return [:alta, altas[0]] if altas[0]
    urgente = listas.find { |l| !l[:charla] }
    return [:llamada, urgente] if urgente
    return nil if hace < PAUSA_CHARLA || listas.empty?
    return [:llamada, listas[0]]
  end

  def cada_paso
    return if !$player || !$PokemonGlobal
    estado[:pasos] += 1
    tipo, que = toca
    if $player.has_pokegear && otra_llamada_pendiente?
      estado[:ultima] = estado[:pasos]   # Primero llaman Omanyte y el Safari
      return
    end
    return if !tipo || !se_puede_llamar?
    if tipo == :alta
      f = AGENDA[que]
      (f[:habla]) ? suena(f[:habla]) : suena
      dice(f[:habla] || f[:nombre], f[:telefono])
      cuelga
      apunta(que)
    else
      estado[:hechas].push(que[:id])
      suena(en_frase(ficha(que[:quien])))
      dice(ficha(que[:quien])[:nombre], que[:textos])
      cuelga
      que[:hace]&.call
    end
  end

  # Llamas tú desde el Pokégear
  def llama_a(contacto)
    f = ficha_de(contacto.name)
    return false if !f
    Phone::Call.start_message(contacto)
    dice(f[:nombre], f[:llamar])
    Phone::Call.end_message(contacto)
    return true
  end
end

EventHandlers.add(:on_frame_update, :escorial_telefono_numeros,
  proc { EscorialTelefono.cada_fotograma })

EventHandlers.add(:on_player_step_taken, :escorial_telefono_llamadas,
  proc { EscorialTelefono.cada_paso })

#===============================================================================
# Pantalla del teléfono
#===============================================================================
module Phone::Call
  class << self
    alias escorial_make_outgoing make_outgoing unless method_defined?(:escorial_make_outgoing)
    def make_outgoing(*args)
      contacto = (args[0].is_a?(Phone::Contact)) ? args[0] : nil
      contacto = $PokemonGlobal.phone.get(false, args[0]) if !contacto && args.length == 1
      if contacto && !contacto.trainer? && EscorialTelefono.ficha_de(contacto.name)
        return if !can_call_contact?(contacto)
        EscorialTelefono.llama_a(contacto)
        return
      end
      escorial_make_outgoing(*args)
    end
  end
end

class PokemonPhone_Scene
  # Igual que la original, pero con la cara de cada uno
  def pbRefreshScreen
    @sprites["list"].refresh
    if @sprites["rematch_0"]
      @sprites["list"].page_item_max.times do |i|
        @sprites["rematch_#{i}"].clearBitmaps
        j = i + @sprites["list"].top_item
        if j < @contacts.length && @contacts[j].can_rematch?
          @sprites["rematch_#{i}"].setBitmap("Graphics/UI/Phone/icon_rematch")
        end
      end
    end
    contact = @contacts[@sprites["list"].index]
    if !contact
      @sprites["icon"].setBitmap(nil)
      @sprites["bottom"].text = ""
      return
    end
    ficha = (contact.trainer?) ? nil : EscorialTelefono.ficha_de(contact.name)
    if contact.trainer?
      archivo = GameData::TrainerType.charset_filename(contact.trainer_type)
    elsif ficha
      archivo = "Graphics/Characters/#{ficha[:grafico]}"
    else
      archivo = sprintf("Graphics/Characters/phone%03d", contact.common_event_id)
    end
    archivo = "Graphics/Characters/phone001" if !pbResolveBitmap(archivo)
    @sprites["icon"].setBitmap(archivo)
    ancho = @sprites["icon"].bitmap.width
    alto  = @sprites["icon"].bitmap.height
    @sprites["icon"].x        = ICON_X - (ancho / 8)
    @sprites["icon"].y        = ICON_Y - (alto / 8)
    @sprites["icon"].src_rect = Rect.new(0, 0, ancho / 4, alto / 4)
    lugar = (contact.map_id > 0) ? pbGetMapNameFromId(contact.map_id) : ""
    @sprites["bottom"].text = "<ac>" + lugar
  end
end
