#===============================================================================
# Pokémon Escorial - El inicial que eliges evoluciona a su Forma Escorial
#
# Raúl (28 dic): solo el que te da Wael en La Manguilla, y siempre. Los demás
# Treecko, Chimchar y Sobble (Safari, intercambios...) evolucionan a la normal.
# Se le reconoce porque se consiguió en La Manguilla (32) al nivel 5: allí no hay
# ninguno salvaje de estas familias.
#===============================================================================
module EscorialInicial
  MAPA    = 32
  FAMILIA = [:TREECKO, :GROVYLE, :SCEPTILE, :CHIMCHAR, :MONFERNO, :INFERNAPE,
             :SOBBLE, :DRIZZILE, :INTELEON]
  @revisado = nil

  module_function

  def es?(pkmn)
    return pkmn && !pkmn.egg? && FAMILIA.include?(pkmn.species) &&
           pkmn.obtain_map == MAPA && pkmn.obtain_level == 5
  end

  # [forma, movimiento] si esa especie tiene Forma Escorial
  def datos(especie)
    return EscorialCustoms::INICIALES[GameData::Species.get(especie).species]
  end

  # Partidas donde ya había evolucionado al normal: se le cambia al entrar en un mapa
  def revisar
    return if !$player || !$PokemonStorage || @revisado.equal?($PokemonGlobal)
    @revisado = $PokemonGlobal
    todos = $player.party.compact
    $PokemonStorage.maxBoxes.times do |c|
      $PokemonStorage.maxPokemon(c).times { |i| todos.push($PokemonStorage[c, i]) if $PokemonStorage[c, i] }
    end
    todos.each do |pk|
      d = es?(pk) && datos(pk.species)
      next if !d || pk.form_simple != 0
      pk.setForm(d[0])
      pk.learn_move(d[1]) if pk.numMoves < Pokemon::MAX_MOVES   # si no cabe, se puede recordar
    end
  end
end

class PokemonEvolutionScene
  alias escorial_inicial_inicio pbStartScreen unless method_defined?(:escorial_inicial_inicio)
  alias escorial_inicial_evolucion pbEvolution unless method_defined?(:escorial_inicial_evolucion)

  # La forma se pone antes para que la animación ya enseñe la Forma Escorial
  def pbStartScreen(pokemon, newspecies)
    @escorial_inicial = EscorialInicial.es?(pokemon) ? EscorialInicial.datos(newspecies) : nil
    pokemon.form_simple = @escorial_inicial[0] if @escorial_inicial
    escorial_inicial_inicio(pokemon, newspecies)
  end

  def pbEvolution(cancancel = true)
    antes = @pokemon.species
    ret = escorial_inicial_evolucion(cancancel)
    if @escorial_inicial
      if @pokemon.species == antes
        @pokemon.form_simple = 0
      else
        pbLearnMove(@pokemon, @escorial_inicial[1], true) { pbUpdate }
      end
    end
    return ret
  end
end

EventHandlers.add(:on_enter_map, :escorial_inicial, proc { |_viejo| EscorialInicial.revisar })
EventHandlers.add(:on_player_step_taken, :escorial_inicial, proc { EscorialInicial.revisar })
