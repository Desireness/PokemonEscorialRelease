#===============================================================================
# Pokémon Escorial - Partidas de versiones anteriores
#
# Quien pasó por un punto antes de que se añadiera la escena siguiente se queda
# parado. Esto lo detecta al entrar en un mapa y al dar un paso, y enciende lo
# que falta. En partidas normales no hace nada. Para añadir un caso, meter otro
# "if" en revisar.
#===============================================================================
module EscorialPartidasAntiguas
  module_function

  def revisar
    return if !$player || !$game_switches || !$game_map
    return if !$player.badges[2]
    s = $game_switches
    antes = [s[6], s[124], s[139]]
    # 3ª medalla ganada, pero la historia no lo sabe
    s[6] = true if !s[6]
    # Ganó a Hernán antes de que existiera el aviso de la plaza (13 dic)
    if $game_map.map_id == 48 && [124, 125, 126, 127, 131, 139, 142, 7].none? { |i| s[i] }
      s[124] = true
    end
    # Recuperó el balón y vio la escena de Hita y los frikis con la versión del
    # 22 dic, que acababa ahí: la feria medieval (139) no llegaba a empezar.
    # 135 y 136 están encendidos mientras duran esas escenas.
    if s[126] && s[131] && [135, 136, 139, 142, 7].none? { |i| s[i] }
      s[139] = true
    end
    $game_map.need_refresh = true if antes != [s[6], s[124], s[139]]
  end
end

EventHandlers.add(:on_enter_map, :escorial_partidas_antiguas,
  proc { |_old_map_id| EscorialPartidasAntiguas.revisar }
)

EventHandlers.add(:on_player_step_taken, :escorial_partidas_antiguas,
  proc { EscorialPartidasAntiguas.revisar }
)
