#===============================================================================
# Pokémon Escorial - Dónde está cada cosa (sin tocar los .rxdata)
#===============================================================================
module EscorialBuildeo
  # mapa => { evento => servicio }
  ENGANCHES = {
    80  => { 1 => :edu },
    89  => { 1 => :javigeral, 2 => :javigeral },
    131 => { 4 => :hernan },
    248 => { 6 => :reser, 9 => :jorge },
    258 => { 5 => :rober },
    261 => { 8 => :lorena },
    77  => { 8 => :reser, 17 => :reser, 19 => :reser },
    236 => { 3 => :duna },
    218 => { 1 => :mohsin },
    211 => { 2 => :tienda0 },
    212 => { 1 => :tienda1 },
    213 => { 1 => :tienda2 },
    214 => { 1 => :tienda3 },
    259 => { 10 => :casino, 11 => :casino, 12 => :casino, 13 => :casino, 14 => :casino, 15 => :casino }
  }
  # MTs escondidas: mapa => [x, y, MT]
  ESCONDIDAS = {
    90  => [7, 32, :TM09],  124 => [31, 4, :TM19],  151 => [28, 23, :TM39], 153 => [32, 35, :TM47],
    157 => [37, 17, :TM81], 162 => [77, 13, :TM84], 207 => [31, 34, :TM83], 254 => [35, 9, :TM60]
  }

  module_function

  def engancha(ev, quien)
    ev.pages.each do |pag|
      next if pag.trigger != 0
      pag.list.unshift(
        RPG::EventCommand.new(111, 0, [12, "EscorialBuildeo.atiende(:#{quien})"]),
        RPG::EventCommand.new(115, 1, []),
        RPG::EventCommand.new(0, 1, []),
        RPG::EventCommand.new(412, 0, [])
      )
    end
  end

  def nuevo(id, x, y, nombre, grafico, orden)
    ev = RPG::Event.new(x, y)
    ev.id = id
    ev.name = nombre
    ev.pages[0].graphic.character_name = grafico
    ev.pages[0].graphic.direction = 2
    ev.pages[0].trigger = 0
    ev.pages[0].list = [RPG::EventCommand.new(355, 0, [orden]), RPG::EventCommand.new(0, 0, [])]
    return ev
  end

  def coge_mt(mapa)
    mt = ESCONDIDAS[mapa][2]
    return if !pbItemBall(mt)
    (estado[:escondidas] ||= []).push(mapa)
    pbMapInterpreter.get_self&.erase
  end
end

class Game_Map
  alias escorial_buildeo_setup setup unless method_defined?(:escorial_buildeo_setup)
  def setup(map_id)
    escorial_buildeo_setup(map_id)
    return if !$PokemonGlobal || !$player
    m = EscorialBuildeo
    (m::ENGANCHES[map_id] || {}).each do |id, quien|
      ev = @map.events[id]
      next if !ev
      m.engancha(ev, quien)
      @events[id] = Game_Event.new(@map_id, ev, self)
    end
    # Duna sale a la tienda para no repetir las salas de tinta
    if $game_switches[7]
      if map_id == 236
        @events.delete(3)
      elsif map_id == 232
        escorial_nuevo(900, m.nuevo(900, 10, 8, "Duna tienda", "Duna", "EscorialBuildeo.duna_tienda"))
      end
    end
    if map_id == 359 && m.abierto?(:ralf) && !$game_switches[309]
      escorial_nuevo(901, m.nuevo(901, 22, 7, "Ralf hacker", "ralf2", "EscorialBuildeo.ralf_bunker"))
    end
    d = m::ESCONDIDAS[map_id]
    if d && !(m.estado[:escondidas] || []).include?(map_id)
      escorial_nuevo(902, m.nuevo(902, d[0], d[1], "MT escondida", "Object ball", "EscorialBuildeo.coge_mt(#{map_id})"))
    end
  end

  def escorial_nuevo(id, ev)
    @map.events[id] = ev
    @events[id] = Game_Event.new(@map_id, ev, self)
  end
end

module EscorialBuildeo
  module_function

  def duna_tienda
    return if atiende(:duna)
    dice("Duna", "Estoy tomando el aire. La tinta marea.")
  end

  def ralf_bunker
    return if atiende(:ralf)
    dice("Ralf", "No toques nada, que hay MUCHÍSIMA technoloogia.")
  end
end

#===============================================================================
# Avisos por teléfono al desbloquearse cada cosa
#===============================================================================
[
  { :id => :b_edu, :quien => :edu, :pasos => 40,
    :cuando => proc { EscorialBuildeo.abierto?(:edu) }, :caduca => proc { false },
    :textos => ["Vente al gym, que te voy a poner el bicho mazado.", "Te dejo los EVs como quieras."] },
  { :id => :b_reser, :quien => :reser, :pasos => 40,
    :cuando => proc { EscorialBuildeo.abierto?(:reser) }, :caduca => proc { false },
    :textos => ["Pásate y te remezclo los ataques.", "Estoy en casa de Charlie."] },
  { :id => :b_duna, :quien => :duna, :pasos => 40,
    :cuando => proc { EscorialBuildeo.abierto?(:duna) }, :caduca => proc { false },
    :textos => ["Si tu Pokémon tiene mal carácter, se lo tatúo.", "Ven al estudio."] },
  { :id => :b_mohsin, :quien => :mohsin, :pasos => 40,
    :cuando => proc { EscorialBuildeo.abierto?(:mohsin) }, :caduca => proc { false },
    :textos => ["Mételo en la cámara, ya verás cómo sale.", "Con otra habilidad, digo."] },
  { :id => :b_ralf, :quien => :ralf, :pasos => 120,
    :cuando => proc { EscorialBuildeo.abierto?(:ralf) }, :caduca => proc { false },
    :textos => ["(El Pokégear se vuelve loco.)", "(Todos los contactos se llaman RALF.)",
                "Soy yo. Te he hackeado el móvil, perdón.", "Ven a mi búnker, que te quiero enseñar una cosa."] }
].each do |l|
  EscorialTelefono::LLAMADAS.unshift(l) if EscorialTelefono::LLAMADAS.none? { |x| x[:id] == l[:id] }
end
