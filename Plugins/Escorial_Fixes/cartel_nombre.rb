# Cuando el cuadro de texto sale arriba, el cartelito del nombre va pegado
# debajo de él (antes se quedaba suelto en mitad de la pantalla).
module NameBox
  class << self
    alias escorial_cartel_show show unless method_defined?(:escorial_cartel_show)
    def show(msgwindow)
      escorial_cartel_show(msgwindow)
      return if !@namebox || !msgwindow
      arriba = $game_system && $game_system.message_position == 0
      @namebox.y = arriba ? 92 : NAMEBOX_Y
    end
  end
end
