#===============================================================================
# Pokémon Escorial - Minijuegos de la feria medieval y avance de la escena
#-------------------------------------------------------------------------------
# Cada actividad (combate, minijuego) se apunta en la variable 39. Con tres
# distintas se enciende el interruptor 141 y salen Jorge y Duna en La Plaza.
#===============================================================================
module EscorialFeria
  VAR_HECHAS  = 39
  NECESARIAS  = 3
  SW_PAREJA   = 141
  SW_PRESENTADOS = 142
  PRECIO      = 100

  def self.hechas
    v = $game_variables[VAR_HECHAS]
    return v.is_a?(Array) ? v : []
  end

  def self.apuntar(clave)
    v = hechas
    $game_variables[VAR_HECHAS] = v + [clave] if !v.include?(clave)
    juegos = hechas.reject { |c| c.start_with?("premio_") }
    if juegos.length >= NECESARIAS && !$game_switches[SW_PRESENTADOS]
      aviso = !$game_switches[SW_PAREJA] && $game_map.map_id != MAPAS[48]
      $game_switches[SW_PAREJA] = true
      pbMessage(_INTL("Ya has visto bastante feria. Toca volver a La Plaza.")) if aviso
    end
    $game_map.need_refresh = true
  end

  # Da el premio solo la primera vez que se gana
  def self.premio(clave, objeto)
    if hechas.include?("premio_" + clave)
      pbMessage(_INTL("Ya te llevaste el premio, pero lo has bordado."))
    elsif pbReceiveItem(objeto)
      apuntar("premio_" + clave)
    end
  end

  def self.pagar
    if $player.money < PRECIO
      pbMessage(_INTL("No llevas dinero suficiente."))
      return false
    end
    $player.money -= PRECIO
    pbSEPlay("Mart buy item")
    return true
  end

  #-----------------------------------------------------------------------------
  # Barra: la marca va y viene, y se para al pulsar. Devuelve lo lejos que ha
  # quedado del centro (0 = clavado, 100 = en un extremo).
  #-----------------------------------------------------------------------------
  def self.barra(segundos)
    ancho = 320
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99999
    fondo = Sprite.new(vp)
    fondo.bitmap = Bitmap.new(ancho + 8, 32)
    fondo.bitmap.fill_rect(0, 0, ancho + 8, 32, Color.new(24, 24, 32))
    fondo.bitmap.fill_rect(4, 4, ancho, 24, Color.new(200, 64, 64))
    fondo.bitmap.fill_rect(4 + (ancho * 3 / 10), 4, ancho * 4 / 10, 24, Color.new(232, 192, 72))
    fondo.bitmap.fill_rect(4 + (ancho * 43 / 100), 4, ancho * 14 / 100, 24, Color.new(72, 184, 88))
    fondo.x = (Graphics.width - ancho - 8) / 2
    fondo.y = 96
    marca = Sprite.new(vp)
    marca.bitmap = Bitmap.new(8, 48)
    marca.bitmap.fill_rect(0, 0, 8, 48, Color.new(24, 24, 32))
    marca.bitmap.fill_rect(2, 2, 4, 44, Color.new(248, 248, 248))
    marca.y = fondo.y - 8
    inicio = System.uptime
    pos = 0.0
    loop do
      Graphics.update
      Input.update
      pbUpdateSceneMap
      fase = ((System.uptime - inicio) / segundos) % 2.0
      pos = (fase <= 1.0) ? fase : 2.0 - fase
      marca.x = fondo.x + 4 + (pos * ancho).to_i - 4
      break if Input.trigger?(Input::USE)
    end
    pbSEPlay("GUI sel decision")
    pbWait(0.5)
    return ((pos - 0.5).abs * 200).round
  ensure
    [fondo, marca].each do |s|
      next if !s
      s.bitmap&.dispose
      s.dispose
    end
    vp&.dispose
  end

  def self.fuerza
    return if !pagar
    lejos = barra(0.7)
    pbSEPlay("Rock Smash")
    if lejos <= 14
      pbMessage(_INTL("¡CLONC! ¡La campana ha sonado en toda la feria!"))
      premio("fuerza", :PROTEIN)
    elsif lejos <= 40
      pbMessage(_INTL("Casi. Le ha faltado un palmo para llegar arriba."))
    else
      pbMessage(_INTL("Ha sonado a hueco. Mejor no lo cuentes."))
    end
    apuntar("fuerza")
  end

  def self.arco
    return if !pagar
    dianas = 0
    [1.0, 0.8, 0.6].each_with_index do |vel, i|
      pbMessage(_INTL("Flecha {1} de 3.", i + 1))
      if barra(vel) <= 40
        dianas += 1
        pbSEPlay("Battle damage normal")
        pbMessage(_INTL("¡En todo el pecho del muñeco!"))
      else
        pbSEPlay("Player bump")
        pbMessage(_INTL("Se ha ido a la valla."))
      end
    end
    if dianas >= 2
      pbMessage(_INTL("{1} de 3. ¡Tienes buena mano!", dianas))
      premio("arco", :SCOPELENS)
    else
      pbMessage(_INTL("{1} de 3. Hoy no era tu día.", dianas))
    end
    apuntar("arco")
  end

  #-----------------------------------------------------------------------------
  # Trile: tres bolas, una lleva una baya. Se cruzan y hay que decir dónde está.
  #-----------------------------------------------------------------------------
  def self.trile
    return if !pagar
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99999
    centro = Graphics.width / 2
    sitios = [centro - 120, centro, centro + 120]
    y0 = 130
    mesa = Sprite.new(vp)
    mesa.bitmap = Bitmap.new(400, 150)
    mesa.bitmap.fill_rect(0, 0, 400, 150, Color.new(72, 40, 24))
    mesa.bitmap.fill_rect(6, 6, 388, 138, Color.new(40, 104, 72))
    mesa.x = centro - 200
    mesa.y = y0 - 80
    icono = lambda { |nombre, x, y|
      s = Sprite.new(vp)
      s.bitmap = Bitmap.new("Graphics/Items/" + nombre)
      s.ox = s.bitmap.width / 2
      s.oy = s.bitmap.height / 2
      s.x = x
      s.y = y
      s
    }
    baya = icono.call("ORANBERRY", sitios[0], y0)
    bolas = sitios.map { |x| icono.call("POKEBALL", x, y0) }
    flecha = Sprite.new(vp)
    flecha.bitmap = Bitmap.new(20, 12)
    6.times { |i| flecha.bitmap.fill_rect(i * 2 - (i * 1), i * 2, 20 - (i * 2), 2, Color.new(248, 216, 72)) }
    flecha.ox = 10
    flecha.y = y0 - 56
    flecha.visible = false
    premiada = rand(3)
    baya.x = sitios[premiada]
    mover = lambda { |tiempo, &bloque|
      t0 = System.uptime
      loop do
        Graphics.update
        Input.update
        f = [(System.uptime - t0) / tiempo, 1.0].min
        bloque.call(f)
        break if f >= 1.0
      end
    }
    # Se enseña la baya y se tapa
    bolas[premiada].y = y0 - 48
    mover.call(1.2) { |_f| }
    mover.call(0.3) { |f| bolas[premiada].y = y0 - 48 + (48 * f).to_i }
    baya.visible = false
    # Cruces, cada vez más rápidos
    orden = [0, 1, 2]      # orden[sitio] = bola que hay en ese sitio
    7.times do |i|
      a, b = [[0, 1], [1, 2], [0, 2]].sample
      ba = bolas[orden[a]]
      bb = bolas[orden[b]]
      pbSEPlay("GUI sel cursor")
      mover.call([0.42 - (i * 0.03), 0.24].max) { |f|
        arco = (Math.sin(f * Math::PI) * 26).to_i
        ba.x = sitios[a] + ((sitios[b] - sitios[a]) * f).to_i
        bb.x = sitios[b] + ((sitios[a] - sitios[b]) * f).to_i
        ba.y = y0 - arco
        bb.y = y0 + arco
      }
      orden[a], orden[b] = orden[b], orden[a]
    end
    # Elegir con izquierda y derecha
    sel = 1
    flecha.visible = true
    loop do
      Graphics.update
      Input.update
      flecha.x = sitios[sel]
      if Input.trigger?(Input::LEFT) && sel > 0
        sel -= 1
        pbSEPlay("GUI sel cursor")
      elsif Input.trigger?(Input::RIGHT) && sel < 2
        sel += 1
        pbSEPlay("GUI sel cursor")
      elsif Input.trigger?(Input::USE)
        break
      end
    end
    pbSEPlay("GUI sel decision")
    donde = orden.index(premiada)
    baya.x = sitios[donde]
    baya.visible = true
    mover.call(0.4) { |f| bolas[orden[sel]].y = y0 - (48 * f).to_i }
    mover.call(0.4) { |f| bolas[premiada].y = y0 - (48 * f).to_i } if sel != donde
    mover.call(0.8) { |_f| }
    acierto = (sel == donde)
    [baya, flecha, mesa, *bolas].each { |s| s.bitmap&.dispose; s.dispose }
    vp.dispose
    if acierto
      pbMessage(_INTL("¡Ahí estaba! Vaya ojo tienes."))
      premio("trile", :QUICKCLAW)
    else
      pbMessage(_INTL("¡Nada por aquí! Otra vez será."))
    end
    apuntar("trile")
  end
end
