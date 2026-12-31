#===============================================================================
# Surf: si no se puede, que diga por qué (Raúl, 30 dic 2026). Antes no pasaba
# nada al darle al agua. Vale también un Pokémon que sepa Surf, no solo de Agua.
#===============================================================================
def pbSurf
  if !$game_player.can_ride_vehicle_with_follower?
    pbMessage(_INTL("No puedes hacer Surf con alguien siguiéndote."))
    return false
  end
  if !pbCheckHiddenMoveBadge(Settings::BADGE_FOR_SURF, false)
    pbMessage(_INTL("El agua cubre mucho.\nNecesitas {1} medallas para hacer Surf.", Settings::BADGE_FOR_SURF))
    return false
  end
  poke = $player.party.find { |pk| !pk.egg? && pk.hasType?(:WATER) }
  poke ||= $player.party.find { |pk| !pk.egg? && pk.hasMove?(:SURF) }
  if !poke && !$DEBUG
    pbMessage(_INTL("El agua cubre mucho. Necesitas un Pokémon\nde tipo Agua o que sepa Surf."))
    return false
  end
  return false if !pbConfirmMessage(_INTL("El agua se ve un poco profunda... ¿Te gustaría hacer Surf?"))
  pbMessage(_INTL("¡{1} usó {2}!", poke ? poke.name : $player.name, GameData::Move.get(:SURF).name))
  pbCancelVehicles
  pbHiddenMoveAnimation(poke)
  surfbgm = GameData::Metadata.get.surf_BGM
  pbCueBGM(surfbgm, 0.5) if surfbgm
  pbStartSurfing
  return true
end
