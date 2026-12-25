#===============================================================================
# Pokémon Escorial - Teléfono: quién te da el número y qué te dice
#
# Aquí solo hay textos y condiciones. El funcionamiento está en 2_motor.rb.
#
# AGENDA: los del grupo. Te dan el número ellos solos.
#   :nombre  :grafico (Graphics/Characters)  :donde (mapa que sale en la lista)
#   :art       cómo se dice en una frase, si no es un nombre ("el capataz")
#   :cuando    condición para darte el número
#   :persona   lo que dice si está a tu lado
#   :telefono  lo que dice si ya se ha ido: te llama y te lo da por teléfono
#   :pasos     pasos que espera antes de llamar para dártelo (40 si no se pone)
#   :llamar    lo que contesta si le llamas tú desde el Pokégear
#
# VECINOS: los que te dicen "vuelve". Te piden el número al hablar con ellos.
#   :eventos   [mapa, evento]          :si     cuándo te lo piden
#   :pide      lo que dicen            :llamar lo que contestan si les llamas
#
# LLAMADAS: las que recibes tú. Salen por orden, de una en una.
#   :quien  :cuando  :caduca (ya no hace falta)  :pasos (lo que tarda)
#   :charla => true  si es una chorrada: solo sale cuando no hay nada mejor
#   :hace => proc    algo que pasa al colgar
#
# En los textos: "> " delante es que habla el jugador, y entre paréntesis no
# habla nadie. Si :telefono, :textos, etc. es un proc, se lee en el momento.
#
# Atajos: sw(4) interruptor, auto(mapa, evento, "A") interruptor local, medallas,
#         en_equipo?(:BUDEW), uno([..], [..]) elige una respuesta al azar.
#===============================================================================
module EscorialTelefono
  module_function

  def sw(n);                 return $game_switches[n] == true; end
  def auto(mapa, ev, letra); return $game_self_switches[[mapa, ev, letra]] == true; end
  def medallas;              return $player.badge_count; end
  def en_equipo?(especie);   return $player.party.any? { |p| p && !p.egg? && p.isSpecies?(especie) }; end
  def uno(*opciones);        return opciones.sample; end
  def san(clave);            return $game_switches[EscorialSanLorenzo::SW[clave]] == true; end

  # Mapas de escena: aquí no llama nadie
  MAPAS_SIN_LLAMADAS = [148, 171, 210, 238, 246, 249]

  #-----------------------------------------------------------------------------
  AGENDA = {
    :charlie => {
      :nombre => "Charlie", :grafico => "charlie", :donde => 77,
      :cuando => proc { true },   # En cuanto te da el Pokégear
      :persona  => ["Ah, y ya te he metido mi número en el Pokégear.",
                    "Si te pierdes, me llamas, manín."],
      :telefono => ["¡Manín! Soy Charlie.",
                    "Te he metido mi número en el Pokégear.",
                    "Si te pierdes, me llamas."],
      :llamar => proc {
        next ["Manín, que estoy en La Plaza. Vente pacá."] if !sw(83)
        next ["Vente a mi casa, manín. Están todos en el salón."] if sw(4) && !sw(89)
        next ["Estamos todos en La Plaza. Vente."] if sw(6) && !sw(125)
        next ["Tú date una vuelta por la feria, manín.", "Prueba los puestos, que están guapos."] if sw(139) && !sw(141)
        next ["¿Dónde andas? Vente pa La Plaza."] if sw(141) && !sw(142)
        next uno(["¿Qué pasa, manín? Yo aquí, de chill."],
                 ["Ahora no puedo, manín, que estoy en la ruleta."],
                 ["Dime, manín. ¿Dinero? No, no, dinero no tengo."],
                 ["Si no sabes qué hacer, llama al Omanyte ese, manín."])
      }
    },
    :reser => {
      :nombre => "Reser", :grafico => "Dj Reser", :donde => 77,
      :cuando => proc { sw(85) },
      :persona  => ["Espera, apúntate mi número.",
                    "Si no contesto, es que estoy con un tema."],
      :telefono => ["Soy Reser, el rayo fugaz que atraviesa tu vida.",
                    "Guárdate mi número. Algún día valdrá dinero."],
      :llamar => proc {
        next ["¿Quieres entrar en la sala de entrenamiento?",
              "Pues ven a casa de Charlie y gáname."] if sw(91) && !sw(93)
        next uno(["Ahora no puedo, que estoy con mi tema."],
                 ["Escucha este temazo.", "(Solo se oye ruido.)", "¿A que es una locura?"],
                 ["¿Me llamas para una colaboración? Habla con mi mánager."])
      }
    },
    :edu => {
      :nombre => "Edu", :grafico => "Edu", :donde => 80,
      :cuando => proc { sw(4) },
      :persona  => ["Espera, apúntate mi número.",
                    "Así no tienes que venir hasta aquí a pedirme ayuda."],
      :telefono => ["¡Eyyyy, tío! Soy Edu, el del gimnasio.",
                    "Guárdate mi número. Si necesitas ayuda, me llamas."],
      :llamar => proc {
        next ["Tío, te estoy esperando en el puente del canal.",
              "Se va por El Corte Inglés."] if sw(175) && !sw(177)
        next ["Estamos en casa de Jorge. ¡Vente, tío!"] if sw(179) && !sw(182)
        case medallas
        when 0, 1
          next ["¿El siguiente gimnasio? Ya te di una pista, tío.", "Harina, fiambre, blanco y negro."]
        when 2
          next ["Hernán usa Pokémon de tipo Volador, tío.", "Llévate algo Eléctrico, de Hielo o de Roca."]
        when 3
          next ["Duna usa Pokémon de tipo Siniestro, tío.", "Llévate algo de Lucha, Bicho o Hada."]
        when 4
          next ["Jorge usa Pokémon de tipo Eléctrico, tío.", "Con uno de Tierra vas sobrado."]
        when 5
          next ["Del sexto líder no sé nada, tío.", "Pregúntale a Charlie, que se entera de todo."] if !sw(130)
          next ["Mohsin usa Pokémon de tipo Hielo, tío.", "Llévate algo de Fuego, Lucha o Acero."]
        when 6
          next ["Rober usa Pokémon de tipo Acero, tío.", "Llévate algo de Fuego, Lucha o Tierra."]
        when 7
          next ["Del octavo líder no sabe nada nadie, tío.", "Lleva un equipo variado y suerte."]
        end
        next ["¡Eyyyy, tío! ¿Ocho medallas? Qué locura.", "Ahora la ayuda te la tengo que pedir yo a ti."]
      }
    },
    :rober => {
      :nombre => "Rober", :grafico => "Rob", :donde => 77,
      :cuando => proc { sw(88) || sw(91) },
      :persona  => ["Y apúntate mi número, bro.",
                    "Si se complica la cosa, me das un toque."],
      :telefono => ["¿Qué tal, bro? Soy Rober.",
                    "Me ha pasado tu número Charlie. Guárdate el mío."],
      :llamar => proc {
        next ["Estoy en casa de Charlie, bro.", "Cuando acabes con esos, pásate y nos cuentas."] if !sw(93)
        next ["Estoy en casa de Charlie, bro.", "Pásate, que tengo una cosa para ti."] if sw(186) && !sw(187)
        next ["Te espero en las catacumbas del Monasterio, bro.", "Se entra por la Lonja."] if sw(255) && !sw(10)
        next ["Del octavo solo sé que cita a la gente en el casino.", "Suerte, bro."] if sw(10) && !sw(208)
        next uno(["Luego te llamo, bro, que me pillas liado."],
                 ["¿Cómo vas, bro? Tú a tu ritmo."])
      }
    },
    :ralf => {
      :nombre => "Ralf", :grafico => "ralf2", :donde => 86,
      :cuando => proc { sw(94) },
      :persona  => ["Apúntate mi número. Ya te daré un toque."],
      :telefono => ["Soy Ralf. Me ha pasado tu número Charlie.",
                    "Guárdate el mío. Ya te daré un toque."],
      :llamar => proc {
        next ["Primero gana a Javi y luego hablamos."] if !sw(97)
        next ["Estoy al fondo de la Extensión Manguilla.",
              "Trae el equipo al nivel 30, que voy en serio."] if !auto(86, 16, "A")
        next uno(["¡LALALALALA!", "(Está cantando. No te ha oído.)"],
                 ["zZzZzzZz", "(Se ha quedado dormido con el móvil en la mano.)"])
      }
    },
    :cachundra => {
      :nombre => "Cachundra", :grafico => "Cachopo", :donde => 0,
      :cuando => proc { sw(87) || sw(97) },
      :persona  => ["Pero, pero, tiooo, apúntate mi número.",
                    "Que yo de gimnasios sé un rato."],
      :telefono => ["Pero, pero, tiooo, soy Cachundra.",
                    "Apúntate mi número, que yo de gimnasios sé un rato."],
      :llamar => proc {
        next ["(Comunica. Estará hablando con Lorena.)"] if sw(210)
        next ["¡Te espero al fondo, tiooo!"] if sw(208)
        next ["¿Del octavo gimnasio? No te puedo decir nada, tiooo.",
              "Ya te enterarás, jejej."] if sw(10)
        next uno(["Pero, pero, tiooo, los consejos los doy en persona.",
                  "Búscame en la entrada del gimnasio."],
                 ["(Comunica. Estará hablando con Lorena.)"],
                 ["Tiooo, que me pillas comiendo."])
      }
    },
    :hita => {
      :nombre => "Hita", :grafico => "trainer_BURGLAR", :donde => 0,
      :cuando => proc { sw(101) && !sw(102) },
      :habla    => "Charlie",
      :persona  => ["Manín, te paso el número de Hita.", "A ver si a ti te lo coge."],
      :telefono => ["Manín, te paso el número de Hita.", "A ver si a ti te lo coge."],
      :llamar => proc {
        next ["(No contesta.)"] if !sw(102)
        next ["(No contesta. Qué raro.)"]
      }
    },
    :javi => {
      :nombre => "Javi", :grafico => "Javi", :donde => 89,
      :cuando => proc { sw(103) },
      :persona  => ["Toma mi número, manín, por si te pierdes subiendo."],
      :telefono => proc {
        next ["¿Qué pasa, manín? Soy Javi.",
              "Guárdate mi número, por si te pierdes subiendo."] if !sw(104)
        next ["¿Qué pasa, manín? Soy Javi.", "Guárdate mi número, por si acaso."]
      },
      :llamar => proc {
        next ["Estamos en la Lonja del Monasterio, manín.",
              "Sube por detrás de la RENFE."] if !sw(104)
        next uno(["Estoy cenando en el Macas con Geral, manín.", "Luego hablamos."],
                 ["¿Qué pasa, manín? ¿Otro combate? Que me dejas tieso."])
      }
    },
    :hernan => {
      :nombre => "Hernán", :grafico => "Hernan", :donde => 131,
      :cuando => proc { sw(106) },
      :persona  => ["Toma mi número, y no me llames para chorradas."],
      :telefono => ["Soy Hernán. Guárdate este número.",
                    "Y no me llames para chorradas."],
      :llamar => proc {
        next ["¿Dónde coño estás? Que se me acaba el rato libre.",
              "Calle del Gimnasio, en San Lorenzo. ¡Corre!"] if !sw(6)
        next uno(["Que no perdí, ¿vale? Estaba borracho."],
                 ["¿OTRA VEZ TÚ? ¡Que estoy de fiesta!"],
                 ["(Solo se oye música y a alguien gritando.)"])
      }
    },
    :mohsin => {
      :nombre => "Mohsin", :grafico => "Moshin", :donde => 0,
      :cuando => proc { sw(125) },
      :pasos  => 60,
      :persona  => ["Bro, apúntate mi número, por si nos perdemos."],
      :telefono => proc {
        next ["Bro, soy Mohsin. Te espero en el Callejón del BM.",
              "Estoy al lado de la escalera. Date prisa, que me da pereza."] if !sw(127)
        next ["Bro, soy Mohsin. Guárdate mi número."]
      },
      :llamar => proc {
        next ["Estoy en el Callejón del BM, bro.", "Al lado de la escalera. Date prisa."] if !sw(127)
        next ["Ahora no puedo, bro, que estoy currando.", "Como me vea la encargada, la liamos."] if sw(9)
        next uno(["Ahora no puedo, bro, que estoy ocupado.", "¿En qué? En cosas."],
                 ["Bro, luego te llamo, que me da pereza."])
      }
    },
    :duna => {
      :nombre => "Duna", :grafico => "Duna", :donde => 236,
      :cuando => proc { sw(142) },
      :persona  => ["Toma mi número. Te doy un toque cuando esté en el estudio."],
      :telefono => proc {
        next ["Soy Duna. Me ha pasado tu número Charlie.",
              "Te doy un toque cuando esté en el estudio."] if !sw(7)
        next ["Soy Duna. Guárdate mi número, por si quieres un tatuaje."]
      },
      :llamar => proc {
        next ["Estoy en el estudio. Está en la Calle del Rey.", "Venga, vente, que así descanso un rato."] if !sw(7)
        next uno(["Estoy tatuando a uno que no para de quejarse.", "Luego hablamos."],
                 ["¿Un tatuaje? Tengo hueco en marzo."])
      }
    },
    :pedro => {
      :nombre => "Profesor Pedro", :art => "el profesor Pedro", :grafico => "trainer_SCIENTIST", :donde => 125,
      :cuando => proc { sw(148) },   # Ya te ha llamado él
      :llamar => proc {
        next ["Chaval, han visto un Pokémon raro.", "Está en la Casita del Príncipe. Ve con cuidado."] if !sw(152)
        next ["El otro alfa está en el anfiteatro de La Manguilla.",
              "Se llega por el Camino Entrevías."] if sw(190) && !sw(193)
        next ["Sigo investigando lo de los alfas, chaval.", "Si descubro algo, te llamo."]
      }
    },
    :guarda => {
      :nombre => "Guarda del Safari", :art => "el guarda del Safari", :grafico => "trainer_POKEMONRANGER_M", :donde => 0,
      :cuando => proc { sw(153) },   # Ya te ha llamado él
      :llamar => proc {
        zona = EscorialSafari::MEDALLAS_ZONA.find { |_z, m| medallas < m }
        next ["Está todo abierto. Pásate cuando quieras."] if !zona
        next ["La próxima zona que abrimos es la de #{EscorialSafari::NOMBRE_ZONA[zona[0]]}.",
              "Te hacen falta #{zona[1]} medallas."]
      }
    },
    :jorge => {
      :nombre => "Jorge", :grafico => "Jorge", :donde => 248,
      :cuando => proc { sw(8) },
      :persona  => ["Toma mi número, tío. Igual te llamo para otro corto."],
      :telefono => ["¡SÍ, HOMBREEE! Soy Jorge.",
                    "Guárdate mi número, tío. Igual te llamo para otro corto."],
      :llamar => proc {
        next uno(["¡SÍ, HOMBREEE! Estoy editando el corto.", "Luego hablamos, tío."],
                 ["¿Tú sabes flotar, tío? Es para una escena."],
                 ["¡Corten! Tío, que me has jodido la toma."])
      }
    },
    :encargada => {
      :nombre => "Encargada", :art => "la encargada de El Corte Inglés", :grafico => "NPC 22", :donde => 211,
      :cuando => proc { sw(196) && !sw(197) },
      :pasos  => 400,
      :telefono => ["Te llamo de El Corte Inglés. Hoy es tu primer día.",
                    "¿Piensas venir o te esperamos sentados?",
                    "> Sí, sí... Voy de camino."],
      :llamar => proc {
        next ["El Corte Inglés, dígame. ¿Tú otra vez?", "¡Menos llamar y más venir!"] if !sw(197)
        next ["El Corte Inglés, dígame. ¿Tú otra vez?", "Hoy libras. No me lo recuerdes."] if sw(202)
        next ["¿Me estás llamando desde dentro de la tienda?", "¡A trabajar!"]
      }
    }
  }

  #-----------------------------------------------------------------------------
  VECINOS = {
    :carmen => {
      :nombre => "Carmen", :grafico => "trainer_AROMALADY", :donde => 81,
      :eventos => [[81, 12], [231, 12]],
      :si     => proc { !sw(91) },
      :pide   => ["¿Me das tu número, cielo? Te llamo cuando me apetezca."],
      :llamar => proc { ["Estoy oliendo las flores, cielo. Llámame luego."] }
    },
    :toni => {
      :nombre => "Toni", :grafico => "trainer_JUGGLER", :donde => 81,
      :eventos => [[81, 13], [231, 13]],
      :si     => proc { !sw(91) },
      :pide   => ["Dame tu número y te aviso cuando estés a mi altura."],
      :llamar => proc { ["¡No me llames ahora, que se me caen las bolas!"] }
    },
    :paco => {
      :nombre => "Paco", :grafico => "trainer_ENGINEER", :donde => 84,
      :eventos => [[84, 5]],
      :si     => proc { !sw(89) },
      :pide   => ["Dame tu número y te aviso cuando afloje el turno."],
      :llamar => proc { ["Su tren llegará con retraso. ¡Ah, que eres tú!", "Pues los trenes van con retraso igual."] }
    },
    :capataz => {
      :nombre => "Capataz", :art => "el capataz", :grafico => "trainer_HIKER", :donde => 85,
      :eventos => [[85, 22]],
      :si     => proc { !sw(103) },
      :pide   => ["Dame tu número y te aviso cuando se seque."],
      :llamar => proc {
        next ["Todavía no se ha secado. Lo estoy mirando ahora mismo."] if !sw(103)
        next ["Estoy en otra obra. Bueno, en el bar de otra obra."]
      }
    },
    :jardinera => {
      :nombre => "Jardinera", :art => "la jardinera", :grafico => "NPC 26", :donde => 79,
      :eventos => [[79, 22], [79, 23], [230, 22], [230, 23]],
      :si     => proc { !sw(97) },
      :pide   => ["Si me das tu número, te aviso cuando acabemos."],
      :llamar => proc {
        next ["Todavía estamos con los setos. No me pises nada."] if !sw(97)
        next ["Los setos están preciosos. No los toques."]
      }
    },
    :paqui => {
      :nombre => "Paqui", :grafico => "NPC 17", :donde => 48,
      :eventos => [[48, 53], [229, 53]],
      :si     => proc { !auto(48, 53, "A") && !auto(229, 53, "A") && !en_equipo?(:BUDEW) },
      :pide   => ["Dame tu número, por si se te olvida."],
      :llamar => proc {
        next ["¡Puerro! ¿Cómo está Puerro? ¿Come bien?"] if auto(48, 53, "A") || auto(229, 53, "A")
        next ["¿Ya tienes mi Budew? Estoy en La Plaza."]
      }
    },
    :adlibs => {
      :nombre => "Señor de los ad-libs", :art => "el señor de los ad-libs", :grafico => "NPC custom 19", :donde => 123,
      :eventos => [[262, 3]],
      :si     => proc { !san(:adlibs) },
      :pide   => ["¡STRAIGHT UP! Dame tu número y te aviso para repetir."],
      :llamar => proc { ["¡MOMA!", "(Ha colgado.)"] }
    },
    :llavero => {
      :nombre => "Señor de las llaves", :art => "el señor de las llaves", :grafico => "NPC 21", :donde => 127,
      :eventos => [[276, 3], [276, 4], [276, 5], [276, 6], [276, 7], [276, 8], [276, 9]],
      :si     => proc { san(:llaves_ok) && medallas <= pbGet(EscorialSanLorenzo::VAR_TIENDA) && medallas < 8 },
      :pide   => ["Dame tu número y te aviso cuando abra la tienda."],
      :llamar => proc {
        next ["Todavía estoy colocando el género."] if medallas <= pbGet(EscorialSanLorenzo::VAR_TIENDA) && medallas < 8
        next ["La tienda está abierta. Cuantas más medallas, más género.",
              "Y las llaves las tengo, gracias por preguntar."]
      }
    },
    :tepig => {
      :nombre => "Señor del Tepig", :art => "el señor del Tepig", :grafico => "NPC 07", :donde => 128,
      :eventos => [[285, 4]],
      :si     => proc { !san(:tepig) && !en_equipo?(:VULPIX) },
      :pide   => ["Dame tu número, que este cambio no se me escapa."],
      :llamar => proc {
        next ["¿Quieres cambiar algo más? Tengo un sofá."] if san(:tepig)
        next ["¿Tienes ya el Vulpix? El Tepig te está esperando."]
      }
    },
    :vecino => {
      :nombre => "Vecino del gimnasio", :art => "el vecino del gimnasio", :grafico => "NPC 18", :donde => 130,
      :eventos => [[287, 3]],
      :si     => proc { !sw(6) },
      :pide   => ["Dame tu número, que quiero enterarme el primero."],
      :llamar => proc {
        next ["¿Le has ganado ya? ¿No? Pues venga."] if !sw(6)
        next ["Pásate por casa, que tengo tu recompensa."] if !san(:respiro)
        next ["Ahora abre todas las mañanas. ¡Todas! Es un milagro."]
      }
    }
  }

  #-----------------------------------------------------------------------------
  LLAMADAS = [
    # --- Historia ---
    { :id => :charlie_medalla1, :quien => :charlie, :pasos => 30,
      :cuando => proc { sw(4) }, :caduca => proc { sw(88) || sw(89) || sw(91) },
      :textos => ["¡Manín! ¿Qué tal con el Edu?", "Pásate por mi casa, que estamos todos."] },
    { :id => :charlie_pc, :quien => :charlie, :pasos => 250,
      :cuando => proc { sw(4) }, :caduca => proc { false },
      :textos => proc { ["¡Manín! Ya puedes abrir el PC desde el móvil.", "Me lo ha montado un colega. No preguntes.",
                         "Eso sí, en los gimnasios no tira.", EscorialPC.aviso] },
      :hace => proc { EscorialPC.activa } },
    { :id => :rober_banda, :quien => :rober, :pasos => 30,
      :cuando => proc { sw(91) }, :caduca => proc { sw(93) },
      :textos => ["¿Qué tal, bro? ¿Ya has acabado con esos?", "Pásate por casa de Charlie y nos cuentas."] },
    { :id => :reser_sala, :quien => :reser, :pasos => 500,
      :cuando => proc { sw(91) }, :caduca => proc { sw(93) },
      :textos => ["Oye, que la sala de entrenamiento la guardo yo.", "Si quieres entrar, ven a casa de Charlie y gáname."] },
    { :id => :ralf_reto, :quien => :ralf, :pasos => 60,
      :cuando => proc { sw(97) && sw(102) }, :caduca => proc { auto(86, 16, "A") },
      :textos => ["Ya tienes la segunda medalla, ¿no? Pues ven a verme.", "Estoy al fondo de la Extensión Manguilla.",
                  "Trae el equipo al nivel 30, que voy en serio."] },
    { :id => :javi_lonja, :quien => :javi, :pasos => 500,
      :cuando => proc { sw(103) }, :caduca => proc { sw(104) },
      :textos => ["Manín, ¿vienes o qué? Estamos en la Lonja.", "Sube por detrás de la RENFE y tira pa arriba."] },
    { :id => :hernan_prisa, :quien => :hernan, :pasos => 300,
      :cuando => proc { sw(106) }, :caduca => proc { sw(6) },
      :textos => ["¿Dónde coño estás? Que se me acaba el rato libre.", "Calle del Gimnasio, en San Lorenzo.",
                  "Como me quede sin la copa, te vas a enterar."] },
    { :id => :charlie_plaza, :quien => :charlie, :pasos => 30,
      :cuando => proc { sw(6) && sw(124) }, :caduca => proc { sw(125) },
      :textos => ["¡Manín! Estamos todos en La Plaza.", "Vente, que ya nos hemos enterado de lo del Hernán."] },
    { :id => :charlie_feria, :quien => :charlie, :pasos => 20,
      :cuando => proc { sw(141) }, :caduca => proc { sw(142) },
      :textos => ["Manín, ¿dónde andas?", "Vente pa La Plaza, que ha llegado gente."] },
    { :id => :duna_estudio, :quien => :duna, :pasos => 150,
      :cuando => proc { sw(142) }, :caduca => proc { sw(7) },
      :textos => ["Ya estoy en el estudio. Qué puta pereza.", "Está en la Calle del Rey, en San Lorenzo.",
                  "Venga, vente, que así descanso un rato."] },
    { :id => :edu_puente, :quien => :edu, :pasos => 500,
      :cuando => proc { sw(175) }, :caduca => proc { sw(176) || sw(177) },
      :textos => ["Tío, ¿dónde andas? Estoy en el puente del canal.", "Se va por El Corte Inglés. ¡Date prisa, que llegamos tarde!"] },
    { :id => :edu_casa, :quien => :edu, :pasos => 500,
      :cuando => proc { sw(179) }, :caduca => proc { sw(182) },
      :textos => ["Tío, ¿te has perdido? Estamos en casa de Jorge.", "Vente, que te está esperando en la puerta."] },
    { :id => :rober_piedras, :quien => :rober, :pasos => 500,
      :cuando => proc { sw(186) }, :caduca => proc { sw(187) },
      :textos => ["Bro, ¿te has olvidado de mí?", "Estoy en casa de Charlie. Te va a molar, confía."] },
    { :id => :rober_gimnasio, :quien => :rober, :pasos => 30,
      :cuando => proc { sw(255) }, :caduca => proc { sw(10) },
      :textos => ["¿Qué tal, bro? Ya tienes seis medallas, ¿no?", "Pues ahora te toca conmigo.",
                  "Te espero en las catacumbas del Monasterio.", "Se entra por la puerta de la Lonja. No tardes, bro."] },
    { :id => :cachundra_casino, :quien => :cachundra, :pasos => 120,
      :cuando => proc { sw(10) }, :caduca => proc { sw(208) },
      :textos => ["Pero, pero, tiooo, ¿vas a ir al casino?", "Nada, nada. Era por saberlo, jejej.", "(Ha colgado.)"] },

    # --- Safari: la Nieve (el Pantano y el Volcán los avisa guardas.rb) ---
    { :id => :safari_nieve, :quien => :guarda, :pasos => 60,
      :cuando => proc { medallas >= 2 }, :caduca => proc { medallas >= 4 || sw(153) },
      :textos => ["Buenas, te llamo del Safari.", "Ya puedes entrar en la zona de la Nieve.", "Pásate cuando quieras."] },

    # --- Los que te dijeron que volvieras ---
    { :id => :v_carmen, :quien => :carmen, :pasos => 60,
      :cuando => proc { sw(91) }, :caduca => proc { auto(81, 12, "A") || auto(231, 12, "A") },
      :textos => ["Hola, cielo. Me han dicho que ya eres más fuerte.", "Ahora sí me apetece un combate.",
                  "Estoy en la calle de La Plaza a Los Jardines."] },
    { :id => :v_toni, :quien => :toni, :pasos => 60,
      :cuando => proc { sw(91) }, :caduca => proc { auto(81, 13, "A") || auto(231, 13, "A") },
      :textos => ["¡Eh, eh! Que ya estás a mi altura.", "Ven y te enseño un truco con las Poké Balls."] },
    { :id => :v_paco, :quien => :paco, :pasos => 60,
      :cuando => proc { sw(89) }, :caduca => proc { auto(84, 5, "A") },
      :textos => ["Soy Paco, el de la RENFE. Esto ya está tranquilo.", "Si quieres combatir, pásate."] },
    { :id => :v_capataz, :quien => :capataz, :pasos => 60,
      :cuando => proc { sw(103) }, :caduca => proc { sw(104) },
      :textos => ["Chaval, el asfalto ya está seco.", "Puedes pasar por detrás de la RENFE.", "Y que conste que lo he mirado yo todo el rato."] },
    { :id => :v_jardinera, :quien => :jardinera, :pasos => 60,
      :cuando => proc { sw(97) }, :caduca => proc { sw(7) },
      :textos => ["Ya hemos acabado con los setos.", "Puedes pasar por el lado derecho de Los Jardines."] },
    { :id => :v_paqui, :quien => :paqui, :pasos => 30,
      :cuando => proc { en_equipo?(:BUDEW) }, :caduca => proc { auto(48, 53, "A") || auto(229, 53, "A") },
      :textos => ["¡Hola! Soy Paqui, la de La Plaza.", "Me han dicho que te han visto con un Budew.", "¡Tráemelo, que Puerro tiene la maleta hecha!"] },
    { :id => :v_adlibs, :quien => :adlibs, :pasos => 600,
      :cuando => proc { true }, :caduca => proc { san(:adlibs) },
      :textos => ["¡MOMA! ¿Has escuchado ya la música?", "Pues ven y te lo vuelvo a preguntar."] },
    { :id => :v_llavero, :quien => :llavero, :pasos => 60,
      :cuando => proc { medallas > pbGet(EscorialSanLorenzo::VAR_TIENDA) }, :caduca => proc { false },
      :textos => ["Soy el de las llaves. ¡Ya he abierto la tienda!", "Está en mi casa, en Floridablanca.", "Y esta vez se entra por la puerta."] },
    { :id => :v_tepig, :quien => :tepig, :pasos => 30,
      :cuando => proc { en_equipo?(:VULPIX) }, :caduca => proc { san(:tepig) },
      :textos => ["Oye, chico, que me han dicho que tienes un Vulpix.", "Pásate por casa y hacemos el cambio.", "¡Antes de que mi mujer diga que no!"] },
    { :id => :v_vecino, :quien => :vecino, :pasos => 60,
      :cuando => proc { sw(6) }, :caduca => proc { san(:respiro) },
      :textos => ["Chaval, ¿es verdad que has derrotado al líder?", "Pásate por mi casa, que te debo una recompensa."] },

    # --- Chorradas ---
    { :id => :c_edu, :quien => :edu, :charla => true,
      :cuando => proc { sw(103) }, :caduca => proc { sw(163) },
      :textos => ["¡Eyyyy, tío! ¿Cuántas medallas llevas ya?", "Qué locura, tío. Sigue así.", "Te dejo, que me toca pierna."] },
    { :id => :c_cachundra, :quien => :cachundra, :charla => true,
      :cuando => proc { sw(131) }, :caduca => proc { sw(208) },
      :textos => ["Pero, pero, tiooo, ¿te ha escrito Lorena?", "No, nada. Es que a mí no me contesta."] },
    { :id => :c_hernan, :quien => :hernan, :charla => true,
      :cuando => proc { sw(7) }, :caduca => proc { false },
      :textos => ["¡EEEH! ¿VIENES O NO? ¡QUE YA HEMOS PEDIDO!", "> ¿Hernán? Soy yo, el de la medalla.",
                  "Hostia, me he equivocado de número."] },
    { :id => :c_javi, :quien => :javi, :charla => true,
      :cuando => proc { sw(152) }, :caduca => proc { false },
      :textos => ["Manín, estamos en el Macas. ¿Te pido algo?", "¿Que estás en mitad de la ruta? Pues me lo como yo."] },
    { :id => :c_charlie, :quien => :charlie, :charla => true,
      :cuando => proc { sw(182) }, :caduca => proc { false },
      :textos => ["Manín, ¿tú has visto mis fichas? Las doradas.", "Nada, nada. Ya aparecerán."] },
    { :id => :c_reser, :quien => :reser, :charla => true,
      :cuando => proc { sw(8) }, :caduca => proc { false },
      :textos => ["He terminado el tema. Te lo canto.", "> Se corta, Reser. Estoy en un túnel.", "Pero si estás en la calle. Oigo los pájaros."] },
    { :id => :c_duna, :quien => :duna, :charla => true,
      :cuando => proc { sw(196) }, :caduca => proc { false },
      :textos => ["Oye, ¿tú no querrás un tatuaje?", "Se me ha caído una cita y me aburro.", "¿No? Pues tú te lo pierdes."] },
    { :id => :c_jorge, :quien => :jorge, :charla => true,
      :cuando => proc { sw(202) }, :caduca => proc { false },
      :textos => ["¡SÍ, HOMBREEE! ¿Te vienes a grabar otro corto?", "Esta vez sin policía, tío. Creo."] }
  ]
end
