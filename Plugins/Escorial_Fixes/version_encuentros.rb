#===============================================================================
# Pokémon Escorial - Versión de encuentros salvajes según medallas
# Las tablas de encounters.txt tienen variantes ",1" (tras la 1ª medalla) y ",2"
# (tras la 2ª). Esto asegura que la versión sea la correcta también en partidas
# guardadas de antes del arreglo.
#===============================================================================
EventHandlers.add(:on_enter_map, :escorial_version_encuentros,
  proc { |_old_map_id|
    next if !$player || !$PokemonGlobal
    medallas = $player.badge_count
    objetivo = [medallas, 2].min
    if $PokemonGlobal.encounter_version < objetivo
      $PokemonGlobal.encounter_version = objetivo
      $PokemonEncounters&.setup($game_map.map_id)
    end
  }
)
