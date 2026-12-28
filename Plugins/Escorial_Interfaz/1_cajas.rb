#===============================================================================
# Pokémon Escorial - Interfaz de combate (1): cajas de vida
# Gráficos de Pokémon GS Vitro, en Graphics/UI/Battle/Escorial.
# Los alfas (los que pasan por EscorialAlfaFuerza.dar) llevan una barra propia.
#===============================================================================
module EscorialInterfaz
  RUTA   = "Graphics/UI/Battle/Escorial/"
  BLANCO = Color.new(248, 248, 248)
  NEGRO  = Color.new(22, 22, 22)
  BRILLO = Color.new(248, 232, 120)    # nombre de los variocolor
  ROJO   = Color.new(255, 96, 96)      # la palabra "alfa"
  BORDE  = Color.new(30, 0, 30)
  MACHO  = Color.new(96, 160, 255)
  HEMBRA = Color.new(255, 136, 104)

  # Sitio de cada caja: tamaño del equipo => { combatiente => [x, y] }
  CAJAS = {
    1 => { 0 => [270, 202], 1 => [0, 36] },
    2 => { 0 => [258, 172], 2 => [270, 230], 1 => [0, 0], 3 => [0, 64] },
    3 => { 0 => [246, 118], 2 => [258, 172], 4 => [270, 226], 1 => [0, -4], 3 => [0, 48], 5 => [0, 100] }
  }
  ALTO_PIE = 24   # cuánto bajan tus Pokémon, porque ya no los tapa el cuadro

  module_function

  def texto(bitmap, lista)
    pbDrawTextPositions(bitmap, lista.map { |t| t + [:outline] })
  end

  # Los tipos que se ven (si es una Ilusión, los del Pokémon que parece ser)
  def tipos_visibles(battler)
    return battler.pokemon.types if !battler.respond_to?(:displayPokemon)   # Safari
    falso = battler.displayPokemon
    return falso.types if falso && falso != battler.pokemon
    return battler.pbTypes(true)
  end
end

