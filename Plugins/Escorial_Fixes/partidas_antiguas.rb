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

#===============================================================================
# Mapas rehechos (26 dic): si la partida se guardó en un sitio donde ahora hay
# un árbol, una roca o una pared, el prota no podría moverse. Se le lleva a la
# entrada del mapa. Solo se mira una vez, al cargar la partida.
# mapa => [x, y]
#===============================================================================
module EscorialMapasRehechos
  ENTRADA = { 77 => [22, 13], 81 => [13, 9], 83 => [12, 9], 84 => [26, 38], 86 => [30, 19], 90 => [9, 7],
              207 => [19, 2], 208 => [20, 2], 209 => [20, 2], 231 => [13, 9],
              78 => [10, 12], 170 => [10, 12], 241 => [10, 12] }
  @visto = nil

  module_function

  # Encerrado: andando no se llega ni a 40 casillas
  def encerrado?(x0, y0)
    vistas = { [x0, y0] => true }
    cola = [[x0, y0]]
    while (x, y = cola.shift)
      [[2, 0, 1], [4, -1, 0], [6, 1, 0], [8, 0, -1]].each do |d, dx, dy|
        nx, ny = x + dx, y + dy
        next if vistas[[nx, ny]] || !$game_map.valid?(nx, ny)
        next if !$game_map.passable?(x, y, d, $game_player)
        next if !$game_map.passable?(nx, ny, 10 - d, $game_player)
        vistas[[nx, ny]] = true
        return false if vistas.size >= 40
        cola.push([nx, ny])
      end
    end
    return true
  end

  def revisar
    return if !$game_map || !$game_player || !$scene.is_a?(Scene_Map)
    return if @visto.equal?($PokemonGlobal)
    sitio = ENTRADA[$game_map.map_id]
    if sitio
      return if $game_player.moving? || $game_temp.in_menu || $game_system.map_interpreter.running?
      x, y = $game_player.x, $game_player.y
      # El túnel del bosque (86) está cerrado por la historia: ahí no se toca
      tunel = $game_map.map_id == 86 && x.between?(29, 32) && y.between?(11, 15)
      if !tunel && !$PokemonGlobal.surfing && encerrado?(x, y)
        $game_player.moveto(*sitio)
        $game_player.center(*sitio)
      end
    end
    @visto = $PokemonGlobal
  end
end

EventHandlers.add(:on_frame_update, :escorial_mapas_rehechos,
  proc { EscorialMapasRehechos.revisar }
)
