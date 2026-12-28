#===============================================================================
# Pokémon Escorial - Ceruledge alfa, de noche en el cementerio (Map189)
# Sitio, hora y sprite de combate, de Raúl (28 dic). Textos y premio, de Claude.
# Es secundaria. Interruptores: 306 Pedro ha llamado, 307 vencido.
#===============================================================================
module EscorialCeruledge
  module_function

  def llamada
    2.times { pbSEPlay("Itemfinder"); pbWait(0.8) }
    pbExclaim($game_player)
    pbMessage(_INTL("¡Te están llamando al móvil!"))
    EscorialQuests.say("Profe Pedro",
      _INTL("Chaval, ya sé que vas con prisa."),
      _INTL("Pero me están llegando avisos del cementerio."),
      _INTL("De noche se oye galopar entre las tumbas. Y lo que galopa lleva armadura."),
      _INTL("Tiene que ser otro alfa. De día no aparece."),
      _INTL("Cuando puedas, pásate a oscuras. Y si hay fuego, mejor que lo pongas tú."))
    pbSEPlay("GUI save choice")
    $game_switches[306] = true
    $game_map.need_refresh = true
  end

  def panteon
    if $game_switches[307]
      pbMessage(_INTL("(La puerta del panteón. Vuelve a estar fría.)"))
    elsif $game_switches[306]
      pbMessage(_INTL("(La puerta del panteón está negra. Todavía quema.)"))
      pbMessage(_INTL("(Hay marcas de herraduras en la piedra.)"))
    end
  end

  def combate
    GameData::Species.play_cry(:CERULEDGE, 90, 80)
    pbMessage(_INTL("(Un caballo con armadura. No, un jinete. No... las dos cosas.)"))
    return if !pbCombateAlfa(:CERULEDGE)
    GameData::Species.play_cry(:CERULEDGE, 90, 70)
    pbFadeOutIn { $game_switches[307] = true; $game_map.need_refresh = true; $scene.updateSpritesets(true) rescue nil }
    pbMessage(_INTL("(Galopa hacia el panteón y se deshace en ceniza.)"))
    pbMessage(_INTL("(Entre la ceniza se mueve algo pequeño.)"))
    pbAddPokemon(:CHARCADET, 40)
    pbReceiveItem(:MALICIOUSARMOR)
    2.times { pbSEPlay("Itemfinder"); pbWait(0.8) }
    EscorialQuests.say("Profe Pedro",
      _INTL("¿Un Charcadet? ¿Y te lo has quedado?"),
      _INTL("Bueno. Mejor contigo que suelto."))
    pbSEPlay("GUI save choice")
  end
end
