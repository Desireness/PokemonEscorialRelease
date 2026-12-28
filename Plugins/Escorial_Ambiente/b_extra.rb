#===============================================================================
# Pokémon Escorial - Ambiente: lluvia, palomas, neones y salas de la Liga
#===============================================================================
module EscorialAmbiente
  # Luces de la base Magreb: [x, y, radio, color, cómo se mueve]
  LUCES = {
    174 => [[556, 484, 70, :azul, :falla],
            [782, 484, 70, :azul, :fijo],
            [556, 793, 70, :azul, :fijo],
            [782, 793, 70, :azul, :falla],
            [673, 378, 64, :rojo, :falla],
            [400, 720, 110, :cian, :respira],
            [916, 720, 110, :cian, :respira],
            [331, 793, 60, :rojo, :sirena],
            [491, 793, 60, :rojo, :sirena],
            [844, 793, 60, :rojo, :sirena],
            [1004, 793, 60, :rojo, :sirena]],
    219 => [[600, 291, 66, :rojo, :sirena],
            [753, 291, 66, :rojo, :sirena],
            [465, 291, 70, :azul, :fijo],
            [885, 291, 70, :azul, :falla],
            [673, 240, 60, :azul, :falla],
            [145, 844, 90, :cian, :respira],
            [1040, 844, 90, :rosa, :respira]],
    220 => [[538, 284, 66, :rojo, :sirena],
            [1102, 811, 95, :rosa, :respira],
            [593, 1135, 90, :cian, :respira],
            [217, 250, 60, :azul, :fijo],
            [1000, 250, 60, :azul, :falla],
            [615, 225, 60, :azul, :fijo]],
    221 => [[251, 364, 66, :rojo, :sirena],
            [138, 353, 100, :cian, :respira],
            [378, 353, 100, :cian, :respira],
            [655, 429, 95, :rosa, :respira],
            [538, 811, 66, :rojo, :sirena],
            [800, 811, 66, :rojo, :sirena],
            [102, 740, 80, :azul, :respira],
            [338, 740, 80, :azul, :respira],
            [880, 245, 70, :azul, :fijo],
            [1190, 245, 70, :azul, :falla]],
    222 => [[416, 327, 100, :cian, :respira],
            [922, 327, 100, :cian, :respira],
            [575, 370, 66, :rojo, :sirena],
            [782, 370, 66, :rojo, :sirena],
            [527, 196, 70, :azul, :falla],
            [818, 196, 70, :azul, :fijo],
            [673, 190, 60, :azul, :falla],
            [927, 829, 60, :rojo, :sirena],
            [1135, 829, 60, :rojo, :sirena],
            [1040, 938, 90, :rosa, :respira]]
  }

  # Sitios puestos a mano, en casillas (esquina de arriba a la izquierda)
  CHARCOS_FIJOS = { 48 => [[11, 5], [2, 9], [11, 23], [11, 20], [19, 23], [2, 26], [22, 26]] }
  PALOMAS_FIJAS = { 48 => [11, 8] }

  @forzar = nil
  @suelo = {}

  module_function

  def forzar
    return @forzar
  end

  def forzar=(valor)
    @forzar = valor
  end

  # Un día de cada cinco, el mismo para todos los mapas
  def dia_de_lluvia?
    return @forzar if !@forzar.nil?
    hoy = pbGetTimeNow
    # En cada tanda de cinco días toca uno al azar: nunca se junta una semana entera
    tanda, dia = (hoy.yday - 1).divmod(DIAS_LLUVIA)
    return Random.new((hoy.year * 1000) + tanda).rand(DIAS_LLUVIA) == dia
  end

  # Si el mapa tiene una escena automática a punto de salir, no llueve
  def escena?(mapa)
    return mapa.events.values.any? { |e| e.trigger == 3 && e.list && e.list.size > 1 }
  end

  def llueve_en?(mapa)
    return false if !LLUVIA.include?(mapa.map_id)
    return dia_de_lluvia? && !escena?(mapa)
  end

  def lloviendo?
    return $game_screen && $game_screen.weather_type == :Rain
  end

  # Casillas de suelo liso: se pisan, no llevan nada encima ni tienen un evento
  def suelo(mapa)
    return @suelo[mapa.map_id] if @suelo[mapa.map_id]
    d = mapa.data
    ocupadas = {}
    mapa.events.each_value { |e| ocupadas[[e.x, e.y]] = true }
    libres = {}
    mapa.width.times do |x|
      mapa.height.times do |y|
        next if ocupadas[[x, y]] || d[x, y, 0] < 384 || d[x, y, 1] != 0 || d[x, y, 2] != 0
        next if mapa.terrain_tag(x, y).id != :None || !mapa.passable?(x, y, 0)
        libres[[x, y]] = true
      end
    end
    @suelo[mapa.map_id] = libres
    return libres
  end

  # Sitios de ancho x alto casillas lisas, separados entre sí. Fijos en cada mapa.
  def huecos(mapa, ancho, alto, cuantos, separacion, semilla = 0)
    libres = suelo(mapa)
    lista = libres.keys.shuffle(:random => Random.new(mapa.map_id + semilla))
    elegidos = []
    lista.each do |x, y|
      break if elegidos.length >= cuantos
      next if elegidos.any? { |a, b| (a - x).abs + (b - y).abs < separacion }
      next if !ancho.times.all? { |i| alto.times.all? { |j| libres[[x + i, y + j]] } }
      elegidos.push([x, y])
    end
    return elegidos
  end

  #-----------------------------------------------------------------------------
  # Charcos con ondas. La lluvia que cae la pone el tiempo del juego.
  #-----------------------------------------------------------------------------
  class Charcos < Ambiente
    def preparar
      casillas = Game_Map::TILE_WIDTH
      cuantos = (@mapa.width * @mapa.height / 170).clamp(4, 22)
      @charcos = (CHARCOS_FIJOS[@mapa.map_id] || EscorialAmbiente.huecos(@mapa, 4, 2, cuantos, 8)).each_with_index.map do |(x, y), i|
        s = sprite("charco_#{(i % 4) + 1}", 1)
        next if !s
        { :s => s, :x => (x * casillas) + ((128 - s.bitmap.width) / 2),
          :y => (y * casillas) + ((64 - s.bitmap.height) / 2), :a => s.bitmap.width, :b => s.bitmap.height }
      end
      @charcos.compact!
      @ondas = []
      @charcos.each do |c|
        3.times do
          s = sprite("onda", 2)
          next if !s
          s.src_rect.set(0, 0, 32, 16)
          @ondas.push({ :s => s, :c => c, :f => rand, :n => -1, :x => 0, :y => 0 })
        end
      end
    end

    def mover
      llueve = lloviendo?
      @charcos.each do |c|
        c[:s].visible = llueve
        c[:s].x = c[:x] - @cx
        c[:s].y = c[:y] - @cy
      end
      @ondas.each do |o|
        o[:s].visible = llueve
        next if !llueve
        fase = (@t * 1.1) + o[:f]
        if fase.floor != o[:n]   # cada onda sale en un sitio distinto
          o[:n] = fase.floor
          o[:x] = o[:c][:x] + 8 + rand([o[:c][:a] - 48, 1].max)
          o[:y] = o[:c][:y] + 4 + rand([o[:c][:b] - 24, 1].max)
        end
        o[:s].src_rect.x = 32 * ((fase % 1) * 8).floor
        o[:s].x = o[:x] - @cx
        o[:s].y = o[:y] - @cy
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Palomas (Pidove). Picotean y salen volando si te acercas. Con lluvia o de
  # noche no hay.
  #-----------------------------------------------------------------------------
  class Palomas < Ambiente
    CUANTAS   = 6
    SUSTO     = 84    # distancia en píxeles
    CELDA     = 64

    def preparar
      @volando = nil
      @palomas = []
      @bitmaps["paloma"] = Bitmap.new("Graphics/Characters/Followers/PIDOVE") if pbResolveBitmap("Graphics/Characters/Followers/PIDOVE")
      return if !@bitmaps["paloma"] || @noche > 0.8
      grupo = PALOMAS_FIJAS[@mapa.map_id] || EscorialAmbiente.huecos(@mapa, 4, 3, 1, 1, pbGetTimeNow.yday)[0]
      return if !grupo
      sitios = []
      4.times { |i| 3.times { |j| sitios.push([grupo[0] + i, grupo[1] + j]) } }
      sitios.shuffle.first(CUANTAS).each_with_index do |(x, y), i|
        s = sprite("paloma", 3)
        s.src_rect.set(0, 0, CELDA, CELDA)
        s.ox = CELDA / 2
        s.oy = 46
        lado = [1, 2].sample
        @palomas.push({ :s => s, :x => (x * 32) + 10 + rand(12), :y => (y * 32) + 20 + rand(8), :lado => lado,
                        :f => rand * 9, :sale => (i % 4) * 0.13, :v => 100 + rand(70) })
      end
    end

    def mover
      if lloviendo? && !@volando
        @palomas.each { |p| p[:s].visible = false }
        return
      end
      px = $game_player.screen_x + @cx
      py = $game_player.screen_y + @cy
      if !@volando && @palomas.any? { |p| Math.hypot(p[:x] - px, p[:y] - py) < SUSTO }
        @volando = @t
        pbSEPlay("Cries/PIDOVE", 45) if pbResolveAudioSE("Cries/PIDOVE") && !pbMapInterpreterRunning?
        @palomas.each { |p| p[:dir] = (p[:x] >= px) ? 1 : -1 }
      end
      @palomas.each { |p| (@volando && @t - @volando >= p[:sale]) ? volar(p) : picotear(p) }
    end

    def picotear(p)
      r = (@t + p[:f]) % 5
      bote = ((r > 1.2 && r < 1.35) || (r > 3.1 && r < 3.25)) ? 3 : 0
      pica = ((r > 2.0 && r < 2.2) || (r > 2.4 && r < 2.6)) ? 2 : 0
      p[:s].src_rect.x = CELDA * 2
      p[:s].src_rect.y = CELDA * (((@t + p[:f]) % 9 < 5) ? p[:lado] : 3 - p[:lado])
      p[:s].x = p[:x] - @cx
      p[:s].y = p[:y] - @cy - bote + pica
      p[:s].z = p[:y] - @cy + 8
    end

    def volar(p)
      k = @t - @volando - p[:sale]
      alto = (95 * k) + (75 * k * k)
      if alto > 700
        p[:s].visible = false
        return
      end
      p[:s].src_rect.x = CELDA * ((k * 14).floor % 4)
      p[:s].src_rect.y = CELDA * ((p[:dir] > 0) ? 2 : 1)
      p[:s].x = p[:x] - @cx + (p[:dir] * p[:v] * k)
      p[:s].y = p[:y] - @cy - alto
      p[:s].z = 2900
    end
  end

  #-----------------------------------------------------------------------------
  # Capas que usan los neones y la Liga
  #-----------------------------------------------------------------------------
  class ConLuces < Ambiente
    def oscuridad(nombre)
      s = sprite(nombre, 3001)
      return nil if !s
      s.zoom_x = s.zoom_y = 2
      return s
    end

    def luz(x, y, radio, color, modo = :vela)
      s = sprite("halo_#{color}", 3002)
      return if !s
      s.blend_type = 1
      s.ox = s.oy = s.bitmap.width / 2
      s.zoom_x = s.zoom_y = radio * 2 / s.bitmap.width.to_f
      (@luces ||= []).push({ :s => s, :x => x, :y => y, :modo => modo, :f => rand * 6.28, :i => @luces.length })
    end

    # Tapa toda la pantalla con un color
    def tono(nombre, z = 3001)
      s = sprite(nombre, z)
      return nil if !s
      s.zoom_x = Graphics.width / s.bitmap.width.to_f
      s.zoom_y = Graphics.height / s.bitmap.height.to_f
      return s
    end

    def motas(nombre, cuantas, dibujos, lado = 6)
      lista = puntos(nombre, cuantas, 3004)
      lista.each { |m| m[:s].src_rect.set(lado * rand(dibujos), 0, lado, lado) }
      return lista
    end

    def fuerza(l)
      case l[:modo]
      when :sirena  then return [0, Math.sin((@t * 4) + ((l[:i] % 2) * Math::PI))].max
      when :respira then return 0.65 + (0.35 * Math.sin((@t * 2) + l[:i]))
      when :falla
        q = ((@t * 12) + (l[:i] * 13)).floor % 50
        return 0.12 if [4, 5, 8, 27].include?(q)
        return 0.5 if [6, 28].include?(q)
        return 1
      when :fijo    then return 0.92 + (0.08 * Math.sin((@t * 9) + l[:i]))
      end
      return 0.82 + (0.1 * Math.sin((@t * 6) + l[:f])) + (0.08 * Math.sin((@t * 13) + (l[:f] * 2)))
    end

    def mover
      if @oscuro
        @oscuro.x = -@cx
        @oscuro.y = -@cy
      end
      (@luces || []).each do |l|
        l[:s].x = l[:x] - @cx
        l[:s].y = l[:y] - @cy
        l[:s].opacity = 255 * fuerza(l)
      end
    end

    def correr(plano, vx, vy, opacidad)
      return if !plano
      plano.ox = @cx + (@t * vx).round
      plano.oy = @cy + (@t * vy).round
      plano.opacity = opacidad
    end
  end

  class Neon < ConLuces
    def preparar
      @oscuro = oscuridad("neon_#{@mapa.map_id}")
      @luces = []
      LUCES[@mapa.map_id].each { |l| luz(*l) }
    end
  end

  # Félix: ceniza, bruma morada y velas
  class Muerte < ConLuces
    def preparar
      @luces = []
      tono("tono_muerte")
      [[172, 215], [368, 215], [182, 590], [362, 590]].each { |x, y| luz(x, y, 110, :morado) }
      @bruma = plano("vaho_morado", 3003)
      @ceniza = motas("ceniza", 60, 3)
    end

    def mover
      super
      correr(@bruma, 14, 3, 80)
      @ceniza.each { |c| poner(c[:s], c[:x] + (14 * Math.sin((@t * 0.9) + c[:f])), c[:y] + (@t * c[:v]), 8) }
    end
  end

  # Wael: brasas y resplandor
  class Guerra < ConLuces
    def preparar
      @luces = []
      tono("tono_guerra")
      @fuego = tono("tono_fuego", 3002)
      @fuego.blend_type = 1 if @fuego
      [[168, 175], [380, 175]].each { |x, y| luz(x, y, 100, :naranja) }
      @humo = plano("vaho_humo", 3003)
      @brasas = motas("brasa", 60, 3)
    end

    def mover
      super
      @fuego.opacity = 215 + (40 * Math.sin(@t * 3)) if @fuego
      correr(@humo, 18, 26, 55)
      @brasas.each do |b|
        poner(b[:s], b[:x] + (18 * Math.sin((@t * 1.2) + b[:f])), b[:y] - (@t * b[:v] * 1.6), 8)
        b[:s].opacity = 150 + (105 * Math.sin((@t * 5) + (b[:f] * 3)))
      end
    end
  end

  # Moscas alrededor de unos puntos del mapa
  module ConMoscas
    def moscas(centros, cuantas)
      @moscas = []
      centros.each do |x, y|
        cuantas.times do |j|
          s = sprite("mosca", 3004)
          next if !s
          s.src_rect.set(0, 0, 4, 4)
          @moscas.push({ :s => s, :x => x, :y => y, :a => 0.9 + ((j % 3) * 0.5), :f => rand * 6.28 })
        end
      end
    end

    def mover_moscas
      @moscas.each_with_index do |m, i|
        m[:s].x = m[:x] - @cx + (26 * Math.sin((@t * m[:a]) + m[:f])) + (9 * Math.sin((@t * 4.3) + (m[:f] * 2)))
        m[:s].y = m[:y] - @cy + (16 * Math.sin((@t * m[:a] * 1.3) + (m[:f] * 1.7))) + (7 * Math.cos((@t * 3.7) + m[:f]))
        m[:s].src_rect.x = (((@t * 15).floor + i).even?) ? 0 : 4
      end
    end
  end

  # Hita: gas verde, calderos y moscas
  class Peste < ConLuces
    include ConMoscas
    CALDEROS = [[128, 256], [390, 256], [168, 486], [352, 486]]

    def preparar
      @gas = plano("vaho_verde", 3001)
      @gas2 = plano("vaho_verde", 3002)
      @burbujas = []
      CALDEROS.each do |x, y|
        3.times do |j|
          s = sprite("burbuja", 3003)
          next if !s
          s.src_rect.set(6 * (j % 2), 0, 6, 6)
          @burbujas.push({ :s => s, :x => x, :y => y, :f => (j / 3.0) + (rand * 0.2) })
        end
      end
      moscas([[144, 250], [412, 250], [186, 480], [376, 480], [272, 340]], 6)
    end

    def mover
      super
      correr(@gas, 20, 4, 88)
      correr(@gas2, -14, 9, 58)
      @burbujas.each do |b|
        k = ((@t * 0.6) + b[:f]) % 1
        b[:s].x = b[:x] - @cx + (6 * Math.sin((k * 9) + b[:f]))
        b[:s].y = b[:y] - @cy - (k * 46)
        b[:s].opacity = 230 * (1 - k)
      end
      mover_moscas
    end
  end

  # Mister: casi a oscuras, velas y moscas en la comida
  class Hambre < ConLuces
    include ConMoscas

    def preparar
      @luces = []
      @oscuro = oscuridad("velas_363")
      [[200, 175], [344, 175], [200, 480], [344, 480]].each { |x, y| luz(x, y, 130, :amarillo) }
      moscas([[148, 250], [396, 250], [148, 370], [396, 370], [148, 490], [396, 490]], 3)
    end

    def mover
      super
      mover_moscas
    end
  end

  # ChatGPT: píxeles que suben, barrido y fallos de imagen
  class Campeon < ConLuces
    def preparar
      @luces = []
      tono("tono_campeon")
      luz(338, 130, 210, :verde, :respira)
      @lineas = tono("lineas", 3005)
      @barrido = sprite("barrido", 3005)
      @barrido.zoom_x = Graphics.width / @barrido.bitmap.width.to_f if @barrido
      @bits = motas("bit", 60, 3)
      @barras = Array.new(5) { sprite("barrido", 3006) }.compact
    end

    def mover
      super
      @barrido.y = (@t * 130) % (Graphics.height + 60) if @barrido
      @bits.each { |b| poner(b[:s], b[:x], b[:y] - (@t * b[:v] * 1.5), 8) }
      fallo = (@t % 3.1) < 0.3 || ((@t + 1.2) % 4.7) < 0.15
      quieto = pbMapInterpreterRunning? || $game_temp.message_window_showing
      salto = (@t * 14).floor
      if fallo && salto != @salto
        @salto = salto
        @empuje = (quieto) ? 0 : [-6, -4, 4, 8].sample
        @barras.each do |b|
          b.x = rand(Graphics.width) - 160
          b.y = rand(Graphics.height)
          b.zoom_x = 0.2 + (rand * 0.6)
          b.zoom_y = 1 + rand(3)
        end
      end
      @barras.each { |b| b.visible = fallo }
      @viewport.ox += @empuje.to_i if fallo   # la pantalla vuelve sola a su sitio
    end
  end
end
