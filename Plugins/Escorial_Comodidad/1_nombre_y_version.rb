#===============================================================================
# Pokémon Escorial - Nombre de la ventana y versión en la portada
#
# OJO: no cambiar "Title" en Game.ini. El juego guarda las partidas en una
# carpeta con ese nombre: si se cambia, todo el mundo pierde la suya.
# La versión de la portada se lee sola de version.txt. Los números están en
# Graphics/Titles/version_numeros.png (del 0 al 9 y el punto, en columnas iguales).
#===============================================================================
NOMBRE_VENTANA = "Pokémon Escorial"

def pbSetWindowText(string)
  System.set_window_title(string || NOMBRE_VENTANA)
end

class IntroEventScene
  NUMEROS         = "0123456789."
  VERSION_X       = 128
  VERSION_Y       = 340
  VERSION_ANCHOS  = [19, 17, 19, 20, 20, 20, 19, 20, 20, 20, 9]   # Lo que avanza cada número

  def version_del_juego
    texto = File.read("version.txt", :encoding => "UTF-8").delete("^0-9.")
    return (texto.empty?) ? nil : texto
  rescue StandardError
    return nil
  end

  def pon_version
    texto = version_del_juego
    tira  = pbResolveBitmap("Graphics/Titles/version_numeros")
    return if !texto || !tira
    tira  = Bitmap.new(tira)
    ancho = tira.width / NUMEROS.length
    @version = Sprite.new(@viewport)
    @version.bitmap = Bitmap.new((ancho * texto.length) + 8, tira.height)
    x = 0
    texto.each_char do |c|
      i = NUMEROS.index(c)
      @version.bitmap.blt(x, 0, tira, Rect.new(i * ancho, 0, ancho, tira.height))
      x += VERSION_ANCHOS[i]
    end
    tira.dispose
    @version.x = VERSION_X
    @version.y = VERSION_Y
    @version.z = 50
    @version.opacity = 0
  end

  alias escorial_open_title open_title_screen unless method_defined?(:escorial_open_title)
  def open_title_screen(*args)
    pon_version if !@version
    escorial_open_title(*args)
  end

  # Aparece y se va a la vez que la portada
  def update
    super
    return if !@version || @version.disposed? || disposed?
    @version.opacity = @pic.opacity
  end

  def dispose
    if @version && !@version.disposed?
      @version.bitmap.dispose
      @version.dispose
    end
    super
  end
end
