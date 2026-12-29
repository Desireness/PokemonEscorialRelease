#===============================================================================
# Pokémon Escorial - Vecinos: misiones y servicios
# Cada función es la de un personaje (:hace => :nombre). Si devuelve true, ya
# ha hablado; si no, dice sus frases normales.
#===============================================================================
module EscorialVecinos
  module_function

  #=============================================================================
  # EL ÁLBUM DEL GRUPO: doce cromos y uno secreto
  #=============================================================================
  CROMOS = {
    :charlie   => ["Charlie",       "Fichas jugadas: todas. Fichas ganadas: no consta."],
    :reser     => ["Reser",         "Temas publicados: uno. Veces que lo ha puesto: mil."],
    :edu       => ["Edu",           "Día de pierna: hoy. Y mañana. Y ayer."],
    :rober     => ["Rober",         "Peso con armadura: el doble. Sin armadura: bro."],
    :ralf      => ["Ralf",          "Pantallas en casa: dieciséis. Encendidas: diecisiete."],
    :cachundra => ["Cachundra",     "Lo sabe todo. Menos volver a casa con el pan."],
    :javigeral => ["Javi y Geral",  "Van en el mismo cromo. Nadie ha podido separarlos."],
    :hernan    => ["Hernán",        "Insultos por minuto: récord provincial."],
    :mohsin    => ["Mohsin",        "Velocidad máxima: la de llegar tarde al curro."],
    :duna      => ["Duna",          "Tatuajes hechos: muchos. Clientes despiertos: pocos."],
    :jorge     => ["Jorge",         "Cortos acabados: ninguno. Policías en ellos: todos."],
    :mister    => ["Mister",        "Exámenes de conducir: once. Kebabs: no caben aquí."],
    :omanyte   => ["???",           "Es un Omanyte. El cromo te está mirando a ti."]
  }
  # Pokémon que regala el coleccionista por el álbum completo
  FAVORITOS = [["Charlie", :TORCHIC], ["Edu", :TIMBURR], ["Reser", :TADBULB], ["Rober", :ARON],
               ["Ralf", :CYNDAQUIL], ["Cachundra", :SPINDA], ["Javi", :TOTODILE], ["Hernán", :FLETCHLING],
               ["Mohsin", :STARLY], ["Duna", :PURRLOIN], ["Jorge", :TOXEL], ["Mister", :DIGLETT]]

  def cromos;      return CROMOS.keys.select { |k| e("cromo_#{k}".to_sym) }; end
  def cromo?(k);   return e("cromo_#{k}".to_sym) == true; end

  def cromo(k)
    return if cromo?(k)
    e!("cromo_#{k}".to_sym)
    nombre, detras = CROMOS[k]
    pbMessage(_INTL("\\me[Item get]¡Has conseguido el cromo de {1}!", nombre))
    pbMessage(_INTL("(Detrás pone: «{1}»)", detras))
    n = (cromos - [:omanyte]).length
    pbMessage(_INTL("(Llevas {1} de 12.)", n)) if e(:album) && k != :omanyte
  end

  def coleccionista(f)
    n = f[:nombre]
    if !e(:album)
      charla(f)
      return true if !si?(n, "¿Te doy un álbum y me ayudas a completarlo?")
      e!(:album)
      dice(n, "Son doce cromos del grupo ese que arma tanto jaleo.",
           "Están en casas de vecinos, de fans y de gente que los sufre.",
           "Dicen que hay uno secreto. Yo no lo he visto nunca.")
      return true
    end
    van = (cromos - [:omanyte]).length
    if van >= 6 && !e(:album6)
      dice(n, "¡Seis! Hay gente que lleva años y tiene tres.", "Toma, para gastos de coleccionista.")
      dinero(6000)
      e!(:album6)
      return true
    end
    if van >= 12 && !e(:album12)
      dice(n, "Los doce. LOS DOCE. Espera, que me siento.",
           "Dime de quién eres más fan y te doy su Pokémon.")
      i = elige(n, "¿De quién?", FAVORITOS.map { |x| x[0] } + ["Luego"])
      return dice(n, "Piénsatelo. Esto es más serio que una boda.") if i >= FAVORITOS.length
      e!(:album12) if pbAddPokemon(FAVORITOS[i][1], 20)
      return true
    end
    if cromo?(:omanyte) && !e(:albumsec)
      dice(n, "Ese cromo... Ese cromo no existe.", "Quédate esto. Y no le digas a nadie de dónde ha salido.")
      e!(:albumsec) if pbAddPokemon(:OMANYTE, 20)
      return true
    end
    return dice(n, "Álbum completo. Ya puedo morirme. O empezar otro.") if e(:album12)
    faltan = (CROMOS.keys - cromos - [:omanyte]).map { |k| CROMOS[k][0] }
    dice(n, "Llevas #{van} de doce.")
    dice(n, "Me han dicho que alguien tiene el de #{faltan.sample}.") if !faltan.empty?
    return true
  end

  # Casas donde solo hay que hablar para que te den el cromo (:cromo => :edu)
  def con_cromo(f)
    charla(f)
    cromo(f[:cromo])
    return true
  end

  # El abuelo de la mili: a la quinta visita te da el cromo
  MILI = [["Yo en la mili capturé un Snorlax con una cantimplora."],
          ["¿Te he contado lo de los dos Snorlax de la mili?", "Con la misma cantimplora."],
          ["Eran un Snorlax y un Gyarados. En el mismo charco.", "La cantimplora ya casi no me quedaba."],
          ["Llegó el sargento montado en un Dragonite.", "Y me dijo: «Quillo, déjame la cantimplora»."],
          ["Y entonces Rayquaza me pidió fuego.", "Anda, toma. Eres el único que se ha quedado hasta el final."]]
  def mili(f)
    n = cuenta(:mili)
    if n >= MILI.length
      return dice(f[:nombre], "¿Otra? Es que ya solo me queda la de Arceus.", "Y esa es de mayores.")
    end
    dice(f[:nombre], MILI[n])
    suma(:mili)
    cromo(:javigeral) if cuenta(:mili) == MILI.length
    return true
  end

  # El antiguo dueño del Omanyte
  def omanyte(f)
    charla(f)
    if defined?(EscorialOmanyte) && EscorialOmanyte.activado? && !cromo?(:omanyte)
      dice(nil, "(Le enseñas el número de Omanyte en el Pokégear.)")
      dice(f[:nombre], "¿Tiene móvil? A mí me dijo que no tenía cobertura.", "Llámale. Ponlo en alto.")
      dice(nil, "(Da tono... Ha colgado al oír la respiración.)")
      dice(f[:nombre], "Es él. Reconozco esa forma de colgar.", "Toma, quédate esto. A mí me hace daño mirarlo.")
      cromo(:omanyte)
    end
    return true
  end

  #=============================================================================
  # DE UNA CROQUETA A UNA MEGAPIEDRA: cadena de cambios
  # Lo que llevas encima en cada paso:
  #=============================================================================
  TRUEQUE = ["nada", "una croqueta", "un subrayador", "un libro firmado", "una silla coja",
             "seis tornillos", "un casco de obra", "un capote", "una foto movida", "nada"]

  # Devuelve true si hoy tocaba este cambio y se ha hecho
  def cambia(f, paso, antes, despues)
    return false if cuenta(:trueque) != paso
    charla(f)
    dice(f[:nombre], antes)
    return true if !si?(f[:nombre], "¿Hacemos el cambio?")
    e!(:trueque, paso + 1)
    pbMessage(_INTL("\\me[Item get]Has cambiado {1} por {2}.", TRUEQUE[paso], TRUEQUE[paso + 1]))
    dice(f[:nombre], despues)
    return true
  end

  def croqueta(f)
    n = f[:nombre]
    charla(f)
    if cuenta(:trueque) == 0
      e!(:trueque, 1)
      pbMessage(_INTL("\\me[Item get]¡Has recibido una croqueta!"))
      dice(n, "Y no te la comas ya, que quema.", "Dásela a alguien que lleve mala cara. Funciona siempre.")
    elsif si?(n, "¿Te sientas a comer un rato?")
      $player.heal_party
      pbMEPlay("Pkmn healing") rescue nil
      dice(nil, "(Comes tú y come tu equipo. Estáis como nuevos.)")
      dice(n, "Y te vas sin repetir. Qué poco comes, hijo.")
    end
    return true
  end

  #=============================================================================
  # EL RUMOR: crece con cada vecino al que se lo oyes, dé igual el orden
  #=============================================================================
  RUMOR = [["Que me han dicho que le has ganado a Edu.", "> Pues sí.", "¡Lo sabía! Esto lo cuento."],
           ["¿Tú eres el que hizo llorar a Edu?", "> ¿Llorar? No lloró.", "Eso dicen todos los que hacen llorar."],
           ["Pobre Edu. Lo de irse del país ha sido muy fuerte.", "> Si le vi ayer.", "Claro, despidiéndose."],
           ["Oye, me han dicho que tú eres primo de Edu.", "> ¿Quién dice eso?", "Tu tía."],
           ["¡Anda, Edu! ¡Qué cambiado estás!", "> Que yo no soy Edu.", "Y qué humilde te has vuelto."],
           ["¡EDU! ¡EDU! ¡UNA FOTO!", "> ...", "Firma aquí. Pon «Edu», que se entienda."]]
  def rumor(f)
    charla(f)
    return oye_rumor(f)
  end

  def oye_rumor(f)
    ya = (e(:rumor_en) || [])
    return true if medallas < 1 || ya.include?(f[:clave]) || ya.length >= RUMOR.length
    dice(f[:nombre], RUMOR[ya.length])
    e!(:rumor_en, ya + [f[:clave]])
    return true
  end

  #=============================================================================
  # DILE A MI HERMANA
  #=============================================================================
  HERMANAS = [
    [:arriba, ["Dile a mi hermana que no le hablo.", "Y que baje a cenar."]],
    [:abajo,  ["¿Que no me habla? Pues dile que yo tampoco.", "Y que qué hay de cenar."]],
    [:arriba, ["Lentejas. Dile que lentejas. Y que las hago por mí."]],
    [:abajo,  ["Dile que las suyas saben a zapato.", "Y que lo del Magikarp en 1994 no se me olvida."]],
    [:arriba, ["¡El Magikarp era MÍO! Dile que era mío.", "¡Y que solo lo dejé caer un poco!"]],
    [:abajo,  ["¿Un poco? ¡Lo dejó caer por un puente!", "Un momento. ¿Eso que huele son las lentejas?"]],
    [:arriba, ["¡LAS LENTEJAS! ¡QUE SE QUEMAN!", "¡Dile que baje! ¡Dile que baje YA!"]]
  ]
  # La de abajo manda recados arriba y al revés
  def hermana_abajo(f); return hermana(f, :arriba); end
  def hermana_arriba(f); return hermana(f, :abajo); end

  def hermana(f, hacia)
    n = cuenta(:hermanas)
    if n >= HERMANAS.length
      if hacia == :abajo && !e(:lentejas)
        dice(f[:nombre], "¿Que se queman? ¡Ay, madre, que bajo!", "Oye. Hacía treinta años que no me gritaba así.",
             "Toma, lentejas para el camino. De las de ayer.")
        e!(:lentejas) if da(:HYPERPOTION, 3)
        return true
      end
      return dice(f[:nombre], (hacia == :abajo) ? "Cenamos juntas. Sin hablarnos, pero juntas." :
                                                  "Se le quemaron. Las mejores lentejas en treinta años.")
    end
    destino, frase = HERMANAS[n]
    return charla(f) if n == 0 && destino != hacia
    if destino == hacia
      dice(f[:nombre], frase)
      e!(:hermanas, n + 1)
    else
      dice(f[:nombre], "¿Qué miras? El recado es para la otra. Venga, escaleras.")
    end
    return true
  end

  #=============================================================================
  # LIBROS SIN DEVOLVER
  #=============================================================================
  def bibliotecaria(f)
    return true if cambia(f, 3, ["¿Eso es un libro? ¿FIRMADO? Dámelo.", "Yo te doy una silla. Está coja, como el sistema."],
                          "Por fin un libro que vuelve a casa.")
    n = f[:nombre]
    if e(:libros_ok)
      return dice(n, "He dormido ocho horas. Seguidas.", "No sabía que las mañanas tuvieran color.")
    end
    if !e(:libros)
      charla(f)
      return true if !si?(n, "¿Me ayudas a buscarlos?")
      e!(:libros)
      return dice(n, "Uno lo tienen por Las dos calles. El otro, también.", "El tercero se fue a San Lorenzo. Cuesta arriba.")
    end
    van = [:libro1, :libro2, :libro3].count { |k| e(k) }
    if van < 3
      return dice(n, "Llevas #{van} de tres.", "Sigo sin dormir. Pero con esperanza.")
    end
    dice(n, "Los tres. Desde 1987. La multa sale a 214.000.", "> ¿Perdón?", "A ti no. A ellos. Toma, esto es tuyo.")
    e!(:libros_ok) if da(:TM29)
    return true
  end

  def libro(k, *frases)
    return false if !e(:libros) || e(k)
    dice(nil, frases)
    e!(k)
    pbMessage(_INTL("\\me[Item get]¡Has recuperado un libro de la biblioteca!"))
    return true
  end

  def nota_yusef(f)
    charla(f)
    libro(:libro1, "(Debajo de la nota hay un libro de la biblioteca.)", "(Va de Pokémon legendarios. Está todo subrayado.)")
    return true
  end

  def papel_de_plata(f)
    charla(f)
    if e(:libros) && !e(:libro2)
      dice(f[:nombre], "¿El libro? Lo tengo tapando la ventana.", "Llévatelo. Pongo una lasaña, que aísla más.")
      libro(:libro2, "(Huele a lasaña.)")
    end
    return true
  end

  def escritor(f)
    n = f[:nombre]
    if cuenta(:trueque) == 2
      return cambia(f, 2, ["¿Eso es un subrayador? El mío murió en el capítulo tres.", "Te doy uno de mis libros. Firmado y todo."],
                    "«Y así fue como cambió un boli por literatura.»")
    end
    horas = ($stats.play_time / 3600).to_i
    charla(f)
    dice(n, "«Llevaba #{horas} horas dando vueltas. Y no se había duchado.»") if horas > 0
    if e(:libros) && !e(:libro3)
      dice(n, "¿La biblioteca? Ah. Sí. Es que me documentaba.")
      libro(:libro3, "(En la última página pone «devolver antes de 1988».)")
    end
    return true
  end

  #=============================================================================
  # UNO CONTRA UNO: un combate por medalla con el abuelo del ajedrez
  #=============================================================================
  AJEDREZ = [:MAROWAK, :ESCAVALIER, :BRONZONG, :AEGISLASH, :SLOWKING]
  def ajedrez(f)
    n = f[:nombre]
    k = cuenta(:ajedrez)
    if k >= AJEDREZ.length
      return dice(n, "Jaque mate. Lo ha dicho él, ¿eh? Yo no.", "Ahora le toca mover otra vez. Vuelve en marzo.")
    end
    if e(:ajedrez_med) && e(:ajedrez_med) >= medallas
      return dice(n, "Una por medalla, que luego me acelero.", "Vuelve cuando tengas otra.")
    end
    charla(f)
    dice(n, "Un Pokémon tú y un Pokémon yo. Sin cambios.") if k == 0
    dice(n, "¡Silencio! ¡El Slowking va a mover!", "¡Juega ÉL!") if k == AJEDREZ.length - 1
    return true if !si?(n, "¿Una partida?")
    mio = del_equipo { |p| p.able? }
    return dice(n, "Sin prisa. Aquí nadie la tiene.") if !mio
    if solo_con(mio) { combate(:GAMBLER, n, [[AJEDREZ[k], nivel]], "Me lo has comido. Bien jugado.") }
      suma(:ajedrez)
      e!(:ajedrez_med, medallas)
      if cuenta(:ajedrez) == AJEDREZ.length
        dice(n, "Ha perdido. Pero ha movido. ¡Ha MOVIDO!", "Toma. Es la piedra que usaba de rey.")
        da(:KINGSROCK)
      else
        dice(n, "Muy bien. Toma, para la siguiente.")
        da(:RARECANDY)
      end
    else
      dice(n, "Tablas no, chaval. Has perdido.", "Vuelve cuando quieras, que este no se mueve.")
    end
    return true
  end

  # Combate usando solo ese Pokémon. El equipo vuelve a estar igual después
  def solo_con(pkmn)
    equipo = $player.party
    $player.party = [pkmn]
    return yield
  ensure
    $player.party = equipo
  end

  #=============================================================================
  # EL ESCONDITE
  #=============================================================================
  NINOS = [:nino1, :nino2, :nino3, :nino4, :nino5]
  def contador(f)
    n = f[:nombre]
    return dice(n, "¡Me toca esconderme! Ya verás qué sitio.", "Tú cuenta hasta mil.") if e(:escondite_ok)
    if !e(:escondite)
      charla(f)
      return true if !si?(n, "¿Los buscas tú?")
      e!(:escondite)
      return dice(n, "Son cinco. Están por el pueblo.", "Uno siempre se va a sitios con muertos. Cosas suyas.")
    end
    van = NINOS.count { |k| e(k) }
    return dice(n, "Te faltan #{5 - van}. Yo sigo contando, por si acaso.") if van < 5
    dice(n, "¡Los cinco! ¡Y yo iba por el doscientos!", "Toma, era para el que ganara. Has ganado tú.")
    e!(:escondite_ok) if da(:REAPERCLOTH)
    return true
  end

  def nino(f)
    charla(f)
    e!(f[:clave])
    pbSEPlay("GUI party switch")
    se_va(f[:clave])
    pbMessage(_INTL("(Has encontrado a {1} de 5.)", NINOS.count { |k| e(k) }))
    return true
  end

  #=============================================================================
  # SEIS PERROS SUELTOS: cada uno se fía de una cosa distinta
  #=============================================================================
  PERROS = {
    # clave => [especie, opciones, la buena, si aciertas, si fallas]
    :snubbull  => [:SNUBBULL,  ["Decirle que está guapo", "Decirle que el rosa le pega", "Reñirle"], 0,
                   "(Se pone contento. Hacía meses que no se lo decían.)", "(Se tapa la cara con las patas.)"],
    :yamper    => [:YAMPER,    ["Quedarte quieto", "Echar a correr", "Silbar"], 1,
                   "(Sale corriendo detrás de ti. Has ganado. Más o menos.)", "(Bosteza. Quiere que corras.)"],
    :rockruff  => [:ROCKRUFF,  ["Tirarle un palo", "Tirarle una piedra", "Darle la pata"], 2,
                   "(Te da la pata él a ti. Parece un acuerdo.)", "(Se la come. Le ha gustado.)"],
    :houndour  => [:HOUNDOUR,  ["Hablarle bajito", "Gritarle", "Enseñarle los dientes"], 0,
                   "(Se acerca. Solo quería que alguien no gritara.)", "(Gruñe. En un cementerio impresiona más.)"],
    :lillipup  => [:LILLIPUP,  ["Perseguirlo", "Hacerte el dormido", "Llamarlo Toby"], 1,
                   "(Te lame la cara. Ya eres suyo.)", "(Da tres vueltas y te mira. Es más rápido que tú.)"],
    :growlithe => [:GROWLITHE, ["Decirle que vuelva al trabajo", "Enseñarle una placa", "Darle el día libre"], 2,
                   "(Es un perro policía. Lleva seis años sin vacaciones.)", "(Se hace el sueco.)"]
  }
  def veterinaria(f)
    n = f[:nombre]
    if e(:perros_ok)
      return dice(n, "Duermen todos en el mismo rincón.", "Hay quinientas viviendas libres, pero les da igual.")
    end
    if !e(:perros)
      charla(f)
      dice(n, "Se me han escapado los seis.", "Y con cada uno hay que hacer una cosa distinta.")
      return true if !si?(n, "¿Me echas una mano?")
      e!(:perros)
      return dice(n, "Uno en la calle de Los Jardines y otro en la RENFE.", "Otro en la Herrería, otro en las Afueras...",
                  "Uno en el cementerio, que es muy suyo.", "Y el policía, en la Bajada. No quiere volver a trabajar.")
    end
    van = PERROS.keys.count { |k| e(k) }
    return dice(n, "Han vuelto #{van} de seis.", "Yo sigo haciendo sándwiches. No sé para quién.") if van < 6
    dice(n, "¡Los seis! Mira cómo mueven el rabo.", "Me falta uno que les haga de padre. ¿Te quedas con alguno?")
    i = elige(n, "¿Con cuál?", PERROS.values.map { |x| GameData::Species.get(x[0]).name } + ["Luego"])
    return dice(n, "Tú piénsatelo. Ellos ya han elegido.") if i >= PERROS.length
    e!(:perros_ok) if pbAddPokemon(PERROS.values[i][0], [nivel, 25].min)
    return true
  end

  def perro(f)
    _sp, opciones, buena, bien, mal = PERROS[f[:clave]]
    Pokemon.play_cry(PERROS[f[:clave]][0]) rescue nil
    dice(nil, f[:frases])
    if elige(nil, "¿Qué haces?", opciones) != buena
      return dice(nil, mal)
    end
    dice(nil, bien)
    e!(f[:clave])
    se_va(f[:clave])
    pbMessage(_INTL("(Se ha ido él solo al granero. Llevas {1} de 6.)", PERROS.keys.count { |k| e(k) }))
    return true
  end

  #=============================================================================
  # LOS SIN GARAJE
  #=============================================================================
  def cantante(f)
    n = f[:nombre]
    if e(:grupo_ok)
      return dice(n, "Tenemos primer concierto. En mi salón.", "Aforo: el bajista.")
    end
    if !e(:grupo)
      charla(f)
      return true if !si?(n, "¿Nos ayudas a buscar gente?")
      e!(:grupo)
      return dice(n, "Falta una guitarra, un batería y un altavoz.", "El bajo... el bajo ya lo miraremos.")
    end
    falta = { :guitarra => "la guitarra", :bateria => "el batería", :altavoz => "el altavoz" }.reject { |k, _t| e(k) }
    return dice(n, "Nos falta #{falta.values.join(' y ')}.", "Y el bajo. Siempre falta el bajo.") if !falta.empty?
    if !e(:bajista)
      return dice(n, "¡Está todo! Solo falta el bajo.", "¿Arriba? Arriba no hay nadie. Bueno, sube a ver.")
    end
    dice(n, "¿Que ha estado AHÍ ARRIBA todo el rato?", "Da igual. ¡Uno, dos, tres, cuatro!",
         "(Suena fatal. Pero suenan juntos.)", "Toma, tu parte de las ganancias. Es toda.")
    dinero(4000)
    e!(:grupo_ok) if da(:METRONOME)
    return true
  end

  def bajista(f)
    if e(:grupo) && [:guitarra, :bateria, :altavoz].all? { |k| e(k) } && !e(:bajista)
      dice(f[:nombre], "¿Me buscaban? Si llevo aquí desde el primer ensayo.", "Me dijeron «espera arriba». En 2019.",
           "Vale, bajo. ¿Lo pillas? Bajo.")
      e!(:bajista)
      return true
    end
    return charla(f)
  end

  def opositora(f)
    n = f[:nombre]
    if cuenta(:trueque) == 1
      return cambia(f, 1, ["¿Eso es comida? ¿Comida DE VERDAD?", "Te doy mi subrayador. Me da igual. Todo es amarillo."],
                    "(Se la come sin respirar.) Tema 85: la felicidad.")
    end
    if e(:grupo) && !e(:guitarra)
      dice(n, "¿La guitarra? Llévatela. Si la toco una vez más, suspendo.")
      e!(:guitarra)
      pbMessage(_INTL("\\me[Item get]¡Te llevas la guitarra!"))
      return true
    end
    return charla(f)
  end

  def madre_diez(f)
    if e(:grupo) && !e(:bateria)
      dice(f[:nombre], "¿Un batería? ¿Que se lleve los golpes A OTRA CASA?", "¡OCHO! ¡Coge las cacerolas, que tienes trabajo!")
      e!(:bateria)
      return true
    end
    return rumor(f)
  end

  def dj(f)
    if e(:grupo) && !e(:altavoz)
      dice(f[:nombre], "¿Un grupo nuevo? ¿Sin autotune?", "Tomad mi altavoz. Con él vacié la discoteca en el 98.")
      e!(:altavoz)
      pbMessage(_INTL("\\me[Item get]¡Te llevas el altavoz!"))
      return true
    end
    return con_cromo(f)
  end

  #=============================================================================
  # VUELVA USTED MAÑANA
  #=============================================================================
  def funcionario(f)
    n = f[:nombre]
    case cuenta(:ventanilla)
    when 0
      charla(f)
      return true if !si?(n, "¿Viene a por el permiso de pesca?")
      e!(:ventanilla, 1)
      dice(n, "Impreso A. Que se lo selle el presidente de la comunidad.", "Calle de en medio. Y que no sea lunes.")
    when 1, 2, 3
      dice(n, "Sin el sello no hay permiso. Sin permiso no hay sello.", "No, no sé lo que he dicho. Pero está en vigor.")
    when 4
      dice(n, "Sellado, fotocopiado y con copia de la fotocopia.", "Me ha emocionado. En serio. Esto ya no se ve.",
           "Tome su permiso. Y una caña, que el permiso solo no pesca.")
      e!(:ventanilla, 5) if da(:GOODROD)
    else
      dice(n, "Son las 14:01. Pero para usted, las 13:59.")
    end
    return true
  end

  def presidente(f)
    n = f[:nombre]
    case cuenta(:ventanilla)
    when 1
      charla(f)
      e!(:ventanilla, 2)
      dice(n, "¿Un sello? Para eso necesito fotocopia del impreso A.", "La fotocopiadora está en el centro cultural.")
    when 2
      dice(n, "La fotocopia. Centro cultural. Las Afueras.")
    when 3
      e!(:ventanilla, 4)
      dice(n, "¡PUNTO DOS! ¡SE APRUEBA EL SELLO! ¿Votos en contra?", "(Nadie.)", "¡SELLADO! ¡Llévaselo al funcionario!")
    else
      return rumor(f)
    end
    return true
  end

  def monitora(f)
    if cuenta(:ventanilla) == 2
      dice(f[:nombre], "¿Fotocopia? Claro. Pero aquí todo se paga con zumba.", "¡Y uno! ¡Y dos! ¡Y esa cadera!",
           "(Diez minutos después, tienes la fotocopia y agujetas.)")
      e!(:ventanilla, 3)
      return true
    end
    return charla(f)
  end

  #=============================================================================
  # EL APAGÓN
  #=============================================================================
  def apagon_chaval(f)
    n = f[:nombre]
    if e(:apagon_ok)
      # El Catálogo Rotom, después de ganar a Hernán (Raúl)
      if !e(:catalogo)
        if !$game_switches[6]
          return dice(n, "Ya guardo cada cinco minutos.", "He pedido un catálogo para tu Rotom. El de Correos no llega.",
                      "Vuelve cuando le hayas ganado al piloto, a Hernán.")
        end
        dice(n, "¡Ha llegado el catálogo! Lo traía un avión.", "Salen neveras, hornos, lavadoras... Tu Rotom se mete en lo que elijas.")
        e!(:catalogo) if da(:ROTOMCATALOG)
        return true
      end
      return dice(n, "Ya guardo cada cinco minutos.", "Y cuando parpadea la luz, lloro.")
    end
    if e(:rotom)
      dice(n, "¡LUZ! ¡HAY LUZ! ¿Qué era?", "> Un Rotom metido en una lavadora.", "Ah. Lo normal.",
           "Toma. Es el cable que sobraba. No sé qué es, pero mola.")
      e!(:apagon_ok) if da(:LINKINGCORD)
      return true
    end
    charla(f)
    if !e(:apagon)
      dice(n, "Del enchufe sale un cable que no es mío.", "Va hacia la casa roja de las Afueras. ¿Vas tú? Yo soy de interior.")
      e!(:apagon)
    end
    return true
  end

  def paraguas(f)
    return dice(f[:nombre], "Ya no llueve en el salón. Lo echo de menos.", "El paraguas me quedaba bien.") if e(:rotom)
    charla(f)
    dice(f[:nombre], "Sube tú, que a mí me da calambre.") if e(:apagon)
    return true
  end

  def rotom(f)
    dice(nil, "(Hay una lavadora. Aquí no debería haber una lavadora.)", "(Se enciende sola. Y se ríe.)")
    Pokemon.play_cry(:ROTOM) rescue nil
    r = salvaje(:ROTOM, nivel)
    if r == 2
      dice(nil, "(El Rotom sigue centrifugando. Te ha ganado una lavadora.)")
      return true
    end
    return true if r == 3   # huir: sigue ahí
    if !e(:rotom)
      e!(:rotom)
      e!(:apagon)
      dice(nil, "(Vuelve la luz en medio pueblo. Se oye a un chaval gritar.)")
    end
    # Hasta que no lo captures, no se va
    if $player.owned?(:ROTOM)
      se_va(f[:clave])
    else
      dice(nil, "(La lavadora sigue aquí. Quiere la revancha.)")
    end
    return true
  end

  #=============================================================================
  # SIGUE A LA MISDREAVUS (solo de noche; una vez empezada, a cualquier hora)
  #=============================================================================
  def viuda(f)
    if e(:fantasma_ok)
      return dice(f[:nombre], "Le ha dejado flores. Todos estos años, era ella.", "Ay, qué par. Y yo sin enterarme.")
    end
    charla(f)
    dice(f[:nombre], "Por las noches sale una Misdreavus de la iglesia.", "Se gira, como si quisiera que alguien la siguiera.",
         "Yo ya no estoy para esos trotes. Pero tú...")
    e!(:viuda)
    return true
  end

  def fantasma(f)
    paso = f[:paso]
    Pokemon.play_cry(:MISDREAVUS) rescue nil
    dice(nil, f[:frases])
    if f[:ultimo]
      dice(nil, "(Es la tumba del marido de la viuda. «Aquí sigue sentado».)", "(La Misdreavus te mira. Ya no quiere estar sola.)")
      return true if !pbAddPokemon(:MISDREAVUS, [nivel - 2, 5].max)
      e!(:fantasma_ok)
    end
    e!(:fantasma, paso + 1)
    se_va(f[:clave])
    return true
  end

  #=============================================================================
  # SAN LORENZO
  #=============================================================================
  # El autógrafo de Hernán: se pide hablándole en su gimnasio después de ganarle
  def fans(f)
    n = f[:nombre]
    if e(:autografo_ok)
      return dice(n, "Lo hemos enmarcado. Mi madre no nos deja colgarlo.", "Dice que qué lenguaje es ese.")
    end
    if e(:autografo) == :firmado
      dice(n, "¡LA SERVILLETA! ¿Qué pone?", "(Lo leen las tres a la vez. Se hace un silencio.)", "Es PRECIOSO.",
           "Ha insultado a las tres por separado. ¡Se ha acordado!")
      e!(:autografo_ok) if da(:PRETTYFEATHER, 5)
      cromo(:hernan)
      return true
    end
    charla(f)
    if !e(:autografo)
      return true if !si?(n, "¿Nos consigues un autógrafo?")
      e!(:autografo, :pedido)
    end
    return dice(n, "Está siempre en su gimnasio. ¡Que ponga los tres nombres!")
  end

  def firma_hernan
    dice(nil, "(Le pides un autógrafo para tres fans.)", "(Hernán firma en una servilleta, muy concentrado.)",
         "(No se puede leer en voz alta. Hay menores.)")
    e!(:autografo, :firmado)
    pbMessage(_INTL("\\me[Item get]¡Has conseguido el autógrafo de Hernán!"))
  end

  def fregadero(f)
    n = f[:nombre]
    if e(:muk)
      return dice(n, "Ya no hay Muk. Los platos sí. Le toca a él.", "(Los tres se señalan entre ellos.)")
    end
    charla(f)
    return true if !si?(n, "¿Puedes hablar tú con él?")
    dice(nil, "(Del fregadero sale una mano. Lleva un tenedor.)")
    r = salvaje(:MUK, nivel)
    return dice(n, "Nos ha pedido la contraseña otra vez. Vuelve, porfa.") if r == 2
    e!(:muk)
    dice(n, "¡Increíble! Toma, estaba pegado al plato de abajo.")
    da(:BLACKSLUDGE)
    return true
  end

  MENU = [["De primero, ensalada.",       "Primer plato",  [[:LILLIGANT, 0], [:BELLOSSOM, 0]], "Fresquita."],
          ["De segundo, chuletón.",       "Segundo plato", [[:TAUROS, 1], [:EMBOAR, 0]],       "Al punto."],
          ["De postre, helado y tarta.",  "Postre",        [[:VANILLUXE, 1], [:ALCREMIE, 1]],  "Con nata."]]
  def camarero(f)
    n = f[:nombre]
    if e(:menu)
      return dice(n, "¿Mesa para uno? Hoy no hay menú.", "El cocinero sigue llorando. De orgullo, dice.")
    end
    charla(f)
    dice(n, "Son tres platos seguidos. Entre plato y plato no se cura.")
    return true if !si?(n, "¿Le tomo nota?")
    MENU.each do |anuncio, plato, equipo, al_perder|
      dice(n, anuncio)
      if !combate(:GENTLEMAN, plato, equipo.map { |sp, mas| [sp, nivel(mas)] }, al_perder)
        return dice(n, "¿No puede más? Se lo pongo para llevar.", "Vuelva cuando tenga hambre.")
      end
    end
    dice(n, "Se lo ha comido TODO.", "Tenga. Esto es lo que ha sobrado.")
    e!(:menu) if da(:LEFTOVERS)
    return true
  end

  # Hipnotizador: te debe el dinero hasta que le ganas
  def hipnotizador(f)
    n = f[:nombre]
    if e(:hipno_ok)
      dice(n, "Ya no me sale. Desde que perdí, me duermo yo.")
      cromo(:rober)
      return true
    end
    if cuenta(:hipno) == 0 || !si?(n, "¿Y si combatimos y se me pasa la tontería?")
      charla(f)
      quita = [500, $player.money].min
      $player.money -= quita
      suma(:hipno, quita)
      return true
    end
    if combate(:PSYCHIC_M, n, [[:HYPNO, nivel], [:MUSHARNA, nivel(1)]], "Tres, dos, uno... despierta.")
      dice(n, "Vale, vale. Toma lo tuyo. Era broma. Casi todo.")
      dinero(cuenta(:hipno) + 1000)
      dice(n, "Y esto se lo dejó aquí un chico grande. Decía «bro».")
      cromo(:rober)
      e!(:hipno_ok)
    else
      dice(n, "Cuando chasquee los dedos, no te acordarás de esto.")
    end
    return true
  end

  # El telediario cambia con las medallas
  TELE = [["«Un joven sin identificar entra en casas ajenas y nadie dice nada.»"],
          ["«Edu, desaparecido. Edu, desde el gimnasio: "+"no estoy desaparecido.»"],
          ["«Dos líderes caen a la vez. Se investiga si iban en el mismo coche.»"],
          ["«Hernán pierde. La subtituladora pide la baja.»"],
          ["«Desalojado de la biblioteca un grupo de lectores muy ruidosos.»"],
          ["«Estreno local: una película en la que la policía actúa muy bien.»"],
          ["«El Corte Inglés busca empleado. El último duró una jornada.»"],
          ["«Ruidos de armadura en el Monasterio. Los monjes: "+"será el viento.»"],
          ["«Récord del pueblo: ocho medallas. El pan sigue sin aparecer.»"]]
  def tele(f)
    charla(f) if !e("visto_#{f[:clave]}".to_sym)
    dice("Telediario", TELE[[medallas, 8].min])
    return oye_rumor(f)
  end

  VIDENTE = { 0 => ["Veo pan. Mucho pan.", "Y a una mujer muy enfadada."],
              4 => ["Veo a alguien gritando «¡ACCIÓN!».", "Y a mucha gente corriendo. No es parte de la película."],
              5 => ["Veo una nevera. Muy grande.", "Lleva abrigo."],
              6 => ["Veo una armadura entre tumbas.", "Dice «bro». Las armaduras no dicen «bro»."],
              7 => ["Veo cartas, fichas y una libreta.", "En la libreta ganaba él."],
              8 => ["Ya no veo nada. Me he quedado sin batería.", "La bola es de las baratas."] }
  def vidente(f)
    dice(f[:nombre], "Siéntate. No me digas tu nombre, que ya lo veo.", "...¿Edu?") if !e(:vidente)
    e!(:vidente)
    dice(f[:nombre], VIDENTE.select { |m, _t| medallas >= m }.max_by { |m, _t| m }[1])
    return true
  end

  HOROSCOPO = [["Tauros: hoy, cuidado con los Tauros.", nil],
               ["Meowth: encontrarás dinero donde menos lo esperes.", 600],
               ["Snorlax: día perfecto para no hacer nada.", :cura],
               ["Magikarp: tu esfuerzo de hoy no servirá. Mañana tampoco.", nil],
               ["Chansey: alguien te hará un regalo. Soy yo. Es esto.", :FRESHWATER],
               ["Psyduck: te dolerá la cabeza. Bebe agua.", :SODAPOP],
               ["Unown: el destino te enviará una señal. No la entenderás.", nil]]
  def horoscopo(f)
    n = f[:nombre]
    return dice(n, "Uno al día. El destino también tiene horario.") if hoy?(:horoscopo)
    charla(f)
    return true if !si?(n, "¿Le echamos un ojo a tu día por 200 ₽?")
    return dice(n, "Los astros dicen que no llevas dinero.") if !paga(200)
    hoy!(:horoscopo)
    texto, premio = HOROSCOPO.sample
    dice(n, texto)
    case premio
    when Integer then dinero(premio)
    when :cura   then $player.heal_party; dice(nil, "(Te entra una siesta. El equipo está como nuevo.)")
    when Symbol  then da(premio)
    end
    return true
  end

  #-----------------------------------------------------------------------------
  # El récord de los recreativos: pulsar la flecha que sale, cada vez más rápido
  #-----------------------------------------------------------------------------
  FLECHAS = [["ARRIBA", :UP], ["ABAJO", :DOWN], ["IZQUIERDA", :LEFT], ["DERECHA", :RIGHT]]
  RECORD  = 14
  def recreativos(f)
    n = f[:nombre]
    if e(:record) && !e(:primo) && !hoy?(:record_dia)
      dice(n, "Ha venido el del récord. Ha visto tu nombre y se ha ido.", "Y ha mandado a su primo. Tiene once años. Suerte.")
      if combate(:YOUNGSTER, "Primo del récord", [[:MAGNETON, nivel], [:PORYGON2, nivel(1)], [:ELECTRODE, nivel]],
                 "¡LAG! ¡HA SIDO LAG!")
        dice("Primo del récord", "Se lo voy a decir a mi primo.", "Toma. Me ha dicho que si perdía te diera esto.")
        e!(:primo) if da(:UPGRADE)
      else
        dice("Primo del récord", "Récord recuperado. Bueno, el de caer mal.")
      end
      return true
    end
    charla(f)
    return true if !si?(n, "Son 100 ₽ la partida. ¿Juegas?")
    return dice(n, "Sin moneda no hay partida.") if !paga(100)
    dice(n, "Pulsa la flecha que salga. A cada acierto, más rápido.")
    puntos = maquina
    dice(nil, "(Has hecho #{puntos} puntos. El récord son #{RECORD}.)")
    if puntos > RECORD && !e(:record)
      dice(n, "¡LO HAS BATIDO! ¡Llevaba ahí desde que abrí!", "Toma. Y vuelve mañana, que esto va a traer cola.")
      e!(:record)
      hoy!(:record_dia)
      da(:FICHA, 3)
    elsif puntos > RECORD
      dice(n, "Otra vez. Voy a tener que cambiar la máquina.")
    else
      dice(n, "Casi. Bueno, casi no. Pero lo has intentado.")
    end
    return true
  end

  def maquina
    vista = Viewport.new(0, 0, Graphics.width, Graphics.height)
    vista.z = 99999
    caja = BitmapSprite.new(320, 120, vista)
    caja.x = (Graphics.width - 320) / 2
    caja.y = 96
    puntos = 0
    limite = 1.3
    fin = false
    until fin
      nombre, tecla = FLECHAS.sample
      caja.bitmap.clear
      caja.bitmap.fill_rect(0, 0, 320, 120, Color.new(24, 24, 40, 230))
      pbSetSystemFont(caja.bitmap)
      pbDrawTextPositions(caja.bitmap, [
        [_INTL(nombre), 160, 30, :center, Color.new(248, 248, 120), Color.new(40, 40, 40)],
        [_INTL("Puntos: {1}", puntos), 160, 80, :center, Color.new(248, 248, 248), Color.new(40, 40, 40)]
      ])
      pbSEPlay("GUI sel cursor")
      inicio = System.unscaled_uptime    # Con el turbo puesto va igual de rápido
      loop do
        Graphics.update
        Input.update
        pulsada = FLECHAS.find { |_n, t| Input.trigger?(Input.const_get(t)) }
        if pulsada
          fin = (pulsada[1] != tecla)
          break
        end
        if System.unscaled_uptime - inicio > limite
          fin = true
          break
        end
      end
      next if fin
      puntos += 1
      limite = [limite * 0.94, 0.42].max
    end
    pbSEPlay("GUI sel buzzer")
    caja.dispose
    vista.dispose
    return puntos
  end

  #-----------------------------------------------------------------------------
  # Plaza de Toros
  #-----------------------------------------------------------------------------
  def torrijas(f)
    charla(f)
    if !hoy?(:torrijas)
      hoy!(:torrijas)
      dice(f[:nombre], "Bueno, coge una torrija, que estás muy delgado.")
      $player.heal_party
      dice(nil, "(Está buenísima. El equipo también ha comido.)")
    end
    return true
  end

  PIEDRAS_MEGA = [:LUCARIONITE, :GARDEVOIRITE, :GYARADOSITE, :SCIZORITE]
  def galerista(f)
    n = f[:nombre]
    if cuenta(:trueque) == 8
      charla(f)
      dice(n, "Un momento. ¿Qué es ESO? ¿Una foto movida?", "La soledad. El vértigo. El dedo delante. ¡Es ARTE!",
           "Te la cambio por una de estas. Son pedruscos, a mí no me dicen nada.")
      i = elige(n, "¿Cuál quieres?", PIEDRAS_MEGA.map { |x| GameData::Item.get(x).name } + ["Luego"])
      return dice(n, "No tardes. El arte se pasa de moda.") if i >= PIEDRAS_MEGA.length
      if da(PIEDRAS_MEGA[i])
        e!(:trueque, 9)
        dice(n, "La voy a colgar al revés. Para que incomode.")
      end
      return true
    end
    return charla(f)
  end

  def torero(f)
    return true if cambia(f, 6, ["¿Un casco? ¡Lo que me faltaba en el 83!", "Te doy mi capote. Está nuevo. Nuevo de verdad."],
                          "Con esto, igual este año salgo. Al balcón.")
    return charla(f)
  end

  STATS_CHAPA = [[:HP, "PS"], [:ATTACK, "Ataque"], [:DEFENSE, "Defensa"], [:SPECIAL_ATTACK, "At. Esp."],
                 [:SPECIAL_DEFENSE, "Def. Esp."], [:SPEED, "Velocidad"]]
  def chapas(f)
    n = f[:nombre]
    if e(:chapa_med) && e(:chapa_med) >= medallas
      return dice(n, "Una por medalla, que luego me quedo sin.", "Tengo tres mil. Pero las quiero a todas.")
    end
    charla(f)
    dice(n, "Le pongo una chapa a tu Pokémon y mejora. Es magnetismo.")
    p = del_equipo
    return true if !p
    i = elige(n, "¿Qué le mejoramos?", STATS_CHAPA.map { |x| x[1] } + ["Nada"])
    return dice(n, "Otra vez será.") if i >= STATS_CHAPA.length
    stat = STATS_CHAPA[i][0]
    if p.iv[stat] >= 31 || (p.ivMaxed && p.ivMaxed[stat])
      return dice(n, "Ahí ya no le cabe otra chapa.")
    end
    p.ivMaxed ||= {}
    p.ivMaxed[stat] = true
    p.calc_stats
    e!(:chapa_med, medallas)
    pbSEPlay("Pkmn move learnt")
    return dice(n, "Clac. #{p.name} ya tiene el potencial a tope ahí.")
  end

  def futuro_villano(f)
    n = f[:nombre]
    return dice(n, "He decidido que voy a ser astronauta.", "También dan mochila.") if e(:villano)
    charla(f)
    combate(:YOUNGSTER, n, [[:RATTATA, 5]], "¡Jo! ¡Pues ya no quiero!")
    e!(:villano)
    return dice(n, "Ser malo es un rollo. ¿Los astronautas pierden?")
  end

  #-----------------------------------------------------------------------------
  # Las Pozas: la compra del accidente
  #-----------------------------------------------------------------------------
  def cajera(f)
    n = f[:nombre]
    if e(:compra) == :pedida
      dice(n, "¿El carro de la señora del coche? Ahí sigue.", "La leche ya anda sola. Llévatelo.")
      e!(:compra, :llevas)
      pbMessage(_INTL("\\me[Item get]¡Has recogido el carro de la compra!"))
      return true
    end
    charla(f)
    lista = [:POKEBALL, :GREATBALL, :POTION, :SUPERPOTION]
    lista += [:HYPERPOTION, :REVIVE] if medallas >= 3
    lista += [:ULTRABALL, :FULLHEAL] if medallas >= 5
    lista += [:MAXPOTION] if medallas >= 7
    pbPokemonMart(lista + [:FRESHWATER, :SODAPOP, :LEMONADE, :MOOMOOMILK, :HONEY, :REPEL, :ESCAPEROPE])
    return true
  end

  def accidentada(f)
    n = f[:nombre]
    case e(:compra)
    when nil
      charla(f)
      return true if !si?(n, "¿Me traes la compra del Ahorramas?")
      e!(:compra, :pedida)
      return dice(n, "El carro se quedó en la caja. ¡Gracias, Edu!", "> Que no soy Edu.", "Y gracioso, además.")
    when :pedida
      return dice(n, "El Ahorramas está aquí al lado. No tiene pérdida.")
    when :llevas
      dice(n, "¡Mi compra! Solo falta que ese pida perdón.", "El que iba mirando el móvil. Vive cerca de la cuesta.")
      e!(:compra, :entregada)
      return true
    when :entregada
      return dice(n, "¿Ha pedido perdón ya? ¿No? Pues eso.")
    when :perdon
      dice(n, "¿Que lo siente? ¿De verdad? Bueno. Yo también corría.", "Toma. Es pan. Integral. Guárdalo, que está muy buscado.")
      dinero(5000)
      e!(:compra, :fin) if da(:MOOMOOMILK, 5)
      return true
    end
    return rumor(f)
  end

  def conductor(f)
    n = f[:nombre]
    if e(:compra) == :entregada
      dice(n, "¿Pedir perdón? ¿Con lo bueno que era el vídeo?", "Vale, si me ganas, llamo ahora mismo.")
      if combate(:CAMPER, n, [[:MANECTRIC, nivel], [:RAPIDASH, nivel], [:TOGEDEMARU, nivel(1)]], "Vale. Tenía que mirar a la carretera.")
        dice(n, "¿Señora? Sí. Que lo siento. No, no estoy conduciendo.", "Ya. Sentado. En el sofá. Con las dos manos.")
        e!(:compra, :perdon)
      else
        dice(n, "Espera, que me ha llegado otro vídeo.")
      end
      return true
    end
    return dice(n, "Ahora miro a la carretera. Y a los lados.", "El móvil lo lleva mi Pokémon.") if [:perdon, :fin].include?(e(:compra))
    return charla(f)
  end

  def camionero(f)
    n = f[:nombre]
    return dice(n, "El camión corre el doble. Y ya no ronca.") if e(:camion)
    charla(f)
    dice(n, "Si me enseñas un Magikarp de nivel 45, me fío de ti.", "Nadie llega a 45 con un Magikarp sin ser buena gente.")
    p = $player.party.find { |x| !x.egg? && x.species == :MAGIKARP && x.level >= 45 }
    return true if !p
    dice(n, "...", "Cuarenta y cinco. Y sin evolucionar. Eso es amor.", "Ven. No se lo digas a nadie.",
         "(Abre el camión. Dentro hay un Snorlax. Solo un Snorlax.)", "Se subió en Burgos y no hay quien lo baje. ¿Te lo llevas?")
    e!(:camion) if pbAddPokemon(:SNORLAX, 45)
    return true
  end

  def enfermera(f)
    charla(f)
    return true if !si?(f[:nombre], "¿Le echo un vistazo a tu equipo?")
    $player.heal_party
    pbMEPlay("Pkmn healing") rescue nil
    return dice(f[:nombre], "Listo. Y sin sala de espera.")
  end

  #-----------------------------------------------------------------------------
  # Pueblo del Canal
  #-----------------------------------------------------------------------------
  def quesero(f)
    return dice(f[:nombre], "Hoy ya ha dado todo lo que tenía. Yo también.") if hoy?(:leche)
    charla(f)
    hoy!(:leche) if da(:MOOMOOMILK, 2)
    return true
  end

  MAREEPS = [:mareep1, :mareep2, :mareep3, :mareep4, :mareep5]
  def pastora(f)
    n = f[:nombre]
    if e(:mareep_ok)
      return dice(n, "Una... dos... zzz.", "(Se ha dormido. Ellas también.)")
    end
    if !e(:mareep)
      charla(f)
      return true if !si?(n, "Se me han ido cinco. ¿Las buscas?")
      e!(:mareep)
      return dice(n, "Tres andan por el pueblo y dos, por las ruinas.", "Si ves cámaras grabando, mira ahí. Una es muy artista.")
    end
    van = MAREEPS.count { |k| e(k) }
    return dice(n, "Han vuelto #{van}. Te las cuento: una, dos... zzz.") if van < 5
    i = elige(n, "¡Ya están! ¿Las contamos?", ["Una, dos, tres...", "Están las cinco, fíate"])
    if i == 0
      return dice(n, "Zzz...", "(Se ha dormido de pie. Habrá que decírselo de otra forma.)")
    end
    dice(n, "¿Las cinco? ¿Sin contarlas? Eres un genio.", "Toma. Lo llevaba una pegado a la lana.")
    e!(:mareep_ok) if da(:MAGNET)
    return true
  end

  def mareep(f)
    Pokemon.play_cry(:MAREEP) rescue nil
    dice(nil, f[:frases])
    e!(f[:clave])
    se_va(f[:clave])
    pbMessage(_INTL("(Vuelve sola con la pastora. Llevas {1} de 5.)", MAREEPS.count { |k| e(k) }))
    return true
  end

  def pescador(f)
    n = f[:nombre]
    return dice(n, "Era verdad. ERA VERDAD.", "Ahora no sé qué contar en el bar.") if e(:pez_ok)
    if $player.party.any? { |x| !x.egg? && x.species == :FEEBAS }
      dice(n, "Ese. ESE. ¡Ese es el pez del jarrón!", "Cuarenta años me han llamado mentiroso. Toma, que te lo has ganado.")
      e!(:pez_ok) if da(:PRISMSCALE)
      return true
    end
    charla(f)
    dice(n, "Pica en el estanque del pueblo. Al lado del jarrón roto.", "Sí, otro jarrón. Tengo mala suerte con los jarrones.")
    e!(:pez)
    return true
  end

  def jarron(f)
    dice(nil, f[:frases])
    if [:OLDROD, :GOODROD, :SUPERROD].none? { |c| $bag.has?(c) }
      return dice(nil, "(Con una caña se podría probar suerte.)")
    end
    return true if elige(nil, "¿Echas la caña?", ["Sí", "No"]) != 0
    dice(nil, "(...)", "(¡Ha picado algo muy feo!)")
    salvaje(:FEEBAS, [nivel - 10, 15].max)
    return true
  end

  #=============================================================================
  # SERVICIOS
  #=============================================================================
  # Bayas del hortelano, una vez al día
  def hortelano(f)
    charla(f)
    return true if hoy?(:bayas)
    hoy!(:bayas)
    dice(f[:nombre], "Coge unas bayas, que se me caen al suelo.")
    da([:ORANBERRY, :CHERIBERRY, :PECHABERRY, :RAWSTBERRY].sample, 3)
    da((medallas >= 3) ? :SITRUSBERRY : :LEPPABERRY)
    return true
  end

  ROCAS = [:HEATROCK, :DAMPROCK, :SMOOTHROCK, :ICYROCK]
  TIEMPO_AYER = ["Ayer hizo sol.", "Ayer llovió. A ratos.", "Ayer hubo polvo. Mucho polvo.", "Ayer heló. Se me cayó el bigote."]
  def tiempo(f)
    n = cuenta(:rocas)
    charla(f)
    return dice(f[:nombre], "Ayer hizo tiempo. De ese que hace.") if n >= ROCAS.length
    dice(f[:nombre], TIEMPO_AYER[n])
    return dice(f[:nombre], "Vuelve con otra medalla y te digo lo de antes de ayer.") if medallas < n + 1
    dice(f[:nombre], "Toma, un recuerdo de la tele.")
    suma(:rocas) if da(ROCAS[n])
    return true
  end

  def erasmus(f)
    n = f[:nombre]
    return dice(n, "Tu Pokémon ya habla mejor que yo.", "Perdona mi acento. Es que soy de Lyon.") if e(:erasmus)
    charla(f)
    dice(n, "Te cambio mi Farfetch'd de fuera por un Pidgey de aquí.")
    return true if !si?(n, "¿Tienes un Pidgey?")
    i = del_equipo_i { |p| !p.egg? && p.species == :PIDGEY }
    return dice(n, "Sin prisa. Yo también dije seis meses.") if !i
    suyo = Pokemon.new(:FARFETCHD, [$player.party[i].level, 15].max)
    suyo.form = 1
    pbStartTrade(i, suyo, nil, n, 0)
    e!(:erasmus)
    return dice(n, "¡Un Pidgey! ¡Qué exótico!")
  end

  # Carrera de Slowpoke: apuestas y vuelves con otra medalla
  SLOWPOKES = ["El Rayo", "Prisas", "Mañana Voy"]
  def carrera(f)
    n = f[:nombre]
    ap = e(:carrera)
    if ap && medallas > ap[2]
      gana = rand(3)
      dice(n, "¡Ha terminado! ¡Por fin! ¡Foto finish! De hace un mes.", "Ha ganado... #{SLOWPOKES[gana]}.")
      if gana == ap[0]
        dice(n, "¡Y es el tuyo!")
        dinero(ap[1] * 3)
      else
        dice(n, "El tuyo sigue en la segunda curva.")
      end
      e!(:carrera, nil)
      cromo(:charlie)
      return true
    end
    return dice(n, "Tu Slowpoke ha movido una oreja. ¡Emoción pura!", "Vuelve cuando tengas otra medalla.") if ap
    charla(f)
    return true if !si?(n, "¿Una apuesta de 1.000 ₽? Se paga tres a uno.")
    return dice(n, "Aquí no se fía. Bueno, a Charlie una vez.") if $player.money < 1000
    i = elige(n, "¿Por quién?", SLOWPOKES + ["Por nadie"])
    return true if i >= SLOWPOKES.length
    paga(1000)
    e!(:carrera, [i, 1000, medallas])
    return dice(n, "#{SLOWPOKES[i]}. Valiente. Vuelve con otra medalla.", "Antes no habrá acabado, te lo digo yo.")
  end

  def gatos(f)
    if !hoy?(:gatos) && $player.money >= 100
      hoy!(:gatos)
      $player.money -= 100
      dice(nil, "(Al entrar, algo te ha rozado el bolsillo.)")
      charla(f)
      cromo(:duna)
      return dice(nil, "(Te faltan 100 ₽. Los catorce te miran.)")
    end
    charla(f)
    cromo(:duna)
    return true
  end

  # --- Ensanche ---
  def profesor(f)
    n = f[:nombre]
    charla(f)
    return true if !si?(n, "¿Le enseño a tu Pokémon algo que se aprende en el huevo? 3.000 ₽")
    return dice(n, "Tres mil. De eso sí me acuerdo.") if $player.money < 3000
    p = del_equipo { |x| x.can_learn_egg_move? }
    return dice(n, "Pues otro día. ¿Has visto mis gafas?") if !p
    if pbLearnEggMoveScreen(p)
      paga(3000)
      dice(n, "Ya está. ¿Qué le he enseñado? Pues no me acuerdo.")
    end
    return true
  end

  def guarderia(f)
    n = f[:nombre]
    charla(f) if !e("visto_#{f[:clave]}".to_sym)
    if DayCare.egg_generated?
      dice(n, "Oye, que ha aparecido un huevo. Yo no pregunto.")
      if !si?(n, "¿Te lo llevas?")
        return dice(n, "Pues lo pongo encima de la tele, que da calor.")
      end
      return dice(n, "No te cabe. Haz sitio y vuelve.") if !DayCare.can_add_egg?
      if DayCare.collect_egg
        pbMessage(_INTL("\\me[Egg get]¡Has recibido un huevo!"))
        dice(n, "Cuídalo. Y dile quiénes son sus padres.")
      end
      return true
    end
    ops = []
    ops.push([:deja, "Dejar un Pokémon (500 ₽)"]) if DayCare.count < 2 && $player.party.length > 1
    ops.push([:coge, "Recoger uno"]) if DayCare.count > 0
    ops.push([:nada, "Nada"])
    r = elige(n, "Tengo #{DayCare.count} de dos sitios ocupados. ¿Qué hacemos?", ops.map { |o| o[1] })
    case ops[r][0]
    when :deja
      return dice(n, "Son 500. El armario no se paga solo.") if $player.money < 500
      i = del_equipo_i { |p| !p.egg? }
      return true if !i
      if $player.party.each_with_index.none? { |p, k| k != i && p.able? }
        return dice(n, "Ese no, que te quedas sin nadie que te defienda.")
      end
      nombre = $player.party[i].name
      paga(500)
      DayCare.deposit(i)
      dice(n, "#{nombre} ya se ha pedido el sofá.")
    when :coge
      return dice(n, "Llevas seis. ¿Dónde lo metes, en el bolsillo?") if $player.party_full?
      DayCare.choose(_INTL("¿Cuál te llevas?"), 1)
      i = pbGet(1)
      return true if !i.is_a?(Integer) || i < 0
      DayCare.withdraw(i)
      dice(n, "Aquí lo tienes. Ha engordado un poco. De cariño.")
    end
    return true
  end

  STATS_EV = [[:HP, "PS"], [:ATTACK, "Ataque"], [:DEFENSE, "Defensa"], [:SPECIAL_ATTACK, "At. Esp."],
              [:SPECIAL_DEFENSE, "Def. Esp."], [:SPEED, "Velocidad"]]
  def boxeador(f)
    n = f[:nombre]
    charla(f)
    i = elige(n, "¿Qué hacemos?", ["Entrenar (2.000 ₽)", "Olvidar lo entrenado (gratis)", "Nada"])
    return true if i == 2
    p = del_equipo
    return true if !p
    if i == 1
      GameData::Stat.each_main { |s| p.ev[s.id] = 0 }
      p.calc_stats
      return dice(n, "Hecho. #{p.name} está como el primer día.", "Yo también, pero por los golpes.")
    end
    return dice(n, "Dos mil. El saco no es gratis.") if $player.money < 2000
    s = elige(n, "¿Qué le entrenamos?", STATS_EV.map { |x| x[1] } + ["Nada"])
    return true if s >= STATS_EV.length
    stat  = STATS_EV[s][0]
    total = 0
    GameData::Stat.each_main { |x| total += p.ev[x.id] }
    sube = [50, Pokemon::EV_STAT_LIMIT - p.ev[stat], Pokemon::EV_LIMIT - total].min
    return dice(n, "A ese no le cabe más músculo ahí.") if sube <= 0
    paga(2000)
    p.ev[stat] += sube
    p.calc_stats
    pbSEPlay("Pkmn level up")
    return dice(n, "¡Uno, dos! ¡Uno, dos! Y... ¡listo!", "#{p.name} pega más que yo. No es mérito.")
  end

  BOLAS = [:POKEBALL, :GREATBALL, :ULTRABALL, :PREMIERBALL, :LUXURYBALL, :DUSKBALL, :HEALBALL, :NETBALL, :QUICKBALL]
  def reformas(f)
    n = f[:nombre]
    charla(f)
    return true if !si?(n, "¿Le cambio la Poké Ball a uno de los tuyos? 1.000 ₽")
    return dice(n, "Mil. Es mano de obra.") if $player.money < 1000
    p = del_equipo
    return true if !p
    i = elige(n, "¿A cuál lo mudamos?", BOLAS.map { |b| GameData::Item.get(b).name } + ["Se queda"])
    return true if i >= BOLAS.length
    paga(1000)
    p.poke_ball = BOLAS[i]
    return dice(n, "Techos altos, luz natural. #{p.name} está encantado.")
  end
