#===============================================================================
# Pokémon Escorial - "Anteriormente, en El Escorial..."
#
# Al volver al juego después de unas horas, dice lo último que pasó y lo que
# toca ahora. Los textos están en Escorial_Misiones/1_lista.rb: :antes es lo que
# se cuenta cuando ese paso ya está hecho.
#===============================================================================
module EscorialAnteriormente
  HORAS = 3    # Si se cargó hace menos, no sale

  module_function

  def al_cargar
    archivo = EscorialAutoguardado.cargado
    @toca = File.file?(archivo) && Time.now - File.mtime(archivo) >= HORAS * 3600
  end

  # [lo último que pasó, lo que toca]
  def textos
    lista = EscorialMisiones::HISTORIA
    paso  = EscorialMisiones.paso_historia
    i     = (paso) ? lista.index(paso) : lista.length
    antes = (i > 0) ? lista[i - 1][:antes] : nil
    return [antes, (paso) ? _INTL("Ahora, {1}:\n{2}", paso[:donde], paso[:que]) : nil]
  end

  def cada_fotograma
    return if !@toca || !EscorialAutoguardado.tranquilo?
    @toca = false
    antes, ahora = textos
    return if !antes
    pbMessage(_INTL("Anteriormente, en El Escorial..."))
    pbMessage(_INTL(antes))
    pbMessage(ahora) if ahora
  end
end

EventHandlers.add(:on_game_load, :escorial_anteriormente,
  proc { EscorialAnteriormente.al_cargar })

EventHandlers.add(:on_frame_update, :escorial_anteriormente,
  proc { EscorialAnteriormente.cada_fotograma })
