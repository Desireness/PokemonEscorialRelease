#===============================================================================
# Pokémon Escorial - Misiones: la pantalla (botón del Pokégear)
#   Arriba / abajo: cambiar de misión. Abajo sale el detalle de la elegida.
#===============================================================================
class EscorialMisiones_Scene
  FILAS     = 5
  ALTO_FILA = 34
  LISTA_Y   = 46
  DETALLE_Y = 226
  PANEL     = Color.new(16, 24, 40, 208)
  FILA_SEL  = Color.new(96, 152, 224, 120)
  BLANCO    = Color.new(248, 248, 248)
  GRIS      = Color.new(160, 168, 184)
  SOMBRA    = Color.new(40, 40, 40)
  AMARILLO  = Color.new(248, 208, 88)
  AZUL      = Color.new(128, 192, 248)
  VERDE     = Color.new(136, 224, 136)

  def pbStartScene
    @index = 0
    @top   = 0
    @filas = preparar_filas
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @sprites = {}
    @sprites["background"] = IconSprite.new(0, 0, @viewport)
    @sprites["background"].setBitmap("Graphics/UI/Pokegear/#{$PokemonSystem.pokegear || 'Theme 1'}/bg")
    @sprites["fondo"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    @sprites["texto"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    pbSetSystemFont(@sprites["texto"].bitmap)
    flecha("arriba", "up_arrow", 24)
    flecha("abajo", "down_arrow", LISTA_Y + (FILAS * ALTO_FILA) - 22)
    refrescar
    pbFadeInAndShow(@sprites) { pbUpdate }
  end

  def flecha(nombre, archivo, y)
    s = AnimatedSprite.new("Graphics/UI/#{archivo}", 8, 28, 40, 2, @viewport)
    s.x = (Graphics.width / 2) - 14
    s.y = y
    s.visible = false
    s.play
    @sprites[nombre] = s
  end

  # Cada fila: nombre, etiqueta, color de la etiqueta, sitio, texto, premio
  def preparar_filas
    filas = []
    h = EscorialMisiones.paso_historia
    if h
      que = _INTL(h[:que])
      if h[:progreso]
        hecho, total = EscorialMisiones.module_eval_proc(h[:progreso])
        que += " " + _INTL("({1} de {2})", hecho, total)
      end
      filas.push([_INTL("Historia"), _INTL("AHORA"), AMARILLO, _INTL(h[:donde]), que, nil])
    else
      filas.push([_INTL("Historia"), _INTL("HECHA"), VERDE, nil,
                  _INTL("Has completado toda la historia que hay por ahora."), nil])
    end
    EscorialMisiones.secundarias.each do |estado, m|
      case estado
      when :bloqueada
        filas.push(["???", _INTL("{1} medallas", m[:medallas]), GRIS, nil,
                    _INTL("Vuelve a mirar cuando tengas {1} medallas.", m[:medallas]), nil])
      when :hecha
        filas.push([_INTL(m[:nombre]), _INTL("HECHA"), VERDE, _INTL(m[:donde]),
                    _INTL("Ya está hecha."), m[:premio]])
      else
        paso = _INTL(EscorialMisiones.module_eval_proc(m[:paso]))
        etiqueta = (estado == :nueva) ? _INTL("NUEVA") : _INTL("EN CURSO")
        filas.push([_INTL(m[:nombre]), etiqueta, (estado == :nueva) ? BLANCO : AZUL,
                    _INTL(m[:donde]), paso, m[:premio]])
      end
    end
    return filas
  end

  def refrescar
    b = @sprites["fondo"].bitmap
    b.clear
    b.fill_rect(8, 6, Graphics.width - 16, 34, PANEL)
    b.fill_rect(8, LISTA_Y - 2, Graphics.width - 16, (FILAS * ALTO_FILA) + 4, PANEL)
    b.fill_rect(8, DETALLE_Y, Graphics.width - 16, Graphics.height - DETALLE_Y - 6, PANEL)
    b.fill_rect(12, LISTA_Y + ((@index - @top) * ALTO_FILA), Graphics.width - 24, ALTO_FILA, FILA_SEL)
    t = @sprites["texto"].bitmap
    t.clear
    hechas = EscorialMisiones.secundarias.count { |e| e[0] == :hecha }
    textos = [
      [_INTL("Misiones"), 20, 13, :left, BLANCO, SOMBRA],
      [_INTL("Hechas: {1} de {2}", hechas, EscorialMisiones::SECUNDARIAS.length),
       Graphics.width - 20, 13, :right, GRIS, SOMBRA]
    ]
    @filas[@top, FILAS].each_with_index do |f, i|
      y = LISTA_Y + (i * ALTO_FILA) + 7
      textos.push([f[0], 24, y, :left, BLANCO, SOMBRA])
      textos.push([f[1], Graphics.width - 24, y, :right, f[2], SOMBRA])
    end
    f = @filas[@index]
    y = DETALLE_Y + 8
    if f[3]
      textos.push([f[3], 24, y, :left, AZUL, SOMBRA])
      y += 28
    end
    partir(t, f[4], Graphics.width - 48).first(3).each do |linea|
      textos.push([linea, 24, y, :left, BLANCO, SOMBRA])
      y += 28
    end
    if f[5]
      textos.push([_INTL("Premio: {1}", _INTL(f[5])), 24, DETALLE_Y + 122, :left, AMARILLO, SOMBRA])
    end
    pbDrawTextPositions(t, textos)
    @sprites["arriba"].visible = @top > 0
    @sprites["abajo"].visible  = @top + FILAS < @filas.length
  end

  # Parte un texto en líneas que quepan, sin cortar palabras
  def partir(bitmap, texto, ancho)
    lineas = [""]
    texto.split(" ").each do |palabra|
      prueba = (lineas.last.empty?) ? palabra : "#{lineas.last} #{palabra}"
      if lineas.last.empty? || bitmap.text_size(prueba).width <= ancho
        lineas[-1] = prueba
      else
        lineas.push(palabra)
      end
    end
    return lineas
  end

  def mover(cambio)
    return if @filas.length < 2
    @index = (@index + cambio) % @filas.length
    @top = @index if @index < @top
    @top = @index - FILAS + 1 if @index >= @top + FILAS
    pbPlayCursorSE
    refrescar
  end

  def pbScene
    loop do
      Graphics.update
      Input.update
      pbUpdate
      if Input.trigger?(Input::BACK)
        pbPlayCloseMenuSE
        break
      elsif Input.repeat?(Input::UP)
        mover(-1)
      elsif Input.repeat?(Input::DOWN)
        mover(1)
      end
    end
  end

  def pbUpdate
    pbUpdateSpriteHash(@sprites)
  end

  def pbEndScene
    pbFadeOutAndHide(@sprites) { pbUpdate }
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end
end

def pbMisiones
  scene = EscorialMisiones_Scene.new
  scene.pbStartScene
  scene.pbScene
  scene.pbEndScene
end

MenuHandlers.add(:pokegear_menu, :misiones, {
  "name"      => _INTL("Misiones"),
  "icon_name" => "misiones",
  "order"     => 5,
  "effect"    => proc { |menu|
    pbFadeOutIn { pbMisiones }
    next false
  }
})
