#===============================================================================
# Pokémon Escorial - Efectos de ambiente por encima del mapa
#
# Para añadir un mapa: ponerlo en MAPAS con el nombre de su ambiente.
# Para quitarlo: borrarlo de la lista. Los dibujos están en Graphics/Ambiente.
#===============================================================================
module EscorialAmbiente
  MAPAS = {
    :bosque     => [86, 120, 124, 162, 163, 189, 207, 208, 209],
    :campo      => [32, 79, 85, 90, 91, 121, 150, 152, 155, 156, 164, 171, 186,
                    223, 224, 225, 230, 238, 249, 252],
    :biblioteca => [143, 144, 145, 146],
    :hielo      => [217, 218],
    :cueva      => [151, 153, 154, 157, 158, 159, 160, 161, 173, 254],
    :catacumbas => [257, 258],
    :ventisca   => [250, 253],
    :neon       => [174, 219, 220, 221, 222],
    :muerte     => [360],
    :guerra     => [361],
    :peste      => [362],
    :hambre     => [363],
    :campeon    => [364]
  }
  # Llamas de cada mapa de catacumbas, en píxeles
  VELAS = {
    257 => [[688, 270], [910, 270], [400, 432], [1200, 432], [400, 714], [1200, 714], [720, 650],
            [878, 650], [622, 1103], [977, 1103], [622, 1226], [977, 1226], [750, 205], [845, 205]],
    258 => [[368, 259], [592, 259], [241, 385], [721, 385], [241, 519], [721, 519], [368, 645], [592, 645]]
  }

  # Mapas donde puede llover (uno de cada DIAS_LLUVIA días) y plazas con palomas
  DIAS_LLUVIA = 5
  LLUVIA = [32, 48, 79, 81, 82, 83, 84, 85, 86, 88, 90, 91, 120, 121, 123, 126, 127, 128, 129, 130,
            139, 140, 147, 150, 152, 155, 156, 162, 163, 164, 165, 166, 167, 168, 169, 171, 179, 186,
            187, 188, 189, 206, 207, 208, 209, 223, 224, 225, 237, 238, 239, 240, 256]
  PALOMAS = [48, 128, 179]

  module_function

  def de(map_id)
    MAPAS.each { |nombre, mapas| return nombre if mapas.include?(map_id) }
    return nil
  end

  def dibujo(nombre)
    ruta = "Graphics/Ambiente/#{nombre}"
    return nil if !pbResolveBitmap(ruta)
    return Bitmap.new(ruta)
  end

  # 0 = de día, 1 = de noche. Al atardecer va cambiando poco a poco.
  def noche
    return 0.0 if !Settings::TIME_SHADING
    ahora = pbGetTimeNow
    h = ahora.hour + (ahora.min / 60.0)
    return 1.0 if h >= 20 || h < 5
    return (h - 17) / 3.0 if h >= 17
    return 6 - h if h < 6
    return 0.0
  end

  #-----------------------------------------------------------------------------
  # Lo común a todos: crear, esconder y borrar capas
  #-----------------------------------------------------------------------------
  class Ambiente
    def initialize(viewport, mapa)
      @viewport = viewport
      @mapa = mapa
      @bitmaps = {}
      @todo = []
      @noche = EscorialAmbiente.noche
      @mirado = System.uptime
      preparar
      update
    end

    def bitmap(nombre)
      @bitmaps[nombre] = EscorialAmbiente.dibujo(nombre) if !@bitmaps.has_key?(nombre)
      return @bitmaps[nombre]
    end

    def anotar(objeto, nombre, z)
      objeto.bitmap = bitmap(nombre)
      objeto.z = z
      @todo.push(objeto)
      return objeto
    end

    # Dibujo que se repite por todo el mapa
    def plano(nombre, z)
      return nil if !bitmap(nombre)
      return anotar(Plane.new(@viewport), nombre, z)
    end

    def sprite(nombre, z)
      return nil if !bitmap(nombre)
      return anotar(Sprite.new(@viewport), nombre, z)
    end

    # Cosas pequeñas sueltas: hojas, luces, polvo...
    def puntos(nombre, cuantos, z)
      return [] if !bitmap(nombre)
      return Array.new(cuantos) do
        { :s => sprite(nombre, z), :x => rand(Graphics.width), :y => rand(Graphics.height),
          :v => 24 + rand(26), :f => rand * 6.28 }
      end
    end

    # Coloca un punto del mapa en pantalla, repitiéndolo para que siempre haya
    def poner(sprite, x, y, borde)
      sprite.x = ((x - @cx) % (Graphics.width + (borde * 2))) - borde
      sprite.y = ((y - @cy) % (Graphics.height + (borde * 2))) - borde
    end

    def lloviendo?
      return EscorialAmbiente.lloviendo?
    end

    def dispose
      @todo.each { |s| s.dispose if !s.disposed? }
      @todo = []
      @bitmaps.each_value { |b| b.dispose if b && !b.disposed? }
      @bitmaps = {}
    end

    def update
      visible = (@mapa == $game_map)   # con mapas unidos, solo el del jugador
      @todo.each { |s| s.visible = visible }
      return if !visible || @todo.empty?
      @t = System.uptime
      if @t - @mirado > 5
        @noche = EscorialAmbiente.noche
        @mirado = @t
      end
      @cx = (@mapa.display_x / Game_Map::X_SUBPIXELS).round
      @cy = (@mapa.display_y / Game_Map::Y_SUBPIXELS).round
      mover
    end
  end

  #-----------------------------------------------------------------------------
  # Bosque. De día: sombra de las copas, rayos de sol y hojas que caen.
  # De noche: sombra más suave y luciérnagas.
  #-----------------------------------------------------------------------------
  class Bosque < Ambiente
    ANCHO_HOJA = 8
    ALTO_HOJA  = 6

    def preparar
      @mapa.fog_name = ""   # quita la niebla vieja del tileset
      @sombra = plano("hojas_sombra", 3001)
      @sol = sprite("sol", 3002)
      if @sol
        @sol.zoom_x = Graphics.width / @sol.bitmap.width.to_f
        @sol.zoom_y = Graphics.height / @sol.bitmap.height.to_f
      end
      @hojas = puntos("hoja", 18, 3003)
      @hojas.each { |h| h[:s].src_rect.set(ANCHO_HOJA * rand(3), 0, ANCHO_HOJA, ALTO_HOJA) }
      @luces = puntos("luciernaga", 22, 3003)
      @luces.each { |l| l[:s].blend_type = 1 }
    end

    def mover
      viento = @t * 6.28 / 5
      if @sombra
        @sombra.ox = @cx + (9 * Math.sin(viento)).round
        @sombra.oy = @cy + (5 * Math.sin(viento + 1)).round
        @sombra.opacity = 255 - (55 * @noche)
      end
      @sol.opacity = (lloviendo?) ? 0 : (1 - @noche) * (185 + (55 * Math.sin(viento))) if @sol
      @hojas.each do |h|
        poner(h[:s], h[:x] + (@t * h[:v] * 1.3) + (10 * Math.sin((@t * 1.6) + h[:f])), h[:y] + (@t * h[:v]), 16)
        giro = (2 * Math.sin((@t * 2.4) + h[:f])).to_i
        h[:s].src_rect.y = ALTO_HOJA * ((giro > 0) ? 0 : (giro < 0) ? 1 : 2)
        h[:s].opacity = 255 * (1 - @noche)
      end
      @luces.each do |l|
        poner(l[:s], l[:x] + (26 * Math.sin((@t * 0.7) + l[:f])), l[:y] + (16 * Math.sin((@t * 1.1) + (l[:f] * 2))), 28)
        brillo = Math.sin((@t * 1.4) + (l[:f] * 3))
        l[:s].opacity = (brillo > 0 && !lloviendo?) ? 255 * brillo * @noche : 0
      end
    end
  end

  # Campo: sombras de nubes que cruzan el suelo. De noche casi no se ven.
  class Campo < Ambiente
    def preparar
      @nubes = plano("nubes_sombra", 3001)
    end

    def mover
      return if !@nubes
      @nubes.ox = @cx - (@t * 26).round
      @nubes.oy = @cy - (@t * 7).round
      @nubes.opacity = (lloviendo?) ? 110 : 255 - (170 * @noche)
    end
  end

  # Biblioteca: luz que entra de arriba y polvo dentro de los rayos.
  class Biblioteca < Ambiente
    RAYOS = [[40, 54], [210, 70], [400, 54]]

    def preparar
      @rayos = plano("rayos", 3001)
      @polvo = puntos("polvo", 40, 3002)
      @polvo.each do |p|
        x, ancho = RAYOS.sample
        p[:y] = 40 + rand(300)
        p[:x] = x + (p[:y] * 0.42) + 6 + rand(ancho - 8) + (512 * rand(2))
      end
    end

    def mover
      if @rayos
        @rayos.ox = @cx
        @rayos.oy = @cy
        @rayos.opacity = (205 + (35 * Math.sin(@t * 0.8))) * (1 - (0.7 * @noche))
      end
      @polvo.each do |p|
        p[:s].x = p[:x] + (7 * Math.sin((@t * 0.5) + p[:f])) - @cx
        p[:s].y = p[:y] + (12 * Math.sin((@t * 0.35) + (p[:f] * 2))) - @cy
        p[:s].opacity = (130 + (110 * Math.sin((@t * 1.1) + (p[:f] * 3)))) * (1 - (0.7 * @noche))
      end
    end
  end

  # Hielo: vaho en dos capas y destellos.
  class Hielo < Ambiente
    def preparar
      @vaho = plano("vaho", 3001)
      @vaho2 = plano("vaho", 3002)
      @destellos = puntos("destello", 22, 3003)
    end

    def mover
      if @vaho
        @vaho.ox = @cx + (@t * 22).round
        @vaho.oy = @cy + 40
        @vaho.opacity = 120
        @vaho2.ox = @cx - (@t * 16).round
        @vaho2.oy = @cy + 260
        @vaho2.opacity = 66
      end
      @destellos.each do |d|
        poner(d[:s], d[:x], d[:y], 14)
        b = Math.sin((@t * 1.5) + (d[:f] * 5))
        d[:s].opacity = (b > 0.4) ? 255 * (b - 0.4) / 0.6 : 0
      end
    end
  end

  # Cueva: a oscuras, con luz alrededor del jugador.
  class Cueva < Ambiente
    def preparar
      @oscuro = sprite("cueva", 3001)
      return if !@oscuro
      @oscuro.ox = @oscuro.bitmap.width / 2
      @oscuro.oy = @oscuro.bitmap.height / 2
    end

    def mover
      return if !@oscuro
      @oscuro.x = $game_player.screen_x
      @oscuro.y = $game_player.screen_y - 20
      z = 1.02 + (0.012 * Math.sin(@t * 5)) + (0.008 * Math.sin(@t * 11))
      @oscuro.zoom_x = z
      @oscuro.zoom_y = z
    end
  end

  # Catacumbas: oscuras salvo las velas, que tiemblan, y algo de niebla.
  class Catacumbas < Ambiente
    def preparar
      @oscuro = sprite("velas_#{@mapa.map_id}", 3001)
      if @oscuro
        @oscuro.zoom_x = 2
        @oscuro.zoom_y = 2
      end
      @brillos = (VELAS[@mapa.map_id] || []).map do |x, y|
        s = sprite("brillo", 3002)
        next if !s
        s.blend_type = 1
        s.ox = s.oy = s.bitmap.width / 2
        { :s => s, :x => x, :y => y, :f => rand * 6.28 }
      end
      @brillos.compact!
      @mio = sprite("brillo", 3002)
      if @mio
        @mio.blend_type = 1
        @mio.ox = @mio.oy = @mio.bitmap.width / 2
        @mio.opacity = 170
      end
      @niebla = plano("vaho", 3003)
    end

    def mover
      if @oscuro
        @oscuro.x = -@cx
        @oscuro.y = -@cy
      end
      @brillos.each do |b|
        b[:s].x = b[:x] - @cx
        b[:s].y = b[:y] - @cy
        b[:s].opacity = 200 + (28 * Math.sin((@t * 6) + b[:f])) + (22 * Math.sin((@t * 13) + (b[:f] * 2)))
      end
      if @mio
        @mio.x = $game_player.screen_x
        @mio.y = $game_player.screen_y - 20
      end
      if @niebla
        @niebla.ox = @cx + (@t * 12).round
        @niebla.oy = @cy + 90
        @niebla.opacity = 30
      end
    end
  end

  # Cima: viento con nieve. Los copos los pone el tiempo del mapa.
  class Ventisca < Ambiente
    def preparar
      @viento = plano("vaho", 3001)
      @viento2 = plano("vaho", 3002)
    end

    def mover
      return if !@viento
      fuerza = 1 + (0.35 * Math.sin(@t * 0.6))
      @viento.ox = @cx + (@t * 95).round
      @viento.oy = @cy + 60 - (@t * 18).round
      @viento.opacity = 88 * fuerza
      @viento2.ox = @cx + (@t * 150).round
      @viento2.oy = @cy + 300 - (@t * 30).round
      @viento2.opacity = 52 * fuerza
    end
  end
end
