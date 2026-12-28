#===============================================================================
# Pokémon Escorial - Vecinos de la calle: frases nuevas según avanzas
#
# NO se toca ningún mapa ni ninguna frase de las que ya había: estas salen
# DESPUÉS, y luego se van turnando con la de siempre.
#
#   [MAPA, EVENTO] => { cuándo => "Frase." }     cada "/" es otro cuadro
#     cuándo: un número (medallas), :torneo (ganado el de Abantos),
#             :campeon (Liga ganada) o :lluvia (mientras llueve)
#   Manda lo último que haya pasado. Para quitar una frase, se borra su línea.
#===============================================================================
module EscorialVecinos
  SUCESOS = { :torneo => 278, :campeon => 284 }

  FRASES = {
    # --- La Plaza ---
    [48, 47] => { 3 => "Ha cambiado él la suya. ¿Qué esconde?", 7 => "Ya tengo su contraseña. / Ojalá no la tuviera.",
                  :campeon => "Oye, campeón, tú sí me darías la contraseña. ¿Verdad, cariño?" },
    [48, 46] => { 3 => "Ya las he borrado. / A casi todas.", 7 => "Me ha pillado la de repuesto.",
                  :campeon => "Dile que soy un buen tío. A ti te hace caso." },
    [48, 48] => { 3 => "Mi Adrián dice que te conoce. / Mi Adrián dice muchas cosas.",
                  6 => "Adrián llegó ayer a las siete. / De la mañana del otro día.",
                  8 => "Mi Adrián ya no es tan buen chaval. / ¿Tú tienes madre?",
                  :campeon => "Le he puesto tu foto a Adrián en la nevera. / A ver si aprende." },
    [48, 42] => { 3 => "Sigo con dos. Es una pausa táctica.", 6 => "Seis tú, dos yo. / Pero las mías son de coleccionista.",
                  :campeon => "Dos medallas. Pero con mucha personalidad." },
    [48, 43] => { 2 => "Camarero, he dicho la multa. Digo, la cuenta.", 5 => "Camarero, otra. / Multa no. Bueno, también.",
                  :lluvia => "Camarero, hay agua en mi cerveza." },
    [48, 44] => { 3 => "¿Llevas chaqueta? Que luego refresca.", 6 => "Te veo más delgado. / ¿Quieres un caldo?",
                  :torneo => "Te vi en el torneo. / Grité tanto que me echaron.",
                  :campeon => "Ese es mi niño. Bueno, mío no. / Pero lo digo igual.",
                  :lluvia => "¡Hijo, que te vas a empapar! / Los Pokémon también se resfrían." },
    [48, 45] => { 4 => "(Sigue borracho. Al menos es constante.)", :campeon => "(Te aplaude dormido.)",
                  :lluvia => "(Está borracho y mojado. No parece importarle.)" },

    # --- Los Jardines ---
    [79, 5]  => { 3 => "He encontrado el agujero de la cerveza. / Era arriba.", 6 => "Les he pedido una sin agujero. No hacen." },
    [79, 11] => { 4 => "Los ruidos de abajo han parado. / Eso me da más miedo." },
    [79, 9]  => { 3 => "Mi novio ya no pasa por las puertas.", 6 => "Mi novio y yo lo hemos dejado. / No cabíamos los tres: él, yo y su espalda." },
    [79, 4]  => { 3 => "Ya no la sigo. Me ha bloqueado.", :campeon => "¿Me sigues? Yo te sigo si me sigues." },
    [79, 8]  => { 5 => "Mi padre ha aprendido a poner un emoticono. / Ha sido un fin de semana duro." },

    # --- Hacia el centro ---
    [81, 11] => { 2 => "Otra vez tú. Que esta es mi casa.", 6 => "Venga, pasa. Ah, no, que es broma. Fuera." },
    [81, 10] => { 3 => "Mami ha vuelto. / Sin tabaco.", 6 => "Mami se ha ido a por pan. / Esta vez le he puesto un localizador." },
    [82, 5]  => { 4 => "¿Otra vez aquí, puto vago? / Bueno, con cuatro medallas ya no tan vago." },
    [84, 10] => { 3 => "El tren a Madrid sale cada hora. / Hoy ha decidido que no es su hora.",
                  :lluvia => "Con lluvia el tren va más lento. / Sin lluvia también." },
    [84, 11] => { 3 => "He encontrado el Monasterio. / Era el edificio grande.", 6 => "Llevo aquí un mes. / Ya sé pedir bravas y quejarme.",
                  :campeon => "¡Tú eres el entrenador fuerte! / ¿Me haces una foto? No, a mí solo." },
    [85, 8]  => { 3 => "I found the tapas. / I cannot stand up." },
    [85, 10] => { 4 => "El bus ese no existe. / Lo he esperado dos medallas tuyas." },

    # --- San Lorenzo ---
    [123, 11] => { 3 => "Hoy la he subido dos veces. / La segunda, rodando y hacia abajo.", 6 => "Mis Pokémon suben andando y yo en taxi.",
                   :lluvia => "Con lluvia la cuesta no se sube. / Se bucea." },
    [123, 10] => { 5 => "Se ve todo el valle. / Y desde hoy, a ti llegando tarde a todo." },
    [127, 27] => { 3 => "Ya no tengo gemelos. Tengo mellizos.", 6 => "Me han dicho que hay taxi. / ¿Y me lo dices ahora?" },
    [127, 28] => { 4 => "¡Bayas! ¡Las mejores de la sierra! / Ha llegado competencia. Ahora son las segundas.",
                   :lluvia => "¡Bayas lavadas! ¡Recién lavadas!" },
    [127, 29] => { 4 => "Mi abuelo ha vuelto a hablar de Villanueva. / Ha sido una tarde larga." },
    [127, 30] => { 3 => "Sigo andando. / El Monasterio se ha acercado un poco.", 6 => "He llegado. Estaba cerrado." },
    [127, 26] => { 4 => "He subido el café. / Es que las vistas también suben.", :campeon => "A ti te invito. / Solo al agua, tampoco te flipes." },
    [128, 16] => { 3 => "Ayer vi a dos críos pegarse con un Magikarp. / Eso sí que era un festejo.",
                   7 => "Tú eres el de las medallas. / En mis tiempos se daban por algo.",
                   :campeon => "Campeón. ¿Y para eso tanto ruido? / Anda, siéntate. Cuéntamelo." },
    [128, 17] => { 4 => "¿Mesa para seis? / Los Pokémon pagan aparte.", :lluvia => "La terraza sigue abierta. / Las bravas ahora son sopa." },
    [128, 18] => { 5 => "Subí al campanario. No hay ningún Pokémon. / Hay un señor muy cansado." },
    [128, 19] => { 4 => "Lo he visto. Es enorme. / ¿Y no tienen nada más pequeño?" },
    [128, 15] => { 4 => "Hemos ampliado el horario. / De 9:00 a 9:06.", :campeon => "Señor campeón. Sigue cerrado. / Pero con todo el respeto." },
    [129, 14] => { 5 => "Han quitado una valla. / Han puesto dos." },
    [129, 15] => { 3 => "¿Ganaste a Hernán? / Ya no se oyen aleteos. Se oyen llantos." },
    [130, 11] => { 3 => "Dice Hernán que perdió por el viento. / Hoy no hacía viento." },
    [130, 12] => { 3 => "Ya van siete bocadillos. / Ahora me los piden con lomo." },
    [130, 13] => { 3 => "Hernán ha bajado al bar. / Lleva tres días bajando." },
    [130, 14] => { 5 => "La estatua me ha guiñado un ojo. / Yo ya no paso por ahí de noche." },
    [139, 13] => { 4 => "Más entrenadores. Más ruido. / He empezado a coger cariño a dos." },
    [139, 14] => { 5 => "Siguen restaurando la iglesia. / Empezaron con un cura y van por el tercero." },

    # --- Bajada, toros y Las Pozas ---
    [165, 22] => { 5 => "Han vendido el último huerto. / Ahora es un piso con vistas a otro piso." },
    [165, 23] => { 5 => "La obra va muy bien. / Ya sabemos dónde está la calle.", :campeon => "¿Campeón ya? / Pues la calle sigue igual." },
    [165, 20] => { 5 => "Hoy he pasado por la calle de Juan de Herrera. / La suya es más ancha. No aprendemos." },
    [165, 21] => { 5 => "Bajé al centro comercial. / Subir, ya si eso, mañana." },
    [166, 69] => { 5 => "Comisaría de San Lorenzo. / Lo del corto está archivado. Lo de las velas, no.",
                   :campeon => "Comisaría de San Lorenzo. / El jefe quiere un autógrafo. Es una orden." },
    [167, 41] => { 5 => "¡Melones! ¡Medallas no, que de esas ya vas servido!", :lluvia => "¡Paraguas a cinco! ¡Fruta mojada a cuatro!" },
    [167, 36] => { 5 => "Hoy tampoco hay festejo. / Un Tauros ha venido a preguntar y se ha ido tranquilo." },
    [167, 42] => { 5 => "Hoy he sacado a tres del Machucho. / Uno era yo." },
    [167, 43] => { 5 => "La estación está arriba. / Me he comprado una casa aquí abajo." },
    [168, 27] => { 5 => "La Paca ya está bien. / Dice que el coche está peor.",
                   7 => "¿Te has enterado de lo de Rober? / Yo sí, pero cuéntamelo tú." },
    [168, 24] => { 6 => "Gasolina, café y bocadillos. / Hoy la gasolina sabe mejor que el café." },
    [168, 25] => { 6 => "Me han pisado una flor. / Tengo una lista. Es corta.", :lluvia => "Hoy no riego. / Día libre." },
    [168, 26] => { 6 => "Los sábados ya no bajo. / Una vez entré a por pilas y salí con un sofá." },
    [169, 9]  => { 6 => "¡Ya han abierto! / Y ya no quedan rebajas." },

    # --- El Escorial, barrio y Pueblo del Canal ---
    [179, 34] => { 4 => "La plaza está preciosa. / Dale dos semanas." },
    [179, 35] => { 3 => "La cola de quejas va por el 40. / Tú tienes el 912.", 7 => "Hay una queja sobre ti. / La ha puesto un Diglett." },
    [179, 36] => { 3 => "Dicen que un crío le ganó a Hernán. / Eres tú. Ya lo sabía, quería ver tu cara.",
                   6 => "Lo del Team Magreb ya lo sabía. / Yo lo sé todo. Me siento aquí.",
                   :torneo => "Me ha dicho la fuente que ganaste en Abantos. / La fuente y la Marivi.",
                   :campeon => "Campeón. Ya lo sabía. / Yo siempre lo sé." },
    [179, 38] => { 4 => "Quedan once macetas. / Hemos traído merienda." },
    [237, 7]  => { 6 => "El pozo sigue dando agua. / Ayer dio un Magikarp." },
    [237, 8]  => { 6 => "Hoy había cola en el pozo. / Éramos dos. Una locura." },
    [237, 9]  => { 6 => "Anoche vi luz en las casas de arriba. / No subo ni loco. Sube tú, que tienes medallas." },
    [237, 12] => { 6 => "He vuelto a las ruinas. / He vuelto a volver." },
    [237, 13] => { 6 => "El Murkrow y el espantapájaros ya van en serio. / Le ha presentado a la familia." },
    [239, 9]  => { 4 => "Aquí nunca pasa nada. / Ayer pasó un gato. Todavía se habla de ello.", :campeon => "Aquí nunca pasa nada. / Y ahora vas y pasas tú." },
    [240, 5]  => { 5 => "El chaval alto me ha saludado. / Le he dicho que no cabe en la calle." }
  }

  # Eventos que además dan algo al principio del juego, pero ya lo han dado
  FRASES_FORZADAS = [[48, 44]]

  module_function

  # Lo último que ha pasado y tiene frase
  def momento(f)
    return :lluvia if f[:lluvia] && $game_screen && $game_screen.weather_type == :Rain
    [:campeon, :torneo].each { |k| return k if f[k] && $game_switches[SUCESOS[k]] }
    return f.keys.select { |k| k.is_a?(Integer) && k <= medallas }.max
  end

  # true si ha hablado; si no, el juego sigue con la frase de siempre
  def frase_nueva(mapa, evento)
    # Antes de nada, que te haya dado el Pokégear
    return false if FRASES_FORZADAS.include?([mapa, evento]) && !$player.has_pokegear
    f = FRASES[[mapa, evento]]
    m = momento(f) if f
    return false if !m
    clave = "frase_#{mapa}_#{evento}".to_sym
    return false if e(clave) == m && rand(2) == 0
    e!(clave, m)
    f[m].split(" / ").each { |t| pbMessage(_INTL(t)) }
    return true
  end

  # Mete la pregunta delante de lo que ya decía. Solo en memoria.
  def prepara_frases(mapa, eventos)
    FRASES.each_key do |m, id|
      next if m != mapa || !eventos[id]
      eventos[id].pages.each do |pag|
        next if pag.trigger != 0 || pag.graphic.character_name == ""
        next if !solo_habla?(pag.list) && !FRASES_FORZADAS.include?([m, id])
        pag.list.unshift(RPG::EventCommand.new(111, 0, [12, "EscorialVecinos.frase_nueva(#{m}, #{id})"]),
                         RPG::EventCommand.new(115, 1, []),
                         RPG::EventCommand.new(0, 1, []),
                         RPG::EventCommand.new(412, 0, []))
      end
    end
  end

  # Páginas que solo tienen texto: si dan algo o cambian algo, no se tocan
  def solo_habla?(lista)
    return false if lista.none? { |c| c.code == 101 }
    return lista.all? do |c|
      [0, 101, 401].include?(c.code) || ([355, 655].include?(c.code) && c.parameters[0].to_s.start_with?("NameBox"))
    end
  end
end

class Game_Map
  alias escorial_frases_setup setup unless method_defined?(:escorial_frases_setup)
  def setup(map_id)
    escorial_frases_setup(map_id)
    EscorialVecinos.prepara_frases(map_id, @map.events) if $PokemonGlobal && $player
  end
end
