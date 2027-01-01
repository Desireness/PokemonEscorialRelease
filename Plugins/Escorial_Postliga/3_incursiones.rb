#===============================================================================
# Pokémon Escorial - Postliga, parte 3: las incursiones
#
#   sw316 -> Ensanche (223-225): reclutas del Team Magreb, y Osama con el
#   radiotelescopio en el huerto de la finca (225) -> sw317 -> mirar la consola
#   del radiotelescopio: sale el punto de la siguiente -> sw318 (hecha, tope +1)
#
# Cada incursión defendida sube 1 el level cap (ver INCURSIONES y level_cap.rb).
#===============================================================================
module EscorialPostliga
  POLICIAS        = 316
  ENSANCHE_OSAMA  = 317
  ENSANCHE        = 318
  INCURSIONES     = [ENSANCHE]   # Al meter cada una, añadir aquí su interruptor
  CAMPO           = 225
  HUERTO          = [29..41, 33..39]
  # Lo que sale en la pantalla de cada torre: solo el sitio siguiente (Raúl, 1 ene).
  # mapa de la torre => [casilla en el mapa de la región, nombre]
  # El anfiteatro es provisional: falta que Raúl diga cuál va después.
  SIGUIENTE = { CAMPO => [1, 14, "el anfiteatro"] }

  module_function

  def incursiones; return INCURSIONES.count { |s| sw(s) }; end

  # El huerto, sin cultivos mientras está el radiotelescopio (quedan dos plantas)
  def arranca_cultivos(mapa)
    HUERTO[0].each do |x|
      HUERTO[1].each do |y|
        next if y <= 35 && [30, 40].include?(x)
        mapa.data[x, y, 1] = 0
        mapa.data[x, y, 2] = 0
      end
    end
  end

  # La pantalla del radiotelescopio: el mapa con el punto de la torre siguiente
  def mapa_torres
    x, y, nombre = SIGUIENTE[$game_map.map_id]
    return if !x
    vp = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vp.z = 99990
    fondo = BitmapSprite.new(Graphics.width, Graphics.height, vp)
    fondo.bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(0, 0, 0, 200))
    mapa = Sprite.new(vp)
    mapa.bitmap = Bitmap.new("Graphics/UI/Town Map/mapRegion_escorial")
    mapa.x = (Graphics.width - mapa.bitmap.width) / 2
    mapa.y = 8
    marca = Sprite.new(vp)
    marca.bitmap = Bitmap.new("Graphics/UI/Town Map/marca_torre")
    marca.x = mapa.x + (x * 16) + 8 - (marca.bitmap.width / 2)
    marca.y = mapa.y + (y * 16) + 8 - (marca.bitmap.height / 2)
    marca.visible = false
    pbWait(0.5)
    marca.visible = true
    pbSEPlay("GUI save choice")
    parpadea = proc { marca.opacity = ((System.uptime * 2).to_i.even?) ? 255 : 90 }
    pbMessage(_INTL("(En la pantalla sale un mapa de El Escorial. Hay un punto encendido: {1}.)", nombre)) { parpadea.call }
    [marca, mapa, fondo].each { |s| s.bitmap.dispose; s.dispose }
    vp.dispose
  end
end

class Game_Map
  alias escorial_incursiones_setup setup unless method_defined?(:escorial_incursiones_setup)
  def setup(map_id)
    escorial_incursiones_setup(map_id)
    return if map_id != EscorialPostliga::CAMPO || !$game_switches
    EscorialPostliga.arranca_cultivos(@map) if $game_switches[EscorialPostliga::POLICIAS]
  end
end
