#===============================================================================
# Pokémon Escorial - PokéNav
#
# Botón del Pokégear que enseña los Pokémon salvajes de la zona donde estás:
# nivel, lo raros que son y cuáles has visto o capturado.
#   Izquierda / derecha: hierba, agua, cañas...   Arriba / abajo: mover la lista
#
# Lee la misma tabla que usan los encuentros (versión por medallas y salas del
# Safari incluidas), así que no hay que apuntar nada a mano.
#===============================================================================
module EscorialPokeNav
  # Tablas que no se enseñan
  OCULTAS = [:PokeRadar, :BugContest]

  # Rareza, comparada con el más común de la misma lista
  RAREZAS = [[0.6, "Común"], [0.35, "Poco común"], [0.12, "Raro"], [0.0, "Muy raro"]]

  Entrada = Struct.new(:id, :nivel_min, :nivel_max, :peso, :rareza)

  module_function

  # Qué hay en el mapa: hierba y agua (una tabla sin casillas donde usarse no sale)
  def terreno(mapa)
    hierba = false
    agua = false
    mapa.width.times do |x|
      mapa.height.times do |y|
        t = mapa.terrain_tag(x, y)
        hierba = true if t.land_wild_encounters
        agua = true if t.can_surf
        return [true, true] if hierba && agua
      end
    end
    return [hierba, agua]
  end

  # Lista de [tipo de encuentro, entradas] del mapa actual
  def tablas(mapa = $game_map)
    datos = GameData::Encounter.get(mapa.map_id, $PokemonGlobal.encounter_version)
    return [] if !datos
    hierba, agua = terreno(mapa)
    ret = []
    datos.types.each do |tipo, huecos|
      next if !huecos || huecos.empty? || OCULTAS.include?(tipo)
      case GameData::EncounterType.get(tipo).type
      when :land then next if !hierba
      when :water, :fishing then next if !agua
      end
      ret.push([tipo, entradas(huecos)])
    end
    return ret
  end

  # Junta los huecos repetidos de una especie y los ordena del más común al más raro
  def entradas(huecos)
    juntos = {}
    huecos.each do |peso, id, nivel_min, nivel_max|
      nivel_max ||= nivel_min
      nivel_min, nivel_max = EscorialNiveles.rango(nivel_min, nivel_max)
      e = (juntos[id] ||= Entrada.new(id, nivel_min, nivel_max, 0, nil))
      e.peso += peso
      e.nivel_min = [e.nivel_min, nivel_min].min
      e.nivel_max = [e.nivel_max, nivel_max].max
    end
    lista = juntos.values
    mayor = lista.map { |e| e.peso }.max.to_f
    lista.each { |e| e.rareza = RAREZAS.find { |r| e.peso / mayor >= r[0] }[1] }
    return lista.each_with_index.sort_by { |e, i| [-e.peso, i] }.map { |e, _i| e }
  end

  # [capturados, total] de especies de la zona, sin repetir
  def recuento(tablas)
    especies = tablas.flat_map { |_t, l| l.map { |e| GameData::Species.get(e.id).species } }.uniq
    return [especies.count { |s| $player.owned?(s) }, especies.length]
  end

  def nombre_tipo(tipo)
    nombres = EncounterListSettings::USER_DEFINED_NAMES
    return (nombres && nombres[tipo]) || GameData::EncounterType.get(tipo).name
  end
end

