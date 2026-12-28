#===============================================================================
# Pokémon Escorial - Interfaz de combate (2): mensajes y botones
#===============================================================================
class Battle::Scene
  # Letra blanca, porque los mensajes van sobre una franja oscura
  { :MESSAGE_BASE_COLOR            => Color.new(248, 248, 248),
    :MESSAGE_SHADOW_COLOR          => Color.new(22, 22, 22),
    :MESSAGE_SHADOW_CRITICAL_COLOR => Color.new(80, 24, 0) }.each do |nombre, color|
    remove_const(nombre)
    const_set(nombre, color)
  end

  remove_const(:TRAINER_PLAYER_OFFSET_Y)
  TRAINER_PLAYER_OFFSET_Y = 4   # y el entrenador, para que los botones le tapen el corte

  # Tus Pokémon, un poco más abajo: antes les tapaba los pies el cuadro
  def self.PLAYER_BASE_Y; Settings::SCREEN_HEIGHT - 80 + EscorialInterfaz::ALTO_PIE; end

  alias escorial_ui_pbCreateBackdropSprites pbCreateBackdropSprites
  def pbCreateBackdropSprites
    escorial_ui_pbCreateBackdropSprites
    # El suelo de abajo, detrás de los Pokémon. Los fondos nuevos ya llegan hasta
    # el final de la pantalla y no lo necesitan
    pie = @sprites["cmdBar_bg"]
    pie.z = 1
    fondo = @sprites["battle_bg"].bitmap
    pie.y = Graphics.height if fondo && fondo.height >= Graphics.height   # fuera de la vista
  end

  alias escorial_ui_pbInitSprites pbInitSprites
  def pbInitSprites
    escorial_ui_pbInitSprites
    @sprites["messageBox"].setBitmap(EscorialInterfaz::RUTA + "mensaje")
    @sprites["messageWindow"].y += 10
    if @sprites["nameWindow"]   # el nombre de quien habla tiene fondo claro
      @sprites["nameWindow"].baseColor   = Color.new(80, 80, 88)
      @sprites["nameWindow"].shadowColor = Color.new(160, 160, 168)
    end
  end

  #-----------------------------------------------------------------------------
  # Menú principal: los cuatro botones van en fila
  #-----------------------------------------------------------------------------
  def pbCommandMenuEx(idxBattler, texts, mode = 0)
    pbShowWindow(COMMAND_BOX)
    cw = @sprites["commandWindow"]
    # En dobles se dice a quién le toca
    varios = !pbInSafari? && @battle.pbSideSize(0) > 1
    cw.escorial_pregunta = (varios) ? _INTL("¿Qué hará {1}?", @battle.battlers[idxBattler].name) : nil
    cw.setIndexAndMode(@lastCmd[idxBattler], mode)
    pbSelectBattler(idxBattler)
    ret = -1
    mouseState = pbInitializeMouseState
    loop do
      oldIndex = cw.index
      pbUpdate(cw)
      if Input.trigger?(Input::LEFT)
        cw.index -= 1 if cw.index > 0
      elsif Input.trigger?(Input::RIGHT)
        cw.index += 1 if cw.index < 3
      end
      pbPlayCursorSE if cw.index != oldIndex
      clickedIndex = pbCheckMouseButtons(cw.buttons, mouseState)
      cw.index = clickedIndex if clickedIndex
      if clickedIndex || Input.trigger?(Input::USE)    # Confirmar
        pbPlayDecisionSE
        ret = cw.index
        @lastCmd[idxBattler] = ret
        break
      elsif Input.trigger?(Input::BACK) && mode == 1   # Volver
        pbPlayCancelSE
        break
      elsif Input.trigger?(Input::F9) && $DEBUG        # Menú de pruebas
        pbPlayDecisionSE
        ret = -2
        break
      end
    end
    return ret
  end

  #-----------------------------------------------------------------------------
  # Menú de ataques: igual que el del Deluxe Battle Kit, pero en fila
  #-----------------------------------------------------------------------------
  def pbFightMenu(idxBattler, specialAction = nil)
    battler = @battle.battlers[idxBattler]
    cw = @sprites["fightWindow"]
    cw.battler = battler
    moveIndex = 0
    moveIndex = @lastMove[idxBattler] if battler.moves[@lastMove[idxBattler]]&.id
    cw.setIndexAndMode(moveIndex, (specialAction.nil?) ? 0 : 1)
    pbSetSpecialActionModes(idxBattler, specialAction, cw)
    cw.refresh
    needFullRefresh = true
    needRefresh = false
    mouseState = pbInitializeMouseState
    loop do
      if needFullRefresh
        pbShowWindow(FIGHT_BOX)
        pbSelectBattler(idxBattler)
        needFullRefresh = false
      end
      if needRefresh
        newMode = (@battle.pbBattleMechanicIsRegistered?(idxBattler, specialAction)) ? 2 : 1
        if newMode != cw.mode
          cw.mode = newMode
          pbFightMenu_Update(battler, specialAction, cw)
        end
        needRefresh = false
      end
      oldIndex = cw.index
      pbUpdate(cw)
      if Input.trigger?(Input::LEFT)
        cw.index -= 1 if cw.index > 0
      elsif Input.trigger?(Input::RIGHT)
        cw.index += 1 if battler.moves[cw.index + 1]&.id
      end
      clickedIndex = pbCheckMouseButtons(cw.buttons, mouseState, proc { |i| battler.moves[i]&.id })
      cw.index = clickedIndex if clickedIndex
      if cw.index != oldIndex
        pbPlayCursorSE
        pbFightMenu_Update(battler, specialAction, cw)
      end
      if clickedIndex || Input.trigger?(Input::USE)
        break if yield pbFightMenu_Confirm(battler, specialAction, cw)
        needFullRefresh = true
        needRefresh = true
      elsif Input.trigger?(Input::BACK)
        break if yield pbFightMenu_Cancel(battler, specialAction, cw)
        needRefresh = true
      elsif Input.trigger?(Input::ACTION)
        if specialAction
          needFullRefresh = pbFightMenu_Action(battler, specialAction, cw)
          break if yield specialAction
          needRefresh = true
        end
      elsif Input.trigger?(Input::SPECIAL)
        if cw.shiftMode > 0
          break if yield pbFightMenu_Shift(battler, cw)
          needRefresh = true
        end
      end
      pbFightMenu_Extra(battler, specialAction, cw)
    end
    pbFightMenu_End(battler, specialAction, cw)
    @lastMove[idxBattler] = cw.index
  end

  #-----------------------------------------------------------------------------
  # Al elegir objetivo en dobles, cada rival lleva su marca de eficacia
  #-----------------------------------------------------------------------------
  alias escorial_ui_pbChooseTarget pbChooseTarget
  def pbChooseTarget(idxBattler, target_data, visibleSprites = nil)
    eleccion = @battle.choices[idxBattler]
    move = (eleccion && eleccion[0] == :UseMove) ? eleccion[2] : nil
    @sprites["targetWindow"].escorial_ataque(@battle.battlers[idxBattler], move)
    return escorial_ui_pbChooseTarget(idxBattler, target_data, visibleSprites)
  end
