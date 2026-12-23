#===============================================================================
# Pokémon Escorial - Huevos e Incubadora
#
# Había dos funciones pbGenerateEgg: la de la Incubadora y la normal de
# Essentials, que se carga después y la anulaba. Con el equipo lleno no se
# podía recibir ningún huevo aunque se llevara la Incubadora.
#===============================================================================
def pbGenerateEgg(pkmn, text = "")
  return false if !pkmn
  incubadora = GameData::Item.exists?(:EGGHATCHER) && $bag.has?(:EGGHATCHER)
  return false if $player.party_full? && !(incubadora && incubator_has_space?)
  pkmn = Pokemon.new(pkmn, Settings::EGG_LEVEL) if !pkmn.is_a?(Pokemon)
  pkmn.name           = _INTL("Huevo")
  pkmn.steps_to_hatch = pkmn.species_data.hatch_steps
  pkmn.obtain_text    = text
  pkmn.calc_stats
  if incubadora && incubator_has_space? &&
     pbConfirmMessage(_INTL("¿Quieres agregar el Huevo a la incubadora?"))
    return addEgg(pkmn)
  end
  return false if $player.party_full?
  $player.party[$player.party.length] = pkmn
  return true
end

alias pbAddEgg pbGenerateEgg
alias pbGenEgg pbGenerateEgg

module EscorialHuevo
  module_function

  # Entrega un huevo de la historia. Nunca falla: equipo, Incubadora o PC.
  def entregar(especie, texto = "")
    return true if pbGenerateEgg(especie, texto)
    huevo = Pokemon.new(especie, Settings::EGG_LEVEL)
    huevo.name           = _INTL("Huevo")
    huevo.steps_to_hatch = huevo.species_data.hatch_steps
    huevo.obtain_text    = texto
    huevo.calc_stats
    if incubator_has_space?
      addEgg(huevo)
      pbMessage(_INTL("No te caben más Pokémon. El huevo va a la Incubadora."))
    elsif !$player.party_full?
      $player.party[$player.party.length] = huevo
    else
      $PokemonStorage.pbStoreCaught(huevo)
      pbMessage(_INTL("No te caben más Pokémon. El huevo se ha enviado al PC."))
    end
    return true
  end
end
