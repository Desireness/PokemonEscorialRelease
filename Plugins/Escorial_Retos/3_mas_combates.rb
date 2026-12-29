#===============================================================================
# Pokémon Escorial - Más combates
#
#  Torneo de la feria (230): mientras esté puesta la feria.
#  Javi en la Herrería (207): tras la medalla de Hernán.
#  Duna en el cementerio (189), solo de noche: tras la de Rober.
#  Hernán en el Ensanche - Campo (225): tras la de Rober.
#  Seis entrenadores por el Ensanche (223 y 225): tras la de Rober.
#  Turno de noche en El Corte Inglés (211-214): tras derrotar a Aron.
#
# Equipos al final de PBS/trainers.txt. No toca ningún mapa. Textos de Claude.
#===============================================================================
module EscorialRetos
  # Combates sueltos con gente del grupo
  SUELTOS = {
    :javi => {
      :id => 940, :mapa => 207, :pos => [21, 18, 4], :grafico => "Javi", :nombre => "Javi",
      :rival => [:LEADER_JAVI, "Javi", 2], :premio => [:HEAVYDUTYBOOTS],
      :abre   => proc { $game_switches[6] == true },
      :invita => "Llevo diez kilómetros y ni he sudado.\n¿Un combate para estirar?",
      :gana   => "Vale, ahora sí que he sudado.\nToma, para que no te pinches los pies.",
      :pierde => "¡Venga, otra! Que se te enfrían\nlas piernas.",
      :luego  => "Me quedan otros diez. ¿Te vienes?"
    },
    :duna => {
      :id => 941, :mapa => 189, :pos => [31, 23, 2], :grafico => "Duna", :nombre => "Duna",
      :rival => [:LEADER_DUNA, "Duna", 1], :premio => [:CHOICESPECS],
      :abre   => proc { $game_switches[10] == true }, :noche => true,
      :invita => "Copio lápidas para un tatuaje.\nYa que estás, ¿me despiertas?",
      :gana   => "Me has dado una idea buenísima.\nToma, que a oscuras no las uso.",
      :pierde => "Qué silencio, ¿eh?\nVuelve cuando quieras.",
      :luego  => "No me tapes la luna, que dibujo."
    },
    :hernan => {
      :id => 942, :mapa => 225, :pos => [27, 20, 2], :grafico => "Hernan", :nombre => "Hernán",
      :rival => [:LEADER_HERNAN, "Hernán", 2], :premio => [:CHOICESCARF],
      :abre   => proc { $game_switches[10] == true },
      :invita => "He aterrizado donde no era.\nMe debes una revancha, ¿ahora?",
      :gana   => "Segunda vez que me tiras.\nToma, para el frío de ahí arriba.",
      :pierde => "Eso es volar.\nCuando quieras, repetimos.",
      :luego  => "¿Tú sabes dónde está la pista?"
    }
  }

  # Entrenadores normales: te ven y te retan
  # id => [mapa, x, y, mira, alcance, gráfico, tipo, nombre, antes, después]
  VECINOS = {
    920 => [225, 16, 25, 6, 3, "trainer_FISHERMAN", :FISHERMAN, "Anselmo", "¡Chis! Que me espantas la cena.", "En esta balsa solo hay ranas."],
    921 => [225, 34, 28, 8, 4, "trainer_POKEMONRANGER_F", :POKEMONRANGER_F, "Nieves", "¿Tienes permiso para pisar el sembrado?", "Vale, pisa. Pero por el borde."],
    922 => [223, 46, 21, 2, 4, "trainer_ENGINEER", :ENGINEER, "Baltasar", "¡Alto! Esto es una obra. Desde 2008.", "Quinientas viviendas. Ya casi está."],
    923 => [223, 14, 44, 2, 4, "trainer_LADY", :LADY, "Pitita", "¿Vienes por lo de la piscina?", "La urbanización ya no es lo que era."],
    924 => [223, 24, 53, 8, 4, "trainer_BIKER", :BIKER, "Nando", "¡Aquí no pasa ni un coche! ¡Es mi circuito!", "Una vuelta más y me voy a casa."],
    925 => [223, 14, 21, 2, 3, "trainer_PAINTER", :PAINTER, "Rosalía", "¡Quieto! Que sales en el cuadro.", "Te he pintado de espaldas. Favorece más."]
  }
  GUARDIAS = {
    930 => [211, 16, 8, 4, 5, "Policia", :VIGILANTE, "Benito", "¡Eh! ¡Que está cerrado!", "Sube, sube. Yo no he visto nada."],
    931 => [212, 8, 8, 6, 5, "Policia", :VIGILANTE, "Eladio", "¡Manos fuera de los estantes!", "Mis pies... Doce horas de pie."],
    932 => [213, 11, 7, 2, 5, "Policia", :VIGILANTE, "Matías", "¿Tique de compra, por favor?", "Las cámaras no graban. No lo cuentes."],
    933 => [214, 16, 6, 4, 5, "Policia", :VIGILANTE, "Porfirio", "¡Me has despertado!", "El jefe está ahí. Suerte."]
  }
  PLANTAS  = [211, 212, 213, 214, 215, 216, 217, 218]   # el turno se acaba al salir de aquí
  TIENDAS  = [211, 212, 213, 214]

  class << self
    alias escorial_mas_abierto? abierto? unless method_defined?(:escorial_mas_abierto?)
    def abierto?(quien)
      return false if !$PokemonGlobal || !$game_switches
      return SUELTOS[quien][:abre].call if SUELTOS[quien]
      case quien
      when :torneo then return EscorialFeria.activa? && $game_switches[140] == true
      when :turno  then return $game_switches[274] == true
      end
      return escorial_mas_abierto?(quien)
    end
  end

  module_function

  def premio(lista)
    lista.each { |o| (o.is_a?(Array)) ? pbReceiveItem(*o) : pbReceiveItem(o) }
  end

  def suelto(quien)
    d = SUELTOS[quien]
    return dice(d[:nombre], d[:luego]) if ganado?(quien)
    return if elige(d[:nombre], d[:invita], ["Combatir", "Ahora no"]) != 0
    if combate(quien, *d[:rival])
      dice(d[:nombre], d[:gana])
      premio(d[:premio])
    else
      dice(d[:nombre], d[:pierde])
    end
  end

  #-----------------------------------------------------------------------------
  # Torneo de la feria: cinco seguidos, sin pasar por el Centro
  #-----------------------------------------------------------------------------
  RONDAS = [
    [:GENTLEMAN, "Rodrigo", 1, "¡Primer combate! ¡Con todos ustedes,\nel caballero Rodrigo!"],
    [:TAMER, "Ramiro", 1, "¡Segundo! ¡El domador Ramiro\ny sus fieras!"],
    [:JUGGLER, "Perico", 0, "¡Tercero! El que tenía que venir\nestá malo, así que me toca a mí."],
    [:FEMBOY, "Félix", 2, "¡Semifinal! ¡La elfa Felixia,\nllegada de muy lejos!"],
    [:DISCORDLEGEND, "Mister", 10, "¡Y la final! ¡Contra... Mister!\nNo sé cómo ha llegado hasta aquí."]
  ]

  def torneo
    if ganado?(:torneo)
      return dice("Perico", "¡Paso al campeón de la feria!")
    end
    dice("Perico", "¡Se buscan valientes para el torneo!\nCinco combates, uno detrás de otro.",
         "Entre uno y otro no se cura a nadie.\nSi pierdes, vuelta a empezar.")
    return if elige("Perico", "¿Te apuntas?", ["Sí", "No"]) != 0
    RONDAS.each_with_index do |(tipo, nombre, version, texto), i|
      dice("Perico", texto)
      if i == 3
        dice("Félix", "Que conste que no nos conocemos.")
      elsif i == 4
        dice("Mister", "Ya he ganado. Esto es un trámite.\nEl poder del anime está conmigo.")
      end
      setBattleRule("canLose")
      if !TrainerBattle.start(tipo, nombre, version)
        dice("Perico", "¡Y hasta aquí ha llegado!\nOtra vez será. Te hemos curado.")
        return
      end
    end
    ganados[:torneo] = true
    dice("Mister", "He ganado moralmente.\nY dame el euro del autobús.")
    dice("Perico", "¡Tenemos campeón de la feria!\n¡El premio, por favor!")
    premio([:CHOICEBAND])
    $player.heal_party
    pbMessage(_INTL("(Te han curado al equipo.)"))
  end

  def torneo_felix
    if ganado?(:torneo)
      dice("Félix", "Mi maestro no se puede enterar de esto.")
    else
      dice("Félix", "No soy Félix. Soy Felixia, la elfa.\nTengo ciento veinte años.")
    end
  end

  def torneo_mister
    if ganado?(:torneo)
      dice("Mister", "Estaba lesionado del pulgar, jejej.")
    else
      dice("Mister", "He visto esto en un anime.\nEl prota gana. O sea, yo.")
    end
  end

  #-----------------------------------------------------------------------------
  # Turno de noche
  #-----------------------------------------------------------------------------
  def turno?;    return $PokemonGlobal.escorial_turno == true; end
  def vencido?(id); return $game_self_switches[[GUARDIAS[id][0], id, "A"]] == true; end
  def quedan;    return GUARDIAS.keys.count { |id| !vencido?(id) }; end

  def turno_mohsin
    if turno?
      return if elige("Mohsin", "¿Qué, lo dejas por hoy?", ["Sigo", "Lo dejo"]) != 1
      return cambia_turno(false)
    end
    dice("Mohsin", "Bro, me han puesto el turno de noche\ny los de seguridad se aburren.",
         "Han apostado a que nadie llega\nhasta su jefe, en la planta 3.")
    return if elige("Mohsin", "¿Te quedas cuando cierren?", ["Sí", "No"]) != 0
    cambia_turno(true)
    dice("Mohsin", "Yo te espero aquí. Si te cansas,\nhablas conmigo y ya está.")
  end

  def cambia_turno(si)
    pbFadeOutIn {
      $PokemonGlobal.escorial_turno = si
      $game_map.escorial_recolocar_corte
      pbWait(0.5)
    }
  end

  def turno_jefe
    if ganado?(:turno)
      return dice("Don Aurelio", "Cierra al salir, haz el favor.")
    end
    if quedan > 0
      return dice("Don Aurelio", "Primero, mis chicos.\nTe quedan #{quedan} por ganar.")
    end
    return if elige("Don Aurelio", "Treinta años y nadie ha llegado aquí.\n¿Empezamos?", ["Combatir", "Ahora no"]) != 0
    if combate(:turno, :JEFESEGURIDAD, "Don Aurelio", 0)
      dice("Don Aurelio", "Esto estaba en objetos perdidos.\nLlévatelo tú, que te lo has ganado.")
      premio([:ABILITYCAPSULE, [:RARECANDY, 3]])
    else
      dice("Don Aurelio", "La caja, cerrada. Y tú, a casa.")
    end
  end

  #-----------------------------------------------------------------------------
  # Crear eventos
  #-----------------------------------------------------------------------------
  def orden(codigo, nivel, *p); return RPG::EventCommand.new(codigo, nivel, p); end

  def fijo(id, x, y, mira, nombre, grafico, texto)
    ev = EscorialBuildeo.nuevo(id, x, y, nombre, grafico, texto)
    ev.pages[0].graphic.direction = mira
    return ev
  end

  def entrenador(id, d)
    _mapa, x, y, mira, alcance, grafico, tipo, nombre, antes, despues = d
    ev = fijo(id, x, y, mira, "Trainer(#{alcance})", grafico, "")
    p1 = ev.pages[0]
    p1.trigger = 2
    p1.list = [
      orden(355, 0, "pbTrainerIntro(:#{tipo})"),
      orden(355, 0, "pbNoticePlayer(get_self)"),
      orden(101, 0, antes),
      orden(111, 0, 12, "TrainerBattle.start(:#{tipo}, \"#{nombre}\")"),
      orden(123, 1, "A", 0),
      orden(0, 1),
      orden(412, 0),
      orden(355, 0, "pbTrainerEnd"),
      orden(0, 0)
    ]
    p2 = RPG::Event::Page.new
    p2.graphic.character_name = grafico
    p2.graphic.direction = mira
    p2.condition.self_switch_valid = true
    p2.condition.self_switch_ch = "A"
    p2.trigger = 0
    p2.list = [orden(101, 0, despues), orden(0, 0)]
    ev.pages = [p1, p2]
    return ev
  end
