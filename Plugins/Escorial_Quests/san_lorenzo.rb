#===============================================================================
# Pokémon Escorial - Casas de San Lorenzo (lista de Raúl)
#   Cada función es un personaje. Interruptores 211 a 246 y variable 40.
#   Pendiente de Raúl: rellenar estas constantes y esa misión se abre sola.
#===============================================================================
module EscorialSanLorenzo
  HUEVO   = :LARVITAR   # Especie del huevo que regala Pedro desde la 4.ª medalla (Raúl, 28 dic)
  ROSARIO = nil   # Objeto que da el de las gafas de sol (Floridablanca 6)

  SW = { :adlibs => 211, :lol => 212, :gta => 213, :pinsir => 214, :huevo => 215,
         :huevo_pedro => 216, :huevo_dado => 217, :hostia => 218, :vago => 219,
         :vago_mt => 220, :ditto => 221, :magikarp => 222, :magikarp100 => 223,
         :bayas => 224, :bayas_ok => 225, :inicial => 226, :llaves => 227,
         :klefki => 228, :llaves_ok => 229, :gafas => 230, :togepi => 231,
         :rayo => 232, :ocaso => 233, :repelente => 234, :gimmi => 235,
         :vial => 236, :gabardina => 237, :tepig => 238, :sorpresa => 239,
         :respiro => 240, :agua => 241, :roca => 242, :restos => 243,
         :carbos => 244, :rosario => 245, :madre => 246 }
  VAR_TIENDA = 40   # Medallas que tenías al devolver las llaves

  module_function

  def on?(k);  return $game_switches[SW[k]]; end
  def on!(k);  $game_switches[SW[k]] = true; $game_map.need_refresh = true; end
  def h(n, *t); EscorialQuests.say(n, *t.map { |x| _INTL(x) }); end
  def si?(n, t); return EscorialQuests.yes?(n, _INTL(t)); end
  def elige(n, t, ops, canc = -1); return EscorialQuests.ask(n, _INTL(t), ops.map { |o| _INTL(o) }, canc); end
  def medallas; return $player.badge_count; end

  # Da el objeto y solo marca la misión como hecha si cabe en la mochila
  def da(k, item, n = 1)
    return false if !pbReceiveItem(item, n)
    on!(k)
    return true
  end

  # Elige un Pokémon del equipo que cumpla la condición. Devuelve su posición o nil
  def equipo(&cond)
    pbChoosePokemon(1, 3, cond)
    i = pbGet(1)
    return (i.is_a?(Integer) && i >= 0) ? i : nil
  end

  #-----------------------------------------------------------------------------
  # CUESTA DE SAN LORENZO
  #-----------------------------------------------------------------------------
  PIEDRAS = [:SUNSTONE, :MOONSTONE, :SHINYSTONE, :ICESTONE]
  ARTISTAS = ["Travis Scott", "Playboi Carti", "Takeoff"]

  def adlibs
    n = "Señor de los ad-libs"
    if on?(:adlibs)
      h(n, "¡MOMA! ¡FUEEE! ¡STRAIGHT UP!", "Ya no puedo parar. Es más fuerte que yo.")
      return
    end
    h(n, "¡MOMA!", "¡FUEEE! (¡WHAT!)", "¡STRAIGHT UP!",
      "¿Eh? Perdona, que no te había oído entrar.",
      "Si me dices de quién es cada ad-lib, te doy un mineral evolutivo.")
    return if !si?(n, "¿Te atreves?")
    [["Primero: «¡MOMA!». ¿De quién es?", 2],
     ["Segundo: «¡FUEEE! (¡WHAT!)». ¿De quién es?", 1],
     ["Y el último: «¡STRAIGHT UP!». ¿De quién es?", 0]].each do |t, bien|
      if elige(n, t, ARTISTAS) != bien
        pbSEPlay("GUI sel buzzer")
        h(n, "¿Qué dices? ¡Qué falta de respeto!", "Vete a escuchar música y vuelve.")
        return
      end
      h(n, "¡ESO ES!")
    end
    h(n, "¡Tú sí que sabes! Elige la piedra que quieras.")
    i = elige(n, "¿Cuál te llevas?", PIEDRAS.map { |x| GameData::Item.get(x).name })
    if i < 0
      h(n, "Bueno, pues otro día.")
      return
    end
    h(n, "¡Disfrútala! ¡FUEEE!") if da(:adlibs, PIEDRAS[i])
  end

  def lol
    n = "Anciano"
    if on?(:lol)
      h(n, "Yo ya no juego rankeds, chaval. El corazón no me da.")
      return
    end
    h(n, "Chaval, tú que eres joven. Resuélveme una duda.")
    i = elige(n, "¿Cuál es la botlane más icónica del LoL?",
              ["El dúo del Spinner y el Noxuuuus", "La cabra tetona y la rubia culona", "El dúo de negras"])
    if i < 0
      h(n, "Piénsatelo bien, que esto es serio.")
      return
    end
    case i
    when 0 then h(n, "¡El Spinner y el Noxuuuus! ¡Charlie y Mohsin en estado puro!")
    when 1 then h(n, "¡Jorge y Mohsin! Qué partidas, madre mía. Qué partidas.")
    else        h(n, "¡El dúo de negras! ¡Charlie y Mohsin otra vez!")
    end
    h(n, "Tienes buen gusto. Toma, que me has alegrado el día.")
    da(:lol, :BIGPEARL)
  end

  ENFADOS = ["Mister", "Javi", "Charlie", "Reser", "Hernán", "Jorge", "Mohsin", "Rober", "Raúl"]

  def gta
    n = "Chaval"
    if on?(:gta)
      h(n, "Lo de Mister en las carreras no es normal. Ese mando no llega a enero.")
      return
    end
    h(n, "Estoy haciendo un estudio científico muy serio.",
      "¿Quién del grupo se enfada más jugando a las carreras del GTA V?",
      "Ordénamelos de más a menos. Si lo clavas, te doy una cosa.")
    return if !si?(n, "¿Lo intentas?")
    quedan = ENFADOS.sort
    fallos = 0
    ENFADOS.each_with_index do |bueno, k|
      break if quedan.length == 1
      loop do
        i = elige(n, (k == 0) ? "¿Quién es el que más se enfada?" : "¿Y el siguiente?", quedan)
        if i < 0
          h(n, "¿Te rindes? Pues sin estudio no hay premio.")
          return
        end
        break if quedan[i] == bueno
        fallos += 1
        pbSEPlay("GUI sel buzzer")
        if fallos >= 3
          h(n, "Nada, tú no has jugado con ellos en tu vida.", "Vuelve cuando los hayas visto perder una carrera.")
          return
        end
        h(n, "¡Qué va! Hay otro que se enfada más. Te quedan #{(fallos == 1) ? 'dos fallos' : 'un fallo'}.")
      end
      quedan.delete(bueno)
      pbSEPlay("GUI sel decision")
    end
    h(n, "Y el último, #{ENFADOS.last}. ¡Lo has clavado!", "Toma. Esto aguanta más que el mando de Mister.")
    da(:gta, :FOCUSBAND)
  end

  def doduo
    n = "Señora"
    if on?(:pinsir)
      h(n, "Este Doduo me despierta dos veces cada mañana. Una por cabeza.")
      return
    end
    h(n, "Yo quería un Pokémon para el corral y me trajeron un Pinsir.", "¡Un Pinsir! Me ha podado hasta las cortinas.")
    return h(n, "Pues nada, a seguir cosiendo cortinas.") if !si?(n, "¿Me cambias un Doduo por mi Pinsir?")
    i = equipo { |p| !p.egg? && p.species == :DODUO }
    if !i
      h(n, "Si encuentras un Doduo, ya sabes dónde estoy.")
      return
    end
    pbStartTrade(i, :PINSIR, nil, n, 1)
    on!(:pinsir)
    h(n, "¡Ay, qué bonito! ¡Y viene con dos cabezas!")
  end

  # Growlithe perdido en Los Jardines (Map79 y Map230). Pokémon elegido por Raúl.
  #   303 aceptada   304 encontrado   305 hecha
  def perdido
    n = "Señor"
    if $game_switches[305]
      h(n, "Ya no se escapa. Ahora cava aquí dentro.")
    elsif $game_switches[304]
      h(n, "¡Ha vuelto! ¿Ves? Si el cartel era clavado.", "Toma, que te lo has ganado. Me la enseñó él.")
      if pbReceiveItem(:TM28)
        $game_switches[305] = true
        $game_map.need_refresh = true
      end
    elsif $game_switches[303]
      h(n, "Es un Growlithe. Se me perdió por Los Jardines.", "En el cartel parece un Tauros, pero es un Growlithe.")
    else
      h(n, "¿No habrás visto a mi Pokémon? Se me perdió por Los Jardines.",
        "Estoy haciendo carteles, pero dibujo fatal y no se le reconoce.",
        "Es un Growlithe. Eso de ahí es la cola, no otra pata.")
      if si?(n, "¿Me ayudas a buscarlo?")
        $game_switches[303] = true
        h(n, "¡Gracias! Toma un cartel, por si sirve de algo.")
      else
        h(n, "Pues seguiré dibujando.")
      end
    end
  end

  def growlithe_jardines
    Pokemon.play_cry(:GROWLITHE)
    pbMessage(_INTL("Growlithe: ¡Grrr... guau!"))
    pbMessage(_INTL("(Le enseñas el cartel. No se reconoce.)"))
    pbMessage(_INTL("(Se come el cartel y se va para casa.)"))
    pbFadeOutIn { $game_switches[304] = true; $game_map.need_refresh = true; $scene.updateSpritesets(true) rescue nil }
  end

  def growlithe_casa
    Pokemon.play_cry(:GROWLITHE)
    pbMessage(_INTL("Growlithe: ¡Guau!"))
  end

  def huevo
    n = "Amigo de Pedro"
    if on?(:huevo_pedro)
      h(n, "¿Ya lo tiene Pedro? Pues está en buenas manos.")
    elsif on?(:huevo)
      h(n, "Llévaselo a Pedro, que no se enfríe.")
    else
      h(n, "Tú conoces al profesor Pedro, ¿no? Somos amigos de toda la vida.", "Me he encontrado este huevo y no sé de qué Pokémon es.")
      if si?(n, "¿Se lo llevas para que lo investigue?")
        h(n, "¡Gracias! Trátalo con cariño.") if da(:huevo, :HUEVORARO)
      else
        h(n, "Pues aquí se queda, al lado del radiador.")
      end
    end
  end

  # El profesor Pedro, en su laboratorio (Map125)
  def pedro
    n = "Profesor Pedro"
    if on?(:huevo_dado)
      h(n, "Cuida bien de lo que ha salido de ese huevo.")
    elsif on?(:huevo_pedro)
      if HUEVO && medallas >= 4
        if $player.party_full?
          h(n, "Ya he terminado con el huevo, pero llevas el equipo lleno.", "Haz un hueco y te lo doy.")
          return
        end
        h(n, "Ya he terminado de investigar el huevo.", "Está sano y a punto de abrirse. Creo que debes tenerlo tú.")
        if pbGenerateEgg(HUEVO, _INTL("Profesor Pedro"))
          pbMEPlay("Egg get")
          pbMessage(_INTL("¡{1} ha recibido un huevo!", $player.name))
          on!(:huevo_dado)
        end
      else
        h(n, "Sigo investigando el huevo.", "Se mueve de vez en cuando, pero aún no sé qué hay dentro.")
      end
    elsif $bag.has?(:HUEVORARO)
      h(n, "¿Un huevo? ¿De mi amigo de San Lorenzo? Déjame verlo.")
      $bag.remove(:HUEVORARO)
      on!(:huevo_pedro)
      h(n, "Qué curioso. No había visto uno igual en mi vida.", "Me lo quedo para investigarlo. Pásate más adelante.")
    end
  end

  HOSTIAS = [["Reser y el rulo de papel", "¡Reser tirándole el rulo de papel a la cara a Cachundra!", "¡Es que le dio de lleno! ¡Jajajaja!"],
             ["Wael y la farola", "¡Wael estrellándose contra la farola!", "¡La farola todavía se acuerda! ¡Jajajaja!"],
             ["Mohsin en Abantos", "¡Mohsin cayendo a cámara lenta en Abantos!", "¡Dio tiempo a verlo dos veces! ¡Jajajaja!"],
             ["Lucía y el contenedor", "¡Lucía estrellándose contra el contenedor en la Filomena!", "¡Menuda nevada y menuda hostia! ¡Jajajaja!"],
             ["Charlie bajo la lluvia", "¡Charlie cayéndose bajo la lluvia jugando al fútbol!", "¡Eso no fue una entrada, fue un tobogán! ¡Jajajaja!"]]

  def hostia
    n = "Señor de la taberna"
    if on?(:hostia)
      h(n, "Cada vez que me acuerdo, me atraganto con la cerveza.")
      return
    end
    h(n, "Aquí estamos, repasando las mejores hostias del grupo.")
    i = elige(n, "¿Cuál ha sido la más graciosa?", HOSTIAS.map { |x| x[0] })
    if i < 0
      h(n, "Difícil, ¿eh? Tómate tu tiempo.")
      return
    end
    h(n, HOSTIAS[i][1], HOSTIAS[i][2], "Toma, te has ganado una ficha.")
    da(:hostia, :FICHA)
  end

  def tabernero
    h("Tabernero", "¿Qué te pongo?")
    pbPokemonMart([:FRESHWATER, :SODAPOP, :LEMONADE, :MOOMOOMILK])
  end

  def madre
    n = "Madre"
    if on?(:vago_mt)
      h(n, "Dice que ya ha echado el currículum. Yo no me creo nada.")
    elsif on?(:vago)
      h(n, "¡Ha salido por la puerta! ¡Él solito!", "Toma. Con esto lo despertaba yo para ir al instituto.")
      h(n, "Pega el doble a los Pokémon dormidos, pero los despierta.") if da(:vago_mt, :TM101)
    else
      h(n, "Mira a mi hijo. Todo el día tirado, sin dar un palo al agua.", "Le digo que busque trabajo y me dice que mañana. ¡Siempre mañana!",
        "Ayúdame a sacarlo de casa, aunque sea a combates.")
      on!(:madre)
    end
  end

  # Devuelve true si se le gana: el evento lo saca andando de casa
  def vago
    n = "Hijo vago"
    if !on?(:madre)
      h(n, "Chist. Que estoy en mitad de una partida.")
      return false
    end
    h(n, "¿Trabajar? ¿Yo? ¡Si me acabo de levantar!", "Si quieres sacarme de aquí, vas a tener que ganarme.")
    return false if !TrainerBattle.start(:MALCRIADO, "Iván")
    h(n, "Vale, vale. Ya me levanto.", "Me voy a buscar trabajo. Adiós, mamá.")
    return true
  end

  def filipinos
    h("Señor", "Tú no te acordarás, pero los Filipinos costaban un euro.", "¡Un euro! Las galletas, digo. Un paquete entero.",
      "Y ahora pagas el triple y te vienen cuatro.", "¡Me cago en Pedro Sánchez!", "Perdona. Es que me enciendo.")
  end

  #-----------------------------------------------------------------------------
  # CALLE FLORIDABLANCA
  #-----------------------------------------------------------------------------
  def padres(quien)
    if on?(:ditto)
      h(quien, "Desde que se fue Ditto, ahora imita al cartero.")
    else
      h(quien, "¡Es que mi hija es graciosísima! Ha aprendido un truco nuevo.", "¡Imita a los entrenadores! Enséñale un Pokémon y verás.")
    end
  end

  def imita
    n = "Niña"
    if on?(:ditto)
      h(n, "¡Soy {1}! ¡Y voy a ganar la Liga! ¡Jijiji!".sub("{1}", $player.name))
      return
    end
    h(n, "¡Hola! ¡Yo también soy entrenadora!")
    return h(n, "¡Pues me enfado!") if !si?(n, "¿Me enseñas un Pokémon?")
    i = equipo { |p| !p.egg? }
    return h(n, "¡Jo! ¡Yo quería verlo!") if !i
    pk = $player.party[i]
    pk.play_cry
    h(n, "¡Hala! ¡Cómo mola!", "¡Ahora yo! ¡Mira cómo lo hago!")
    pbSEPlay("Player jump")
    pbWait(0.4)
    pk.play_cry
    h(n, "¿A que me ha salido igual? ¡Pues me ha enseñado este!")
    return if !pbAddPokemon(:DITTO, 25)
    on!(:ditto)
    h(n, "¡Cuídalo mucho! ¡Es el mejor imitador del mundo!")
  end

  def magikarp
    n = "Pokémaniaco"
    if on?(:magikarp100)
      h(n, "Nivel 100. Lo miro por las noches y lloro.")
      return
    end
    if !on?(:magikarp)
      h(n, "Yo a los Magikarp les tengo devoción.", "Pesca uno y enséñamelo. Según cuál sea, te daré una cosa u otra.",
        "La caña la regala el pescador de La Manguilla.")
    else
      h(n, "Dicen que en Los Jardines hay un Magikarp de nivel 100.", "Si lo pescas, ven corriendo.")
    end
    return if $player.party.none? { |p| p && !p.egg? && p.species == :MAGIKARP }
    return h(n, "No me hagas esto, que se me acelera el corazón.") if !si?(n, "¿Eso que llevas es un Magikarp? ¿Me lo enseñas?")
    i = equipo { |p| !p.egg? && p.species == :MAGIKARP }
    return if !i
    pk = $player.party[i]
    if pk.level >= 100
      h(n, "¿Nivel 100? ¿Un Magikarp de nivel 100?")
      return h(n, "Lo entiendo. Yo tampoco lo daría.") if !si?(n, "¡Cámbiamelo por el mío! ¡Brilla y todo! ¿Quieres?")
      if pk.item && !$bag.add(pk.item_id)
        h(n, "Quítale el objeto que lleva, que no te cabe en la mochila.")
        return
      end
      nuevo = Pokemon.new(:MAGIKARP, 20)
      nuevo.shiny = true
      pbStartTrade(i, nuevo, nil, n, 0)
      on!(:magikarp)
      on!(:magikarp100)
      h(n, "Gracias. No sabes lo que has hecho por mí.")
    elsif on?(:magikarp)
      h(n, "Es precioso, pero ese no llega al nivel 100.")
    else
      h(n, "¡Qué escamas! ¡Qué mirada vacía! Es perfecto.", "Quédatelo, que se te ve contento con él. Y toma esto.")
      h(n, "Eso sí, si algún día pescas uno de nivel 100...", "¡Ven corriendo!") if da(:magikarp, :TM102)
    end
  end

  BAYAS = { :ORANBERRY => 5, :PECHABERRY => 3, :CHERIBERRY => 3, :SITRUSBERRY => 1 }

  def agricultor
    n = "Agricultor"
    if on?(:bayas_ok)
      h(n, "Míralo, qué verde. Este año hay aceite para todo el pueblo.")
      return
    end
    if !on?(:bayas)
      h(n, "Mi Arboliva no levanta cabeza. Ni come ni da aceitunas.", "Dicen que se cura con bayas, pero no quiero dejarlo solo.")
      on!(:bayas)
    end
    if BAYAS.any? { |b, c| $bag.quantity(b) < c }
      h(n, "Necesito 5 Bayas Aranja, 3 Meloc, 3 Zreza y 1 Zidra.", "Las venden en el mercadillo de la Renfe.")
      return
    end
    return h(n, "Date prisa, que se me seca.") if !si?(n, "¡Traes todas las bayas! ¿Me las das?")
    return if !da(:bayas_ok, :LIFEORB)
    BAYAS.each { |b, c| $bag.remove(b, c) }
    Pokemon.play_cry(:ARBOLIVA)
    h(n, "¡Mira cómo se las come! ¡Ya tiene otro color!", "Eso que te he dado era de mi abuelo. Úsalo bien.")
  end

  def arboliva
    Pokemon.play_cry(:ARBOLIVA)
    pbMessage(_INTL((on?(:bayas_ok)) ? "Arboliva está frondoso y contento." : "Arboliva está mustio y tiene las hojas caídas."))
  end

  # El mercadillo de la Renfe (Map84)
  def bayas_renfe
    h("Vendedora de bayas", "¡Bayas de la sierra! ¡Recién cogidas!")
    pbPokemonMart([:ORANBERRY, :SITRUSBERRY, :PECHABERRY, :CHERIBERRY, :RAWSTBERRY, :CHESTOBERRY, :ASPEARBERRY, :PERSIMBERRY, :LEPPABERRY])
  end

  INICIALES = [["Chaval de Planta", :TM106], ["Chaval de Fuego", :TM105], ["Chaval de Agua", :TM104]]

  def iniciales(quien)
    n = INICIALES[quien][0]
    if on?(:inicial)
      h(n, ["Planta. No hay más que hablar.", "Fuego. Los demás no lo entendéis.", "Agua. El tiempo me dará la razón."][quien])
      return
    end
    h(n, ["¡El mejor inicial es el de Planta y punto!", "¿Planta? ¡Pero si el de Fuego los quema a todos!", "Sois unos críos. El de Agua siempre acaba ganando."][quien],
      "Llevamos así desde esta mañana. Decide tú.")
    i = elige(n, "¿Cuál es el mejor inicial?", ["El de Planta", "El de Fuego", "El de Agua"])
    return h(n, "¡Mójate, hombre!") if i < 0
    h(INICIALES[i][0], "¡JA! ¿Lo veis? ¡Os lo he dicho!", "Toma, por tener buen gusto.")
    da(:inicial, INICIALES[i][1])
  end

  # Tienda del de las llaves: medallas que hacen falta y precio
  TIENDA = [[0, :QUICKCLAW, 8000], [0, :SCOPELENS, 10_000], [0, :WIDELENS, 10_000], [0, :MUSCLEBAND, 10_000], [0, :WISEGLASSES, 10_000],
            [4, :EXPERTBELT, 15_000], [4, :ROCKYHELMET, 15_000], [4, :LIGHTCLAY, 12_000], [4, :AIRBALLOON, 8000],
            [5, :FOCUSSASH, 15_000], [5, :EVIOLITE, 25_000], [5, :BLACKSLUDGE, 12_000],
            [6, :FLAMEORB, 20_000], [6, :TOXICORB, 20_000], [6, :WEAKNESSPOLICY, 20_000], [6, :ASSAULTVEST, 25_000],
            [7, :LEFTOVERS, 30_000], [7, :HEAVYDUTYBOOTS, 25_000], [7, :LIFEORB, 40_000],
            [8, :CHOICEBAND, 50_000], [8, :CHOICESPECS, 50_000], [8, :CHOICESCARF, 50_000]]

  def llaves
    n = "Señor de las llaves"
    if on?(:llaves_ok)
      if medallas <= pbGet(VAR_TIENDA) && medallas < 8
        h(n, "Estoy pensando en montar una tiendecita aquí, en casa.", "Pásate cuando tengas otra medalla y te la enseño.")
        return
      end
      h(n, "¡Bienvenido a mi tienda! Cuantas más medallas, más género.")
      $game_temp.mart_prices ||= {}
      stock = TIENDA.select { |m, _i, _p| medallas >= m }
      stock.each { |_m, i, p| $game_temp.mart_prices[i] = [p, p / 2] }
      pbPokemonMart(stock.map { |x| x[1] }, nil, true)
    elsif on?(:klefki)
      h(n, "¡Mis llaves! ¡Mis llaves! ¡Ya puedo salir por la puerta!", "Toma, esto te lo has ganado.")
      if da(:llaves_ok, :CHOICESPECS)
        pbSet(VAR_TIENDA, medallas)
        h(n, "Tengo más cosas de estas. Igual monto una tienda y todo.")
      end
    else
      h(n, "¡No encuentro mis llaves! He tenido que entrar por la ventana.", "Fue un Pokémon con forma de llavero. Se las llevó delante de mí.",
        "Lo vieron por última vez en la Casita del Príncipe.")
      on!(:llaves)
    end
  end

  # Klefki, dentro de la Casita del Príncipe (Map122)
  def klefki
    Pokemon.play_cry(:KLEFKI)
    pbMessage(_INTL("¡Un Klefki! Lleva colgadas unas llaves que no son suyas."))
    setBattleRule("outcome", 36)
    WildBattle.start(:KLEFKI, 28)
    return if ![1, 4].include?(pbGet(36))
    pbMEPlay("Key item get")
    pbMessage(_INTL("¡{1} ha recuperado las llaves!", $player.name))
    on!(:klefki)
  end

  def camarera
    h("Camarera", "¡Buenas! ¿Qué te pongo?")
    pbPokemonMart([:FRESHWATER, :SODAPOP, :LEMONADE, :MOOMOOMILK])
  end

  def camarero
    h("Camarero", "¿Qué va a ser, jefe?")
    pbPokemonMart([:FRESHWATER, :SODAPOP, :LEMONADE, :MOOMOOMILK])
  end

  def gafas
    n = "Señora"
    if on?(:gafas)
      h(n, "¡Qué guapo estás con las gafas, hijo!")
      return
    end
    h(n, "Madre mía, cómo pega el sol hoy.", "Toma, hijo, para que te cuides la vista.")
    da(:gafas, :BLACKGLASSES)
  end

  def morovis
    n = "???"
    h(n, "¡Tsaaaaa! ¡Desde Morovi pal mundo entero!")
    da(:rosario, ROSARIO) if ROSARIO && !on?(:rosario)
  end

  def rempalago
    n = "Muchacho"
    h(n, "Oi, muchacho, ¿abéi cuchao el rempalago?")
    da(:rayo, :TM24) if !on?(:rayo)
  end

  def togepi
    n = "???"
    h(n, "¿Has oído a los ángeles batir sus alas?")
    return if on?(:togepi)
    on!(:togepi) if pbAddPokemon(:TOGEPI, 15)
  end

  #-----------------------------------------------------------------------------
  # PLAZA DE LA CONSTITUCIÓN
  #-----------------------------------------------------------------------------
  def ocaso
    n = "Señor"
    if on?(:ocaso)
      h(n, "De noche y en las cuevas, Ocaso Ball. No falla.")
      return
    end
    h(n, "Chico, ¿has probado a capturar Pokémon de noche?", "Suelen salir especies diferentes. Toma estas Poké Balls.")
    h(n, "Son óptimas para atrapar Pokémon por la noche o en cuevas.") if da(:ocaso, :DUSKBALL, 5)
  end

  def repelente
    n = "Chica"
    if on?(:repelente)
      h(n, "¡Otro mosquito! ¡Será cabrón!")
      return
    end
    h(n, "¡Estoy hasta los cojones de los mosquitos!", "Estos repelentes no valen para nada. Toma, te los regalo.")
    return if !da(:repelente, :MAXREPEL, 10)
    h(n, "Bueno, no serán útiles contra los mosquitos...", "Pero si se lo rocías a los moros en las fiestas, es bastante útil.", "¡Jijiji!")
  end

  def verde
    n = "Señor de las apuestas"
    if on?(:gimmi)
      h(n, "¿El bicho no crece? Dale de comer, chaval. Come fichas del casino.", "Lleva cien encima y que suba de nivel. Se las traga TODAS.", "¡TODO AL VERDEEEE!")
      return
    end
    h(n, "Chaval, las apuestas son una mierda.", "O eso diría un perdedor.", "Mira, te voy a dar al Pokémon apuesta por excelencia.",
      "Este hijo de puta traga monedas como mi exmujer. ¡Jajajaja!")
    return if !pbAddPokemon(:GIMMIGHOUL, 20)
    on!(:gimmi)
    h(n, "Cuidado, chaval. El único consejo que te doy: mejor apuesta y no te cases.", "Tienes que estar locked in, ¿me entiendes?", "¡TODO AL VERDEEEE!")
  end

  def izquierda_derecha
    n = "Señor de la barra"
    if on?(:vial)
      h(n, "Siempre a la derecha, chaval. Menos en las rotondas.")
      return
    end
    if !player_has_pokevial?
      h(n, "Te propondría un juego, pero te falta el Curaportátil.")
      return
    end
    i = elige(n, "Escoge, chaval: ¿izquierda o derecha?", ["Izquierda", "Derecha"])
    return if i < 0
    if i == 0
      h(n, "Izquierda. Pues nada, no hay premio.", "Vuelve a intentarlo.")
      return
    end
    h(n, "¡Derecha! Buen ojo. Déjame ese Curaportátil un momento.")
    pbSEPlay("Mining reveal")
    add_new_vial_charge
    on!(:vial)
  end

  PRECIO_CARAMELOS = 100_000

  def gabardina
    n = "Señor con gabardina"
    if on?(:gabardina)
      h(n, "Tú y yo no nos conocemos, chaval.")
      return
    end
    h(n, "Eyyyy, chaval. ¿Quieres algo guapo?", "Mira, si me haces un favor, te doy lo que estoy guardando aquí.", "Digamos que si me das unos 100.000 Pokécuartos, esto es pa ti.")
    return h(n, "Pues circula, que me espantas a la clientela.") if !si?(n, "¿Trato hecho?")
    if $player.money < PRECIO_CARAMELOS
      h(n, "¿Me estás vacilando? Eso no llega ni para el envoltorio.")
      return
    end
    return if !da(:gabardina, :RARECANDY, 10)
    $player.money -= PRECIO_CARAMELOS
    pbSEPlay("Mart buy item")
    h(n, "Un placer. Y si alguien pregunta, son caramelos de menta.")
  end

  def senora_cambio
    h("Señora", (on?(:tepig)) ? "Ahora quiere cambiar el sofá. ¡El sofá!" : "Mi marido está obsesionado con intercambiar Pokémon.")
    h("Señora", "Habla con él.") if !on?(:tepig)
  end

  def tepig
    n = "Señor"
    if on?(:tepig)
      h(n, "Este Vulpix es el mejor cambio de mi vida. Hasta el próximo.")
      return
    end
    return h(n, "Piénsatelo, que es un cambio redondo.") if !si?(n, "Oye, chico, ¿qué te parece si me cambias un Vulpix por este Tepig?")
    i = equipo { |p| !p.egg? && p.species == :VULPIX }
    return h(n, "Pues cuando tengas un Vulpix, aquí estoy.") if !i
    pbStartTrade(i, :TEPIG, nil, n, 0)
    on!(:tepig)
    h(n, "¡Trato hecho! ¡Mira, cariño! ¡Un Vulpix!")
  end

  def sorpresa
    n = "Señor"
    if on?(:sorpresa)
      h(n, "Acuérdate: Sorpresa, solo en el primer turno.")
      return
    end
    h(n, "Chaval, toma, pa ti.")
    h(n, "Esta MT es bastante útil.", "Si la usas en el primer turno, dejas al rival inmóvil en el primer turno.") if da(:sorpresa, :TM103)
  end

  def tendera
    h("Tendera", "¡Hola! Tenemos de todo un poco.")
    pbPokemonMart([:POKEBALL, :GREATBALL, :SUPERPOTION, :ANTIDOTE, :PARALYZEHEAL, :AWAKENING, :REPEL, :ESCAPEROPE])
  end

  #-----------------------------------------------------------------------------
  # CALLE DEL REY Y CALLE DEL GIMNASIO
  #-----------------------------------------------------------------------------
  def respiro
    n = "Señor"
    if on?(:respiro)
      h(n, "Dicen que ahora el líder hasta abre por las mañanas.")
    elsif !$game_switches[6]
      h(n, "Vaya líder tenemos aquí. Solo desatiende sus labores.", "Oye, chaval, si consigues derrotarle, vuelve aquí.", "Te daré una recompensa por derrotarle.")
    else
      h(n, "¿Que le has ganado? ¡Ya era hora de que alguien lo hiciera!", "Lo prometido es deuda. Toma.")
      da(:respiro, :TM51)
    end
  end

  def promesa
    n = "Señor de las gafas de sol"
    if on?(:agua)
      h(n, "¡A por todas, joven promesa!")
      return
    end
    h(n, "¡Eyyy, joven promesa!", "Qué raro se siente decir eso fuera de un gimnasio.",
      "Bueno, al parecer en esta región ya tienen a alguien que se encarga de eso.", "Yo solo te puedo dar esto. Lo hago por costumbre.")
    h(n, "Bueno, suerte con tu camino, joven promesa.") if da(:agua, :FRESHWATER, 5)
  end

  def rocas
    n = "Señor de las rocas"
    if on?(:roca)
      h(n, "Es duro, frío y no habla. ¡Es el compañero perfecto!")
      return
    end
    h(n, "Disculpe, joven. ¿No tendrá en su equipo un Pokémon de tipo Roca?")
    return h(n, "Lo entiendo. A una roca se le coge cariño.") if !si?(n, "¿Le importaría dármelo?")
    i = equipo { |p| !p.egg? && p.hasType?(:ROCK) }
    return h(n, "Si encuentra uno, aquí me tiene.") if !i
    pk = $player.party[i]
    if $player.party.each_with_index.none? { |p, k| k != i && p.able? }
      h(n, "Ese no, que se queda sin nadie que pelee.")
      return
    end
    return h(n, "Tranquilo, sin prisa.") if !si?(n, "¿Me da a #{pk.name}? Mire que no se lo voy a devolver.")
    if pk.item && !$bag.add(pk.item_id)
      h(n, "Quítele el objeto que lleva, que no le cabe en la mochila.")
      return
    end
    pk.item = nil
    return if !da(:roca, :TM71)
    $player.remove_pokemon_at_index(i)
    h(n, "¡Qué dureza! ¡Qué textura! Lo cuidaré como a un hijo.")
  end

  def dominos
    n = "Chaval"
    if on?(:restos)
      h(n, "Oye, ¿eso que te di se podía comer o no?")
      return
    end
    h(n, "Buah, tío, te daría alguna, pero las tengo todas en el túper.", "¡Jajajaja!", "Bueno, te doy esto. No sé si te valdrá. Pensé que era comida.")
    da(:restos, :LEFTOVERS)
  end

  def monasterio
    n = "Señora"
    if $game_switches[202]
      h(n, "¡Qué bonito es nuestro Monasterio! Y ya está abierto.")
    else
      h(n, "¡Qué bonito es nuestro Monasterio! Qué pena que esté cerrado de momento.")
    end
    h(n, "Joven, te recomiendo encarecidamente que visites el Monasterio de El Escorial.", "Es una experiencia única en la vida.", "También dicen que hay bastantes Pokémon raros en los jardines.")
  end

  def okupa
    n = "Recluta"
    if on?(:carbos)
      h(n, "Cierra la puerta al salir, jay, que entra frío.")
      return
    end
    h(n, "¡Klawiii! ¡Qué susto, ah!", "No estoy haciendo nada, jay, te lo prometo. Solo he ocupado la casa.", "Tú no eres poli. Mira, si tú me dejas, te doy esto a cambio.")
    h(n, "Tú no me has visto. Y yo a ti tampoco.") if da(:carbos, :CARBOS, 5)
  end
end
