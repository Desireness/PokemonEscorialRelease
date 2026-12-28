#===============================================================================
# Pokémon Escorial - Ambiente: se cuelga de los mapas y pone la lluvia
#===============================================================================
module EscorialAmbiente
  CLASES = {
    :bosque => Bosque, :campo => Campo, :biblioteca => Biblioteca, :hielo => Hielo,
    :cueva => Cueva, :catacumbas => Catacumbas, :ventisca => Ventisca, :neon => Neon,
    :muerte => Muerte, :guerra => Guerra, :peste => Peste, :hambre => Hambre, :campeon => Campeon
  }

  module_function

  def capas(viewport, mapa)
    lista = [CLASES[de(mapa.map_id)]]
    lista.push(Noche) if VENTANAS.has_key?(mapa.map_id)
    lista.push(Charcos) if LLUVIA.include?(mapa.map_id) && (dia_de_lluvia? || lloviendo?)
    lista.push(Palomas) if PALOMAS.include?(mapa.map_id)
    return lista.compact.map { |clase| clase.new(viewport, mapa) }
  end
end

class Spriteset_Map
  alias escorial_ambiente_initialize initialize unless private_method_defined?(:escorial_ambiente_initialize)
  def initialize(map = nil)
    escorial_ambiente_initialize(map)
    @ambiente = EscorialAmbiente.capas(Spriteset_Map.viewport, @map)
  end

  alias escorial_ambiente_dispose dispose unless method_defined?(:escorial_ambiente_dispose)
  def dispose
    @ambiente&.each { |a| a.dispose }
    @ambiente = nil
    escorial_ambiente_dispose
  end

  alias escorial_ambiente_update update unless method_defined?(:escorial_ambiente_update)
  def update
    escorial_ambiente_update
    @ambiente&.each { |a| a.update }
  end
end

# Va después del tiempo normal del juego, que lo quita al cambiar de mapa.
# Los mapas con tiempo propio no están en la lista.
EventHandlers.add(:on_enter_map, :escorial_lluvia,
  proc { |old_map_id|
    next if old_map_id == 0 || !$game_map
    next if !EscorialAmbiente.llueve_en?($game_map) || EscorialAmbiente.lloviendo?
    $game_screen.weather(:Rain, 5, 0)
  }
)

MenuHandlers.add(:debug_menu, :escorial_lluvia, {
  "name"        => _INTL("Escorial: poner o quitar lluvia"),
  "parent"      => :field_menu,
  "description" => _INTL("Hace que hoy llueva, o que no, en las calles y campos. Sal del mapa y vuelve a entrar."),
  "effect"      => proc {
    EscorialAmbiente.forzar = !EscorialAmbiente.dia_de_lluvia?
    pbMessage((EscorialAmbiente.forzar) ? _INTL("Hoy llueve.") : _INTL("Hoy no llueve."))
  }
})