end

class PokemonGlobalMetadata
  attr_accessor :escorial_turno
end

class Game_Map
  alias escorial_mas_combates_setup setup unless method_defined?(:escorial_mas_combates_setup)
  def setup(map_id)
    escorial_mas_combates_setup(map_id)
    return if !$PokemonGlobal || !$player
    r = EscorialRetos
    $PokemonGlobal.escorial_turno = false if r.turno? && !r::PLANTAS.include?(map_id)
    r::SUELTOS.each do |quien, d|
      next if d[:mapa] != map_id || !r.pendiente?(quien)
      next if d[:noche] && !PBDayNight.isNight?
      escorial_nuevo(d[:id], r.fijo(d[:id], *d[:pos], "#{d[:nombre]} reto", d[:grafico], "EscorialRetos.suelto(:#{quien})"))
    end
    if $game_switches[10]
      r::VECINOS.each { |id, d| escorial_nuevo(id, r.entrenador(id, d)) if d[0] == map_id }
    end
    if map_id == 230 && r.abierto?(:torneo)
      escorial_nuevo(950, r.fijo(950, 16, 22, 4, "Perico torneo", "trainer_JUGGLER", "EscorialRetos.torneo"))
      escorial_nuevo(951, r.fijo(951, 16, 23, 4, "Felix torneo", "Femboy Felix", "EscorialRetos.torneo_felix"))
      escorial_nuevo(952, r.fijo(952, 16, 24, 4, "Mister torneo", "Mister", "EscorialRetos.torneo_mister"))
    end
    escorial_corte if r::TIENDAS.include?(map_id)
  end

  # Quién hay en El Corte Inglés: la gente de siempre o los vigilantes
  def escorial_corte
    r = EscorialRetos
    if r.turno?
      @map.events.each do |id, ev|
        next if id >= 900 || !@events[id]
        dibujos = ev.pages.map { |p| p.graphic.character_name }
        @events.delete(id) if dibujos.any? { |c| c != "" && c != "FlechaSalida" }
      end
      r::GUARDIAS.each { |id, d| escorial_nuevo(id, r.entrenador(id, d)) if d[0] == @map_id }
      if @map_id == 214
        escorial_nuevo(934, r.fijo(934, 10, 12, 2, "Jefe de seguridad", "Policia", "EscorialRetos.turno_jefe"))
      end
    end
    if @map_id == 211 && (r.turno? || r.pendiente?(:turno))
      escorial_nuevo(935, r.fijo(935, 10, 7, 2, "Mohsin turno", "Moshin", "EscorialRetos.turno_mohsin"))
    end
  end

  # Al aceptar o dejar el turno sin salir de la planta: se vuelve a montar el mapa
  def escorial_recolocar_corte
    x, y = self.display_x, self.display_y
    setup(@map_id)
    self.display_x, self.display_y = x, y
    $scene.disposeSpritesets
    $scene.createSpritesets
  end
