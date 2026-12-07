#===============================================================================
# Pokémon Escorial - Hora forzada para escenas
# EscorialHora.forzar(4)  -> el reloj del juego marca las 4:00 (tinte de noche)
# EscorialHora.soltar     -> vuelve a la hora real
# Lo usa la escena de la intro en la Calle de la Iglesia (4 de la mañana).
#===============================================================================
class Game_Temp
  attr_accessor :escorial_hora_forzada
end

module EscorialHora
  module_function

  def forzar(hora, minuto = 0)
    $game_temp.escorial_hora_forzada = [hora, minuto] if $game_temp
    refrescar_tono
  end

  def soltar
    $game_temp.escorial_hora_forzada = nil if $game_temp
    refrescar_tono
  end

  def refrescar_tono
    PBDayNight.instance_variable_set(:@dayNightToneLastUpdate, nil)
  end
end

alias escorial_hora_pbGetTimeNow pbGetTimeNow unless defined?(escorial_hora_pbGetTimeNow)
def pbGetTimeNow
  ahora = escorial_hora_pbGetTimeNow
  forzada = $game_temp&.escorial_hora_forzada
  return ahora if !forzada
  return Time.local(ahora.year, ahora.month, ahora.day, forzada[0], forzada[1])
end