end

#===============================================================================
# Botones de Luchar, Mochila, Pokémon y Huir
#===============================================================================
class Battle::Scene::CommandMenu
  ALTO_BOTON = 64

  def initialize(viewport, z)
    Battle::Scene::MenuBase.instance_method(:initialize).bind(self).call(viewport)
    self.x = 0
    self.y = Graphics.height - 96
    @buttonBitmap = AnimatedBitmap.new(EscorialInterfaz::RUTA + "menu")
    @buttons = Array.new(4) do |i|
      button = Sprite.new(viewport)
      button.bitmap = @buttonBitmap.bitmap
      button.x = i * 128
      button.src_rect.width  = 128
      button.src_rect.height = ALTO_BOTON
      addSprite("button_#{i}", button)
      next button
    end
    franja = IconSprite.new(0, 276, viewport)
    franja.setBitmap(EscorialInterfaz::RUTA + "franja")
    addSprite("franja", franja)
    @pregunta = BitmapSprite.new(Graphics.width, 34, viewport)
    @pregunta.y = 276
    pbSetSystemFont(@pregunta.bitmap)
    addSprite("pregunta", @pregunta)
    self.escorial_pregunta = nil
    self.z = z
    refresh
  end

  def escorial_pregunta=(texto)
    @visibility["franja"]   = !texto.nil?
    @visibility["pregunta"] = !texto.nil?
    @pregunta.bitmap.clear
    if texto
      e = EscorialInterfaz
      e.texto(@pregunta.bitmap, [[texto, 12, 8, :left, e::BLANCO, e::NEGRO]])
    end
    self.visible = @visible
  end

  def z=(value)
    Battle::Scene::MenuBase.instance_method(:z=).bind(self).call(value)
    @pregunta.z = value + 1
  end

  def setTexts(value); end

  def refreshButtons
    @buttons.each_with_index do |button, i|
      elegido = (i == @index)
      button.src_rect.x = (elegido) ? 128 : 0
      button.src_rect.y = MODES[@mode][i] * ALTO_BOTON
      button.y          = (elegido) ? 308 : 316
      button.z          = self.z + ((elegido) ? 3 : 2)
    end
  end

  def refresh
    refreshButtons
  end