end

[
  { :id => :reto_javi, :quien => :javi, :pasos => 300,
    :cuando => proc { EscorialRetos.pendiente?(:javi) }, :caduca => proc { EscorialRetos.ganado?(:javi) },
    :textos => ["¡Manín! Estoy corriendo por la Herrería.", "Vente, que me aburro de ganarme a mí mismo."] },
  { :id => :reto_duna, :quien => :duna, :pasos => 400,
    :cuando => proc { EscorialRetos.pendiente?(:duna) }, :caduca => proc { EscorialRetos.ganado?(:duna) },
    :textos => ["Estoy yendo por las noches al cementerio.", "No es lo que parece. Bueno, un poco sí.", "Pásate, pero de noche."] },
  { :id => :reto_hernan, :quien => :hernan, :pasos => 300,
    :cuando => proc { EscorialRetos.pendiente?(:hernan) }, :caduca => proc { EscorialRetos.ganado?(:hernan) },
    :textos => ["Oye, he tenido un aterrizaje raro.", "Estoy en el campo, por el Ensanche.", "Y ya que vienes, me das la revancha."] },
  { :id => :reto_turno, :quien => :mohsin, :pasos => 200,
    :cuando => proc { EscorialRetos.pendiente?(:turno) }, :caduca => proc { EscorialRetos.ganado?(:turno) },
    :textos => ["Bro, me han puesto el turno de noche.", "Pásate por El Corte Inglés, que te vas a reír."] }
].each do |l|
  EscorialTelefono::LLAMADAS.unshift(l) if EscorialTelefono::LLAMADAS.none? { |x| x[:id] == l[:id] }
