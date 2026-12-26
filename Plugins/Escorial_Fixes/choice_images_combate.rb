# encoding: utf-8
# Fallo de la base: al preguntar "Sí/No" dentro de un combate (p. ej. olvidar un movimiento),
# pbGetChoiceImages leía la lista del evento del mapa, que puede estar ya vacía, y petaba.
alias escorial_pbGetChoiceImages pbGetChoiceImages
def pbGetChoiceImages(commands)
  return nil if $game_temp&.in_battle
  return nil if pbMapInterpreterRunning? && !pbMapInterpreter.get_self&.list
  return escorial_pbGetChoiceImages(commands)
end
