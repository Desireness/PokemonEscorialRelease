#===============================================================================
# Pokémon Escorial - Ambiente dentro de los combates
# La lluvia y la nieve de verdad ya las pinta el juego; esto es lo del sitio.
#===============================================================================
module EscorialAmbiente
  # fondo => [dibujo, cuántos, ancho y alto de cada uno, dibujos en la tira, cómo se mueve]
  COMBATE = {
    "gs_bosque"     => ["hoja", 22, 8, 6, 3, :hoja],
    "gs_campo"      => ["hoja", 7, 8, 6, 3, :hoja],
    "gs_nieve"      => ["copo", 46, 6, 6, 3, :copo],
    "gs_toros"      => ["polvo", 34, 4, 4, 1, :polvo],
    "gs_biblioteca" => ["polvo", 26, 4, 4, 1, :polvo],
    "gs_hielo"      => ["destello", 16, 14, 14, 1, :destello],
    "gs_muerte"     => ["ceniza", 44, 6, 6, 3, :copo],
    "gs_guerra"     => ["brasa", 44, 6, 6, 3, :sube],
    "gs_peste"      => ["burbuja", 30, 6, 6, 2, :sube],
    "gs_campeon"    => ["bit", 44, 6, 6, 3, :sube]
  }
  # De noche, al aire libre: luciérnagas
  COMBATE_NOCHE = { "gs_bosque" => ["luciernaga", 16, 28, 28, 1, :luz], "gs_campo" => ["luciernaga", 12, 28, 28, 1, :luz] }
  ALTO_CAMPO = 288   # por debajo están los mensajes
end

class Battle::Scene
  alias escorial_ambiente_pbInitSprites pbInitSprites unless method_defined?(:escorial_ambiente_pbInitSprites)
  def pbInitSprites
    escorial_ambiente_pbInitSprites
    @ambiente = []
    fondo = @battle.backdrop.to_s
    datos = EscorialAmbiente::COMBATE[fondo]
    datos = EscorialAmbiente::COMBATE_NOCHE[fondo] || datos if @battle.time == 2
    return if !datos
    dibujo, cuantos, ancho, alto, tipos, modo = datos
    @ambiente_bitmap = EscorialAmbiente.dibujo(dibujo)
    return if !@ambiente_bitmap
    cuantos.times do |i|
      s = Sprite.new(@viewport)
      s.bitmap = @ambiente_bitmap
      s.src_rect.set(ancho * rand(tipos), 0, ancho, alto)
      s.z = (i.even?) ? 2 : 140   # la mitad por detrás de los Pokémon
      s.blend_type = 1 if modo == :luz
      if s.z == 140 && dibujo != "luciernaga" && dibujo != "destello"
        s.zoom_x = s.zoom_y = 1.5
      end
      @sprites["ambiente_#{i}"] = s   # así se apagan y se borran con lo demás
      @ambiente.push({ :s => s, :x => rand(Graphics.width), :y => rand(EscorialAmbiente::ALTO_CAMPO),
                       :v => 24 + rand(30), :f => rand * 6.28, :modo => modo, :alto => alto })
    end
    escorial_ambiente_mueve
  end

  alias escorial_ambiente_pbGraphicsUpdate pbGraphicsUpdate unless method_defined?(:escorial_ambiente_pbGraphicsUpdate)
  def pbGraphicsUpdate
    escorial_ambiente_pbGraphicsUpdate
    escorial_ambiente_mueve
  end

  alias escorial_ambiente_pbDisposeSprites pbDisposeSprites unless method_defined?(:escorial_ambiente_pbDisposeSprites)
  def pbDisposeSprites
    @ambiente = nil
    escorial_ambiente_pbDisposeSprites
    @ambiente_bitmap&.dispose
    @ambiente_bitmap = nil
  end

  def escorial_ambiente_mueve
    return if !@ambiente || @ambiente.empty?
    t = System.uptime
    ancho = Graphics.width + 32
    alto = EscorialAmbiente::ALTO_CAMPO + 32
    @ambiente.each do |a|
      s = a[:s]
      next if s.disposed?
      case a[:modo]
      when :hoja
        s.x = ((a[:x] + (t * a[:v] * 2.2) + (14 * Math.sin((t * 1.6) + a[:f]))) % ancho) - 16
        s.y = ((a[:y] + (t * a[:v])) % alto) - 16
        giro = (2 * Math.sin((t * 2.6) + a[:f])).to_i
        s.src_rect.y = a[:alto] * ((giro > 0) ? 0 : (giro < 0) ? 1 : 2)
      when :copo
        s.x = ((a[:x] - (t * a[:v] * 1.1) + (12 * Math.sin((t * 1.2) + a[:f]))) % ancho) - 16
        s.y = ((a[:y] + (t * a[:v] * 1.6)) % alto) - 16
      when :sube
        s.x = ((a[:x] + (14 * Math.sin((t * 1.2) + a[:f]))) % ancho) - 16
        s.y = ((a[:y] - (t * a[:v] * 1.5)) % alto) - 16
      when :polvo
        s.x = ((a[:x] + (t * a[:v] * 0.5) + (10 * Math.sin((t * 0.7) + a[:f]))) % ancho) - 16
        s.y = ((a[:y] + (12 * Math.sin((t * 0.5) + (a[:f] * 2)))) % alto) - 16
        s.opacity = 120 + (90 * Math.sin((t * 1.1) + (a[:f] * 3)))
      when :destello
        s.x = a[:x]
        s.y = a[:y]
        b = Math.sin((t * 1.5) + (a[:f] * 5))
        s.opacity = (b > 0.4) ? 255 * (b - 0.4) / 0.6 : 0
      when :luz
        s.x = a[:x] + (26 * Math.sin((t * 0.7) + a[:f])) - 14
        s.y = a[:y] + (16 * Math.sin((t * 1.1) + (a[:f] * 2))) - 14
        b = Math.sin((t * 1.4) + (a[:f] * 3))
        s.opacity = (b > 0) ? 255 * b : 0
      end
      # Nada por encima de los mensajes
      s.opacity = 0 if s.y > EscorialAmbiente::ALTO_CAMPO - a[:alto]
      s.opacity = 255 if [:hoja, :copo, :sube].include?(a[:modo]) && s.y <= EscorialAmbiente::ALTO_CAMPO - a[:alto]
    end
  end
end