class Battle::Scene::PokemonDataBox
  def escorial_alfa?; return @escorial == :alfa; end

  alias escorial_ui_initializeDataBoxGraphic initializeDataBoxGraphic
  def initializeDataBoxGraphic(sideSize)
    @escorial = nil
    if @battler.battle.databoxStyle   # combate con un estilo puesto a mano
      escorial_ui_initializeDataBoxGraphic(sideSize)
      return
    end
    @style    = nil
    mio       = @battler.index.even?
    @escorial = (mio) ? ((sideSize == 1) ? :mia : :mia_fina) : :rival
    @escorial = :alfa if !mio && sideSize == 1 && @battler.pokemon&.escorial_alfa
    @databoxBitmap&.dispose
    @databoxBitmap   = AnimatedBitmap.new(EscorialInterfaz::RUTA + "caja_#{@escorial}")
    @spriteX, @spriteY = EscorialInterfaz::CAJAS[[sideSize, 3].min][@battler.index]
    @spriteY         = 0 if @escorial == :alfa
    @spriteBaseX     = 0
    @show_exp_bar    = (@escorial == :mia)
    @show_hp_numbers = false
    @show_hp_percent = false
    @escorial_porciento = Settings::SHOW_ENEMY_HP_PERCENTAGE && sideSize < 3
    @escorial_pos = case @escorial
                    when :alfa  then { :vida => [200, 20], :exp => [0, 0], :num => [196, 32] }
                    when :rival then { :vida => [22, 40], :exp => [0, 0], :num => [24, 45] }
                    else             { :vida => [40, 40], :exp => [40, 54], :num => [134, 46] }
                    end
  end

  alias escorial_ui_initializeOtherGraphics initializeOtherGraphics
  def initializeOtherGraphics(viewport)
    escorial_ui_initializeOtherGraphics(viewport)
    return if !@escorial
    escorial_barras
    @hpNumbers.dispose
    @hpNumbers = BitmapSprite.new(104, 28, viewport)
    @sprites["hpNumbers"] = @hpNumbers
    @hpNumbers.z       = self.z + 2
    @hpNumbers.visible = false
    pbSetSmallFont(@hpNumbers.bitmap)
  end

  def escorial_barras
    @hpBarBitmap&.dispose
    @hpBarBitmap = AnimatedBitmap.new(EscorialInterfaz::RUTA + ((@escorial == :alfa) ? "vida_alfa" : "vida"))
    @hpBarDisplay&.dispose
    @hpBarDisplay = Bitmap.new(@hpBarBitmap.width, @hpBarBitmap.height / HP_COLOR_COUNT)
    @hpBar.bitmap = @hpBarDisplay
    @expBarBitmap&.dispose
    @expBarBitmap = AnimatedBitmap.new(EscorialInterfaz::RUTA + "exp")
    @expBar.bitmap = @expBarBitmap.bitmap
  end

  # Si un combate cambia de estilo a mitad y vuelve al normal
  alias escorial_ui_refresh_style refresh_style
  def refresh_style
    escorial_ui_refresh_style
    return if !@escorial || @style
    escorial_barras
    refresh
  end

  alias escorial_ui_x= x=
  def x=(value)
    self.escorial_ui_x = value
    return if !@escorial
    @hpBar.x     = value + @escorial_pos[:vida][0]
    @expBar.x    = value + @escorial_pos[:exp][0]
    @hpNumbers.x = value + @escorial_pos[:num][0]
  end

  alias escorial_ui_y= y=
  def y=(value)
    self.escorial_ui_y = value
    return if !@escorial
    @hpBar.y     = value + @escorial_pos[:vida][1]
    @expBar.y    = value + @escorial_pos[:exp][1]
    @hpNumbers.y = value + @escorial_pos[:num][1]
  end

  alias escorial_ui_refresh refresh
  def refresh
    if !@escorial || @style
      escorial_ui_refresh
      return
    end
    self.bitmap.clear
    return if !@battler.pokemon
    draw_background
    (@escorial == :alfa) ? escorial_pinta_alfa : escorial_pinta_normal
    refresh_hp
    refresh_exp
  end

  def escorial_pinta_normal
    mio = @battler.index.even?
    x = (mio) ? 40 : 18
    e = EscorialInterfaz
    pbSetSystemFont(self.bitmap)
    genero = @battler.displayGender
    # Nombres muy largos: letra estrecha, para no pisar el nivel
    hueco = 114
    pbSetNarrowFont(self.bitmap) if self.bitmap.text_size(@battler.name).width > hueco
    ancho = self.bitmap.text_size(@battler.name).width
    color = (@battler.shiny?) ? e::BRILLO : e::BLANCO
    lista = [[@battler.name, x, 10, :left, color, e::NEGRO]]
    lista.push(["♂", x + ancho + 4, 10, :left, e::MACHO, e::NEGRO]) if genero == 0
    lista.push(["♀", x + ancho + 4, 10, :left, e::HEMBRA, e::NEGRO]) if genero == 1
    e.texto(self.bitmap, lista)
    pbSetSmallFont(self.bitmap)
    e.texto(self.bitmap, [[_INTL("Nv.{1}", @battler.level), (mio) ? 236 : 218, 14, :right, e::BLANCO, e::NEGRO]])
    escorial_estado(*((mio) ? [200, 32] : [22, 48]))
    escorial_iconos((mio) ? 4 : 222, 6)
    escorial_tipos(184, 37) if !mio
    if @battler.owned? && !mio
      pbDrawImagePositions(self.bitmap, [["Graphics/UI/Battle/icon_own", 222, 14]])
    end
  end

  def escorial_pinta_alfa
    e = EscorialInterfaz
    pbSetSystemFont(self.bitmap)
    alfa = _INTL("alfa")
    fin = 184 - self.bitmap.text_size(alfa).width - 8
    e.texto(self.bitmap, [[alfa, 184, 12, :right, e::ROJO, e::BORDE],
                          [@battler.name, fin, 12, :right, e::BLANCO, e::BORDE]])
    escorial_estado(306, 34)
    escorial_tipos(436, 42)
  end

  def escorial_estado(x, y)
    return if @battler.status == :NONE
    if @battler.status == :POISON && @battler.statusCount > 0   # gravemente envenenado
      s = GameData::Status.count - 1
    else
      s = GameData::Status.get(@battler.status).icon_position
    end
    return if s < 0
    pbDrawImagePositions(self.bitmap, [[_INTL("Graphics/UI/Battle/icon_statuses"), x, y,
                                        0, s * STATUS_ICON_HEIGHT, -1, STATUS_ICON_HEIGHT]])
  end

  def escorial_tipos(x, y)
    EscorialInterfaz.tipos_visibles(@battler).each_with_index do |t, i|
      pos = GameData::Type.get(t).icon_position
      pbDrawImagePositions(self.bitmap, [["Graphics/UI/Battle/types_ico", x + (i * 30), y, 0, pos * 13, 32, 13]])
    end
  end

  # Mega, regresión primigenia y modo hiper
  def escorial_iconos(x, y)
    base = nil
    base = "icon_hyper_mode" if @battler.shadowPokemon? && @battler.inHyperMode?
    base = "icon_mega" if @battler.mega?
    base = "icon_primal" if @battler.primal?
    return if !base
    base = "Graphics/UI/Battle/" + base
    propio = base + "_" + @battler.pokemon.speciesName
    fichero = (pbResolveBitmap(propio)) ? propio : base
    pbDrawImagePositions(self.bitmap, [[fichero, x, y]]) if pbResolveBitmap(fichero)
  end

  alias escorial_ui_refresh_hp refresh_hp
  def refresh_hp
    escorial_ui_refresh_hp
    return if !@escorial || !@battler.pokemon || @escorial == :mia_fina
    e = EscorialInterfaz
    if @escorial == :mia
      e.texto(@hpNumbers.bitmap, [["#{self.hp.to_i}/#{@battler.totalhp}", 102, 6, :right, e::BLANCO, e::NEGRO]])
    elsif @escorial_porciento
      porciento = (self.hp * 100.0 / @battler.totalhp).ceil
      e.texto(@hpNumbers.bitmap, [["#{porciento}%", 102, 6, :right, e::BLANCO, e::NEGRO]])
    end
  end
