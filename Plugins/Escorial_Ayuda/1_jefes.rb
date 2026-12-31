#===============================================================================
# Pokémon Escorial - Ayuda al que se atasca: jefes y textos
#
# Solo en Normal. A la 3ª derrota contra el mismo jefe llama un amigo, dice qué
# le va mal al rival, qué Pokémon buscar y dónde, y manda curas. Desde la 5ª deja
# el suyo prestado para ese combate. El rival no cambia nunca.
#
#   :rival    [tipo, versiones de trainers.txt]    :llama  cómo se le nombra
#   :amigo    quién ayuda (el que llama y el que presta)
#   :busca    [especie, mapa]: solo para comprobar que la pista es verdad
#   :pista    lo que dice (cajas de dos líneas)
#   :presta   uno de PRESTADOS
#
# Si se cambia el equipo de un jefe o los salvajes de esa zona, revisar su pista.
# Textos de Claude, para que los cambie Mohsin.
#===============================================================================
module EscorialAyuda
  DERROTAS_PISTA    = 3
  DERROTAS_PRESTAMO = 5

  # {1} es el nombre del jefe y {2} el Pokémon que presta
  LLAMADA_PISTA    = ["Me han dicho que {1} te ha ganado ya tres veces.", "Jajajaja. Perdón. Escucha, anda."]
  LLAMADA_REGALO   = ["Y mira la mochila, que te he mandado unas curas."]
  LLAMADA_PRESTAMO = ["Cinco veces, bro. CINCO.", "Mira, para la próxima contra {1} te dejo a mi {2}.",
                      "Pero me lo devuelves, ¿eh? Que te conozco."]
  OFERTA           = "{1} te deja a su {2} para este combate. ¿Lo usas?"
  QUIEN_SE_QUEDA   = "Llevas el equipo lleno. ¿Quién se queda fuera?"
  DEVUELTO         = "(Le devuelves {2} a {1}.)"

  # Curas según las medallas: [hasta, [objeto, cantidad]...]
  CURAS = [[2, [:SUPERPOTION, 3], [:REVIVE, 1]], [5, [:HYPERPOTION, 3], [:REVIVE, 2]], [8, [:MAXPOTION, 3], [:REVIVE, 3]]]

  PRESTADOS = {
    :staravia   => { :especie => :STARAVIA, :naturaleza => :ADAMANT, :objeto => :SHARPBEAK, :evs => [:ATTACK, :SPEED],
                     :ataques => [:WINGATTACK, :AERIALACE, :QUICKATTACK, :DOUBLETEAM] },
    :starmie    => { :especie => :STARMIE, :naturaleza => :TIMID, :objeto => :LEFTOVERS, :evs => [:SPECIAL_ATTACK, :SPEED],
                     :ataques => [:SCALD, :PSYBEAM, :ICEBEAM, :RECOVER] },
    :bellibolt  => { :especie => :BELLIBOLT, :forma => 1, :habilidad => :HORADELDJ, :naturaleza => :MODEST, :objeto => :LEFTOVERS,
                     :evs => [:HP, :SPECIAL_ATTACK], :ataques => [:OCHOCEROOCHO, :DISCHARGE, :SLUDGEBOMB, :HYPERVOICE] },
    :conkeldurr => { :especie => :CONKELDURR, :forma => 1, :habilidad => :CHUTEDETREMBO, :naturaleza => :ADAMANT, :objeto => :LEFTOVERS,
                     :evs => [:HP, :ATTACK], :ataques => [:PUNOTESTOSTERONA, :DRAINPUNCH, :SEEDBOMB, :ROCKSLIDE] },
    :flygon     => { :especie => :FLYGON, :habilidad => :LEVITATE, :naturaleza => :JOLLY, :objeto => :LUMBERRY,
                     :evs => [:ATTACK, :SPEED], :ataques => [:DRAGONDANCE, :EARTHQUAKE, :DRAGONCLAW, :STONEEDGE] },
    :blaziken   => { :especie => :BLAZIKEN, :forma => 2, :habilidad => :CADENADEOPIUM, :naturaleza => :JOLLY, :objeto => :SITRUSBERRY,
                     :evs => [:ATTACK, :SPEED], :ataques => [:VENDAJEOSCURO, :FLAREBLITZ, :EARTHQUAKE, :SWORDSDANCE] },
    :typhlosion => { :especie => :TYPHLOSION, :forma => 2, :habilidad => :LOTOAZUL, :naturaleza => :TIMID, :objeto => :CHARCOAL,
                     :evs => [:SPECIAL_ATTACK, :SPEED], :ataques => [:ERUPCIONCELESTE, :FLAMETHROWER, :ICEBEAM, :EXTRASENSORY] },
    :aggron     => { :especie => :AGGRON, :forma => 2, :habilidad => :ALZAMIENTOBASTION, :naturaleza => :ADAMANT, :objeto => :LEFTOVERS,
                     :evs => [:HP, :ATTACK], :ataques => [:EMBESTIDAREAL, :STONEEDGE, :EARTHQUAKE, :ICEPUNCH] },
    :staraptor  => { :especie => :STARAPTOR, :forma => 2, :habilidad => :MIGRACIONBAJOCERO, :naturaleza => :JOLLY, :objeto => :SITRUSBERRY,
                     :evs => [:ATTACK, :SPEED], :ataques => [:AULLIDODELMORO, :BRAVEBIRD, :CLOSECOMBAT, :ICESHARD] },
    :talonflame => { :especie => :TALONFLAME, :forma => 1, :habilidad => :ULTIMAPARADA, :naturaleza => :JOLLY, :objeto => :SHARPBEAK,
                     :evs => [:ATTACK, :SPEED], :ataques => [:ALASDEJAGGER, :WILDCHARGE, :TAILWIND, :ROOST] },
    :toxtricity => { :especie => :TOXTRICITY, :forma => 2, :habilidad => :ENTRADAFULMINANTE, :naturaleza => :ADAMANT, :objeto => :LEFTOVERS,
                     :evs => [:ATTACK, :SPEED], :ataques => [:GUITARRAZOGUIONISTA, :KNOCKOFF, :DRAINPUNCH, :THUNDERPUNCH] }
  }

  JEFES = {
    # Gimnasios
    :edu => { :rival => [:GYMLEADEREDU, [0]], :llama => "Edu", :amigo => "Mohsin", :presta => :staravia, :busca => [:ROOKIDEE, 85],
      :pista => ["Edu va entero de tipo Lucha. Métele Volador.",
                 "En la hierba de la Renfe sale Rookidee. Con ese vuelan los cinco."] },
    :javi => { :rival => [:LEADER_JAVI, [0]], :llama => "Javi", :amigo => "Ralf", :presta => :starmie, :busca => [:LOTAD, 79],
      :pista => ["Contra esos dos, un Lotad. Sí, el del nenúfar. No te rías.",
                 "Es Agua y Planta: le pega a los de fuego y a los de agua. Se pesca en Los Jardines.",
                 "¿Sin caña? Enséñale uno de Agua al pescador de la Extensión Manguilla.",
                 "Y si no tienes ninguno, Chinchou, en la pradera del Safari, 2ª generación."] },
    :hernan => { :rival => [:LEADER_HERNAN, [0]], :llama => "Hernán", :amigo => "Reser", :presta => :bellibolt, :busca => [:LUXIO, 90],
      :pista => ["Hernán es todo Volador, y tres son además de Agua. Eléctrico y a correr.",
                 "En el Camino Entrevías sale Luxio. Ojo con los de Tierra, que a volar no llegan."] },
    :duna => { :rival => [:LEADER_DUNA, [0]], :llama => "Duna", :amigo => "Edu", :presta => :conkeldurr, :busca => [:KIRLIA, 85],
      :pista => ["Duna va de tipo Siniestro. Lo que más le duele es Hada.",
                 "En la hierba de la Renfe sale Kirlia. Súbela al 30 y tienes un Gardevoir."] },
    :jorge => { :rival => [:LEADER_JORGE, [0, 1]], :llama => "Jorge", :amigo => "Ralf", :presta => :flygon, :busca => [:KROKOROK, 90],
      :pista => ["Jorge es todo Eléctrico. Uno de Tierra ni se entera de los rayos.",
                 "En el Camino Entrevías sale Krokorok, y al 40 es Krookodile. El Rotom flota, ojo."] },
    :mohsin => { :rival => [:MILFLOVER, [1]], :llama => "Mohsin", :amigo => "Charlie", :presta => :blaziken, :busca => [:LAIRON, 158],
      :pista => ["El Mohsin va de Hielo, que para eso vive en una nevera. Acero o Fuego.",
                 "En la Cueva del Granito, por Abantos, hay Lairon. Sale poco, ten paciencia."] },
    :rober => { :rival => [:LEADER_ROBER, [0]], :llama => "Rober", :amigo => "Ralf", :presta => :typhlosion, :busca => [:LITWICK, 243],
      :pista => ["Rober es una lata: todo Acero. Pues fuego a la lata.",
                 "Litwick, en las Ruinas del Safari, 5ª generación. Con una Piedra Noche, Chandelure."] },
    :cachundra => { :rival => [:LEADER_CACHUNDRA, [0]], :llama => "Cachundra", :amigo => "Edu", :presta => :conkeldurr, :busca => [:GURDURR, 160],
      :pista => ["Cachundra lleva de todo, pero a cuatro de los seis les va fatal Lucha.",
                 "En la Sima de Abantos hay Gurdurr. Guárdalo del Archeops, que vuela."] },
    :lorena => { :rival => [:LEADER_LORENA, [0]], :llama => "Lorena", :amigo => "Rober", :presta => :aggron, :busca => [:STEELIX, 160],
      :pista => ["Lorena va entera de Hada. Acero, siempre Acero.",
                 "En la Sima de Abantos hay Steelix. Con los de Agua, cámbialo."] },
    # Aron
    :aron_cima => { :rival => [:LEADER_ARON, [0]], :llama => "Aron", :amigo => "Mohsin", :presta => :staraptor, :busca => [:PILOSWINE, 253],
      :pista => ["Aron lleva dos dragones, y al Garchomp el hielo lo parte en dos.",
                 "En la Ladera de Abantos sale Piloswine. Abrígate."] },
    :aron => { :rival => [:LEADER_ARON, [1]], :llama => "Aron", :amigo => "Mohsin", :presta => :staraptor, :busca => [:PILOSWINE, 253],
      :pista => ["El Ursorum ese es Tierra y Planta. El hielo le hace el cuádruple.",
                 "En la Ladera de Abantos sale Piloswine. Vale para él y para los dragones."] },
    # Torneo de Abantos
    :t_charlie => { :rival => [:CHARLIE, [0]], :llama => "Charlie", :amigo => "Hernán", :presta => :talonflame, :busca => [:GIGALITH, 160],
      :pista => ["A Charlie le va fatal la Roca: al Charizard lo tumba de una.",
                 "En la Sima de Abantos hay Gigalith. Del Lucario, eso sí, huye."] },
    :t_raul => { :rival => [:HACKER, [1]], :llama => "Ralf", :amigo => "Mohsin", :presta => :staraptor, :busca => [:DRILBUR, 151],
      :pista => ["Al Ralf le entra la Tierra por todos lados, menos en los que vuelan.",
                 "En la Mina de Abantos sale Drilbur. Sube un nivel y es un Excadrill."] },
    :t_mohsin => { :rival => [:MILFLOVER, [2]], :llama => "Mohsin", :amigo => "Edu", :presta => :conkeldurr, :busca => [:GIGALITH, 160],
      :pista => ["El Staraptor de Mohsin es Hielo y Volador. Una pedrada y a casa.",
                 "En la Sima de Abantos hay Gigalith. Al Seismitoad, dale con Planta."] },
    :t_rober => { :rival => [:LEADER_ROBER, [1]], :llama => "Rober", :amigo => "Ralf", :presta => :typhlosion, :busca => [:LITWICK, 243],
      :pista => ["Rober no ha aprendido nada: sigue siendo todo Acero. Fuego otra vez.",
                 "Litwick, en las Ruinas del Safari, 5ª generación. Con una Piedra Noche, Chandelure."] },
    :t_edu => { :rival => [:GYMLEADEREDU, [3]], :llama => "Edu", :amigo => "Hernán", :presta => :talonflame, :busca => [:GOLBAT, 160],
      :pista => ["Edu, Lucha. Como el primer día. Volador y listo.",
                 "En la Sima de Abantos hay Golbat. Y si te coge cariño, es un Crobat."] },
    :t_javi => { :rival => [:LEADER_JAVI, [1]], :llama => "Javi", :amigo => "Reser", :presta => :bellibolt, :busca => [:BRELOOM, 156],
      :pista => ["Javi pone lluvia y va todo de Agua. Planta o Eléctrico.",
                 "En el Collado de Abantos sale Breloom. Poco, pero merece la pena."] },
    :t_hernan => { :rival => [:LEADER_HERNAN, [1]], :llama => "Hernán", :amigo => "Jorge", :presta => :toxtricity, :busca => [:LUXIO, 90],
      :pista => ["Hernán sigue en las nubes. Un enchufe y se cae.",
                 "En el Camino Entrevías sale Luxio. Sube un nivel y es un Luxray."] },
    :t_jorge => { :rival => [:LEADER_JORGE, [2]], :llama => "Jorge", :amigo => "Ralf", :presta => :flygon, :busca => [:DRILBUR, 151],
      :pista => ["Jorge, todo Eléctrico. Tierra, menos al Rotom, que flota.",
                 "En la Mina de Abantos sale Drilbur. Sube un nivel y es un Excadrill."] },
    :t_reser => { :rival => [:DJ, [3]], :llama => "Reser", :amigo => "Ralf", :presta => :flygon, :busca => [:DRILBUR, 151],
      :pista => ["Al Toxtricity y al Bellibolt de Reser, la Tierra les hace el cuádruple.",
                 "En la Mina de Abantos sale Drilbur. Sube un nivel y es un Excadrill."] },
    :t_pedro => { :rival => [:PROFEPEDRO, [0, 1, 2]], :llama => "el profe Pedro", :amigo => "Rober", :presta => :aggron, :busca => [:GIGALITH, 160],
      :pista => ["El profe lleva mucho bicho que vuela. A esos, pedradas.",
                 "En la Sima de Abantos hay Gigalith. Del Scizor, eso sí, apártalo."] },
    # Liga
    :felix => { :rival => [:JINETE_FELIX, [2, 12, 22]], :llama => "Félix", :amigo => "Rober", :presta => :aggron, :busca => [:DRILBUR, 151],
      :pista => ["Félix va de Veneno y de Hada. Hay uno que es Tierra y Acero, y le va mal a todo.",
                 "Excadrill. En la Mina de Abantos sale Drilbur, y con un nivel ya lo tienes."] },
    :wael => { :rival => [:JINETE_WAEL, [5, 15, 25]], :llama => "Wael", :amigo => "Edu", :presta => :conkeldurr, :busca => [:BRELOOM, 156],
      :pista => ["Wael es todo Roca y Tierra. Planta, y a regar.",
                 "En el Collado de Abantos sale Breloom. Poco, pero merece la pena."] },
    :hita => { :rival => [:JINETE_HITA, [3, 13, 23]], :llama => "Hita", :amigo => "Edu", :presta => :conkeldurr, :busca => [:GURDURR, 160],
      :pista => ["Hita es todo Normal. Lucha. Y al Ursaring no lo toques, que te duerme.",
                 "En la Sima de Abantos hay Gurdurr. Al Ursaring, desde lejos."] },
    :mister => { :rival => [:JINETE_MISTER, [4, 14]], :llama => "Mister", :amigo => "Ralf", :presta => :flygon, :busca => [:TRAPINCH, 90],
      :pista => ["Los legendarios de Mister no saben pegar. El peligro es el Dugtrio.",
                 "Hazte un Flygon, que flota. Es un Trapinch del Camino Entrevías y dos niveles."] },
    :chatgpt => { :rival => [:CHATGPT, [0]], :llama => "la IA esa", :amigo => "Charlie", :presta => :blaziken, :busca => [:KROKOROK, 90],
      :pista => ["Escucha, manín: a la mitad de su equipo le va fatal lo Siniestro.",
                 "En el Camino Entrevías sale Krokorok, poco. Un nivel más y es un Krookodile."] }
  }
end
