#===============================================================================
# Pokémon Escorial - Quests de las casas de Jardines y Renfe
#   Interruptores:
#     111 Despensa: encargo aceptado        112 Despensa: Munchlax derrotado
#     113 Despensa: recompensa entregada    114 Payaso: piedra entregada
#     115 Ingeniero: encargo aceptado       116 Ingeniero: motor construido
#     117 Magearna capturada (abre el taller) 118 Vieja de luto: encargo aceptado
#     300 Greavard encontrado   301 Luto: hecha   302 Greavard se queda en casa
#   Variables:
#     35 Piezas metálicas entregadas        36 Resultado del combate de misión
#===============================================================================
module EscorialQuests
  PIEZAS_NECESARIAS = 5
  PRECIO_HABILIDAD  = 30_000
  PRECIO_MEGAPIEDRA = 50_000
  PRECIO_ESPECIA    = 15_000
  PRECIO_MENTA      = 8_000
  MENTAS = [:LONELYMINT, :ADAMANTMINT, :NAUGHTYMINT, :BRAVEMINT, :BOLDMINT, :IMPISHMINT,
            :LAXMINT, :RELAXEDMINT, :MODESTMINT, :MILDMINT, :RASHMINT, :QUIETMINT,
            :CALMMINT, :GENTLEMINT, :CAREFULMINT, :SASSYMINT, :TIMIDMINT, :HASTYMINT,
            :JOLLYMINT, :NAIVEMINT, :SERIOUSMINT]
  MEGAPIEDRAS_RARAS = [
    :GRENINJITE, :DARKRANITE, :BAXCALIBRITE, :MAGEARNITE, :ZERAORITE, :HEATRANITE,
    :GOLURKITE, :CHIMECHITE, :GLIMMORANITE, :TATSUGIRINITE, :GOLISOPITE, :MEOWSTICITE,
    :SCOVILLAINITE, :CRABOMINITE, :STARAPTITE, :RAICHUNITEX, :RAICHUNITEY,
    :CLEFABLITE, :STARMINITE, :VICTREEBELITE, :DRAGONINITE, :MEGANIUMITE, :FERALIGITE,
    :SKARMORITE, :FROSLASSITE, :EMBOARITE, :EXCADRITE, :SCOLIPITE, :EELEKTROSSITE,
    :SCRAFTINITE, :CHANDELURITE, :CHESNAUGHTITE, :DELPHOXITE, :PYROARITE, :MALAMARITE,
    :HAWLUCHANITE, :BARBARACITE, :DRAGALGITE, :DRAMPANITE, :FALINKSITE,
    :GARCHOMPITEZ, :ABSOLITEZ, :LUCARIONITEZ
  ]
  PIEDRAS = [:WATERSTONE, :FIRESTONE, :THUNDERSTONE, :LEAFSTONE, :DUSKSTONE, :DAWNSTONE]

  module_function

  # Habla un personaje con su nombre en el recuadro
  def say(who, *texts)
    NameBox.load(who) if who
    texts.each { |t| pbMessage(t) }
    NameBox.dispose if who
  end

  def ask(who, text, choices, cancel = -1)
    NameBox.load(who) if who
    ret = pbMessage(text, choices, cancel)
    NameBox.dispose if who
    ret
  end

  def yes?(who, text)
    ask(who, text, [_INTL("Sí"), _INTL("No")], 2) == 0
  end

  def refresh
    $game_map.need_refresh = true
  end

  #-----------------------------------------------------------------------------
  # Mercader de dudosa procedencia (Plaza-Jardines, Map133)
  #-----------------------------------------------------------------------------
  def mercader
    n = "Mercader"
    say(n, _INTL("Psst... ¿Buscas algo que no se vende en las tiendas normales?"),
           _INTL("Especias de importación. Muy exclusivas. De dónde vienen... mejor no preguntes."),
           _INTL("Tengo mentas de todas las naturalezas. Y mi joya: la Especia Inversa, que le da la vuelta a la naturaleza de un Pokémon."))
    $game_temp.mart_prices ||= {}
    stock = [:ESPECIAINVERSA] + MENTAS.select { |i| GameData::Item.exists?(i) }
    stock.each do |i|
      precio = (i == :ESPECIAINVERSA) ? PRECIO_ESPECIA : PRECIO_MENTA
      $game_temp.mart_prices[i] = [precio, precio / 2]
    end
    pbPokemonMart(stock, nil, true)
    say(n, _INTL("Un placer hacer negocios. Y tú no me has visto, ¿eh?"))
  end

  #-----------------------------------------------------------------------------
  # Payaso de las preguntas (Plaza-Jardines, Map134)
  #-----------------------------------------------------------------------------
  PREGUNTAS = [
    [_INTL("Primera pregunta: ¿a quién se le atribuye la canción «Quisiera ser una mosca para pararme en tu piel»?"),
     ["Playboi Carti", "Xavi Alonso", "Jovani Vázquez"], 2],
    [_INTL("Segunda pregunta: ¿quién fue el que, jugando al Inazuma Eleven, pegó un aullido a la una de la mañana?"),
     ["Charlie", "Malphite", "Mohsin"], 2],
    [_INTL("Tercera y última: ¿quién fue el genio que preguntó «¿Te puedo morder el muslo?»?"),
     ["Wael", "Ozuna", "Bryant Myers"], 0]
  ]

  def payaso
    n = "Payaso"
    if $game_switches[114]
      say(n, _INTL("¡Tú otra vez! Ya te llevaste tu piedra, listillo."),
             _INTL("Vuelve cuando se me ocurran preguntas nuevas. ¡Tachán!"))
      return
    end
    say(n, _INTL("¡Tachááán! ¡Bienvenido al concurso más difícil de todo El Escorial!"),
           _INTL("Si aciertas mis tres preguntas, te regalo una piedra evolutiva. ¡La que tú quieras!"))
    if !yes?(n, _INTL("¿Te atreves?"))
      say(n, _INTL("¡Gallina! Cuando tengas valor, aquí estaré."))
      return
    end
    PREGUNTAS.each do |texto, opciones, correcta|
      if ask(n, texto, opciones, -1) != correcta
        pbSEPlay("GUI sel buzzer") rescue nil
        say(n, _INTL("¡Meeeeec! ¡Respuesta incorrecta!"),
               _INTL("Estudia un poco y vuelve a intentarlo cuando quieras."))
        return
      end
      pbSEPlay("Mining reveal") rescue nil
      say(n, _INTL("¡Correcto!"))
    end
    say(n, _INTL("¡Increíble! ¡Tres de tres! Nadie había llegado tan lejos..."),
           _INTL("Un trato es un trato. Elige tu piedra."))
    nombres = PIEDRAS.map { |p| GameData::Item.get(p).name }
    eleccion = -1
    eleccion = ask(n, _INTL("¿Qué piedra quieres?"), nombres, -1) while eleccion < 0
    pbReceiveItem(PIEDRAS[eleccion])
    $game_switches[114] = true
    say(n, _INTL("¡Úsala con cabeza! O no. Yo soy payaso, no tu madre."))
  end

  #-----------------------------------------------------------------------------
  # Señor de la despensa (Colindante Jardines, Map136) y Munchlax (desván, Map137)
  #-----------------------------------------------------------------------------
  def despensa
    n = "Señor de la despensa"
    if $game_switches[113]
      say(n, _INTL("Munchlax y yo ya somos uña y carne. Come como una lima, pero ahora por lo menos me pide permiso."))
    elsif $game_switches[112]
      say(n, _INTL("¿Cómo? ¿Un Munchlax? ¡¿Todo este tiempo era un Munchlax?!"),
             _INTL("Y ahora ha bajado él solito... Mira qué carita. Así no hay quien se enfade."),
             _INTL("Ven aquí, glotón. A partir de hoy te quedas conmigo, que comida no te va a faltar."),
             _INTL("Y tú, toma. Es lo menos que puedo hacer."))
      pbReceiveItem(:QUICKBALL, 10)
      $game_switches[113] = true
      refresh
      say(n, _INTL("Las guardaba desde que era joven. Seguro que tú les das mejor uso."))
    elsif $game_switches[111]
      say(n, _INTL("¿Has subido ya al desván? La escalera está ahí, al fondo a la derecha."))
    else
      say(n, _INTL("¡Eh, eh! Ni se te ocurra tocar nada."),
             _INTL("...Perdona. Es que alguien me está vaciando la despensa todas las noches."),
             _INTL("Tarros, pan, embutido... ¡de todo! Y siempre oigo ruidos ahí arriba, en el desván."),
             _INTL("Yo ya no estoy para subir escaleras."))
      if yes?(n, _INTL("¿Echarías un vistazo por mí?"))
        $game_switches[111] = true
        refresh
        say(n, _INTL("¡Gracias! La escalera está al fondo. Ten cuidado, que lo que sea tiene hambre."))
      else
        say(n, _INTL("Pues nada... que me sigan robando."))
      end
    end
  end

  def munchlax_desvan
    pbMessage(_INTL("¡Ñam, ñam, ñam!"))
    pbMessage(_INTL("¡Un Munchlax se está zampando las provisiones del señor!"))
    setBattleRule("cannotRun")
    setBattleRule("disablePokeBalls")
    setBattleRule("outcome", 36)
    WildBattle.start(:MUNCHLAX, 20)
    if pbGet(36) == 1
      pbMessage(_INTL("Munchlax se ha quedado tumbado boca arriba, con la barriga llena y sin ganas de pelea."))
      pbMessage(_INTL("Se levanta despacito... ¡y baja las escaleras hacia la cocina!"))
      $game_switches[112] = true
      refresh
    end
  end

  def munchlax_amigo
    Pokemon.play_cry(:MUNCHLAX)
    pbMessage(_INTL("Munchlax: ¡Munch, munch!"))
  end

  #-----------------------------------------------------------------------------
  # Señora de luto (Colindante Jardines, Map135). Su Greavard está perdido al
  # fondo del cementerio (Map189). Idea de Raúl (28 dic); textos de Claude.
  #   118 encargo aceptado   300 Greavard encontrado
  #   301 misión hecha       302 Greavard se queda en casa
  #-----------------------------------------------------------------------------
  LUTO_NIVELES = [12, 20, 26, 33, 40, 47, 55, 63, 67]   # según tus medallas

  def vieja
    n = "Señora de luto"
    if $game_switches[302]
      say(n, _INTL("Ahora duerme en el sofá. Y yo, en la silla."))
    elsif $game_switches[301]
      say(n, _INTL("¿Cómo está mi Greavard? Dale un beso de mi parte."))
    elsif $game_switches[300]
      luto_final(n)
    elsif $game_switches[118]
      say(n, _INTL("El cementerio está en las Afueras, pasada la Plaza del Ayuntamiento."),
             _INTL("Mira al fondo del todo, cielo. Le encanta escarbar."))
    else
      say(n, _INTL("..."),
             _INTL("Ay, perdona. No te había oído entrar."),
             _INTL("Hace poco se fue mi compañero de toda la vida. Mi Greavard."),
             _INTL("Se escapó al cementerio y no ha vuelto."),
             _INTL("Yo ya me he puesto de luto, por si acaso."))
      if yes?(n, _INTL("¿Me lo buscarías?"))
        $game_switches[118] = true
        refresh
        say(n, _INTL("Gracias, cielo. El cementerio está en las Afueras, pasada la Plaza del Ayuntamiento."))
      else
        say(n, _INTL("Lo entiendo. Si cambias de idea, aquí estaré."))
      end
    end
  end

  def greavard_cementerio
    Pokemon.play_cry(:GREAVARD)
    pbMessage(_INTL("Greavard: ¡Guau!"))
    pbMessage(_INTL("(Lleva un hueso en la boca. Mejor no preguntar de quién.)"))
    pbMessage(_INTL("(Le dices que su dueña le está esperando.)"))
    Pokemon.play_cry(:GREAVARD)
    pbFadeOutIn { $game_switches[300] = true; refresh; $scene.updateSpritesets(true) rescue nil }
    pbMessage(_INTL("(Greavard ha salido corriendo para casa.)"))
  end

  def luto_final(n)
    say(n, _INTL("¡Ha vuelto! ¡Ha entrado él solo por la puerta!"),
           _INTL("Está helado, el pobre. Y a ratos se le ve la pared por detrás."),
           _INTL("Será el hambre."),
           _INTL("Yo ya no tengo piernas para sacarlo a pasear."))
    if yes?(n, _INTL("¿Te lo quieres llevar contigo?"))
      pk = Pokemon.new(:GREAVARD, LUTO_NIVELES[[$player.badge_count, 8].min])
      pk.ability_index = 2
      pk.calc_stats
      if pbAddPokemon(pk)
        $game_switches[301] = true
        refresh
        say(n, _INTL("Pórtate bien, mi niño. Y tú, tráemelo de visita."))
      end
    else
      say(n, _INTL("Pues aquí se queda. Toma, esto lo ha traído él del cementerio."))
      if pbReceiveItem(:SPELLTAG)
        $game_switches[301] = true
        $game_switches[302] = true
        refresh
      end
    end
  end

  def greavard_casa
    Pokemon.play_cry(:GREAVARD)
    pbMessage(_INTL("Greavard: ¡Guau, guau!"))
  end

  #-----------------------------------------------------------------------------
  # Ingeniero frustrado (Detrás de la Renfe, Map138)
  # Magearna duerme en la Casita del Príncipe (Map122). Solo despierta con el
  # motor (116) y las 8 medallas. Lugar y condición, de Raúl (28 dic).
  #-----------------------------------------------------------------------------
  def ingeniero
    n = "Ingeniero"
    if $game_switches[117]
      taller(n)
    elsif $game_switches[116]
      say(n, _INTL("El motor es tuyo. Ahora falta ponérselo al Pokémon dormido."),
             _INTL("Dicen que está en la Casita del Príncipe, entre los relojes parados."))
    elsif $game_switches[115]
      piezas(n)
    else
      say(n, _INTL("Esta pieza es de una locomotora de Renfe. Llevo semanas intentando que vuelva a funcionar y nada."),
             _INTL("Me faltan piezas, y en este pueblo no hay manera de conseguirlas."),
             _INTL("Oye, tú que vas a viajar por ahí... Si encuentras piezas metálicas, tráemelas."),
             _INTL("Con #{PIEZAS_NECESARIAS} podría montar un motor capaz de despertar algo muy especial. Ya te contaré."))
      $game_switches[115] = true
    end
  end

  def piezas(n)
    tengo = $bag.quantity(:PIEZAMETALICA)
    if tengo <= 0
      faltan = PIEZAS_NECESARIAS - pbGet(35)
      say(n, _INTL("¿Alguna pieza metálica? Todavía me faltan {1}.", faltan))
      return
    end
    $bag.remove(:PIEZAMETALICA, tengo)
    pbSet(35, pbGet(35) + tengo)
    say(n, (tengo == 1) ? _INTL("¡Una pieza metálica! ¡Justo lo que necesitaba!") :
                          _INTL("¡{1} piezas metálicas! ¡Eres un crack!", tengo))
    if pbGet(35) >= PIEZAS_NECESARIAS
      say(n, _INTL("Con esto ya las tengo todas. ¡Dame un momento!"))
      pbSEPlay("Battle damage weak") rescue nil
      pbWait(0.4)
      pbSEPlay("Battle damage normal") rescue nil
      pbWait(0.4)
      pbSEPlay("Battle damage super") rescue nil
      pbWait(0.6)
      say(n, _INTL("¡Listo! Un motor de los de antes, de cuando los trenes llegaban a su hora."),
             _INTL("Dicen que hay un Pokémon mecánico que lleva siglos dormido por aquí cerca..."),
             _INTL("Está en la Casita del Príncipe, entre los relojes parados."),
             _INTL("Llévate tú el motor. Yo no salgo del taller desde 2009."))
      $game_switches[116] = true
    else
      say(n, _INTL("Ya van {1} de {2}. ¡Sigue buscando!", pbGet(35), PIEZAS_NECESARIAS))
    end
  end

  MAGEARNA_NIVEL    = 70
  MAGEARNA_MEDALLAS = 8

  def magearna
    if !$game_switches[116]
      pbMessage(_INTL("(Una figura de metal. Tiene hueco para un motor, pero está vacío.)"))
      return
    end
    pbMessage(_INTL("(El motor del ingeniero encaja perfecto.)"))
    if $player.badge_count < MAGEARNA_MEDALLAS
      pbMessage(_INTL("(Magearna abre un ojo, te cuenta las medallas y lo vuelve a cerrar.)"))
      pbMessage(_INTL("(Se ve que con menos de {1} no se levanta.)", MAGEARNA_MEDALLAS))
      return
    end
    return if pbMessage(_INTL("¿Arrancar el motor?"), [_INTL("Sí"), _INTL("No")], 2) != 0
    pbSEPlay("Battle damage weak")
    pbWait(0.6)
    Pokemon.play_cry(:MAGEARNA)
    pbMessage(_INTL("¡Magearna se ha despertado!"))
    pbSet(36, 0)
    setBattleRule("outcome", 36)
    WildBattle.start(:MAGEARNA, MAGEARNA_NIVEL)
    if pbGet(36) == 4   # capturada
      $game_switches[117] = true
      refresh
      pbMessage(_INTL("(El ingeniero tiene que enterarse de esto.)"))
    elsif pbGet(36) != 2
      pbMessage(_INTL("(A Magearna se le ha acabado la cuerda. Se ha vuelto a dormir.)"))
    end
  end

  def taller(n)
    say(n, _INTL("¡Bienvenido al taller! Desde que despertamos a Magearna, esto no para."))
    loop do
      c = ask(n, _INTL("¿Qué te trae por aquí?"),
              [_INTL("Habilidad oculta"), _INTL("Megapiedras"), _INTL("Nada")], 3)
      case c
      when 0 then habilidad_oculta(n)
      when 1
        $game_temp.mart_prices ||= {}
        stock = MEGAPIEDRAS_RARAS.select { |i| GameData::Item.exists?(i) }
        stock.each { |i| $game_temp.mart_prices[i] = [PRECIO_MEGAPIEDRA, PRECIO_MEGAPIEDRA / 2] }
        pbPokemonMart(stock, nil, true)
      else
        say(n, _INTL("¡Vuelve cuando quieras!"))
        break
      end
    end
  end

  def habilidad_oculta(n)
    say(n, _INTL("Por {1}$ despierto la habilidad oculta de un Pokémon. ¿Cuál quieres que mire?",
                 PRECIO_HABILIDAD.to_s_formatted))
    pbChoosePokemon(1, 3, proc { |pk| !pk.egg? })
    idx = pbGet(1)
    return if idx < 0
    pkmn = $player.party[idx]
    oculta = pkmn.getAbilityList.find { |a| a[1] >= 2 }
    if !oculta
      say(n, _INTL("{1} no tiene ninguna habilidad oculta. No puedo hacer magia.", pkmn.name))
    elsif pkmn.ability_index == oculta[1]
      say(n, _INTL("{1} ya tiene su habilidad oculta.", pkmn.name))
    elsif $player.money < PRECIO_HABILIDAD
      say(n, _INTL("No te llega el dinero. Esto no es una ONG."))
    elsif yes?(n, _INTL("La habilidad de {1} pasará a ser {2}. ¿Lo hago por {3}$?",
                        pkmn.name, GameData::Ability.get(oculta[0]).name, PRECIO_HABILIDAD.to_s_formatted))
      $player.money -= PRECIO_HABILIDAD
      pkmn.ability_index = oculta[1]
      pkmn.ability = nil
      pkmn.calc_stats
      pbSEPlay("Mart buy item") rescue nil
      say(n, _INTL("¡Hecho! Ahora {1} tiene {2}.", pkmn.name, pkmn.ability.name))
    end
  end
