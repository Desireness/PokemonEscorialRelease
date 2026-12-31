#===============================================================================
# Pokémon Escorial - Postliga, primera parte: la búsqueda de Raúl y Mohsin
#
#   sw284 campeón -> mensaje de Charlie -> sw309 -> reunión en su casa (77) ->
#   sw310 -> diario en casa de Mohsin (177), Wael y la Guardia Civil -> sw311
#   Parte 2: ermita (164) sw312 -> cueva (368) sw313 -> claro (369) sw314 ->
#   casa de Raúl destrozada (370, 371) sw315 -> amenaza y policías (240) sw316
#
# El mensaje llega andando por la calle, al poco de salir de La Manguilla.
#===============================================================================
module EscorialPostliga
  # false = la postliga no empieza para los jugadores (Charlie no escribe y nada
  # cambia al ser campeón). Jugando desde RMXP sí, para probarla. Al publicarla: true.
  ABIERTA = false

  MENSAJE = 309
  REUNION = 310
  DIARIO  = 311
  PASOS   = 5
  # Raúl y Mohsin ya no andan por aquí, ni en la cámara frigorífica (218). La casa
  # de Raúl está cerrada hasta la parte 2; luego Alex hace lo suyo (2_alex.rb).
  SIN_ELLOS = [32, 86, 88, 124, 149, 218]
  DIBUJOS   = ["Moshin", "ralf2"]

  module_function

  def abierta?; return ABIERTA || $DEBUG == true; end
  def sw(n); return $game_switches[n] == true; end

  def cada_paso
    return if !abierta?
    return if !$game_switches || !sw(284) || sw(MENSAJE)
    @pasos = (@pasos || 0) + 1
    return if @pasos < PASOS || !EscorialTelefono.se_puede_llamar?
    @pasos = 0
    pbSEPlay("GUI save choice")
    pbMessage(_INTL("¡Te ha llegado un mensaje! Es de Charlie."))
    EscorialTelefono.dice("Charlie", ["Hey, tío, ¿cómo vas? Estamos en mi casa."])
    $game_switches[MENSAJE] = true
    $game_map.need_refresh = true
    quita
  end

  # El reto de Raúl en la Extensión Manguilla se queda si aún no se ha hecho
  def quita
    return if !$game_map || !$game_switches || !sw(MENSAJE) || !SIN_ELLOS.include?($game_map.map_id)
    $game_map.events.each_value do |ev|
      next if !DIBUJOS.include?(ev.character_name)
      next if $game_map.map_id == 86 && ev.id == 16 && !EscorialTelefono.auto(86, 16, "A")
      ev.erase
    end
  end
end

EventHandlers.add(:on_player_step_taken, :escorial_postliga, proc { EscorialPostliga.cada_paso })
EventHandlers.add(:on_enter_map, :escorial_postliga, proc { |_viejo| EscorialPostliga.quita })

# Raúl y Mohsin no cogen el teléfono ni llaman
[:ralf, :mohsin].each do |quien|
  ficha = EscorialTelefono::AGENDA[quien]
  next if !ficha || ficha[:sin_postliga]
  ficha[:sin_postliga] = ficha[:llamar]
  ficha[:llamar] = proc {
    next ["(Da tono, pero no contesta.)"] if EscorialPostliga.sw(EscorialPostliga::MENSAJE)
    next EscorialTelefono.lee(ficha[:sin_postliga])
  }
  EscorialTelefono::LLAMADAS.each do |l|
    next if l[:quien] != quien || l[:sin_postliga]
    l[:sin_postliga] = l[:caduca]
    l[:caduca] = proc { EscorialPostliga.sw(EscorialPostliga::MENSAJE) || l[:sin_postliga].call }
  end
end