end

#===============================================================================
# La barra de los alfas es tan ancha como la pantalla: entra y sale por arriba
#===============================================================================
class Battle::Scene::Animation::DataBoxAppear
  alias escorial_ui_createProcesses createProcesses
  def createProcesses
    sprite = @sprites["dataBox_#{@idxBox}"]
    if sprite.respond_to?(:escorial_alfa?) && sprite.escorial_alfa?
      box = addSprite(sprite)
      box.setVisible(0, true)
      box.setDelta(0, 0, -80)
      box.moveDelta(0, 8, 0, 80)
    else
      escorial_ui_createProcesses
    end
  end
end

class Battle::Scene::Animation::DataBoxDisappear
  alias escorial_ui_createProcesses createProcesses
  def createProcesses
    sprite = @sprites["dataBox_#{@idxBox}"]
    if sprite.respond_to?(:escorial_alfa?) && sprite.escorial_alfa? && sprite.visible
      box = addSprite(sprite)
      box.moveDelta(0, 8, 0, -80)
      box.setVisible(8, false)
    else
      escorial_ui_createProcesses
    end
  end
end

#===============================================================================
# Caja de las Safari Balls
#===============================================================================
class Battle::Scene::SafariDataBox
  alias escorial_ui_initialize initialize
  def initialize(battle, viewport = nil)
    escorial_ui_initialize(battle, viewport)
    @databox.dispose
    @databox  = AnimatedBitmap.new(EscorialInterfaz::RUTA + "caja_safari")
    @contents.dispose
    @contents = Bitmap.new(@databox.width, @databox.height)
    self.bitmap = @contents
    self.x = 270
    self.y = 206
    pbSetSystemFont(self.bitmap)
    refresh
  end

  def refresh
    self.bitmap.clear
    self.bitmap.blt(0, 0, @databox.bitmap, Rect.new(0, 0, @databox.width, @databox.height))
    e = EscorialInterfaz
    e.texto(self.bitmap, [[_INTL("Safari Balls: {1}", @battle.ballCount), 236, 20, :right, e::BLANCO, e::NEGRO]])
  end
end