end

#===============================================================================
# Especia Inversa: invierte la naturaleza (la característica que sube pasa a
# bajar y viceversa). Las naturalezas neutras no cambian.
#===============================================================================
module EscorialQuests
  def self.naturaleza_inversa(nature)
    cambios = GameData::Nature.get(nature).stat_changes
    sube = cambios.find { |c| c[1] > 0 }
    baja = cambios.find { |c| c[1] < 0 }
    return nil if !sube || !baja
    GameData::Nature.each do |n|
      s = n.stat_changes.find { |c| c[1] > 0 }
      b = n.stat_changes.find { |c| c[1] < 0 }
      return n.id if s && b && s[0] == baja[0] && b[0] == sube[0]
    end
    nil
  end
end

ItemHandlers::UsableOnPokemon.add(:ESPECIAINVERSA, proc { |item, pkmn|
  next !EscorialQuests.naturaleza_inversa(pkmn.nature_for_stats).nil?
})
ItemHandlers::UseOnPokemon.add(:ESPECIAINVERSA, proc { |item, qty, pkmn, scene|
  nueva = EscorialQuests.naturaleza_inversa(pkmn.nature_for_stats)
  if nueva.nil?
    scene.pbDisplay(_INTL("No tendría ningún efecto."))
    next false
  end
  next pbNatureChangingMint(nueva, item, pkmn, scene)
})

#===============================================================================
# Entrenadores que vuelven a su sitio después de perder (para que no se queden
# bloqueando el paso tras caminar hacia el jugador).
#===============================================================================
module EscorialQuests
  def self.volver_a_su_sitio(ev, ox, oy, dir)
    return if !ev
    r = []
    dx = ox - ev.x
    dy = oy - ev.y
    r += [(dx > 0) ? PBMoveRoute::RIGHT : PBMoveRoute::LEFT] * dx.abs
    r += [(dy > 0) ? PBMoveRoute::DOWN : PBMoveRoute::UP] * dy.abs
    r << { 2 => PBMoveRoute::TURN_DOWN, 4 => PBMoveRoute::TURN_LEFT,
           6 => PBMoveRoute::TURN_RIGHT, 8 => PBMoveRoute::TURN_UP }[dir]
    pbMoveRoute(ev, r.compact)
  end
end
