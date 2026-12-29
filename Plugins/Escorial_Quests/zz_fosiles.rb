#===============================================================================
# Pokémon Escorial - Fósiles
#
#   El profe Pedro los revive en su casa (125). Hay uno por zona, dos veces a
#   elegir entre dos, una pared para picar en la Mina de Abantos (una al día) y
#   las mitades de Galar en los premios del casino. Al revivir los 15, regalo.
#
# TEXTOS: todos aquí arriba, en T. Provisionales de Claude, para Mohsin.
# (El archivo empieza por zz porque tiene que cargarse después de san_lorenzo.rb)
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_fosiles
end

module EscorialFosiles
  T = {
    :consejo    => ["Si encuentras un fósil por ahí, tráemelo.", "Creo que puedo revivirlo."],
    :primero    => ["¿Eso que llevas es un fósil? Trae, trae.", "Esto no está muerto. Está descansando."],
    :cual       => "¿Cuál quieres que reviva?",
    :falta      => ["A esto le falta la otra mitad.", "Tráeme otro trozo y lo pego."],
    :arriba     => "¿Qué trozo pongo arriba?",
    :abajo      => "¿Y abajo?",
    :mitades    => ["Estos trozos no son del mismo bicho.", "Los pego a ojo y a ver qué sale."],
    :vuelta     => ["Date una vuelta, que esto no es un microondas."],
    :todavia    => ["He dicho una vuelta, no una mirada."],
    :listo      => ["Ya está. Ha salido enfadado, pero ha salido."],
    :listo_raro => ["Ha salido... Bueno. Ha salido.", "La cabeza la lleva donde la lleva. No preguntes."],
    :todos      => ["Con este ya van todos. Los quince.", "Toma. La guardaba para algo importante."],
    :alvaro     => ["En la Lonja no había nada.", "Llevo semanas aquí abajo, entre muertos.",
                    "Al final he encontrado uno y da un miedo que no veas.", "Quédatelo."],
    :alvaro_ya  => ["¿Sabes lo peor?", "Que aquí abajo hay cobertura."],
    :pared      => "La pared está llena de grietas. Parece que hay algo dentro. ¿Picas un rato?",
    :pared_ya   => "Por hoy ya has picado bastante.",
    :dos        => "Hay dos fósiles pegados a la misma piedra. Si sacas uno, el otro se rompe.",
    :sacas      => "¿Sacas el {1}?"
  }

  REVIVE = { :HELIXFOSSIL => :OMANYTE, :DOMEFOSSIL => :KABUTO, :OLDAMBER => :AERODACTYL,
             :ROOTFOSSIL => :LILEEP, :CLAWFOSSIL => :ANORITH, :SKULLFOSSIL => :CRANIDOS,
             :ARMORFOSSIL => :SHIELDON, :COVERFOSSIL => :TIRTOUGA, :PLUMEFOSSIL => :ARCHEN,
             :JAWFOSSIL => :TYRUNT, :SAILFOSSIL => :AMAURA }
  ARRIBA = [:FOSSILIZEDBIRD, :FOSSILIZEDFISH]
  ABAJO  = [:FOSSILIZEDDRAKE, :FOSSILIZEDDINO]
  MEZCLA = { [:FOSSILIZEDBIRD, :FOSSILIZEDDRAKE] => :DRACOZOLT, [:FOSSILIZEDBIRD, :FOSSILIZEDDINO] => :ARCTOZOLT,
             [:FOSSILIZEDFISH, :FOSSILIZEDDRAKE] => :DRACOVISH, [:FOSSILIZEDFISH, :FOSSILIZEDDINO] => :ARCTOVISH }
  TODOS  = REVIVE.values + MEZCLA.values
  PREMIO = :MASTERBALL
  PEDRO  = "Profesor Pedro"
  CASA   = 125

  module_function

  def datos;     return $PokemonGlobal.escorial_fosiles ||= { :vivos => [] }; end
  def vivos;     return datos[:vivos].length; end
  def completo?; return vivos >= TODOS.length; end
  def premiado?; return datos[:premio] == true; end
  def nombre(i); return GameData::Item.get(i).name; end
  def tengo(l);  return l.select { |i| $bag.has?(i) }; end
  def alguno?;   return !tengo(REVIVE.keys + ARRIBA + ABAJO).empty?; end
  def empezado?; return vivos > 0 || !datos[:dentro].nil? || alguno?; end

  def di(quien, clave)
    EscorialQuests.say(quien, *T[clave].map { |t| _INTL(t) })
  end

  def nivel
    return [[EscorialLevelCap.tope - 5, 10].max, 50].min
  end

  # Elige un objeto de la lista. nil si se arrepiente
  def elige_uno(texto, lista, extra = nil)
    ops = lista.map { |i| nombre(i) }
    ops.push(extra) if extra
    ops.push(_INTL("Nada"))
    c = EscorialQuests.ask(PEDRO, _INTL(texto), ops, -1)
    return nil if c < 0 || c == ops.length - 1
    return (c < lista.length) ? lista[c] : :mitades
  end

  #-----------------------------------------------------------------------------
  # Pedro. Devuelve true si ya ha dicho algo de fósiles
  #-----------------------------------------------------------------------------
  def pedro
    return true if da_premio
    if datos[:dentro]
      (datos[:listo]) ? recoge : di(PEDRO, :todavia)
      return true
    end
    return false if !alguno?
    di(PEDRO, :primero) if !datos[:visto]
    datos[:visto] = true
    enteros = tengo(REVIVE.keys)
    arriba  = tengo(ARRIBA)
    abajo   = tengo(ABAJO)
    pareja  = !arriba.empty? && !abajo.empty?
    if enteros.empty? && !pareja
      di(PEDRO, :falta)
      return true
    end
    r = elige_uno(T[:cual], enteros, (pareja) ? _INTL("Dos mitades") : nil)
    return true if !r
    if r == :mitades
      a = elige_uno(T[:arriba], arriba)
      return true if !a
      b = elige_uno(T[:abajo], abajo)
      return true if !b
      $bag.remove(a)
      $bag.remove(b)
      datos[:dentro] = MEZCLA[[a, b]]
      di(PEDRO, :mitades)
    else
      $bag.remove(r)
      datos[:dentro] = REVIVE[r]
    end
    datos[:listo] = false
    di(PEDRO, :vuelta)
    return true
  end

  def recoge
    especie = datos[:dentro]
    di(PEDRO, MEZCLA.values.include?(especie) ? :listo_raro : :listo)
    return if !pbAddPokemon(especie, nivel)   # sin sitio: se queda guardado
    datos[:dentro] = nil
    datos[:listo] = false
    datos[:vivos].push(especie) if !datos[:vivos].include?(especie)
    da_premio
  end

  def da_premio
    return false if !completo? || premiado?
    di(PEDRO, :todos)
    datos[:premio] = true if pbReceiveItem(PREMIO)
    return true
  end

  #-----------------------------------------------------------------------------
  # Dos fósiles juntos: coger uno quita el otro. otro = número del otro evento
  #-----------------------------------------------------------------------------
  def elige(item, otro)
    este = pbMapInterpreter.get_self
    pbMessage(_INTL(T[:dos]))
    return if !pbConfirmMessage(_INTL(T[:sacas], nombre(item)))
    return if !pbReceiveItem(item)
    $game_self_switches[[$game_map.map_id, este.id, "A"]] = true
    $game_self_switches[[$game_map.map_id, otro, "A"]] = true
    $game_map.need_refresh = true
  end

  # Álvaro, el de la Calle de los Jardines, en las catacumbas
  def alvaro
    if datos[:alvaro]
      di("Álvaro", :alvaro_ya)
    else
      di("Álvaro", :alvaro)
      datos[:alvaro] = true if pbReceiveItem(:JAWFOSSIL)
    end
  end

  #-----------------------------------------------------------------------------
  # La pared de la mina: una vez al día y siempre con un fósil dentro
  #-----------------------------------------------------------------------------
  def pared
    t = pbGetTimeNow
    hoy = [t.year, t.month, t.day]
    if datos[:pared] == hoy
      pbMessage(_INTL(T[:pared_ya]))
      return
    end
    return if !pbConfirmMessage(_INTL(T[:pared]))
    datos[:pared] = hoy
    @fosil_seguro = true
    pbMiningGame
  ensure
    @fosil_seguro = false
  end

  def fosil_seguro?; return @fosil_seguro == true; end

  # El que toca: uno que falte por revivir y que no se lleve ya encima
  def fosil_de_pared
    faltan = REVIVE.keys.reject { |i| datos[:vivos].include?(REVIVE[i]) || datos[:dentro] == REVIVE[i] || $bag.has?(i) }
    return (faltan.empty? ? REVIVE.keys : faltan).sample
  end
