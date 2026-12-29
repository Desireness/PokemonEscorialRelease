#===============================================================================
# Pokémon Escorial - Final de la Liga: entran todos y epílogo (sala 364)
# Textos de Raúl (29 dic 2026). Para cambiar una pantalla del epílogo basta con
# tocar su línea: se reparte sola en renglones.
#===============================================================================
module EscorialLiga
  # Evento => dibujo. Los eventos esperan en la puerta, fuera de la pantalla.
  GRUPO_FINAL = {
    6  => "charlie",    7  => "Pedro",
    8  => "Cachopo",    9  => "Edu",      10 => "Javi",  11 => "Geral", 12 => "Dj Reser",
    13 => "Hernan",     14 => "Duna",     15 => "Jorge", 16 => "Rob",   17 => "Lorena",
    18 => "Femboy Felix", 19 => "NPC 13", 20 => "trainer_BURGLAR", 21 => "MisterJinete"
  }

  EPILOGO = [
    "Al final... ChatGPT no consiguió ganar.",
    "Mohsin y Ralf desaparecieron. La última vez que se les vio estaban entrando a casa de Mister, creo que para hablar con Cati...",
    "Mister dejó a los Jinetes del Apocalipsis, y también le dejó la novia, pero ya ha conocido a otra...",
    "Charlie sacó un tema con Reser. Ganaron un par de millones, pero lo apostaron todo al rojo y salió el 0...",
    "Jorge grabó un corto. Está bastante guapo, pero las malas lenguas dicen que se tomó un brownie mágico y acabó buscando el amor en Philadelphia.",
    "Duna se enteró de lo de Jorge y fue tras él a castrarlo.",
    "Hernán sigue volando aviones, aunque creo que lo echaron por negarle la entrada a un moro.",
    "Hita se fue en búsqueda de Aron. Igual le gustaba...",
    "Félix creo que está viendo Twitch. Lleva dos meses sin salir de casa.",
    "Wael se juntó con otros moros, y hace cosas... de moros.",
    "Y bueno, el resto sigue igual.",
    "Y tú... Tú saliste de fiesta, pero al final no te dieron premio: resulta que se robaron todo el dinero.",
    "Así que saliste de fiesta... y volviste a aparecer en La Manguilla."
  ]
  EPILOGO_BGM = "SalaMisterTriste"

  module_function

  def entran_todos
    GRUPO_FINAL.each do |id, dibujo|
      ev = $game_map.events[id]
      next if !ev
      ev.character_name = dibujo
      ev.turn_up
    end
  end

  def renglones(bitmap, texto, ancho)
    lineas = [""]
    texto.split(" ").each do |palabra|
      prueba = (lineas.last.empty?) ? palabra : "#{lineas.last} #{palabra}"
      if bitmap.text_size(prueba).width > ancho && !lineas.last.empty?
        lineas.push(palabra)
      else
        lineas[-1] = prueba
      end
    end
    return lineas
  end

  # Pantalla en negro con un texto cada vez. Se pasa con el botón de aceptar.
  def epilogo
    w = Graphics.width
    h = Graphics.height
    vista = Viewport.new(0, 0, w, h)
    vista.z = 99_990
    fondo = Sprite.new(vista)
    fondo.bitmap = Bitmap.new(w, h)
    fondo.bitmap.fill_rect(0, 0, w, h, Color.new(0, 0, 0))
    texto = BitmapSprite.new(w, h, vista)
    pbSetSystemFont(texto.bitmap)
    texto.opacity = 0
    flecha = BitmapSprite.new(16, 8, vista)
    8.times { |i| flecha.bitmap.fill_rect(i, i, 16 - (i * 2), 1, Color.new(200, 200, 208)) }
    flecha.x = (w / 2) - 8
    flecha.y = h - 40
    flecha.visible = false
    pbBGMPlay(EPILOGO_BGM)
    EPILOGO.each do |frase|
      texto.bitmap.clear
      lineas = renglones(texto.bitmap, _INTL(frase), w - 72)
      # Se estrecha mientras quepa igual, para que no quede una palabra suelta
      (w - 88).step(200, -16) do |ancho|
        otras = renglones(texto.bitmap, _INTL(frase), ancho)
        break if otras.length > lineas.length || otras.any? { |l| texto.bitmap.text_size(l).width > ancho }
        lineas = otras
      end
      y = ((h - (lineas.length * 34)) / 2) - 4
      pbDrawTextPositions(texto.bitmap, lineas.each_with_index.map { |l, i|
        [l, w / 2, y + (i * 34), :center, Color.new(248, 248, 248), Color.new(72, 72, 80)]
      })
      epilogo_funde(texto, 0, 255)
      t0 = System.uptime
      loop do
        epilogo_cuadro
        flecha.visible = ((System.uptime - t0) % 1.0) < 0.6
        break if Input.trigger?(Input::USE) || Input.trigger?(Input::BACK)
      end
      flecha.visible = false
      epilogo_funde(texto, 255, 0)
    end
    pbBGMFade(1.0)
    t0 = System.uptime
    epilogo_cuadro while System.uptime - t0 < 1.0
  ensure
    [fondo, texto, flecha].each do |s|
      next if !s
      s.bitmap&.dispose
      s.dispose
    end
    vista&.dispose
    Input.update
  end

  def epilogo_cuadro
    Graphics.update
    Input.update
  end

  def epilogo_funde(sprite, de, a, segundos = 0.6)
    t0 = System.uptime
    loop do
      f = [(System.uptime - t0) / segundos, 1.0].min
      sprite.opacity = de + ((a - de) * f)
      epilogo_cuadro
      break if f >= 1.0
    end
  end
end
