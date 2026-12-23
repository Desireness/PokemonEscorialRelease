#===============================================================================
# Pokémon Escorial - Casino (mapas 259, 260 y 261)
#-------------------------------------------------------------------------------
# EscorialCasino.tragaperras       juega con fichas (1 ficha = 10 créditos)
# EscorialCasino.vender            cambia fichas por dinero
# EscorialCasino.ficha(:ruleta)    da una ficha del reto (:ruleta, :cartas, :maquinas)
#                                  y enciende su línea de luz en el gimnasio
#===============================================================================
module EscorialCasino
  MAPA_RETO    = 260
  RETO         = { :ruleta => [205, "roja"], :cartas => [206, "verde"], :maquinas => [207, "morada"] }
  SW_VIP       = 209
  CREDITOS     = 10     # créditos por ficha en las tragaperras
  MAX_FICHAS   = 20     # fichas que se pueden meter de una vez
  PRECIO_VENTA = 500

  module_function

  # 0-7: qué fichas del reto se tienen
  def estado
    ret = 0
    RETO.values.each_with_index { |r, i| ret |= (1 << i) if $game_switches && $game_switches[r[0]] }
    return ret
  end

  def encender(datos)
    e = estado
    LUCES.each { |x, y, tiles| datos[x, y, 0] = tiles[e] }
  end

  def ficha(cual)
    sw, color = RETO[cual]
    $game_switches[sw] = true
    encender($game_map.data) if $game_map.map_id == MAPA_RETO
    pbMessage("\\me[Item get]" + _INTL("¡Has conseguido la ficha {1}!", color) + "\\wtnp[60]")
    if estado == 7
      $game_switches[SW_VIP] = true
      pbSEPlay("Door enter")
      pbMessage(_INTL("Ya tienes las tres. ¡La sala VIP se ha abierto!"))
    end
    $game_map.need_refresh = true
  end

  def tragaperras
    fichas = $bag.quantity(:FICHA)
    if fichas <= 0
      pbMessage(_INTL("Es una tragaperras. Hacen falta fichas para jugar."))
      return
    end
    pbMessage(_INTL("Es una tragaperras. Cada ficha son {1} créditos.", CREDITOS))
    params = ChooseNumberParams.new
    params.setRange(0, [fichas, MAX_FICHAS].min)
    params.setDefaultValue(1)
    n = pbMessageChooseNumber(_INTL("¿Cuántas fichas metes?"), params)
    return if n <= 0
    monedas = $player.coins   # las monedas normales no se tocan
    $bag.remove(:FICHA, n)
    $player.coins = n * CREDITOS
    begin
      pbFadeOutIn { SlotMachine.new(SlotMachineScene.new).pbStartScreen(1) }
      premio = $player.coins / CREDITOS
    ensure
      $player.coins = monedas
    end
    if premio > 0
      $bag.add(:FICHA, premio)
      pbMessage(_INTL("Recoges {1} fichas.", premio))
    else
      pbMessage(_INTL("No te queda ni una ficha que recoger."))
    end
  end

  def vender
    fichas = $bag.quantity(:FICHA)
    if fichas <= 0
      pbMessage(_INTL("No tienes ninguna ficha."))
      return
    end
    params = ChooseNumberParams.new
    params.setRange(0, [fichas, 999].min)
    params.setDefaultValue(0)
    n = pbMessageChooseNumber(_INTL("¿Cuántas fichas quieres cambiar?"), params)
    return if n <= 0
    $bag.remove(:FICHA, n)
    $player.money += n * PRECIO_VENTA
    pbMessage(_INTL("Has recibido {1} $ por {2} fichas.", (n * PRECIO_VENTA).to_s_formatted, n))
  end
end

EventHandlers.add(:on_game_map_setup, :escorial_casino_luces,
  proc { |map_id, map, _tileset|
    EscorialCasino.encender(map.data) if map_id == EscorialCasino::MAPA_RETO
  }
)
