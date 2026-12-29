#===============================================================================
# Pokémon Escorial - Logros: la pantalla (botón del Pokégear)
#   Izquierda / derecha: cambiar de pestaña.  Arriba / abajo: moverse.
#===============================================================================
class EscorialLogros_Scene < EscorialMisiones_Scene
  COPAS = [Color.new(208, 136, 80), Color.new(200, 208, 224), Color.new(248, 208, 88)]
  VACIA = Color.new(72, 80, 104)
  BARRA = Color.new(96, 184, 248)
  FILAS_DATOS = 9

  def pbStartScene
    @pestana = 0
    super
  end

  def estadisticas?; return @pestana == EscorialLogros::GRUPOS.length; end
  def visibles;      return (estadisticas?) ? FILAS_DATOS : FILAS; end

  def preparar_filas
    return preparar_datos if estadisticas?
    clave, _nombre, lista = EscorialLogros::GRUPOS[@pestana]
    @clave = clave
    secreto = false
    return lista.map do |l|
      hecho = EscorialLogros.completo?(l)
      f = { :l => l, :nivel => EscorialLogros.nivel(l), :hecho => hecho, :nombre => l[:nombre], :que => l[:que] }
      if l[:metas]
        i = [f[:nivel], l[:metas].length - 1].min
        f[:n]     = EscorialLogros.valor(l[:cuenta])
        f[:meta]  = l[:metas][i]
        f[:que]   = l[:que].sub("{1}", EscorialLogros.puntos(f[:meta]))
        f[:premio] = EscorialLogros::PREMIO_NUMEROS[i]
      else
        f[:premio] = { :historia => EscorialLogros::PREMIO_HISTORIA, :retos => EscorialLogros::PREMIO_RETO }[clave] || EscorialLogros::PREMIO_OCULTO
        # De la historia solo se ve el siguiente, para no destripar nada
        if !hecho && (clave == :ocultos || secreto)
          f[:nombre] = "???"
          f[:que]    = (clave == :ocultos) ? "Es un secreto. Algo harás para conseguirlo." : "Sigue con la historia para saber cuál es."
        end
        secreto = true if !hecho && clave == :historia
      end
      f
    end
  end

  def preparar_datos
    return EscorialLogros::ESTADISTICAS.map do |d|
      next [d] if d.is_a?(String)
      v = EscorialLogros.valor(d[1])
      [d[0], (v.is_a?(Integer)) ? EscorialLogros.puntos(v) : v.to_s]
    end
  end

  def cabecera(textos)
    if estadisticas?
      nombre  = _INTL("Estadísticas")
      derecha = $player.name
    else
      grupo = EscorialLogros::GRUPOS[@pestana]
      nombre = _INTL(grupo[1])
      derecha = _INTL("{1} de {2}", *EscorialLogros.recuento(grupo[2]))
    end
    textos.push([_INTL("Logros"), 20, 13, :left, GRIS, SOMBRA])
    textos.push(["<  #{nombre}  >", Graphics.width / 2, 13, :center, AMARILLO, SOMBRA])
    textos.push([derecha, Graphics.width - 20, 13, :right, GRIS, SOMBRA])
  end

  def refrescar
    return refrescar_datos if estadisticas?
    b = @sprites["fondo"].bitmap
    b.clear
    b.fill_rect(8, 6, Graphics.width - 16, 34, PANEL)
    b.fill_rect(8, LISTA_Y - 2, Graphics.width - 16, (FILAS * ALTO_FILA) + 4, PANEL)
    b.fill_rect(8, DETALLE_Y, Graphics.width - 16, Graphics.height - DETALLE_Y - 6, PANEL)
    b.fill_rect(12, LISTA_Y + ((@index - @top) * ALTO_FILA), Graphics.width - 24, ALTO_FILA, FILA_SEL)
    t = @sprites["texto"].bitmap
    t.clear
    textos = []
    cabecera(textos)
    @filas[@top, FILAS].each_with_index do |f, i|
      y = LISTA_Y + (i * ALTO_FILA)
      color = (f[:nivel] > 0) ? BLANCO : GRIS
      if f[:meta]
        3.times { |j| copa(b, 18 + (j * 18), y + 9, (f[:nivel] > j) ? COPAS[j] : VACIA) }
        textos.push([f[:nombre], 78, y + 7, :left, color, SOMBRA])
      else
        copa(b, 36, y + 9, (f[:hecho]) ? COPAS[2] : VACIA)
        textos.push([f[:nombre], 78, y + 7, :left, (f[:hecho]) ? BLANCO : GRIS, SOMBRA])
      end
      if f[:hecho]
        textos.push([_INTL("HECHO"), Graphics.width - 24, y + 7, :right, VERDE, SOMBRA])
      elsif f[:meta]
        textos.push([corto(f[:n]) + " / " + corto(f[:meta]), Graphics.width - 24, y + 7, :right, AZUL, SOMBRA])
      end
    end
    detalle(b, t, textos)
    pbDrawTextPositions(t, textos)
    flechas
  end

  def detalle(b, t, textos)
    f = @filas[@index]
    y = DETALLE_Y + 10
    textos.push([f[:nombre], 24, y, :left, AMARILLO, SOMBRA])
    y += 30
    partir(t, _INTL(f[:que]), Graphics.width - 48).first(2).each do |linea|
      textos.push([linea, 24, y, :left, BLANCO, SOMBRA])
      y += 28
    end
    if f[:meta] && !f[:hecho]
      ancho = 216
      yb = DETALLE_Y + 124
      b.fill_rect(24, yb, ancho, 14, Color.new(248, 248, 248))
      b.fill_rect(26, yb + 2, ancho - 4, 10, VACIA)
      lleno = ((ancho - 4) * [f[:n].to_f / f[:meta], 1.0].min / 2).floor * 2
      b.fill_rect(26, yb + 2, lleno, 10, BARRA)
      b.fill_rect(26, yb + 2, lleno, 4, Color.new(160, 216, 248))
    end
    premio = (f[:premio] == 1) ? _INTL("1 Ficha") : _INTL("{1} Fichas", f[:premio])
    premio = (f[:hecho]) ? _INTL("Premio cobrado") : _INTL("Premio: {1}", premio)
    textos.push([premio, Graphics.width - 24, DETALLE_Y + 122, :right, (f[:hecho]) ? VERDE : AMARILLO, SOMBRA])
  end

  # Medallita redonda de 16x16
  def copa(b, x, y, color)
    borde = Color.new(16, 16, 24)
    b.fill_rect(x + 4, y, 8, 16, borde)
    b.fill_rect(x, y + 4, 16, 8, borde)
    b.fill_rect(x + 2, y + 2, 12, 12, borde)
    b.fill_rect(x + 4, y + 2, 8, 12, color)
    b.fill_rect(x + 2, y + 4, 12, 8, color)
    return if color == VACIA
    b.fill_rect(x + 4, y + 4, 4, 4, Color.new([color.red + 48, 255].min, [color.green + 48, 255].min, [color.blue + 48, 255].min))
  end

  # 1500000 -> 1,5 M: para que quepa en la fila
  def corto(n)
    return EscorialLogros.puntos(n) if n < 1_000_000
    return ("%.1f M" % (n / 1_000_000.0)).sub(".0", "").sub(".", ",")
  end

  def refrescar_datos
    b = @sprites["fondo"].bitmap
    b.clear
    b.fill_rect(8, 6, Graphics.width - 16, 34, PANEL)
    b.fill_rect(8, LISTA_Y - 2, Graphics.width - 16, Graphics.height - LISTA_Y - 4, PANEL)
    t = @sprites["texto"].bitmap
    t.clear
    textos = []
    cabecera(textos)
    @filas[@top, FILAS_DATOS].each_with_index do |f, i|
      y = LISTA_Y + (i * 36)
      if f[1]
        textos.push([_INTL(f[0]), 36, y + 9, :left, BLANCO, SOMBRA])
        textos.push([f[1], Graphics.width - 24, y + 9, :right, AZUL, SOMBRA])
      else
        b.fill_rect(12, y + 2, Graphics.width - 24, 32, FILA_SEL)
        textos.push([_INTL(f[0]), 24, y + 9, :left, AMARILLO, SOMBRA])
      end
    end
    pbDrawTextPositions(t, textos)
    flechas
  end

  def flechas
    @sprites["arriba"].visible = @top > 0
    @sprites["abajo"].visible  = @top + visibles < @filas.length
    @sprites["abajo"].y = (estadisticas?) ? Graphics.height - 34 : LISTA_Y + (FILAS * ALTO_FILA) - 22
  end

  def mover(cambio)
    return super if !estadisticas?
    nuevo = (@top + cambio).clamp(0, @filas.length - FILAS_DATOS)
    return if nuevo == @top
    @top = nuevo
    pbPlayCursorSE
    refrescar
  end

  def cambiar_pestana(cambio)
    @pestana = (@pestana + cambio) % (EscorialLogros::GRUPOS.length + 1)
    @index = 0
    @top   = 0
    @filas = preparar_filas
    pbPlayCursorSE
    refrescar
  end

  def pbUpdate
    super
    return if !@filas || !@sprites["abajo"]
    cambiar_pestana(-1) if Input.trigger?(Input::LEFT)
    cambiar_pestana(1) if Input.trigger?(Input::RIGHT)
  end
end

def pbLogros
  EscorialLogros.revisa
  scene = EscorialLogros_Scene.new
  scene.pbStartScene
  scene.pbScene
  scene.pbEndScene
end

MenuHandlers.add(:pokegear_menu, :logros, {
  "name"      => _INTL("Logros"),
  "icon_name" => "logros",
  "order"     => 7,
  "effect"    => proc { |menu|
    pbFadeOutIn { pbLogros }
    next false
  }
})
