#===============================================================================
# Pokémon Escorial - Ambiente: farolas y ventanas encendidas de noche
#===============================================================================
module EscorialAmbiente
  class Noche < Ambiente
    def preparar
      id = @mapa.map_id
      dia = pbGetTimeNow.yday
      azar = Random.new((dia * 1000) + id)
      @ventanas = []
      (VENTANAS[id] || []).each do |x, y, w, h, ax, ay|
        s = sprite("ventanas_#{id}", 1)
        next if !s
        s.src_rect.set(ax, ay, w, h)
        s.zoom_x = s.zoom_y = 2
        tele = azar.rand < 0.1
        s.tone = Tone.new(-120, -20, 90) if tele
        @ventanas.push({ :s => s, :x => x, :y => y, :alto => h * 2, :tele => tele, :f => azar.rand * 6.28,
                         :hora => 0.15 + (azar.rand * 0.75), :sale => azar.rand, :p => prioridad(x + w, y + h) })
      end
      @farolas = (FAROLAS[id] || []).each_with_index.map do |(x, y), i|
        g = sprite("farola", 3002)
        b = sprite("bombilla", 3003)
        next if !g || !b
        [g, b].each { |s| s.blend_type = 1; s.ox = s.oy = s.bitmap.width / 2 }
        { :g => g, :b => b, :x => x, :y => y, :i => i, :rota => azar.rand < 0.12 }
      end
      @farolas.compact!
    end

    # Prioridad del tile que hay debajo: la luz va justo encima de la pared
    def prioridad(x, y)
      casilla = Game_Map::TILE_WIDTH
      d = @mapa.data
      return 3.times.map { |z| @mapa.priorities[d[x / casilla, y / casilla, z] || 0] || 0 }.max
    end

    # Según avanza la noche se va acostando la gente
    def despiertos
      h = pbGetTimeNow.hour
      return 0.7 if h >= 17 && h < 23
      return 0.45 if h == 23 || h == 0
      return 0.18
    end

    def mover
      if @noche <= 0
        @todo.each { |s| s.visible = false }
        return
      end
      if !@contado || @t - @contado > 5
        @contado = @t
        @gente = despiertos
      end
      casilla = Game_Map::TILE_WIDTH
      rato = (@t / 40).floor
      @ventanas.each_with_index do |v, i|
        # Cada rato alguna se enciende o se apaga
        luz = v[:sale] < @gente
        luz = !luz if ((i * 37) + (rato * 101)) % 29 == 0
        sy = v[:y] - @cy
        sx = v[:x] - @cx
        v[:s].visible = luz && @noche > v[:hora] && sy > -64 && sy < Graphics.height && sx > -64 && sx < Graphics.width
        next if !v[:s].visible
        v[:s].x = sx
        v[:s].y = sy
        fila = v[:y] / casilla
        v[:s].z = (v[:p] == 0) ? 1 : ((fila + v[:p] + 1) * casilla) + 2 - @cy
        v[:s].opacity = (v[:tele]) ? 190 + (60 * Math.sin((@t * 7) + v[:f]) * Math.sin(@t * 2.3)) : 245
      end
      @farolas.each do |f|
        falla = f[:rota] && [3, 4, 7, 20].include?(((@t * 9) + (f[:i] * 17)).floor % 60)
        fuerza = (falla) ? 0.25 : 1
        f[:g].x = f[:b].x = f[:x] - @cx
        f[:g].y = f[:y] - @cy + 26
        f[:b].y = f[:y] - @cy
        f[:g].opacity = 255 * @noche * fuerza
        f[:b].opacity = 230 * @noche * fuerza
      end
    end
  end
end