end

[
  [:torneo, "El torneo de la feria", "Los Jardines (feria)", "Cinta Elección", proc { "Gana los cinco combates seguidos." }],
  [:javi,   "Diez kilómetros más", "La Herrería", "Botas Gruesas", proc { "Gana a Javi en la Herrería." }],
  [:duna,   "Dibujos de cementerio", "Cementerio", "Gafas Elección", proc { "Gana a Duna. Solo está de noche." }],
  [:hernan, "Aterrizaje de emergencia", "Ensanche", "Pañuelo Elección", proc { "Gana a Hernán en el campo." }],
  [:turno,  "Turno de noche", "El Corte Inglés", "Cápsula Habilidad", proc { (EscorialRetos.quedan > 0) ? "Gana a los vigilantes. Quedan #{EscorialRetos.quedan}." : "Gana al jefe, en la última planta." }]
].each do |quien, nombre, donde, premio, paso|
  next if EscorialMisiones::SECUNDARIAS.any? { |x| x[:nombre] == nombre }
  EscorialMisiones::SECUNDARIAS.push({
    :nombre => nombre, :donde => donde, :premio => premio, :paso => paso,
    :perdible => (quien == :torneo),   # se va con la feria: no hace falta para "Alcalde honorario"
    :sale  => proc { EscorialRetos.abierto?(quien) || EscorialRetos.ganado?(quien) },
    :hecha => proc { EscorialRetos.ganado?(quien) }
  })
end