#===============================================================================
# Pantalla
#===============================================================================
class EscorialPokeNav_Scene
  FILAS     = 6
  ALTO_FILA = 44
  LISTA_Y   = 76
  PANEL     = Color.new(16, 24, 40, 208)
  FILA_SEL  = Color.new(96, 152, 224, 120)
  BLANCO    = Color.new(248, 248, 248)
  GRIS      = Color.new(176, 184, 200)
  SOMBRA    = Color.new(40, 40, 40)
  SILUETA   = Color.new(88, 104, 136, 255)
  COLOR_RAREZA = {
    "Común"      => Color.new(248, 248, 248),
    "Poco común" => Color.new(136, 224, 136),
    "Raro"       => Color.new(128, 192, 248),
    "Muy raro"   => Color.new(248, 208, 88)
  }

  def pbStartScene
    @tablas = EscorialPokeNav.tablas
    @tabla  = 0
    @index  = 0
    @top    = 0
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @sprites = {}
    @sprites["background"] = IconSprite.new(0, 0, @viewport)
    @sprites["background"].setBitmap("Graphics/UI/Pokegear/#{$PokemonSystem.pokegear || 'Theme 1'}/bg")
    @sprites["fondo"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    FILAS.times do |i|
      icono = PokemonSpeciesIconSprite.new(nil, @viewport)
      icono.x = 12
      icono.y = LISTA_Y + (i * ALTO_FILA) - 16
      icono.visible = false
      @sprites["icono#{i}"] = icono
    end
    @sprites["texto"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    pbSetSystemFont(@sprites["texto"].bitmap)
    flecha("izquierda", "left_arrow", 40, 28, 100, 38)
    flecha("derecha", "right_arrow", 40, 28, Graphics.width - 140, 38)
    flecha("arriba", "up_arrow", 28, 40, (Graphics.width / 2) - 14, LISTA_Y - 22)
    flecha("abajo", "down_arrow", 28, 40, (Graphics.width / 2) - 14, LISTA_Y + (FILAS * ALTO_FILA) - 20)
    refrescar
    pbFadeInAndShow(@sprites) { pbUpdate }
  end

  def flecha(nombre, archivo, ancho, alto, x, y)
    s = AnimatedSprite.new("Graphics/UI/#{archivo}", 8, ancho, alto, 2, @viewport)
    s.x = x
    s.y = y
    s.visible = false
    s.play
    @sprites[nombre] = s
  end

  def lista
    return (@tablas.empty?) ? [] : @tablas[@tabla][1]
  end

  def refrescar
    dibujar_fondo
    dibujar_textos
    colocar_iconos
    @sprites["izquierda"].visible = @tablas.length > 1
    @sprites["derecha"].visible   = @tablas.length > 1
    @sprites["arriba"].visible    = @top > 0
    @sprites["abajo"].visible     = @top + FILAS < lista.length
  end

  def dibujar_fondo
    b = @sprites["fondo"].bitmap
    b.clear
    b.fill_rect(8, 6, Graphics.width - 16, 64, PANEL)
    b.fill_rect(8, LISTA_Y - 2, Graphics.width - 16, (FILAS * ALTO_FILA) + 4, PANEL)
    b.fill_rect(8, 346, Graphics.width - 16, 32, PANEL)
    return if lista.empty?
    b.fill_rect(12, LISTA_Y + ((@index - @top) * ALTO_FILA), Graphics.width - 24, ALTO_FILA, FILA_SEL)
  end

  def dibujar_textos
    b = @sprites["texto"].bitmap
    b.clear
    centro = Graphics.width / 2
    textos = [[$game_map.name, centro, 12, :center, BLANCO, SOMBRA]]
    if lista.empty?
      textos.push([_INTL("Aquí no hay Pokémon salvajes."), centro, 190, :center, BLANCO, SOMBRA])
      pbDrawTextPositions(b, textos)
      return
    end
    textos.push([EscorialPokeNav.nombre_tipo(@tablas[@tabla][0]), centro, 42, :center, GRIS, SOMBRA])
    marcas = []
    lista[@top, FILAS].each_with_index do |e, i|
      y = LISTA_Y + (i * ALTO_FILA) + 12
      especie = GameData::Species.get(e.id)
      visto = $player.seen?(especie.species)
      nivel = (e.nivel_min == e.nivel_max) ? e.nivel_min.to_s : "#{e.nivel_min}-#{e.nivel_max}"
      textos.push([visto ? especie.name : "???", 80, y, :left, BLANCO, SOMBRA])
      textos.push([_INTL("Nv.{1}", visto ? nivel : "?"), 330, y, :right, GRIS, SOMBRA])
      textos.push([_INTL(e.rareza), 342, y, :left, COLOR_RAREZA[e.rareza], SOMBRA])
      if $player.owned?(especie.species)
        marcas.push(["Graphics/UI/Pokedex/icon_own", 473, y - 2])
      end
    end
    capturados, total = EscorialPokeNav.recuento(@tablas)
    textos.push([_INTL("Capturados aquí: {1} de {2}", capturados, total), centro, 352, :center,
                 (capturados == total) ? COLOR_RAREZA["Muy raro"] : BLANCO, SOMBRA])
    pbDrawTextPositions(b, textos)
    pbDrawImagePositions(b, marcas)
  end

  def colocar_iconos
    FILAS.times do |i|
      icono = @sprites["icono#{i}"]
      e = lista[@top + i]
      icono.visible = !e.nil?
      next if !e
      especie = GameData::Species.get(e.id)
      icono.pbSetParams(especie.species, 0, especie.form, false)
      visto = $player.seen?(especie.species)
      icono.color = (visto) ? Color.new(0, 0, 0, 0) : SILUETA
      icono.tone  = Tone.new(0, 0, 0, (visto && !$player.owned?(especie.species)) ? 255 : 0)
    end
  end

  def mover(cambio)
    return if lista.length < 2
    @index = (@index + cambio) % lista.length
    @top = @index if @index < @top
    @top = @index - FILAS + 1 if @index >= @top + FILAS
    pbPlayCursorSE
    refrescar
  end

  def cambiar_tabla(cambio)
    return if @tablas.length < 2
    @tabla = (@tabla + cambio) % @tablas.length
    @index = 0
    @top = 0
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
      elsif Input.trigger?(Input::LEFT)
        cambiar_tabla(-1)
      elsif Input.trigger?(Input::RIGHT)
        cambiar_tabla(1)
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

def pbPokeNav
  scene = EscorialPokeNav_Scene.new
  scene.pbStartScene
  scene.pbScene
  scene.pbEndScene
end

MenuHandlers.add(:pokegear_menu, :pokenav, {
  "name"      => _INTL("PokéNav"),
  "icon_name" => "pokenav",
  "order"     => 15,
  "effect"    => proc { |menu|
    pbFadeOutIn { pbPokeNav }
    next false
  }
})