end

# Está listo en cuanto se sale de su casa
EventHandlers.add(:on_enter_map, :escorial_fosiles, proc { |_viejo|
  next if !$PokemonGlobal || !$game_map || $game_map.map_id == EscorialFosiles::CASA
  EscorialFosiles.datos[:listo] = true if EscorialFosiles.datos[:dentro]
})

module EscorialSanLorenzo
  class << self
    alias escorial_fosiles_pedro pedro unless method_defined?(:escorial_fosiles_pedro)
    def pedro
      toca_huevo = $bag.has?(:HUEVORARO) && !on?(:huevo_pedro) && !on?(:huevo_dado)
      toca_huevo = true if on?(:huevo_pedro) && !on?(:huevo_dado) && HUEVO && medallas >= 4
      return escorial_fosiles_pedro if toca_huevo && !EscorialFosiles.datos[:dentro]
      return if EscorialFosiles.pedro
      escorial_fosiles_pedro
      callado = !on?(:huevo_pedro) && !on?(:huevo_dado)
      if callado || !EscorialFosiles.datos[:consejo]
        EscorialFosiles.di(EscorialFosiles::PEDRO, :consejo)
        EscorialFosiles.datos[:consejo] = true
      end
    end
  end
end

class MiningGameScene
  alias escorial_fosiles_reparte pbDistributeItems unless method_defined?(:escorial_fosiles_reparte)
  def pbDistributeItems
    if EscorialFosiles.fosil_seguro?
      lista = ITEMS.reject { |i| GameData::Item.get(i[0]).is_mega_stone? && !ALLOW_MEGA_STONE_MINING }
      fosil = EscorialFosiles.fosil_de_pared
      n = lista.each_index.select { |i| lista[i][0] == fosil }.sample
      if n
        @items.push([n, rand(BOARD_WIDTH - lista[n][4] + 1), rand(BOARD_HEIGHT - lista[n][5] + 1)])
      end
    end
    escorial_fosiles_reparte
  end
end

if EscorialMisiones::SECUNDARIAS.none? { |x| x[:nombre] == "Huesos viejos" }
  EscorialMisiones::SECUNDARIAS.push({
    :nombre => "Huesos viejos", :donde => "Casa del profe Pedro", :premio => "Master Ball",
    :sale     => proc { EscorialFosiles.empezado? },
    :empezada => proc { EscorialFosiles.vivos > 0 },
    :paso     => proc { "Llévale fósiles a Pedro. Van #{EscorialFosiles.vivos} de #{EscorialFosiles::TODOS.length}." },
    :hecha    => proc { EscorialFosiles.premiado? }
  })
end
