# Movimientos de escena calculados sobre la marcha:
#   escorial_encara(id)        el personaje camina hasta ponerse delante del jugador
#   escorial_mirarse(id)       quedan los dos frente a frente
#   escorial_ir(id, x, y, dir) camina hasta una casilla (para apartarse, no desaparecer)
def escorial_camino(ev, llega)
  inicio = [ev.x, ev.y]
  previo = { inicio => nil }
  cola = [inicio]
  fin = nil
  while (p = cola.shift)
    if llega.call(p)
      fin = p
      break
    end
    [[2, 0, 1, PBMoveRoute::DOWN], [4, -1, 0, PBMoveRoute::LEFT],
     [6, 1, 0, PBMoveRoute::RIGHT], [8, 0, -1, PBMoveRoute::UP]].each do |d, dx, dy, paso|
      z = [p[0] + dx, p[1] + dy]
      next if previo.key?(z) || (z[0] - inicio[0]).abs > 40 || (z[1] - inicio[1]).abs > 40
      next if !ev.passable?(p[0], p[1], d)
      previo[z] = [p, paso]
      cola.push(z)
    end
  end
  return nil if !fin
  pasos = []
  while previo[fin]
    fin, paso = previo[fin]
    pasos.unshift(paso)
  end
  return pasos
end

def escorial_encara(id)
  ev = $game_map.events[id]
  return if !ev
  pasos = escorial_camino(ev, ->(p) { (p[0] - $game_player.x).abs + (p[1] - $game_player.y).abs == 1 })
  pbMoveRoute(ev, pasos) if pasos && !pasos.empty?
end

def escorial_mirarse(id)
  ev = $game_map.events[id]
  return if !ev
  dx = $game_player.x - ev.x
  dy = $game_player.y - ev.y
  if dx.abs > dy.abs
    dx < 0 ? (ev.turn_left; $game_player.turn_right) : (ev.turn_right; $game_player.turn_left)
  else
    dy < 0 ? (ev.turn_up; $game_player.turn_down) : (ev.turn_down; $game_player.turn_up)
  end
end

def escorial_ir(id, x, y, dir = nil)
  ev = $game_map.events[id]
  return if !ev
  pasos = escorial_camino(ev, ->(p) { p == [x, y] }) ||
          escorial_camino(ev, ->(p) { (p[0] - x).abs + (p[1] - y).abs <= 2 }) || []
  giro = { 2 => PBMoveRoute::TURN_DOWN, 4 => PBMoveRoute::TURN_LEFT,
           6 => PBMoveRoute::TURN_RIGHT, 8 => PBMoveRoute::TURN_UP }[dir]
  pasos += [giro] if giro
  pbMoveRoute(ev, pasos) if !pasos.empty?
end
