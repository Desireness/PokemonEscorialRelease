#===============================================================================
# Ruleta (plugin propio para Essentials v21.1)
#
# Uso desde un evento (comando Script):
#   Ruleta.jugar                 -> abre la mesa de ruleta (con animacion)
#   Ruleta.comprar_fichas(1000)  -> cambia dinero por fichas (precio por ficha)
#===============================================================================
module Ruleta
  TOKEN           = :FICHA
  TOKEN_ORO       = :FICHA_ORO
  MAX_BET         = 50   # apuesta maxima por tirada
  ORO_MIN_APUESTA = 25   # apuesta minima para ganar una ficha dorada
                         # al acertar un numero exacto

  ROJOS = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36]
  # Orden real de los numeros en una ruleta europea
  ORDEN = [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8,
           23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12,
           35, 3, 26]
  CELL_W = 48
  CELL_H = 64
  FRAMES = 160   # duracion de la animacion (frames)

  def self.color_de(n)
    return :verde if n == 0
    return ROJOS.include?(n) ? :rojo : :negro
  end

  def self.nombre_color(c)
    return { :rojo => "rojo", :negro => "negro", :verde => "verde" }[c]
  end

  #-----------------------------------------------------------------------------
  # Cambiar dinero por fichas
  #-----------------------------------------------------------------------------
  def self.comprar_fichas(precio)
    maximo = $player.money / precio
    if maximo <= 0
      pbMessage(_INTL("No tienes dinero suficiente para una ficha."))
      return false
    end
    params = ChooseNumberParams.new
    params.setRange(1, [maximo, 99].min)
    params.setDefaultValue(1)
    cantidad = pbMessageChooseNumber(
      _INTL("¿Cuántas fichas quieres? (${1} cada una)", precio.to_s_formatted), params
    )
    return false if cantidad <= 0
    coste = cantidad * precio
    if !pbConfirmMessage(_INTL("¿Pagar ${1} por {2} fichas?", coste.to_s_formatted, cantidad))
      return false
    end
    $player.money -= coste
    if !pbReceiveItem(TOKEN, cantidad)
      $player.money += coste   # si no cabian, se devuelve el dinero
      return false
    end
    return true
  end

  #-----------------------------------------------------------------------------
  # Animacion: una tira de casillas que gira y frena en el numero que sale.
  # Pulsa el boton de confirmar para saltarla.
  #-----------------------------------------------------------------------------
  def self.animar(salida)
    ancho = ORDEN.length * CELL_W
    cx    = Graphics.width / 2
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99999

    banda_h = CELL_H + 40
    fondo = Sprite.new(vp)
    fondo.bitmap = Bitmap.new(Graphics.width, banda_h)
    fondo.bitmap.fill_rect(0, 0, Graphics.width, banda_h, Color.new(15, 15, 25))
    fondo.y = (Graphics.height - banda_h) / 2

    tira = Bitmap.new(ancho, CELL_H)
    pbSetSystemFont(tira)
    tira.font.size  = 24
    tira.font.color = Color.new(255, 255, 255)
    ORDEN.each_with_index do |n, i|
      col = case color_de(n)
            when :rojo  then Color.new(190, 30, 30)
            when :negro then Color.new(35, 35, 35)
            else             Color.new(30, 140, 60)
            end
      tira.fill_rect(i * CELL_W, 0, CELL_W - 2, CELL_H, col)
      tira.draw_text(i * CELL_W, 0, CELL_W - 2, CELL_H, n.to_s, 1)
    end

    sprites = []
    3.times do
      s = Sprite.new(vp)
      s.bitmap = tira
      s.y = (Graphics.height - CELL_H) / 2
      s.z = 1
      sprites.push(s)
    end

    marco = Sprite.new(vp)
    mw = CELL_W + 4
    mh = CELL_H + 8
    marco.bitmap = Bitmap.new(mw, mh)
    amarillo = Color.new(255, 220, 0)
    marco.bitmap.fill_rect(0, 0, mw, 3, amarillo)
    marco.bitmap.fill_rect(0, mh - 3, mw, 3, amarillo)
    marco.bitmap.fill_rect(0, 0, 3, mh, amarillo)
    marco.bitmap.fill_rect(mw - 3, 0, 3, mh, amarillo)
    marco.x = cx - mw / 2
    marco.y = (Graphics.height - mh) / 2
    marco.z = 2

    colocar = lambda do |s|
      base = cx - (s % ancho).to_i
      sprites[0].x = base
      sprites[1].x = base + ancho
      sprites[2].x = base - ancho
    end

    idx     = ORDEN.index(salida)
    destino = 2 * ancho + idx * CELL_W + CELL_W / 2
    ultimo  = -1
    FRAMES.times do |f|
      t = (f + 1).to_f / FRAMES
      e = 1 - (1 - t)**3          # empieza rapido y frena al final
      s = destino * e
      colocar.call(s)
      celda = (s / CELL_W).floor
      if celda != ultimo
        pbSEPlay("GUI sel cursor", 60) if t > 0.5
        ultimo = celda
      end
      Graphics.update
      Input.update
      break if f > 20 && Input.trigger?(Input::USE)
    end
    colocar.call(destino)
    40.times do
      Graphics.update
      Input.update
    end

    sprites.each { |s| s.dispose }
    marco.bitmap.dispose
    marco.dispose
    fondo.bitmap.dispose
    fondo.dispose
    tira.dispose
    vp.dispose
  end

  #-----------------------------------------------------------------------------
  # La mesa
  #-----------------------------------------------------------------------------
  def self.jugar
    if $bag.quantity(TOKEN) <= 0
      pbMessage(_INTL("Necesitas fichas para jugar."))
      return
    end
    loop do
      fichas = $bag.quantity(TOKEN)
      break if fichas <= 0
      cmds = [_INTL("Rojo"), _INTL("Negro"), _INTL("Par"),
              _INTL("Impar"), _INTL("Número exacto"), _INTL("Salir")]
      eleccion = pbMessage(_INTL("Tienes {1} fichas. ¿A qué apuestas?", fichas),
                           cmds, cmds.length)
      break if eleccion == 5
      numero_apostado = nil
      if eleccion == 4
        params = ChooseNumberParams.new
        params.setRange(0, 36)
        params.setDefaultValue(0)
        numero_apostado = pbMessageChooseNumber(_INTL("¿A qué número?"), params)
      end
      params = ChooseNumberParams.new
      params.setRange(1, [fichas, MAX_BET].min)
      params.setDefaultValue(1)
      apuesta = pbMessageChooseNumber(_INTL("¿Cuántas fichas apuestas?"), params)
      next if apuesta <= 0
      $bag.remove(TOKEN, apuesta)
      pbMessage(_INTL("La bola gira..."))
      salida = rand(37)
      animar(salida)
      color = color_de(salida)
      pbMessage(_INTL("¡Ha salido el {1} {2}!", salida, nombre_color(color)))
      gana = false
      multiplicador = 2
      case eleccion
      when 0 then gana = (color == :rojo)
      when 1 then gana = (color == :negro)
      when 2 then gana = (salida != 0 && salida.even?)
      when 3 then gana = salida.odd?
      when 4
        gana = (salida == numero_apostado)
        multiplicador = 36
      end
      if gana
        premio = apuesta * multiplicador
        $bag.add(TOKEN, premio)
        pbMessage(_INTL("¡Has ganado {1} fichas!", premio))
        if eleccion == 4 && apuesta >= ORO_MIN_APUESTA
          pbMessage(_INTL("¡Premio especial por acertar el número!"))
          pbReceiveItem(TOKEN_ORO)
        end
      else
        pbMessage(_INTL("Has perdido {1} fichas.", apuesta))
      end
    end
    pbMessage(_INTL("¡Vuelve cuando quieras!"))
  end
end
