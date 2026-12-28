#===============================================================================
# Vídeo corto en una ventana centrada, con el mapa detrás.
#   pbVideoVentana("spiderman_si", 5.4)
# Imagen: Graphics/Pictures/Video_<nombre>.png  (o _0, _1, _2... si se mueve)
# Sonido: Audio/SE/Video_<nombre>.ogg
# Se cierra solo al acabar, o con Aceptar / Cancelar.
#===============================================================================
def pbVideoVentana(nombre, segundos, fps = 12)
  base  = "Graphics/Pictures/Video_#{nombre}"
  rutas = []
  rutas.push("#{base}_#{rutas.length}") while pbResolveBitmap("#{base}_#{rutas.length}")
  rutas.push(base) if rutas.empty? && pbResolveBitmap(base)
  return if rutas.empty?
  musica = $game_system.getPlayingBGM
  vp = marco = nil
  fotos = []
  begin
    fotos = rutas.map { |r| Bitmap.new(r) }
    ancho = fotos[0].width + 12
    alto  = fotos[0].height + 12
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99_999
    marco = Sprite.new(vp)
    marco.bitmap = Bitmap.new(ancho, alto)
    negro  = Color.new(16, 16, 16)
    blanco = Color.new(248, 248, 248)
    marco.bitmap.fill_rect(0, 0, ancho, alto, negro)
    marco.bitmap.fill_rect(2, 2, ancho - 4, alto - 4, blanco)
    marco.bitmap.fill_rect(4, 4, ancho - 8, alto - 8, negro)
    marco.x = (Graphics.width - ancho) / 2
    marco.y = (Graphics.height - alto) / 2
    if musica
      $game_system.bgm_pause
      $game_system.bgm_stop
    end
    pbSEPlay("Video_#{nombre}", 100)
    # Tiempo real: el turbo no acelera el sonido, así que tampoco la imagen.
    inicio = System.unscaled_uptime
    puesta = nil
    loop do
      t = System.unscaled_uptime - inicio
      break if t >= segundos
      n = (t * fps).to_i % fotos.length
      if n != puesta
        marco.bitmap.blt(6, 6, fotos[n], fotos[n].rect)
        puesta = n
      end
      Graphics.update
      Input.update
      pbUpdateSceneMap
      break if t > 0.3 && (Input.trigger?(Input::USE) || Input.trigger?(Input::BACK))
    end
  ensure
    pbSEStop
    $game_system.bgm_resume(musica) if musica
    fotos.each { |b| b.dispose }
    marco&.bitmap&.dispose
    marco&.dispose
    vp&.dispose
    Input.update
  end
end
