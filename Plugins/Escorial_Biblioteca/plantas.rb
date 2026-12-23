#===============================================================================
# Pokémon Escorial - Plantas de la biblioteca tomada
# En cada planta, un recluta tapa la escalera y no combate hasta haber ganado a
# los demás (los eventos con "Trainer(n) toma" en el nombre). Así todos son
# obligatorios.
#===============================================================================
module EscorialBiblioteca
  # Reclutas de esta planta que quedan por vencer.
  def self.quedan
    return $game_map.events.values.count do |ev|
      ev.name[/trainer\(\d+\) toma/i] && !$game_self_switches[[$game_map.map_id, ev.id, "A"]]
    end
  end

  # Devuelve true si el de la escalera ya acepta el combate.
  def self.jefe_de_planta?
    n = quedan
    return true if n == 0
    pbMessage(_INTL("Si quieres subir, antes tendrás que pasar por mi gente."))
    pbMessage((n == 1) ? _INTL("Todavía te queda uno.") : _INTL("Todavía te quedan {1}.", n))
    return false
  end
end
