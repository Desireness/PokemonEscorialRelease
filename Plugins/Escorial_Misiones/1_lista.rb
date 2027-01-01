#===============================================================================
# Pokémon Escorial - Misiones: la lista
#
# Aquí solo hay textos y condiciones. La pantalla está en 2_pantalla.rb.
#
# HISTORIA: pasos en orden. Se enseña el primero que no esté hecho.
#   :donde  sitio            :que    objetivo (sale en la pantalla)
#   :pista  cómo se hace (no sale: la dice Omanyte, ver 3_omanyte.rb)
#   :hecho  condición para pasar al siguiente
#   :antes  resumen de cuando ya está hecho (sale al volver a jugar)
#
# SECUNDARIAS: cada una por su cuenta.
#   :sale     cuándo aparece                  :medallas  si faltan, sale "???"
#   :empezada / :hecha   condiciones          :paso      qué toca ahora
#
# Atajos: sw(4) interruptor, auto(mapa, evento, "A") interruptor local,
#         medallas, objeto?(:KEBAB), en_equipo?(:BUDEW)
#===============================================================================
module EscorialMisiones
  module_function

  def sw(n);                   return $game_switches[n] == true; end
  def estuvo?(mapa);           return $PokemonGlobal.visitedMaps[mapa] == true; end
  def auto(mapa, ev, letra);   return $game_self_switches[[mapa, ev, letra]] == true; end
  def medallas;                return $player.badge_count; end
  def objeto?(id);             return $bag.has?(id); end
  def en_equipo?(especie);     return $player.party.any? { |p| !p.egg? && p.isSpecies?(especie) }; end

  HISTORIA = [
    { :donde => "La Plaza",
      :que   => "Escucha lo que dice Rober en la reunión.",
      :pista => "Habla con Charlie, que está en La Plaza.",
      :antes => "Estuviste en la reunión de Rober en La Plaza.",
      :hecho => proc { sw(83) } },
    { :donde => "Casa de Charlie",
      :que   => "Averigua dónde está el primer gimnasio.",
      :pista => "Reser lo sabe. Está en casa de Charlie, pero antes tendrás que ganarle.",
      :antes => "Le ganaste a Reser y te dijo dónde está el primer gimnasio.",
      :hecho => proc { sw(85) || sw(4) } },
    { :donde => "VivaGym, detrás de la Renfe",
      :que   => "Gana a Edu y consigue la 1ª medalla.",
      :pista => "Edu usa Pokémon de tipo Lucha. Los de tipo Volador, Psíquico y Hada le hacen daño.",
      :antes => "Le ganaste a Edu. Ya tienes la 1ª medalla.",
      :hecho => proc { sw(4) } },
    { :donde => "Casa de Charlie",
      :que   => "Cuéntale a la gente lo de la medalla.",
      :pista => "Están todos en el salón. Habla con Rober.",
      :antes => "Le contaste a la gente lo de la medalla.",
      :hecho => proc { sw(89) } },
    { :donde => "La Manguilla",
      :que   => "Busca a la banda que atacó a una señora.",
      :pista => "Sal de casa de Charlie. Se los ha visto por La Manguilla.",
      :antes => "Encontraste a la banda que atacó a la señora.",
      :hecho => proc { sw(90) } },
    { :donde => "Extensión Manguilla",
      :que   => "Derrota a Bilal, del Team Magreb.",
      :pista => "Baja por el camino de abajo a la derecha de La Manguilla. Bilal está al fondo.",
      :antes => "Derrotaste a Bilal, del Team Magreb.",
      :hecho => proc { sw(91) } },
    { :donde => "Casa de Charlie",
      :que   => "Gana a Reser, que guarda la sala de entrenamiento.",
      :pista => "Está pasadas las máquinas del casino. Si no le ganas, no te dejan ir al segundo gimnasio.",
      :antes => "Le ganaste a Reser y te abrió la sala de entrenamiento.",
      :hecho => proc { sw(93) } },
    { :donde => "Gimnasio Dual",
      :que   => "Gana a Javi y Geral y consigue la 2ª medalla.",
      :pista => "Se va por la derecha de la calle entre La Plaza y Los Jardines. Es un combate doble: uno usa Agua y el otro, Fuego.",
      :antes => "Les ganaste a Javi y a Geral. Ya tienes la 2ª medalla.",
      :hecho => proc { sw(97) } },
    { :donde => "Bosque de la Manguilla",
      :que   => "Encuentra a Hita antes de que le pase algo.",
      :pista => "Entra por el túnel de la Extensión Manguilla y sube hasta el claro.",
      :antes => "Encontraste a Hita en el Bosque de la Manguilla.",
      :hecho => proc { sw(102) } },
    { :donde => "La Plaza",
      :que   => "Habla con Javi y Geral.",
      :pista => "Están en la parte de abajo de La Plaza.",
      :antes => "Hablaste con Javi y Geral en La Plaza.",
      :hecho => proc { sw(103) } },
    { :donde => "Lonja del Monasterio",
      :que   => "Sube a San Lorenzo y busca a Hernán.",
      :pista => "Ve detrás de la Renfe y sigue hacia arriba. Pasa la Casita del Príncipe y sube toda la cuesta.",
      :antes => "Subiste a San Lorenzo y encontraste a Hernán en la Lonja.",
      :hecho => proc { sw(104) } },
    { :donde => "Lonja del Monasterio",
      :que   => "Gana a los cuatro del botellón de Hernán.",
      :pista => "Están al fondo a la derecha de la Lonja. Habla primero con Hernán. El olor a alcohol confunde a tus Pokémon.",
      :antes => "Les ganaste a los cuatro del botellón de Hernán.",
      :hecho => proc { sw(106) } },
    { :donde => "Calle del Gimnasio, San Lorenzo",
      :que   => "Gana a Hernán y consigue la 3ª medalla.",
      :pista => "Sube por Floridablanca, la Plaza de la Constitución y la Calle del Rey. Hernán usa Pokémon de tipo Volador.",
      :antes => "Le ganaste a Hernán. Ya tienes la 3ª medalla.",
      :hecho => proc { sw(6) } },
    { :donde => "La Plaza",
      :que   => "Vuelve con el grupo.",
      :pista => "Están todos en La Plaza, en El Escorial.",
      :antes => "Volviste a La Plaza con el grupo.",
      :hecho => proc { sw(125) } },
    { :donde => "Callejón del BM",
      :que   => "Recupera el balón en casa de Wael.",
      :pista => "El callejón sale de la calle que hay junto a la Renfe. Mohsin te espera al lado de la escalera.",
      :antes => "Recuperaste el balón en casa de Wael.",
      :hecho => proc { sw(127) } },
    { :donde => "Casa de Wael",
      :que   => "Sal de ahí con el balón.",
      :pista => "Baja al garaje y ve hacia la puerta. Cúrate antes, por si acaso.",
      :antes => "Saliste de casa de Wael con el balón.",
      :hecho => proc { sw(131) } },
    { :donde => "La Plaza",
      :que   => "Vuelve a La Plaza con el balón.",
      :pista => "Charlie te está esperando.",
      :antes => "Llevaste el balón a La Plaza.",
      :hecho => proc { sw(139) } },
    { :donde => "Feria medieval",
      :que   => "Pásalo bien: prueba 3 actividades de la feria.",
      :pista => "Hay puestos en La Plaza, en Los Jardines y en la calle que los une.",
      :progreso => proc { [EscorialMisiones.juegos_feria, 3] },
      :antes => "Te lo pasaste bien en la feria medieval.",
      :hecho => proc { sw(141) || sw(142) } },
    { :donde => "La Plaza",
      :que   => "Vuelve a La Plaza, que hay gente nueva.",
      :pista => "Jorge y Duna están por allí.",
      :antes => "Volviste a La Plaza, que había gente nueva.",
      :hecho => proc { sw(142) } },
    { :donde => "Estudio de tatuajes, Calle del Rey",
      :que   => "Gana a Duna y consigue la 4ª medalla.",
      :pista => "Vacía los canales con los depósitos de tinta. El orden es morado, rosa, morado y azul. Duna usa Pokémon de tipo Siniestro.",
      :antes => "Le ganaste a Duna. Ya tienes la 4ª medalla.",
      :hecho => proc { sw(7) } },
    { :donde => "Calle del Rey",
      :que   => "Sal del estudio de tatuajes.",
      :pista => "El profesor Pedro quiere contarte algo.",
      :antes => "Saliste del estudio de tatuajes.",
      :hecho => proc { sw(148) } },
    { :donde => "Casita del Príncipe",
      :que   => "Investiga al Pokémon alfa que ha visto Pedro.",
      :pista => "Está bajando la Cuesta de San Lorenzo. Mira en la entrada de la Casita.",
      :antes => "Investigaste al Pokémon alfa de la Casita del Príncipe.",
      :hecho => proc { sw(149) } },
    { :donde => "Jardín de los Estufines",
      :que   => "Sigue a los del Team Friki y encuentra al alfa.",
      :pista => "Cruza la Casita por dentro y sal por la puerta de atrás. Son varios combates seguidos: cúrate antes.",
      :antes => "Seguiste a los del Team Friki por el Jardín de los Estufines.",
      :hecho => proc { sw(152) } },
    { :donde => "Biblioteca de La Plaza",
      :que   => "Libera la biblioteca del Team Magreb.",
      :pista => "Gana a Adil, que tapa la puerta. Dentro hay tres combates por planta. Lleva antídotos para la última.",
      :progreso => proc { [[166, 167, 168].count { |n| EscorialMisiones.sw(n) }, 3] },
      :antes => "Echaste al Team Magreb de la biblioteca.",
      :hecho => proc { sw(163) } },
    { :donde => "Biblioteca de La Plaza",
      :que   => "Descubre qué buscaba el Team Magreb.",
      :pista => "Habla con las bibliotecarias en la planta baja.",
      :antes => "Descubriste qué buscaba el Team Magreb en la biblioteca.",
      :hecho => proc { sw(174) } },
    { :donde => "Casa de Jorge",
      :que   => "Busca al líder del 5º gimnasio.",
      :pista => "Sal por la izquierda de la Plaza del Ayuntamiento y sigue recto. Es la casa grande de tejado naranja.",
      :antes => "Fuiste a casa de Jorge a buscar al líder.",
      :hecho => proc { sw(175) } },
    { :donde => "El Corte Inglés y Pueblo del Canal",
      :que   => "Ve con Edu al rodaje de Jorge.",
      :pista => "Baja desde San Lorenzo a El Corte Inglés. Luego cruza el puente del canal.",
      :antes => "Llegaste con Edu al rodaje de Jorge.",
      :hecho => proc { sw(177) } },
    { :donde => "Pueblo en ruinas",
      :que   => "Vigila mientras graban el corto.",
      :pista => "Si dices la verdad a la policía, no hay combates. Pero entonces Jorge será más difícil.",
      :antes => "Vigilaste mientras grababan el corto de Jorge.",
      :hecho => proc { sw(179) } },
    { :donde => "Casa de Jorge",
      :que   => "Vuelve a casa de Jorge.",
      :pista => "Te espera en la puerta. Puede que haya policías por el camino.",
      :antes => "Volviste a casa de Jorge.",
      :hecho => proc { sw(182) } },
    { :donde => "Casa de Jorge",
      :que   => "Gana a Jorge y consigue la 5ª medalla.",
      :pista => "Baja al sótano y gana a los tres del plató para apagar las barreras. Jorge usa Eléctrico: el Tierra va de lujo.",
      :progreso => proc { [[183, 184, 185].count { |n| EscorialMisiones.sw(n) }, 3] },
      :antes => "Le ganaste a Jorge. Ya tienes la 5ª medalla.",
      :hecho => proc { sw(8) } },
    { :donde => "Casa de Charlie",
      :que   => "Ve a ver a Rober, que tiene algo para ti.",
      :pista => "Está en el salón de casa de Charlie.",
      :antes => "Rober te dio lo que tenía para ti.",
      :hecho => proc { sw(187) } },
    { :donde => "La Plaza",
      :que   => "Gana a Mister.",
      :pista => "Ojo con su Dugtrio, que sale el último. Su tormenta de arena envenena y paraliza.",
      :antes => "Le ganaste a Mister en La Plaza.",
      :hecho => proc { sw(188) } },
    { :donde => "Anfiteatro de La Manguilla",
      :que   => "Encuentra al segundo Pokémon alfa.",
      :pista => "Se va por el Camino Entrevías, abajo a la derecha de La Manguilla. Son tres combates seguidos sin curarte.",
      :antes => "Encontraste al segundo Pokémon alfa en el anfiteatro.",
      :hecho => proc { sw(193) } },
    { :donde => "Cima de Abantos",
      :que   => "Averigua cómo bajar al pueblo.",
      :pista => "Habla con el anciano y sal de la caseta.",
      :antes => "Bajaste al pueblo desde la Cima de Abantos.",
      :hecho => proc { sw(196) } },
    { :donde => "El Corte Inglés",
      :que   => "Es tu primer día de curro. No llegues tarde.",
      :pista => "Baja por el Sendero, el Collado y los Prados. Entra en la Cueva del Arroyo y sube por la cuerda. Cruza el Huerto y las Faldas y ve a El Corte Inglés.",
      :antes => "Empezaste a currar en El Corte Inglés.",
      :hecho => proc { sw(197) } },
    { :donde => "El Corte Inglés",
      :que   => "Averigua dónde se mete Mohsin.",
      :pista => "Pregunta a las dependientas planta por planta, empezando por la baja.",
      :progreso => proc { [[198, 199, 200, 130].count { |n| EscorialMisiones.sw(n) }, 4] },
      :antes => "Descubriste dónde se mete Mohsin.",
      :hecho => proc { sw(130) } },
    { :donde => "Sótano de El Corte Inglés",
      :que   => "Gana a Mohsin y consigue la 6ª medalla.",
      :pista => "Baja en el ascensor. Mohsin usa Hielo: Fuego, Lucha, Roca y Acero le hacen daño.",
      :antes => "Le ganaste a Mohsin. Ya tienes la 6ª medalla.",
      :hecho => proc { sw(9) } },
    { :donde => "El Corte Inglés",
      :que   => "Termina tu jornada.",
      :pista => "La encargada te espera en la planta baja.",
      :antes => "Terminaste tu jornada en El Corte Inglés.",
      :hecho => proc { sw(202) } },
    # Guion6
    { :donde => "Monasterio",
      :que   => "El profe dice que vayas al Monasterio.",
      :pista => "El Team Magreb anda allí.",
      :antes => "Echaste a Wael y a los suyos del Monasterio.",
      :hecho => proc { sw(248) } },
    # Guion6
    { :donde => "Base del Team Magreb",
      :que   => "Asalta la base del Team Magreb.",
      :pista => "Está detrás de la casa del cuadro, cerca de Los Jardines.",
      :antes => "Asaltaste la base del Team Magreb.",
      :hecho => proc { sw(253) } },
    # Guion6
    { :donde => "Monte Abantos",
      :que   => "Javi te espera en Abantos.",
      :pista => "Se sube por el Paseo de Carlos III.",
      :antes => "Te encontraste con Javi en Abantos.",
      :hecho => proc { sw(254) } },
    # Guion7
    { :donde => "Cima de Abantos",
      :que   => "Sube a la cima de Abantos.",
      :pista => "El Team Friki anda por el camino.",
      :antes => "Le ganaste a Aron, el líder del Team Friki, en la cima de Abantos.",
      :hecho => proc { sw(257) } },
    { :donde => "Casa del profesor Pedro",
      :que   => "Cuéntale al profe lo que ha pasado en Abantos.",
      :pista => "El profe os espera en su casa. Está todo el grupo.",
      :antes => "Os reunisteis en casa del profesor Pedro.",
      :hecho => proc { sw(258) || sw(10) } },
    { :donde => "Catacumbas del Monasterio",
      :que   => "Gana a Rober y consigue la 7ª medalla.",
      :pista => "Entra por la puerta de la Lonja y habla con el guía. Abajo, enciende los dos candelabros. Rober usa Acero.",
      :progreso => proc { [[203, 204].count { |n| EscorialMisiones.sw(n) }, 2] },
      :antes => "Le ganaste a Rober. Ya tienes la 7ª medalla.",
      :hecho => proc { sw(10) } },
    # Guion12
    { :donde => "Ermita de la Virgen de Gracia",
      :que   => "Encárgate del perro rabioso.",
      :pista => "Junto a la cueva, al lado de la ermita.",
      :antes => "Te encargaste del alfa de la ermita.",
      :hecho => proc { sw(262) } },
    { :donde => "Los Jardines",
      :que   => "Acaba con la plaga de Pidoves.",
      :pista => "Algún alfa los está controlando.",
      :antes => "Limpiaste los Jardines de Pidoves.",
      :hecho => proc { sw(263) } },
    { :donde => "Bajada de San Lorenzo",
      :que   => "Gana las tres fichas del reto.",
      :pista => "El casino es el edificio negro y rojo de la Bajada de San Lorenzo. Habla con Cachundra y gana en la ruleta, las cartas y las tragaperras.",
      :progreso => proc { [[205, 206, 207].count { |n| EscorialMisiones.sw(n) }, 3] },
      :antes => "Ganaste las tres fichas del casino.",
      :hecho => proc { sw(209) } },
    { :donde => "Sala VIP del casino",
      :que   => "Gana a Cachundra.",
      :pista => "Está detrás de la puerta de las tres fichas. Sus Pokémon son muy fuertes, pero todos tienen algún fallo.",
      :antes => "Le ganaste a Cachundra.",
      :hecho => proc { sw(210) || sw(264) } },
    { :donde => "Sala VIP del casino",
      :que   => "Gana a Lorena y consigue la 8ª medalla.",
      :pista => "Lorena usa Pokémon de tipo Hada. Los ataques de Acero y Veneno le hacen daño.",
      :antes => "Le ganaste a Lorena. Ya tienes la 8ª medalla.",
      :hecho => proc { sw(264) } },
    { :donde => "Bajada de San Lorenzo",
      :que   => "Sal del casino.",
      :pista => "Te van a llamar al móvil en cuanto salgas a la calle.",
      :antes => "Aron te llamó: tiene a uno de los tuyos en su base.",
      :hecho => proc { sw(266) } },
    { :donde => "Nave del Team Friki, en el Ensanche",
      :que   => "Entra en la base del Team Friki.",
      :pista => "Desde la Calle de las Afueras, coge la calle de la derecha. La nave azul está en las obras del Ensanche.",
      :antes => "Entraste en la base del Team Friki.",
      :hecho => proc { sw(267) || sw(274) } },
    { :donde => "Nave del Team Friki, en el Ensanche",
      :que   => "Gana a los admins y llega hasta Aron.",
      :pista => "Están repartidos por las dos plantas de la nave. Aron está arriba del todo. Cúrate antes de subir.",
      :progreso => proc { [[268, 269, 271, 272, 273].count { |n| EscorialMisiones.sw(n) }, 5] },
      :antes => "Derrotaste a Aron y a todo el Team Friki.",
      :hecho => proc { sw(274) } },
    { :donde => "Nave del Team Friki, en el Ensanche",
      :que   => "Sal de la nave.",
      :pista => "Fuera te espera la policía.",
      :antes => "La policía se llevó al Team Friki.",
      :hecho => proc { sw(275) } },
    { :donde => "Casa del profesor Pedro",
      :que   => "Escucha lo que tiene que decirte el profe.",
      :pista => "El profe quiere proponerte un reto antes de la Liga.",
      :antes => "El profesor Pedro te retó a un torneo en Abantos.",
      :hecho => proc { sw(277) } },
    { :donde => "Cima de Abantos",
      :que   => "Gana a todo el grupo.",
      :pista => "Van en el orden que tú quieras. Pedro te retará él solo cuando hayas ganado a los demás.",
      :progreso => proc { [TORNEO_ABANTOS.keys.count { |id| EscorialMisiones.auto(250, id, "A") }, TORNEO_ABANTOS.length] },
      :antes => "Ganaste el torneo de Abantos. ¡A por la Liga!",
      :hecho => proc { sw(278) } },
    { :donde => "Monasterio",
      :que   => "Entra en la Liga y enseña tus medallas.",
      :pista => "Se entra por el Monasterio. Cada líder querrá ver la suya.",
      :progreso => proc { [(287..294).count { |n| EscorialMisiones.sw(n) }, 8] },
      :antes => "Llegaste al Salón del Alto Mando.",
      :hecho => proc { sw(285) } },
    { :donde => "Salón del Alto Mando",
      :que   => "Gana a los tres primeros Jinetes.",
      :pista => "Félix, Wael y Hita, en el orden que quieras. El cuarto no abre hasta que caigan los tres.",
      :progreso => proc { [(280..282).count { |n| EscorialMisiones.sw(n) }, 3] },
      :antes => "Ganaste a Félix, a Wael y a Hita.",
      :hecho => proc { sw(283) || (sw(280) && sw(281) && sw(282)) } },
    { :donde => "Sala del Hambre",
      :que   => "Gana a Mister, el último Jinete.",
      :pista => "Está viendo Discord. Insiste. Y no te fíes: después del primer combate hay otro.",
      :antes => "Ganaste a Mister. Dos veces.",
      :hecho => proc { sw(283) } },
    { :donde => "Sala del Campeón",
      :que   => "Gana al campeón.",
      :pista => "Guarda antes de entrar. Y lleva algo de Fuego, de Lucha o de Tierra.",
      :antes => "Ganaste la Liga. ¡Eres el campeón!",
      :hecho => proc { sw(284) } },
    # Postliga
    { :donde => "Casa de Charlie",
      :postliga => true,   # De aquí en adelante no sale si EscorialPostliga::ABIERTA es false
      :que   => "Ve a ver a Charlie. Están todos allí.",
      :pista => "Date una vuelta por la calle. Charlie te va a escribir.",
      :antes => "Los del grupo te felicitaron. Raúl y Mohsin han desaparecido.",
      :hecho => proc { sw(310) } },
    { :donde => "Callejón del BM",
      :que   => "Busca pistas en casa de Mohsin.",
      :pista => "Es la casa del Callejón del BM. Mira bien los muebles.",
      :antes => "Leíste el diario de Mohsin. Faltaban hojas.",
      :hecho => proc { sw(311) } },
    { :donde => "Ermita de la Virgen de Gracia",
      :que   => "Ayuda a la Guardia Civil en la ermita.",
      :pista => "La ermita está pasada La Herrería.",
      :antes => "En la ermita se pegaban el Team Facha y el Team Magreb.",
      :hecho => proc { sw(312) || sw(313) } },
    { :donde => "Cueva de la ermita",
      :que   => "Entra en la cueva y mira qué traman.",
      :pista => "La puerta de la ermita que siempre estaba cerrada ya se puede cruzar.",
      :antes => "Hita y Osama abrieron un agujero en la cueva. Trabajan juntos.",
      :hecho => proc { sw(313) } },
    { :donde => "Claro de la ermita",
      :que   => "Sigue a Hita y a Osama.",
      :pista => "Se fueron por el agujero del fondo de la cueva.",
      :antes => "Ganaste a Oscar. Frikis, fachas y magrebíes siguen a un mismo jefe.",
      :hecho => proc { sw(314) } },
    { :donde => "Casa de Raúl",
      :que   => "Busca pistas en casa de Raúl.",
      :pista => "Está en Las dos calles. Baja al búnker y llega hasta el fondo.",
      :antes => "La casa de Raúl estaba destrozada. Alex tampoco sabe nada de él.",
      :hecho => proc { sw(315) } },
    { :donde => "Las dos calles",
      :que   => "Sal de casa de Raúl.",
      :pista => "Alguien te va a escribir.",
      :antes => "Alguien te ha amenazado. Y hay más ataques.",
      :hecho => proc { sw(316) } },
    { :donde => "El Ensanche",
      :que   => "Echa al Team Magreb del Ensanche.",
      :pista => "Desde la Calle de las Afueras, coge la calle de la derecha. Busca en la finca del fondo.",
      :antes => "Osama y los suyos huyeron del Ensanche, pero ya han montado todas las torres.",
      :hecho => proc { sw(317) } },
    { :donde => "El Ensanche",
      :que   => "Mira la torre que han montado en la finca.",
      :pista => "Está en el huerto, con una pantalla al lado.",
      :antes => "En la torre del Ensanche salía otro punto.",
      :hecho => proc { sw(318) } },
    { :donde => "Anfiteatro de La Manguilla",
      :que   => "Ve al punto que salía en la torre. Continuará...",
      :pista => "De momento no hay más.",
      :antes => "Pusiste orden en el anfiteatro.",
      :hecho => proc { false } }
  ]

  SECUNDARIAS = [
    { :nombre => "El reto de Raúl",
      :donde  => "Extensión Manguilla",
      :premio => "Curaportátil y Mineral Evolutivo",
      :sale   => proc { sw(91) },
      :paso   => proc { "Gana a Raúl. Lleva el equipo al nivel 30." },
      :hecha  => proc { auto(86, 16, "A") } },
    { :nombre => "El ladrón de la despensa",
      :donde  => "Colindante Jardines",
      :premio => "10 Veloz Ball",
      :sale   => proc { sw(83) },
      :empezada => proc { sw(111) },
      :paso   => proc {
        next "Cuéntale al señor lo que has visto." if sw(112)
        next "Sube al desván, a ver quién roba." if sw(111)
        next "Habla con el señor de la despensa."
      },
      :hecha  => proc { sw(113) } },
    { :nombre => "La señora de luto",
      :donde  => "Colindante Jardines",
      :premio => "Greavard o un Hechizo",
      :sale   => proc { sw(118) },
      :empezada => proc { sw(118) },
      :paso   => proc {
        next "Vuelve con la señora de luto." if sw(300)
        next "Busca a Greavard al fondo del cementerio."
      },
      :hecha  => proc { sw(301) } },
    { :nombre => "Billete de revisor perdido",
      :donde  => "RENFE",
      :premio => "2 Superpociones y 3 Super Ball",
      :sale   => proc { sw(83) },
      :empezada => proc { objeto?(:BILLETE) },
      :paso   => proc {
        next "Devuélvele el billete al revisor." if objeto?(:BILLETE)
        next "Busca el billete por detrás de la estación."
      },
      :hecha  => proc { auto(84, 9, "A") } },
    { :nombre => "Un kebab para un caballero",
      :donde  => "La Manguilla",
      :premio => "MT21 Brillo Mágico",
      :sale   => proc { sw(83) },
      :empezada => proc { auto(32, 1, "B") || objeto?(:KEBAB) },
      :paso   => proc {
        next "Mister pasa de ti. Insiste hasta que quiera combatir." if !auto(32, 1, "B")
        next "Llévale el kebab a Mister." if objeto?(:KEBAB)
        next "Compra un kebab en La Plaza."
      },
      :hecha  => proc { auto(32, 1, "C") } },
    { :nombre => "El concurso del payaso",
      :donde  => "Calle Plaza - Jardines",
      :premio => "Una piedra evolutiva a elegir",
      :sale   => proc { sw(83) },
      :paso   => proc { "Acierta sus tres preguntas. Vive en la casa rosa." },
      :hecha  => proc { sw(114) } },
    { :nombre => "Paqui busca un Budew",
      :donde  => "La Plaza",
      :premio => "Un Farfetch'd llamado Puerro",
      :sale   => proc { sw(83) },
      :empezada => proc { en_equipo?(:BUDEW) },
      :paso   => proc {
        next "Enséñale tu Budew a Paqui." if en_equipo?(:BUDEW)
        next "Hay Budew en la hierba de Los Jardines." if medallas < 2
        next "Ya no quedan en Los Jardines. Prueba en el Pantano del Safari (4ª generación, Común)."
      },
      :hecha  => proc { auto(48, 53, "A") } },
    { :nombre => "El Sentret fugado",
      :perdible => true,   # se va con la feria
      :donde  => "Los Jardines, en la feria",
      :premio => "Cascabel Alivio",
      :sale   => proc { auto(230, 231, "A") || (sw(139) && !sw(7)) },
      :empezada => proc { sw(144) },
      :paso   => proc {
        next "Llévaselo a su dueña." if sw(145)
        next "Arrincónalo cerca del pozo de piedra." if sw(144)
        next "Habla con la chica que ha perdido a su Sentret."
      },
      :hecha  => proc { auto(230, 231, "A") } },
    { :nombre => "Un huevo para Pedro",
      :donde  => "Cuesta de San Lorenzo",
      :premio => "Por descubrir",
      :sale   => proc { sw(215) },
      :empezada => proc { sw(215) },
      :paso   => proc {
        next "Llévale el huevo al profesor Pedro." if !sw(216)
        next "Pedro investiga el huevo. Vuelve con 4 medallas." if medallas < 4
        next "Vuelve a hablar con el profesor Pedro."
      },
      :hecha  => proc { sw(217) } },
    { :nombre => "El hijo vago",
      :donde  => "Cuesta de San Lorenzo",
      :premio => "MT101 Espabila",
      :sale   => proc { sw(246) },
      :empezada => proc { sw(246) },
      :paso   => proc {
        next "Cuéntale a la madre que se ha ido." if sw(219)
        next "Gánale un combate al hijo."
      },
      :hecha  => proc { sw(220) } },
    { :nombre => "Un Arboliva mustio",
      :donde  => "Calle Floridablanca",
      :premio => "Vidasfera",
      :sale   => proc { sw(224) },
      :empezada => proc { sw(224) },
      :paso   => proc {
        next "Trae 5 Bayas Aranja, 3 Meloc, 3 Zreza y 1 Zidra. Las venden en la Renfe."
      },
      :hecha  => proc { sw(225) } },
    { :nombre => "Las llaves perdidas",
      :donde  => "Calle Floridablanca",
      :premio => "Gafas Elección",
      :sale   => proc { sw(227) },
      :empezada => proc { sw(227) },
      :paso   => proc {
        next "Devuélvele las llaves a su dueño." if sw(228)
        next "Busca al Pokémon llavero en la Casita del Príncipe."
      },
      :hecha  => proc { sw(229) } },
    # --- Añadidas el 28 dic: existían en el juego y no salían aquí ---
    { :nombre => "El motor del ingeniero",
      :donde  => "Detrás Renfe",
      :premio => "Magearna y el taller",
      :sale   => proc { sw(115) },
      :empezada => proc { sw(115) },
      :paso   => proc {
        next "Lleva las 5 piezas metálicas al ingeniero." if !sw(116)
        next "Magearna duerme en la Casita. Vuelve con 8 medallas." if medallas < 8
        next "Despierta a Magearna en la Casita del Príncipe."
      },
      :hecha  => proc { sw(117) } },
    { :nombre => "Galope en el cementerio",
      :donde  => "Cementerio",
      :premio => "Charcadet y su armadura",
      :sale   => proc { sw(306) },
      :empezada => proc { sw(306) },
      :paso   => proc { "Busca al alfa de noche, delante del panteón." },
      :hecha  => proc { sw(307) } },
    { :nombre => "Se busca Growlithe",
      :donde  => "Cuesta de San Lorenzo",
      :premio => "MT28 Excavar",
      :sale   => proc { sw(303) },
      :empezada => proc { sw(303) },
      :paso   => proc {
        next "Vuelve con el señor de los carteles." if sw(304)
        next "Busca al Growlithe por Los Jardines."
      },
      :hecha  => proc { sw(305) } },
    { :nombre => "Un recado de Gerardo",
      :donde  => "Sala de entrenamiento",
      :premio => "Otro Huevo Suerte",
      :sale   => proc { !EscorialHuevo.datos[:recado].nil? },
      :empezada => proc { true },
      :paso   => proc {
        next "Vuelve con Gerardo, que te debe algo." if EscorialHuevo.datos[:recado] == :entregado
        next "El huevo se ha roto. Pídele otro a Gerardo." if EscorialHuevo.datos[:recado] == :roto
        next "Lleva el huevo a la Ermita sin que caiga ninguno de tus Pokémon."
      },
      :hecha  => proc { EscorialHuevo.datos[:recado] == :hecho } },
    { :nombre => "Los tres ad-libs",
      :donde  => "Cuesta de San Lorenzo",
      :premio => "Una piedra evolutiva a elegir",
      :sale   => proc { estuvo?(262) },
      :paso   => proc { "Adivina de quién es cada ad-lib." },
      :hecha  => proc { sw(211) } },
    { :nombre => "¿Quién se pica más?",
      :donde  => "Cuesta de San Lorenzo",
      :premio => "Cinta Aguante",
      :sale   => proc { estuvo?(264) },
      :paso   => proc { "Ordena al grupo por quién se enfada más en las carreras del GTA." },
      :hecha  => proc { sw(213) } },
    { :nombre => "Un Doduo para el corral",
      :donde  => "Cuesta de San Lorenzo",
      :premio => "Un Pinsir",
      :sale   => proc { estuvo?(265) },
      :empezada => proc { en_equipo?(:DODUO) },
      :paso   => proc { (en_equipo?(:DODUO)) ? "Enséñale tu Doduo a la señora." : "Consigue un Doduo para la señora." },
      :hecha  => proc { sw(214) } },
    { :nombre => "Devoción por Magikarp",
      :donde  => "Calle Floridablanca",
      :premio => "MT102 Hidroariete",
      :sale   => proc { estuvo?(273) },
      :empezada => proc { en_equipo?(:MAGIKARP) },
      :paso   => proc { "Pesca un Magikarp y enséñaselo al pokémaniaco." },
      :hecha  => proc { sw(222) } },
    { :nombre => "El Magikarp de nivel 100",
      :donde  => "Calle Floridablanca",
      :premio => "Un Magikarp muy especial",
      :sale   => proc { sw(222) },
      :paso   => proc { "Dicen que hay uno en Los Jardines. Llévaselo al pokémaniaco." },
      :hecha  => proc { sw(223) } },
    { :nombre => "Un Vulpix por un Tepig",
      :donde  => "Plaza de la Constitución",
      :premio => "Un Tepig",
      :sale   => proc { estuvo?(285) },
      :empezada => proc { en_equipo?(:VULPIX) },
      :paso   => proc { (en_equipo?(:VULPIX)) ? "Cámbiale tu Vulpix al señor." : "Consigue un Vulpix para el señor." },
      :hecha  => proc { sw(238) } },
    { :nombre => "Ganarle al líder",
      :donde  => "Calle del Rey",
      :premio => "MT51 Respiro",
      :sale   => proc { estuvo?(287) },
      :empezada => proc { sw(6) },
      :paso   => proc { (sw(6)) ? "Cuéntale al señor que le has ganado a Hernán." : "Gana a Hernán y vuelve a ver al señor." },
      :hecha  => proc { sw(240) } },
    { :nombre => "Un compañero de piedra",
      :donde  => "Calle del Rey",
      :premio => "MT71 Roca Afilada",
      :sale   => proc { estuvo?(291) },
      :paso   => proc { "Dale un Pokémon de tipo Roca al señor. Ojo, que no lo devuelve." },
      :hecha  => proc { sw(242) } }
  ]

  #-----------------------------------------------------------------------------
  # Consultas
  #-----------------------------------------------------------------------------
  def juegos_feria
    return 0 if !defined?(EscorialFeria) || !EscorialFeria.respond_to?(:hechas)
    return [EscorialFeria.hechas.count { |c| !c.start_with?("premio_") }, 3].min
  end

  def cumple?(condicion)
    return (condicion) ? module_eval_proc(condicion) == true : false
  end

  # Las condiciones se leen desde este módulo para poder usar los atajos
  def module_eval_proc(p)
    return EscorialMisiones.instance_exec(&p)
  end

  # Paso actual de la historia (nil si ya no queda nada hecho)
  def historia
    return HISTORIA if EscorialPostliga.abierta?
    return HISTORIA.take_while { |h| !h[:postliga] }
  end

  def paso_historia
    return historia.find { |h| !cumple?(h[:hecho]) }
  end

  # [estado, misión]: :en_curso, :nueva, :hecha o :bloqueada, en ese orden
  def secundarias
    ret = []
    SECUNDARIAS.each do |m|
      if cumple?(m[:hecha])
        ret.push([:hecha, m])
      elsif m[:medallas] && medallas < m[:medallas]
        ret.push([:bloqueada, m])
      elsif m[:sale].nil? || cumple?(m[:sale])
        ret.push([cumple?(m[:empezada]) ? :en_curso : :nueva, m])
      end
    end
    orden = [:en_curso, :nueva, :bloqueada, :hecha]
    return ret.each_with_index.sort_by { |e, i| [orden.index(e[0]), i] }.map { |e, _i| e }
  end

  # Pista del paso actual, en trozos de dos líneas como mucho
  def trozos_pista
    h = paso_historia
    texto = (h) ? h[:pista] : "Por ahora no sé qué más decirte. Ya lo has hecho todo."
    ret = []
    _INTL(texto).split(/(?<=[.!?]) /).each do |frase|
      if ret.last && ret.last.length + frase.length < 70
        ret[-1] += " " + frase
      else
        ret.push(frase)
      end
    end
    return ret
  end

  # Para que la diga cualquier personaje: EscorialMisiones.pista("Nombre")
  def pista(nombre = nil)
    NameBox.load(nombre) if nombre
    trozos_pista.each { |t| pbMessage(t) }
    NameBox.dispose if nombre
  end
end