end

#===============================================================================
# Botones de los ataques
#===============================================================================
class Battle::Scene::FightMenu
  FRANJA_Y = 276

  def initialize(viewport, z)
    Battle::Scene::MenuBase.instance_method(:initialize).bind(self).call(viewport)
    self.x = 0
    self.y = Graphics.height - 96
    @battler = nil
    resetMenuToggles
    ruta = EscorialInterfaz::RUTA
    @buttonBitmap = AnimatedBitmap.new(ruta + "ataques")
    @typeBitmap   = AnimatedBitmap.new(ruta + "tipos")
    @claseBitmap  = AnimatedBitmap.new(ruta + "categoria")
    @shiftBitmap  = AnimatedBitmap.new(_INTL("Graphics/UI/Battle/cursor_shift"))
    @marcas = {}
    [:fuerte, :flojo, :nada].each { |m| @marcas[m] = AnimatedBitmap.new(ruta + m.to_s) }
    @actionButtonBitmap = {}
    addSpecialActionButtons("Graphics/UI/Battle/")
    franja = IconSprite.new(0, FRANJA_Y, viewport)
    franja.setBitmap(ruta + "franja")
    addSprite("background", franja)
    @buttons = Array.new(Pokemon::MAX_MOVES) do |i|
      button = Sprite.new(viewport)
      button.bitmap = @buttonBitmap.bitmap
      button.x = i * 128
      button.src_rect.width  = 128
      button.src_rect.height = 64
      addSprite("button_#{i}", button)
      next button
    end
    @overlay = BitmapSprite.new(Graphics.width, 80, viewport)   # nombres y marcas
    @overlay.y = 304
    addSprite("overlay", @overlay)
    @infoOverlay = BitmapSprite.new(Graphics.width, 34, viewport)   # PP y eficacia
    @infoOverlay.y = FRANJA_Y
    pbSetSystemFont(@infoOverlay.bitmap)
    addSprite("infoOverlay", @infoOverlay)
    @typeIcon = Sprite.new(viewport)
    @typeIcon.bitmap = @typeBitmap.bitmap
    @typeIcon.x      = 372
    @typeIcon.y      = FRANJA_Y + 3
    @typeIcon.src_rect.height = TYPE_ICON_HEIGHT
    addSprite("typeIcon", @typeIcon)
    @claseIcon = Sprite.new(viewport)
    @claseIcon.bitmap = @claseBitmap.bitmap
    @claseIcon.x      = 442
    @claseIcon.y      = FRANJA_Y + 3
    @claseIcon.src_rect.height = TYPE_ICON_HEIGHT
    addSprite("claseIcon", @claseIcon)
    @actionButton = Sprite.new(viewport)
    addSprite("actionButton", @actionButton)
    @shiftButton = Sprite.new(viewport)
    @shiftButton.bitmap = @shiftBitmap.bitmap
    @shiftButton.x      = 4
    @shiftButton.y      = FRANJA_Y - @shiftBitmap.height
    addSprite("shiftButton", @shiftButton)
    self.z = z
  end

  alias escorial_ui_dispose dispose
  def dispose
    return if disposed?
    escorial_ui_dispose
    @claseBitmap&.dispose
    @marcas.each_value { |m| m.dispose }
  end

  def z=(value)
    Battle::Scene::MenuBase.instance_method(:z=).bind(self).call(value)
    @overlay.z     += 5 if @overlay
    @infoOverlay.z += 6 if @infoOverlay
    @typeIcon.z    += 6 if @typeIcon
    @claseIcon.z   += 6 if @claseIcon
  end

  def refreshSelection
    moves = (@battler) ? @battler.moves : []
    @buttons.each_with_index do |button, i|
      @visibility["button_#{i}"] = !moves[i].nil?
      next if !moves[i]
      elegido = (i == @index)
      button.src_rect.x = (elegido) ? 128 : 0
      button.src_rect.y = GameData::Type.get(moves[i].display_type(@battler)).icon_position * 64
      button.y          = (elegido) ? 312 : 320
      button.z          = self.z + ((elegido) ? 4 : 3)
    end
    refreshMoveData(moves[@index])
    self.visible = @visible
  end

  # Nombre del ataque en una o dos líneas, y la marca de eficacia en la esquina
  def refreshButtonNames
    moves = (@battler) ? @battler.moves : []
    @overlay.bitmap.clear
    e = EscorialInterfaz
    @buttons.each_with_index do |button, i|
      next if !moves[i]
      x = (i * 128) + 62
      y = button.y - @overlay.y
      sombra = @buttonBitmap.bitmap.get_pixel(button.src_rect.x + 6, button.src_rect.y + 58)
      sombra = Color.new(sombra.red * 0.6, sombra.green * 0.6, sombra.blue * 0.6)
      marca = @marcas[e.eficacia_general(moves[i], @battler)]
      lineas = escorial_lineas(moves[i].short_name)
      # Si la última línea se mete debajo de la marca, letra estrecha y a la izquierda
      if marca && lineas.length > 1 && @overlay.bitmap.text_size(lineas.last).width > 72
        pbSetNarrowFont(@overlay.bitmap)
        x -= 8
      end
      lineas.each_with_index do |linea, j|
        ly = y + ((lineas.length == 1) ? 24 : 15 + (j * 18))
        e.texto(@overlay.bitmap, [[linea, x, ly, :center, e::BLANCO, sombra]])
      end
      @overlay.bitmap.blt((i * 128) + 90, y + 30, marca.bitmap, Rect.new(0, 0, 30, 30)) if marca
    end
  end

  # Parte el nombre por palabras; si no cabe, usa la letra estrecha
  def escorial_lineas(nombre)
    [:pbSetSmallFont, :pbSetNarrowFont].each_with_index do |letra, n|
      send(letra, @overlay.bitmap)
      lineas = []
      nombre.split(" ").each do |palabra|
        junto = (lineas.empty?) ? palabra : lineas.last + " " + palabra
        if !lineas.empty? && @overlay.bitmap.text_size(junto).width <= 104
          lineas[-1] = junto
        else
          lineas.push(palabra)
        end
      end
      cabe = lineas.length <= 2 && lineas.all? { |l| @overlay.bitmap.text_size(l).width <= 112 }
      return lineas if cabe
      return [lineas[0], lineas[1..-1].join(" ")].reject(&:empty?) if n == 1
    end
  end

  def refreshMoveData(move)
    @infoOverlay.bitmap.clear
    @visibility["typeIcon"]  = !move.nil?
    @visibility["claseIcon"] = !move.nil?
    return if !move
    e = EscorialInterfaz
    @typeIcon.src_rect.y  = GameData::Type.get(move.display_type(@battler)).icon_position * TYPE_ICON_HEIGHT
    clase = move.category
    @claseIcon.src_rect.y = clase * TYPE_ICON_HEIGHT
    aviso, color = e::AVISOS[e.eficacia_general(move, @battler)]
    lista = [[_INTL(aviso), 236, 8, :center, color, e::NEGRO]]
    if move.total_pp > 0
      colores = [[248, 96, 96], [248, 152, 64], [248, 208, 48], [248, 248, 248]]   # sin PP, pocos, la mitad, muchos
      parte = [(4.0 * move.pp / move.total_pp).ceil, 3].min
      lista.push([_INTL("PP {1}/{2}", move.pp, move.total_pp), 8, 8, :left, Color.new(*colores[parte]), e::NEGRO])
    end
    e.texto(@infoOverlay.bitmap, lista)
  end

  alias escorial_ui_refreshSpecialActionButton refreshSpecialActionButton
  def refreshSpecialActionButton
    escorial_ui_refreshSpecialActionButton
    return if !@visibility["actionButton"]
    @actionButton.y = FRANJA_Y - @actionButton.src_rect.height
  end
end

#===============================================================================
# Marca de eficacia al elegir objetivo
#===============================================================================
class Battle::Scene::TargetMenu
  def escorial_ataque(user, move)
    @escorial_user = user
    @escorial_move = move
  end

  alias escorial_ui_refreshButtons refreshButtons
  def refreshButtons
    escorial_ui_refreshButtons
    return if !@escorial_move || !@escorial_user
    @buttons.each_with_index do |button, i|
      next if !button || nil_or_empty?(@texts[i])
      rival = @escorial_user.battle.battlers[i]
      next if !rival || !rival.opposes?(@escorial_user)
      marca = EscorialInterfaz.eficacia(@escorial_move, @escorial_user, rival)
      next if ![:fuerte, :flojo, :nada].include?(marca)
      pbDrawImagePositions(@overlay.bitmap, [[EscorialInterfaz::RUTA + marca.to_s,
                                              button.x + button.src_rect.width - 38, button.y - self.y + 8]])
    end
  end
end
