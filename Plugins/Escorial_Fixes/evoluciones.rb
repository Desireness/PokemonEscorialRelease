#===============================================================================
# Evoluciones que no se podían hacer en Pokémon Escorial (Raúl, 29 dic 2026).
# No toca los PBS: cambia cómo funcionan dos métodos que solo usan estos Pokémon.
# Gimmighoul va aparte, en gimmighoul.rb.
#===============================================================================

# Bisharp: sube de nivel con el Distintivo de Líder puesto (y lo gasta).
# También sigue valiendo vencer a tres Bisharp que lo lleven.
GameData::Evolution.register({
  :id                   => :LevelDefeatItsKindWithItem,
  :parameter            => :Item,
  :any_level_up         => true,
  :level_up_proc        => proc { |pkmn, parameter|
    next pkmn.hasItem?(parameter) || pkmn.evo_crest_count(parameter) >= 3
  },
  :after_evolution_proc => proc { |pkmn, new_species, parameter, evo_species|
    next false if evo_species != new_species
    if pkmn.evo_crest_count(parameter) >= 3
      pkmn.set_evo_crest_count(parameter, 0)
    elsif pkmn.hasItem?(parameter)
      pkmn.item = nil
    else
      next false
    end
    next true
  }
})

# Karrablast y Shelmet: Cordón Unión con el otro en el equipo, o el intercambio de siempre.
GameData::Evolution.register({
  :id            => :TradeSpecies,
  :parameter     => :Species,
  :use_item_proc => proc { |pkmn, parameter, item|
    next GameData::Item.get(item).id == :LINKINGCORD &&
         $player.party.any? { |pk| pk && !pk.egg? && pk.species == parameter }
  },
  :on_trade_proc => proc { |pkmn, parameter, other_pkmn|
    next other_pkmn.species == parameter && !other_pkmn.hasItem?(:EVERSTONE)
  }
})

# Lo que se lee en la Pokédex
GameData::Evolution.get(:LevelDefeatItsKindWithItem).description = _INTL("llevando equipado {1}")

def (GameData::Evolution.get(:TradeSpecies)).description(species, _evo, param = nil, _full = true, _form = false, c = [])
  a = GameData::Species.get(species).name
  b = GameData::Species.get(param).name
  cordon = GameData::Item.get(:LINKINGCORD).name
  if c && !c.empty?
    a = c[1] + a + c[0]
    b = c[2] + b + c[0]
    cordon = c[2] + cordon + c[0]
  end
  return _INTL("Usando {1} en {2} con {3} en el equipo.", cordon, a, b)
end
