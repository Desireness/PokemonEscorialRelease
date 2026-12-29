#===============================================================================
# Pokémon Escorial - Vecinos: quién vive en cada casa
# Aquí se cambian textos, sitios y sprites. Cómo funciona, en 1_motor.rb.
# Ojo con los sprites reservados de los protagonistas.
#===============================================================================
module EscorialVecinos
  MED = 0   # (solo para que se lea mejor: los números de :luego son medallas)

  #-----------------------------------------------------------------------------
  # Callejón del BM
  #-----------------------------------------------------------------------------
  v 177, 9, 9, 2, "Followers/CHATOT", "Chatot", ["¡BRO, DATE PRISA, QUE ME DA PEREZA!", "¡GO CRAZY! ¡GO STUPID!"],
    :vivo => true, :hace => :con_cromo, :cromo => :mohsin,
    :luego => { 6 => ["¡MOHSIN, ACUDA A CONSIGNA!", "¡MOHSIN! ¡QUE SE DERRITE!"] }
  v 178, 7, 11, 2, "ESC_Marivi", "Vecina", ["Yo no espío. Yo riego las plantas con mucha atención."],
    :hace => :rumor,
    :luego => { 4 => ["Anoche salieron dos corriendo con un balón.", "No digo nombres. Pero uno era Wael."] }

  #-----------------------------------------------------------------------------
  # Calle de los Jardines
  #-----------------------------------------------------------------------------
  v 175, 8, 9, 6, "ESC_GuayM", "Él", ["El baño, rosa. La nevera, rosa.", "Yo, de momento, no."], :hace => :pareja_rosa
  v 175, 10, 9, 4, "NPC custom 10", "Ella", ["Todo rosa. Menos él, que no se deja.", "El Snubbull tampoco quería. Y mira que ya venía rosa."]
  v 176, 9, 11, 2, "trainer_GAMBLER", "Abuelo", [], :hace => :mili

  #-----------------------------------------------------------------------------
  # Plaza del Ayuntamiento
  #-----------------------------------------------------------------------------
  v 180, 9, 8, 2, "ESC_Abuelagafas", "Doña Puri", ["El bolso me lo han devuelto.", "Dentro había un ladrillo. Lo llevo siempre."],
    :otra => ["¿Que si me da miedo salir? A mí no.", "Al ladrillo, un poco."],
    :luego => { 5 => ["¿Documentos robados? ¿Otra vez?", "¡Que vengan a por mi ladrillo!"] }
  v 181, 9, 11, 2, "ESC_Rover", "Funcionario", ["Son las 14:01. Vuelva usted mañana.", "Sí, ya sé que esto es mi casa."], :hace => :funcionario
  v 182, 6, 9, 2, "ESC_NinoRata", "Chaval", ["Se ha ido la luz justo cuando iba a guardar.", "Llevaba cuarenta horas de partida."], :hace => :apagon_chaval
  v 183, 8, 11, 2, "ESC_Pintor", "Señor", ["Yo tenía un Omanyte. Un día se fue a por tabaco.", "Me lo dijo él. Eso ya era raro."], :hace => :omanyte
  v 184, 11, 9, 2, "trainer_ELITEFOUR_Lorelei", "Profesora de autoescuela",
    ["El caballero ese ha suspendido once veces.", "Eso sí, cada vez me trae un kebab."], :hace => :con_cromo, :cromo => :mister,
    :luego => { 5 => ["Ha aprobado el teórico. Se ha sacado solo del parking.", "No sé qué ha pasado con el Diglett. No quiero saberlo."] }
  v 185, 9, 11, 2, "NPC custom 30", "Corredor de apuestas", ["La carrera empezó el lunes.", "El favorito acaba de levantar una pata."], :hace => :carrera
  v 185, 13, 11, 4, "Followers/SLOWPOKE", "Slowpoke", ["(Está compitiendo. O durmiendo. No hay diferencia.)"], :vivo => true

  #-----------------------------------------------------------------------------
  # Calle de en medio
  #-----------------------------------------------------------------------------
  v 342, 10, 8, 2, "NPC custom 23", "Albañil", ["Esto se lo acabo mañana.", "Me lo dijo mi padre, que empezó la obra."], :hace => :albanil
  v 343, 6, 8, 2, "NPC custom 2", "Opositora", ["Tema 84: los Magikarp y su marco legal.", "Pregúntame. Lo que sea. Por favor."],
    :hace => :opositora, :otra => ["No me distraigas. Bueno, sí. Distráeme."],
    :luego => { 5 => ["¡He aprobado! Plaza en Teruel.", "En lista de espera. Detrás de un Slowpoke."] }
  v 344, 10, 9, 2, "trainer_GENTLEMAN", "Presidente", ["Punto único: quién toca la guitarra a las tres.", "Y no me digáis que nadie. ¡Se oye!"], :hace => :presidente
  v 345, 9, 9, 2, "trainer_BEAUTY", "Señora de los gatos", ["Yo solo quería uno.", "El sofá es suyo. Yo estoy de alquiler."], :hace => :gatos
  v 345, 6, 9, 2, "Followers/PURRLOIN", "Purrloin", ["(Te mira como si le debieras dinero.)"], :vivo => true
  v 345, 11, 6, 2, "Followers/PURRLOIN", "Purrloin", ["(Tiene tu cartera. Ah, no, es otra.)"], :vivo => true
  v 345, 15, 8, 4, "Followers/PURRLOIN", "Purrloin", ["(No le interesas.)"], :vivo => true
  v 345, 4, 10, 6, "Followers/PURRLOIN", "Purrloin", ["(Bufa. Le has pisado un pelo.)"], :vivo => true
  v 346, 8, 10, 2, "trainer_CAMPER", "Repartidor", ["Me quedan cuatro paquetes y una rodilla.", "¿Tú tienes las dos? Pues disfrútalas."],
    :otra => ["Uno pone «gimnasio, urgente». Es una faja.", "No voy a decir de quién."]

  #-----------------------------------------------------------------------------
  # Las dos calles
  #-----------------------------------------------------------------------------
  v 347, 10, 8, 2, "ESC_Madre", "Vecina", ["Anoche gritaban «¡ACCIÓN!» a las cuatro.", "Creí que eran ladrones. Ojalá."], :hace => :con_cromo, :cromo => :jorge,
    :luego => { 5 => ["Han vuelto con la policía detrás. Qué poca vergüenza.", "¿Y cuándo se estrena?"] }
  v 348, 12, 6, 2, "trainer_JUGGLER", "Actor", ["En el corto de Jorge hice de árbol.", "Me echaron por sobreactuar."],
    :otra => ["Uno de los dos es un Zoroark.", "Llevamos juntos tanto tiempo que ya no sé cuál."]
  v 348, 14, 6, 2, "trainer_JUGGLER", "Actor", ["En el corto de Jorge hice de árbol.", "¡Zoro! Digo... Me echaron por sobreactuar."],
    :otra => ["(Le asoma una cola por detrás.)", "¿Cola? ¿Qué cola? Es atrezo."]
  v 349, 5, 9, 6, "ESC_Jubilado", "Abuelo", ["Lleva pensando la jugada desde marzo.", "Mientras tanto, ¿hacemos una rápida?"], :hace => :ajedrez
  v 349, 10, 9, 4, "Followers/SLOWKING", "Slowking", ["(Piensa.)", "(Sigue pensando.)"]
  v 350, 6, 7, 2, "trainer_SWIMMER_M", "Cachas", ["Hoy toca pierna. Ayer tocó pierna.", "Edu dice que siempre toca pierna."], :hace => :cachas
  v 351, 8, 8, 6, "trainer_YOUNGCOUPLE", "Él", ["Han sobrado seis tornillos.", "Y falta una estantería."], :hace => :mueble
  v 351, 10, 8, 4, "trainer_YOUNGCOUPLE_2", "Ella", ["Yo dije de mirar las instrucciones.", "Lo digo para que conste."]
  v 352, 7, 7, 8, "NPC 04", "Niño", ["...noventa y ocho, noventa y nueve...", "¿Has visto a cinco niños? Es que cuento muy despacio."], :hace => :contador
  v 353, 7, 9, 2, "trainer_ELITEFOUR_Agatha", "Viuda", ["Mi marido sigue aquí. Sentado y sin hablar.", "Vamos, igual que antes."], :hace => :viuda
  v 353, 9, 9, 4, "Followers/DUSKULL", "Duskull", ["(Flota encima del sillón. Tiene cara de marido.)"], :vivo => true
  v 354, 9, 10, 2, "NPC custom 3", "Coleccionista", ["Este cromo vale mil euros.", "Si me lo compras tú. Si lo vendo yo, tres."], :hace => :coleccionista
  v 355, 10, 9, 2, "Followers/ESPURR", "Espurr", ["(Te mira. No parpadea.)", "(Alguien le ha puesto un collar con una M.)"], :vivo => true
  v 355, 8, 7, 2, "Hoja documento", "Nota", ["(Hay una nota: «YUSEF: COMPRA PAN.»)", "(«Y DEJA DE GRITAR DE NOCHE.» La letra es preciosa.)"], :hace => :nota_yusef
  v 356, 9, 8, 2, "NPC custom 4", "Señor del papel de plata", ["Los Pokémon alfa no existen.", "Se los inventó el Ahorramas para vender pan."], :hace => :papel_de_plata,
    :luego => { 5 => ["Vale, un alfa sí. Lo reconozco.", "Pero la luna es un Voltorb."] }
  v 357, 9, 8, 2, "trainer_CUEBALL", "DJ jubilado", ["A Reser le he puesto tres denuncias.", "Dos por el ruido y una por el tema."], :hace => :dj, :cromo => :reser,
    :otra => ["No se lo digas, pero lo tengo de tono de móvil."]
  # Casa de Raúl
  v 358, 10, 9, 2, "Followers/CYNDAQUIL", "Cyndaquil", ["(El Cyndaquil hace guardia. Se le cierran los ojos.)", "(Huele a cable quemado. No es él. Bueno, un poco sí.)"],
    :vivo => true
  v 359, 20, 15, 2, "Followers/PORYGON", "Porygon", ["(BIENVENIDO. CONTRASEÑA: ********)", "(LA CONTRASEÑA ES «CONTRASEÑA». NO SE LO DIGAS A NADIE.)"],
    :vivo => true, :hace => :con_cromo, :cromo => :ralf, :otra => ["(HAY 412 ACTUALIZACIONES. RALF DICE QUE LUEGO.)"]

  #-----------------------------------------------------------------------------
  # Calle de las Afueras
  #-----------------------------------------------------------------------------
  v 190, 9, 11, 2, "trainer_ELITEFOUR_Agatha", "Bibliotecaria jubilada", ["Faltan tres libros desde 1987.", "No duermo desde 1987."], :hace => :bibliotecaria
  v 191, 9, 7, 2, "NPC 23", "Madre de diez", ["Uno, Dos, Tres, Cuatro, Cinco, Seis, Siete y Ocho.", "A los dos últimos les pusimos nombre."], :hace => :madre_diez,
    :otra => ["¿Los has contado? A mí me salen once.", "No digas nada."]
  v 191, 13, 11, 2, "NPC 02", "Ocho", ["¡PIM! ¡PAM! ¡CATAPLÁS!", "¡Soy Ocho! ¡Toco la olla!"], :vivo => true
  v 191, 5, 11, 6, "trainer_TWINS", "Rosa", ["Yo soy de las que tienen nombre."]
  v 192, 6, 10, 2, "ESC_Marivi", "Mujer de Fermín", ["Fermín no está. Fermín nunca está.", "Por eso llevamos treinta años casados."],
    :otra => ["Es taxista. Dice que el suyo vuela.", "Yo le digo que eso es lo que corre."]
  v 193, 7, 9, 2, "trainer_COOLTRAINER_M", "Erasmus", ["Yo vine para seis meses.", "De eso hace nueve años. ¿Qué día es hoy?"], :hace => :erasmus
  v 194, 7, 10, 2, "ESC_Lorenzo", "Señor con paraguas", ["Arriba hay alguien poniendo lavadoras.", "Yo no tengo lavadora."], :hace => :paraguas
  v 201, 9, 8, 2, "Followers/ROTOM", "Lavadora", [], :vivo => true, :hace => :rotom, :id => :rotom201, :si => proc { !e(:rotom) || !$player.owned?(:ROTOM) }
  v 201, 13, 9, 4, "ESC_PunkF", "Inquilina", ["Yo alquilé el piso de arriba. Con lavadora, ponía.", "No ponía que discutiera."], :si => proc { e(:rotom) }
  v 327, 10, 9, 2, "trainer_CRUSHGIRL", "Monitora de zumba", ["Lunes, zumba. Martes, zumba.", "Miércoles, el fisio."], :hace => :monitora
  v 327, 7, 10, 6, "ESC_Viejo", "Jubilado", ["Yo venía a la charla de D. Alfredo.", "«Antes todo esto era campo. Y sigue siéndolo».", "Me he equivocado de puerta y llevo tres kilos menos."]
  v 327, 14, 10, 4, "ESC_Abuelagafas", "Jubilada", ["A mí la zumba, ni fu ni fa.", "Pero el fisio está de muy buen ver."]

  #-----------------------------------------------------------------------------
  # Calle del Huerto
  #-----------------------------------------------------------------------------
  v 195, 12, 11, 2, "trainer_BUGCATCHER", "Hortelano", ["A las ocho duermen todas.", "A mí no me hacen caso ni a las doce."], :hace => :hortelano
  v 195, 4, 11, 6, "Followers/TORCHIC", "Torchic", ["(Pía.)"], :vivo => true
  v 195, 15, 7, 2, "Followers/TORCHIC", "Torchic", ["(Pía más fuerte.)"], :vivo => true
  v 195, 16, 11, 4, "Followers/TORCHIC", "Torchic", ["(Te pica el zapato. Con cariño.)"], :vivo => true
  v 202, 9, 7, 2, "Followers/TORCHIC", "Torchic", ["(Esta es la que canta de madrugada.)", "(Coge aire... No. Se lo guarda para las cinco.)"], :vivo => true
  v 196, 10, 11, 2, "NPC 22", "Hermana de abajo", ["Dile a mi hermana que no le hablo."], :hace => :hermana_abajo
  v 203, 12, 9, 2, "NPC 22", "Hermana de arriba", ["Yo con la de abajo no me hablo."], :hace => :hermana_arriba
  v 197, 9, 10, 2, "ESC_Abuelagafas", "Abuela", ["Estás en los huesos. Toma, una croqueta.", "No me digas que no. Toma dos."], :hace => :croqueta,
    :otra => ["¿Otra vez con esa cara? ¿Tú comes?"]
  v 198, 9, 9, 2, "trainer_ROCKER", "Cantante", ["Somos Los Sin Garaje.", "Tenemos nombre, tenemos logo y no tenemos gente."], :hace => :cantante
  v 204, 8, 6, 2, "NPC custom 8", "Bajista", ["¿Tú también me ves? Qué bien.", "Soy el del bajo. No le digas a nadie que me has visto."], :hace => :bajista,
    :otra => ["(Toca una nota. No se oye. Es el bajo.)"]
  v 199, 8, 10, 2, "ESC_Pintor", "Hombre del tiempo jubilado", ["Mañana llueve. O no.", "En la tele me pagaban por esto."], :hace => :tiempo
  v 200, 12, 6, 8, "Followers/MEOWTH", "Voz de arriba", ["(El Meowth mira hacia arriba y suspira.)", "¡La escalera está mal puesta!", "¡Llevo aquí desde el martes!"],
    :otra => ["¿Ha venido el albañil?", "> No.", "¡Dile que mañana sin falta! ¡Eso me dijo él a mí!"]
  v 205, 9, 9, 2, "ESC_Cunado", "Señor de arriba", ["¿Cómo has subido? No, no me lo digas.", "¿CÓMO BAJO?"]

  #-----------------------------------------------------------------------------
  # El Ensanche: los que ya se han mudado dan servicio
  #-----------------------------------------------------------------------------
  v 328, 9, 9, 2, "trainer_LADY", "Mari Carmen", ["Quinientas viviendas y somos cinco.", "En la junta no llegamos ni para la pocha."],
    :otra => ["El profesor, la chica, el boxeador y el de reformas.", "Todos hacen algo. Pásate, que se aburren."]
  v 329, 9, 9, 2, "trainer_LEADER_Blaine", "Profesor jubilado", ["Yo olvido dónde dejo las gafas.", "Pero de un ataque no me olvido jamás."], :hace => :profesor
  v 330, 9, 10, 2, "NPC custom 17", "Chica de la guardería", ["Antes vivía en un armario. Con vistas al abrigo.", "Ahora tengo casa y cuido Pokémon."], :hace => :guarderia
  v 331, 10, 8, 2, "trainer_ELITEFOUR_Bruno", "Boxeador retirado", ["Perdí cuarenta combates seguidos.", "Pero siempre de pie. Bueno, casi siempre."], :hace => :boxeador
  v 332, 9, 9, 2, "NPC custom 29", "El de las reformas", ["Mi primo es okupa en San Lorenzo. Yo salí serio.", "Reformo Poké Balls. Piso piloto incluido."], :hace => :reformas
  v 333, 10, 9, 2, "trainer_POKEMONRANGER_F", "Veterinaria", ["Aquí caben seis perros.", "Y yo, si se aprietan."], :hace => :veterinaria
  v 333, 13, 8, 2, "Followers/LILLIPUP", "Lillipup", ["(Mueve el rabo.)"], :vivo => true, :si => proc { e(:lillipup) }
  v 333, 6, 10, 2, "Followers/SNUBBULL", "Snubbull", ["(Se cree la jefa. Lo es.)"], :vivo => true, :si => proc { e(:snubbull) }

  #-----------------------------------------------------------------------------
  # Calle Juan de Toledo
  #-----------------------------------------------------------------------------
  v 295, 7, 8, 2, "trainer_COOLTRAINER_F", "Guía turística", ["A su derecha, el Monasterio.", "A su izquierda, el Monasterio. Es que es muy grande."],
    :otra => ["Lo empezaron en 1563 y lo acabaron en 1584.", "Mi baño lleva más."]
  v 296, 8, 8, 2, "trainer_LASS", "Fan de Hernán", ["¡Lo has visto! ¡En persona!", "¿Es verdad que huele a cubata?"], :hace => :fans
  v 296, 7, 9, 6, "ESC_Rubia", "Fan", ["Yo tengo una pluma de su Talonflame.", "Me quemé, pero la tengo."]
  v 296, 10, 9, 4, "trainer_PSYCHIC_F", "Fan", ["Me gritó en la cola del pan.", "Fue el mejor día de mi vida."]
  v 297, 7, 10, 2, "NPC custom 5", "Señora del salón bueno", ["Ahí no se entra. Es el salón de las visitas.", "¿Visitas? No, nunca."],
    :otra => ["¿Te has limpiado los pies? ¿Los dos?"]
  v 298, 9, 10, 2, "ESC_Camarero", "Camarero", ["De primero, combate. De segundo, combate.", "De postre, flan. Y combate."], :hace => :camarero
  v 298, 13, 8, 2, "trainer_BIKER", "Cliente", ["Yo pedí un café hace dos horas.", "Me han traído un Vanilluxe."]
  v 299, 7, 10, 2, "trainer_PAINTER", "Restauradora", ["Lo he dejado mejor de lo que estaba.", "Antes era un santo. Ahora es un Magikarp."],
    :otra => ["Viene gente de fuera a verlo.", "Se ríen, pero pagan."]
  v 300, 10, 9, 2, "trainer_YOUNGSTER", "Estudiante", ["El fregadero ha empezado a hablar.", "Nos ha pedido el Wi-Fi."], :hace => :fregadero
  v 300, 12, 9, 4, "ESC_GuayM", "Estudiante", ["A mí no me tocaba fregar.", "Le tocaba a él. Desde octubre."]
  v 300, 13, 7, 2, "NPC custom 9", "Estudiante", ["Yo como de la olla. No mancho plato.", "Soy parte de la solución."]
  v 301, 8, 8, 2, "NPC custom 25", "Peluquero", ["Tú siéntate y no te muevas.", "Esto que sobra... ¿es oreja?"],
    :otra => ["(Te corta el pelo. No se nota nada.)", "¿Ves? Natural."]
  v 302, 10, 7, 2, "trainer_PSYCHIC_M", "Hipnotizador", ["Cuando chasquee los dedos, me debes 500.", "(Pagas 500 ₽. Ni idea de por qué.)"], :hace => :hipnotizador
  v 302, 12, 8, 4, "Followers/DROWZEE", "Drowzee", ["(Está dormido. Es muy malo en lo suyo.)"]
  v 303, 8, 8, 2, "NPC custom 28", "Escritor", ["«Entonces entró en casa ajena sin llamar.»", "«Otra vez.» Perdona, sigue, sigue."], :hace => :escritor
  v 304, 12, 8, 6, "ESC_Cunado", "Padre", ["Shhh, que sales tú.", "No, espera. Es que se parece mucho a Edu."], :hace => :tele
  v 304, 14, 9, 8, "ESC_Madre", "Madre", ["Yo solo quiero ver el tiempo.", "Pero el señor aquel se jubiló."]
  v 304, 11, 10, 8, "NPC 02", "Hijo", ["¿Eres famoso? ¿Me das tu merienda?"]
  v 305, 8, 9, 2, "trainer_SWIMMER2_M", "Guiri", ["Excuse me, ¿la playa?", "No beach? Pero en la foto había beach."],
    :otra => ["Mañana vamos a la playa del Monasterio.", "He dicho a todos que hay olas."]
  v 305, 10, 9, 4, "trainer_SWIMMER_F", "Guiri", ["La casa ponía «primera línea».", "Primera línea de qué, no ponía."]

  #-----------------------------------------------------------------------------
  # Bajada de San Lorenzo
  #-----------------------------------------------------------------------------
  v 306, 7, 6, 2, "trainer_CHANNELER", "Vidente", [], :hace => :vidente
  v 307, 13, 9, 2, "Policia", "Agente", ["¿Dónde estaba usted la noche del rodaje?", "¿Ah, que ha sido hoy? Pues eso, hoy."],
    :otra => ["Tenemos un retrato robot del culpable.", "Siempre se parece a Mister. Es la impresora."]
  v 307, 6, 11, 2, "NPC 20", "Detenido", ["Yo solo le di «me gusta» a un vídeo.", "Iba conduciendo, eso sí."]
  v 308, 5, 9, 2, "trainer_AROMALADY", "Florista", ["Esta se llama Antonio.", "Está triste porque le has mirado mal."],
    :otra => ["Hoy Antonio está mejor.", "Pero no te acerques mucho, por si acaso."]
  v 309, 8, 10, 2, "NPC custom 20", "Dueña de los recreativos", ["El récord es de un tal XxFeLiXxX.", "Viene cada día a mirarlo y se va."], :hace => :recreativos
  v 310, 9, 6, 2, "NPC custom 27", "Vendedor", ["Todos nuevos, jefe.", "Este se le cayó a un señor hace un rato."], :hace => :moviles
  v 311, 10, 9, 2, "trainer_CHANNELER", "Astróloga", ["El destino está escrito.", "Lo que pasa es que tengo mala letra."], :hace => :horoscopo

  #-----------------------------------------------------------------------------
  # Plaza de Toros
  #-----------------------------------------------------------------------------
  v 312, 8, 10, 8, "Fachaman 3", "Señor del dominó", ["Reunión secreta. Prohibido el paso.", "Las torrijas están al fondo."], :hace => :torrijas
  v 312, 12, 9, 4, "Fachaman 3", "Señor del dominó", ["Me toca poner a mí desde las cinco.", "No me metas prisa, que esto es estrategia."]
  v 312, 18, 12, 2, "NPC 01", "Guarda del museo", ["Esto es un museo. No se toca nada.", "Bueno, la paja sí. Es de ayer."]
  v 313, 9, 11, 2, "NPC custom 12", "Galerista", ["Esto representa el vacío.", "No, espera, es la pared. La obra es la silla."], :hace => :galerista
  v 314, 10, 9, 2, "ESC_Tendero", "Tendero", ["Tengo de todo menos pan.", "Un chico lleva tres días preguntando si es integral."], :hace => :con_cromo, :cromo => :cachundra,
    :otra => ["Se dejó la lista de la compra. Pone «pan» cinco veces.", "La letra no era suya. Daba miedo."]
  v 315, 6, 9, 2, "trainer_TAMER", "Torero retirado", ["Me retiré invicto.", "Nunca llegué a salir."], :hace => :torero
  v 316, 11, 7, 2, "ESC_Senorasombrilla", "Señora con tapones", ["¿QUÉ?", "¡QUE SÍ, QUE VIVO AL LADO DE LA PLAZA!"],
    :otra => ["¿LAS CINCO? ¡NO, YO MERIENDO A LAS SEIS!"]
  v 317, 9, 9, 2, "trainer_ENGINEER", "Mudancero", ["El piano iba al quinto.", "El edificio tiene dos plantas."],
    :otra => ["Lo hemos dejado en el tejado. Por si crece."]
  v 317, 11, 9, 4, "Followers/MACHOKE", "Machoke", ["(Le tiemblan los cuatro brazos. Solo tiene dos.)"]
  v 318, 12, 8, 2, "NPC custom 14", "El de las chapas", ["Tengo tres mil chapas.", "Mi mujer dijo que ella o las chapas. La echo de menos."], :hace => :chapas
  v 319, 8, 9, 2, "NPC 02", "Futuro villano", ["De mayor quiero ser recluta.", "Te dan mochila."], :hace => :futuro_villano
  v 320, 6, 10, 2, "trainer_LEADER_Giovanni", "Abogado", ["Mi cliente Bilal es inocente.", "Hasta que abre la boca."],
    :otra => ["¿Que si cobro? En kebabs.", "La minuta la llevo en el cinturón."]

  #-----------------------------------------------------------------------------
  # Barrio de las Pozas
  #-----------------------------------------------------------------------------
  v 321, 17, 13, 4, "NPC 08", "Cajera", ["¿Bolsa? ¿Tarjeta? ¿Ganas de irse a casa?", "Pues ya somos dos."], :hace => :cajera
  v 321, 12, 10, 2, "ESC_Choni", "Clienta", ["El pan está al fondo del todo.", "Es para que compres otras once cosas por el camino."]
  v 321, 7, 7, 8, "ESC_Lorenzo", "Cliente", ["¿Dónde ponen la sal? La cambian cada semana.", "Lo hacen a propósito. Se ríen por las cámaras."]
  v 322, 9, 8, 2, "ESC_Madre", "Señora del accidente", ["El coche está fatal.", "Yo ya estaba así antes."], :hace => :accidentada
  v 323, 8, 9, 2, "NPC custom 1", "Conductor", ["Iba mirando el móvil, sí.", "Pero es que el vídeo era buenísimo."], :hace => :conductor,
    :otra => ["Sale Mister cayéndose de una silla.", "Dos veces. En la segunda, ya sin silla."]
  v 324, 9, 9, 2, "NPC custom 30", "Camionero", ["En el camión no hay nada.", "(El camión ruge.) Es el motor."], :hace => :camionero
  v 325, 11, 8, 2, "NPC 23", "Enfermera sin plaza", ["He curado a medio pueblo en esta cocina.", "El Centro Pokémon está enfrente. Da igual."], :hace => :enfermera
  v 326, 11, 8, 2, "NPC custom 24", "Chaval", ["¡NO HE PERDIDO, ES EL LAG!", "Y me toca siempre con el mismo. Un tal Félix."],
    :otra => ["Me ha escrito «ez». ¡A MÍ! ¡«EZ»!"]

  #-----------------------------------------------------------------------------
  # Pueblo del Canal
  #-----------------------------------------------------------------------------
  v 334, 9, 9, 2, "ESC_Jubilado", "Abuelo del pueblo", ["Aquí no pasa nada desde 1974.", "Y aquello fue un rebaño."], :hace => :rumor
  v 335, 10, 6, 8, "NPC custom 22", "Vecino asomado", ["Vi velas. Vi luces.", "Y vi a un chaval FLOTANDO."],
    :otra => ["Yo llamé a la policía. Y volvería a llamar.", "Mira, por ahí va una vaca. Voy a llamar."]
  v 336, 8, 8, 2, "ESC_Pueblerino", "Quesero", ["El queso lo hace ella.", "Yo pongo la etiqueta y me llevo el mérito."], :hace => :quesero
  v 336, 10, 8, 4, "Followers/MILTANK", "Miltank", ["(Muge. Sabe lo que vale.)"], :vivo => true
  v 337, 11, 8, 2, "trainer_FISHERMAN", "Pescador", ["Una vez pesqué uno ASÍ.", "(Abre los brazos y tira un jarrón.) Bueno, así."], :hace => :pescador
  v 338, 9, 9, 2, "ESC_Panchita", "Pastora", ["Cuento Mareep para no perderlas.", "Y claro, me duermo."], :hace => :pastora
  v 339, 10, 8, 2, "ESC_Kepler", "El que vino a desconectar", ["Me vine aquí a buscar paz.", "No hay cobertura. NO HAY COBERTURA."],
    :otra => ["He encontrado una raya. En el tejado.", "Si no vuelvo, ha merecido la pena."]
  v 340, 8, 7, 2, "NPC custom 19", "Nadie", ["Aquí no vive nadie.", "¿Yo? Yo soy Nadie. De los Nadie de toda la vida."],
    :otra => ["Si preguntan, no has visto a Nadie."]
  v 341, 6, 8, 2, "Followers/RATTATA", "Rattata", ["(Hay cien mochilas con una M y un kebab.)", "(El Rattata te mira. Tiene salsa en los bigotes.)"], :vivo => true
end
