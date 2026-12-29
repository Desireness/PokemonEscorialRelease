#===============================================================================
# Gimmighoul evoluciona al subir de nivel con fichas de Charlie en la mochila, y
# se las traga (Raúl, 29 dic 2026). La cantidad está en PBS/pokemon.txt (100).
# La base pedía monedas del casino, que en Pokémon Escorial no existen.
#===============================================================================
GameData::Evolution.register({
  :id                   => :LevelCoins,
  :parameter            => Integer,
  :any_level_up         => true,
  :level_up_proc        => proc { |pkmn, parameter|
    next $bag.quantity(:FICHA) >= parameter
  },
  :after_evolution_proc => proc { |pkmn, new_species, parameter, evo_species|
    next false if evo_species != new_species || $bag.quantity(:FICHA) < parameter
    $bag.remove(:FICHA, parameter)
    next true
  }
})
GameData::Evolution.get(:LevelCoins).description = _INTL("con {1} fichas en la mochila")