end

#===============================================================================
# Pedirle el autógrafo a Hernán: al acabar de hablar con él en su gimnasio
#===============================================================================
class Game_Temp
  attr_accessor :escorial_con_hernan
end

class Game_Event
  alias escorial_vecinos_start start unless method_defined?(:escorial_vecinos_start)
  def start(*args)
    escorial_vecinos_start(*args)
    $game_temp.escorial_con_hernan = true if @starting && @trigger == 0 && @map_id == 131 && name[/Hern/]
  end
end

EventHandlers.add(:on_frame_update, :escorial_vecinos_hernan,
  proc {
    next if !$game_temp.escorial_con_hernan || !EscorialTelefono.tranquilo?
    $game_temp.escorial_con_hernan = false
    next if EscorialVecinos.e(:autografo) != :pedido || !$game_switches[6]
    EscorialVecinos.firma_hernan
  }
)

module EscorialVecinos
  module_function

  # --- Vecinos de la villa que solo participan en la cadena de cambios ---
  def pareja_rosa(f)
    return true if cambia(f, 7, ["¿Eso es un capote? ¡Es ROSA!", "Te doy una foto nuestra. Salió movida, pero es de corazón."],
                          "Este va en el salón. Encima del otro.")
    return charla(f)
  end

  def albanil(f)
    return true if cambia(f, 5, ["¡Mis seis tornillos! ¡Los andaba buscando mi padre!", "Toma mi casco. Total, aquí ya no se cae nada más."],
                          "Mañana mismo me pongo. O pasado.")
    return charla(f)
  end

  def mueble(f)
    return true if cambia(f, 4, ["¿Una silla? ¿Montada? ¿POR OTRA PERSONA?", "Te doy los seis tornillos. No queremos verlos más."],
                          "Está coja, pero por lo menos es una silla.")
    return charla(f)
  end

  def cachas(f)
    charla(f)
    cromo(:edu)
    if !e(:proteina)
      dice(f[:nombre], "Has aguantado la charla entera. Respeto. Toma.")
      e!(:proteina) if da(:PROTEIN)
    end
    return true
  end

  AUDIOS = [["(Audio de tres minutos. Solo se oye viento.)"],
            ["(Alguien grita «¡DEVUELVE EL BALÓN!» durante un rato.)"],
            ["(Un señor pide un kebab completo. Con educación. Es Mister.)"],
            ["(Suena una farola. No sabías que las farolas sonaban así.)"]]
  def moviles(f)
    n = f[:nombre]
    charla(f)
    i = elige(n, "¿Le interesa algo?", ["Cotillear los audios", "Repelente «casi nuevo» (300 ₽)", "Nada"])
    case i
    when 0
      dice(nil, AUDIOS.sample)
      dice(n, "Eso venía de serie, jefe.")
    when 1
      return dice(n, "Sin dinero no hay chollo.") if $player.money < 300
      da(:REPEL) if paga(300)
    else
      dice(n, "Usted no me ha visto. Yo a usted, tampoco.")
    end
    return true
  end
end
