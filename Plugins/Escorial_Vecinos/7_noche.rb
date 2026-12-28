#===============================================================================
# Pokémon Escorial - De noche: borrachos, gente que sale del bar y patrullas
#
# De 20 a 5 h. Se colocan solos, cada noche en un sitio y sin tocar los mapas.
# Con lluvia no hay borrachos. Las patrullas salen desde la 1ª medalla.
#===============================================================================
module EscorialVecinos
  MAPAS_NOCHE   = [48, 81, 127, 128, 129, 130, 139, 140, 165, 166, 168, 169, 179, 187, 188, 237, 239, 240]
  MAPAS_PATRULLA = [48, 81, 82, 84, 123, 127, 128, 129, 130, 139, 140, 165, 166, 168, 169, 179, 187, 188, 237, 239, 240]
  # En La Plaza el suelo tiene más capas y no se encuentra solo
  SITIOS_NOCHE = { 48 => [[8, 27], [3, 20], [5, 10], [25, 22], [13, 5], [14, 20], [17, 27]] }
  PATRULLAS_DE_CADA_10 = 4   # en cuántos mapas de cada diez hay patrulla cada noche
  NUMERO_NOCHE = 900

  # [gráfico, anda, frases]. Cada "/" es otro cuadro
  NOCTURNOS = [
    ["NPC 29", false, ["(Ronca. Tiene un cono de obra abrazado.)", "(Habla dormido.) / (Dice que él controla.)", "Cinco minutitos más, mamá..."]],
    ["ESC_Cunado", true, ["Yo a ti te quiero, tío. / ¿Quién eres?", "Conducir no, ¿eh? / Yo voy andando. A Madrid.", "Yo a los líderes les ganaba. / Lo que pasa es que trabajo."]],
    ["ESC_GuayM", true, ["No estoy perdido. / Mi casa se ha movido.", "Hoy era una y a casa. / Era una. Botella.", "¿Tú has visto mi zapato? / ¿Y mi Rattata?"]],
    ["ESC_Cani", true, ["¿Tienes un cigarro? ¿Y un mechero? / ¿Y un Pokémon?", "Que yo controlo, primo. / Agárrame la farola, que se cae."]],
    ["ESC_Choni", true, ["Tía, no le escribas. / ¿Le has escrito? Tía.", "Me duelen los pies. / Y el orgullo."]],
    ["ESC_Rubia", true, ["¿Cierra algo más tarde que esto? / Es para una amiga.", "He perdido a mis amigas. / Bueno, ellas me han perdido a mí."]],
    ["ESC_Jubilado", false, ["Yo no salgo de fiesta. / Yo es que no duermo.", "En mis tiempos la noche era más oscura."]],
    ["ESC_Camarero", false, ["Ya hemos cerrado. / Y tú, y el que está debajo de la mesa, fuera."]]
  ]

  POLICIAS = ["Ramiro", "Quintana", "Salas", "Medrano", "Bermejo", "Ortuño"]
  ALTO = ["Buenas noches. Documentación. / ¿No? Pues combate.", "Alto ahí. ¿Qué llevas en esas bolas? / Ábrelas. De una en una.",
          "¿Tú sabes qué hora es? / Yo tampoco. Combate.", "Control rutinario. / La rutina es que te gano.",
          "Nos han llamado por ruidos. / Eran tus Pokémon."]
  ALTO_FAMA = ["Hombre, el de las medallas. / A ver si son de verdad.", "Me han dicho que no te pare. / Por eso te paro."]
  PIERDE = ["Esto en el informe va a quedar fatal.", "Central... que siga, que siga.", "Yo aquí no he estado."]
  GANA   = ["Circule. / Y son {1} ₽ de multa.", "Multa de {1} ₽. / Por perder de noche."]
  DESPUES = ["Circule, circule.", "Buenas noches. Muy buenas, por lo que veo.", "No te he visto. Tú a mí tampoco."]

  # nivel mínimo => Pokémon que pueden llevar
  UNIDADES = {
    0  => [:GROWLITHE, :LILLIPUP, :POOCHYENA, :YAMPER, :HOUNDOUR, :PIDGEY],
    20 => [:GROWLITHE, :HERDIER, :MIGHTYENA, :YAMPER, :HOUNDOUR, :PIDGEOTTO, :MACHOP],
    30 => [:ARCANINE, :HERDIER, :MIGHTYENA, :BOLTUND, :HOUNDOOM, :NOCTOWL, :GRANBULL, :MACHOKE],
    42 => [:ARCANINE, :STOUTLAND, :MANECTRIC, :BOLTUND, :HOUNDOOM, :PIDGEOT, :GRANBULL, :MACHAMP, :LYCANROC, :STARAPTOR]
  }

  module_function

  # La misma noche antes y después de las 12
  def esta_noche
    t = pbGetTimeNow - (6 * 3600)
    return (t.year * 400) + t.yday
  end

  def azar_noche(mapa, extra = 0); return Random.new((esta_noche * 1000) + (mapa * 7) + extra); end

  # Casillas donde caben, lejos de por donde entras y de puertas y personas
  def sitios_noche(mapa, cuantos)
    if SITIOS_NOCHE[mapa.map_id]
      lista = SITIOS_NOCHE[mapa.map_id].select { |x, y| mapa.passable?(x, y, 0) }
    else
      lista = EscorialAmbiente.huecos(mapa, 3, 3, 12, 6, esta_noche % 1000).map { |x, y| [x + 1, y + 1] }
    end
    px = $game_temp&.player_new_x || -99
    py = $game_temp&.player_new_y || -99
    # En La Plaza hay muchos eventos invisibles: ahí solo cuentan los que se ven
    gente = mapa.events.values
    if SITIOS_NOCHE[mapa.map_id]
      gente = gente.select { |g| g.character_name != "" }
      lista = lista.shuffle(:random => azar_noche(mapa.map_id, 9))
    end
    lista = lista.select do |x, y|
      (x - px).abs + (y - py).abs >= 7 && gente.none? { |g| (g.x - x).abs + (g.y - y).abs < 3 }
    end
    return lista.first(cuantos)
  end

  def crea_noche(id, x, y, nombre, grafico, disparo, orden, anda)
    ev = RPG::Event.new(x, y)
    ev.id   = id
    ev.name = nombre
    pag = ev.pages[0]
    pag.graphic.character_name = grafico
    pag.graphic.direction      = 2
    pag.trigger        = disparo
    pag.move_type      = (anda) ? 1 : 0
    pag.move_speed     = 2
    pag.move_frequency = (disparo == 2) ? 4 : 3
    pag.list = [RPG::EventCommand.new(355, 0, [orden]), RPG::EventCommand.new(0, 0, [])]
    return ev
  end

  def eventos_noche(mapa)
    id = mapa.map_id
    return [] if !noche? || !(MAPAS_NOCHE + MAPAS_PATRULLA).include?(id) || EscorialAmbiente.escena?(mapa)
    ret = []
    azar = azar_noche(id)
    patrulla = MAPAS_PATRULLA.include?(id) && medallas >= 1 && azar.rand(10) < PATRULLAS_DE_CADA_10
    gente = (MAPAS_NOCHE.include?(id) && !EscorialAmbiente.llueve_en?(mapa)) ? 1 + azar.rand(3) : 0
    sitios = sitios_noche(mapa, 5)
    if patrulla && sitios[0]
      x, y = sitios.shift
      hecho = hecha_patrulla?(id)
      ret.push(crea_noche(NUMERO_NOCHE, x, y, "Patrulla Trainer(4)", "Policia", (hecho) ? 0 : 2,
                          "EscorialVecinos.patrulla(#{id}, #{NUMERO_NOCHE})", true))
    end
    NOCTURNOS.each_index.to_a.shuffle(:random => azar).first(gente).each_with_index do |n, i|
      break if !sitios[0]
      x, y = sitios.shift
      ret.push(crea_noche(NUMERO_NOCHE + 1 + i, x, y, "Nocturno #{n}", NOCTURNOS[n][0], 0,
                          "EscorialVecinos.nocturno(#{n})", NOCTURNOS[n][1]))
    end
    return ret
  end

  def nocturno(n)
    todas = NOCTURNOS[n][2]
    clave = "nocturno_#{n}".to_sym
    suma(clave)
    todas[cuenta(clave) % todas.length].split(" / ").each { |t| pbMessage(_INTL(t)) }
  end

  #-----------------------------------------------------------------------------
  # Patrullas: su equipo sube con tus medallas y con el nivel de tu equipo
  #-----------------------------------------------------------------------------
  def hecha_patrulla?(mapa); return e("patrulla_#{mapa}".to_sym) == esta_noche; end

  def nivel_patrulla
    niveles = $player.party.reject { |p| p.egg? }.map { |p| p.level }
    media = (niveles.empty?) ? 5 : (niveles.sum / niveles.length.to_f).round
    return [[media, EscorialLevelCap.tope].min, 3].max
  end

  def equipo_patrulla(azar)
    nv = nivel_patrulla
    cuantos = [0, 1, 2, 2, 3, 3, 3, 4, 4][[medallas, 8].min]
    cuantos = [cuantos, 1].max
    _, lista = UNIDADES.select { |minimo, _l| nv >= minimo }.max_by { |minimo, _l| minimo }
    lista = lista.shuffle(:random => azar).first(cuantos)
    return lista.each_with_index.map { |sp, i| [sp, [nv - ((i == cuantos - 1) ? 0 : 1), 2].max] }
  end

  def habla_policia(nombre, texto)
    dice(nombre, *texto.split(" / "))
  end

  def patrulla(mapa, id)
    ev = $game_map.events[id]
    azar = azar_noche(mapa, 5)
    nombre = POLICIAS.sample(:random => azar)
    if hecha_patrulla?(mapa)
      habla_policia(nombre, DESPUES.sample)
      return
    end
    pbNoticePlayer(ev)
    frases = (medallas >= 5) ? ALTO + ALTO_FAMA : ALTO
    habla_policia(nombre, frases.sample(:random => azar))
    rival = NPCTrainer.new(nombre, :POLICIA)
    rival.id        = $player.make_foreign_ID
    rival.lose_text = _INTL(PIERDE.sample(:random => azar))
    rival.party     = equipo_patrulla(azar).map { |sp, nv| Pokemon.new(sp, nv, rival) }
    setBattleRule("canLose")
    # start_core para no quedarse esperando a otro entrenador. Si otro ya
    # estaba esperando, combate doble normal
    if $game_temp.waiting_trainer
      ganado = TrainerBattle.start(rival)
    else
      ganado = (TrainerBattle.start_core(rival) == Battle::Outcome::WIN)
    end
    e!("patrulla_#{mapa}".to_sym, esta_noche)
    if ganado
      habla_policia(nombre, "Venga, circule. / Y a su casa, que es tarde.")
    else
      multa = [150 * (medallas + 1), $player.money].min
      $player.money -= multa
      $player.heal_party
      habla_policia(nombre, GANA.sample.sub("{1}", multa.to_s))
    end
    # Ya no vuelve a pararte esta noche: se queda por ahí y solo contesta
    ev = $game_map.events[id]
    ev.instance_variable_set(:@trigger, 0) if ev
  end
end

class Game_Map
  alias escorial_noche_setup setup unless method_defined?(:escorial_noche_setup)
  def setup(map_id)
    escorial_noche_setup(map_id)
    return if !$PokemonGlobal || !$player || !defined?(EscorialAmbiente)
    EscorialVecinos.eventos_noche(self).each do |ev|
      @map.events[ev.id] = ev
      @events[ev.id]     = Game_Event.new(@map_id, ev, self)
    end
  end
end

# Durante una escena se quedan quietos y no estorban a los que se mueven
class Game_Event
  def de_la_noche?
    return @id.between?(EscorialVecinos::NUMERO_NOCHE, EscorialVecinos::NUMERO_NOCHE + 3)
  end

  alias escorial_noche_update update unless method_defined?(:escorial_noche_update)
  def update
    @through = pbMapInterpreterRunning? if de_la_noche?
    escorial_noche_update
  end

  alias escorial_noche_command update_command_new unless method_defined?(:escorial_noche_command)
  def update_command_new
    return if de_la_noche? && pbMapInterpreterRunning?
    escorial_noche_command
  end
end
