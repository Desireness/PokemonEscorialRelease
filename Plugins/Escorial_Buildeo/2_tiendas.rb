#===============================================================================
# Pokémon Escorial - El Corte Inglés y premios del casino
#===============================================================================
module EscorialTiendas
  # Planta baja: objetos de combate y bayas
  P0 = [:FOCUSSASH, :ROCKYHELMET, :EXPERTBELT, :WEAKNESSPOLICY, :AIRBALLOON, :HEAVYDUTYBOOTS,
        :SAFETYGOGGLES, :PROTECTIVEPADS, :UTILITYUMBRELLA, :CLEARAMULET, :COVERTCLOAK, :ABILITYSHIELD,
        :MIRRORHERB, :PUNCHINGGLOVE, :BOOSTERENERGY, :EJECTBUTTON, :EJECTPACK, :REDCARD, :SHELLBELL,
        :BLACKSLUDGE, :BIGROOT, :LIGHTCLAY, :HEATROCK, :DAMPROCK, :SMOOTHROCK, :ICYROCK,
        :TERRAINEXTENDER, :GRIPCLAW, :BINDINGBAND, :MENTALHERB, :WHITEHERB, :POWERHERB, :THROATSPRAY,
        :BLUNDERPOLICY, :ROOMSERVICE, :ABSORBBULB, :CELLBATTERY, :LUMINOUSMOSS, :SNOWBALL,
        :ADRENALINEORB, :ELECTRICSEED, :GRASSYSEED, :MISTYSEED, :PSYCHICSEED, :BRIGHTPOWDER,
        :WIDELENS, :ZOOMLENS, :SCOPELENS, :WISEGLASSES, :METRONOME, :RAZORCLAW, :RAZORFANG,
        :KINGSROCK, :QUICKCLAW, :LAGGINGTAIL, :IRONBALL, :RINGTARGET, :FLOATSTONE, :STICKYBARB,
        :DESTINYKNOT, :SMOKEBALL, :LUCKYEGG, :AMULETCOIN, :CLEANSETAG, :LIGHTBALL, :THICKCLUB,
        :LEEK, :LUCKYPUNCH, :METALPOWDER, :QUICKPOWDER, :DEEPSEATOOTH, :DEEPSEASCALE,
        :OCCABERRY, :PASSHOBERRY, :WACANBERRY, :RINDOBERRY, :YACHEBERRY, :CHOPLEBERRY, :KEBIABERRY,
        :SHUCABERRY, :COBABERRY, :PAYAPABERRY, :TANGABERRY, :CHARTIBERRY, :KASIBBERRY, :HABANBERRY,
        :COLBURBERRY, :BABIRIBERRY, :ROSELIBERRY, :CHILANBERRY, :LIECHIBERRY, :GANLONBERRY,
        :SALACBERRY, :PETAYABERRY, :APICOTBERRY, :LANSATBERRY, :STARFBERRY, :CUSTAPBERRY,
        :FIGYBERRY, :WIKIBERRY, :MAGOBERRY, :AGUAVBERRY, :IAPAPABERRY, :POMEGBERRY, :KELPSYBERRY,
        :QUALOTBERRY, :HONDEWBERRY, :GREPABERRY, :TAMATOBERRY]
  # Planta 1: MTs (las que no se consiguen en otro sitio)
  P1 = [:TM01, :TM05, :TM07, :TM08, :TM10, :TM11, :TM16, :TM18, :TM23, :TM25, :TM32, :TM33, :TM34,
        :TM37, :TM42, :TM44, :TM45, :TM46, :TM48, :TM54, :TM56, :TM57, :TM58, :TM64, :TM67,
        :TM69, :TM70, :TM73, :TM74, :TM77, :TM82, :TM85, :TM86, :TM88, :TM93, :TM94, :TM95, :TM96,
        :TM97, :TM98, :TM99, :TM100]
  # Planta 2: entrenamiento y potenciadores de tipo
  P2 = [:HPUP, :PROTEIN, :IRON, :CALCIUM, :ZINC, :CARBOS, :MACHOBRACE, :POWERWEIGHT, :POWERBRACER,
        :POWERBELT, :POWERLENS, :POWERBAND, :POWERANKLET,
        :SILKSCARF, :CHARCOAL, :MAGNET, :BLACKBELT, :POISONBARB, :SOFTSAND, :SHARPBEAK,
        :TWISTEDSPOON, :SILVERPOWDER, :SPELLTAG, :DRAGONFANG, :BLACKGLASSES, :METALCOAT, :FAIRYFEATHER,
        :SEAINCENSE, :WAVEINCENSE, :ROSEINCENSE, :ODDINCENSE, :ROCKINCENSE, :LAXINCENSE, :FULLINCENSE,
        :LUCKINCENSE, :PUREINCENSE,
        :FLAMEPLATE, :SPLASHPLATE, :ZAPPLATE, :MEADOWPLATE, :ICICLEPLATE, :FISTPLATE, :TOXICPLATE,
        :EARTHPLATE, :SKYPLATE, :MINDPLATE, :INSECTPLATE, :STONEPLATE, :SPOOKYPLATE, :DRACOPLATE,
        :DREADPLATE, :IRONPLATE, :PIXIEPLATE,
        :NORMALGEM, :FIREGEM, :WATERGEM, :ELECTRICGEM, :GRASSGEM, :ICEGEM, :FIGHTINGGEM, :POISONGEM,
        :GROUNDGEM, :FLYINGGEM, :PSYCHICGEM, :BUGGEM, :ROCKGEM, :GHOSTGEM, :DRAGONGEM, :DARKGEM,
        :STEELGEM, :FAIRYGEM]
  # Planta 3: evolución y megapiedras
  P3 = [:SUNSTONE, :MOONSTONE, :SHINYSTONE, :DUSKSTONE, :DAWNSTONE, :ICESTONE,
        :LINKINGCORD, :DRAGONSCALE, :UPGRADE, :DUBIOUSDISC, :PROTECTOR, :ELECTIRIZER, :MAGMARIZER,
        :REAPERCLOTH, :PRISMSCALE, :OVALSTONE, :WHIPPEDDREAM, :SACHET, :SWEETAPPLE, :TARTAPPLE,
        :SYRUPYAPPLE, :CRACKEDPOT, :CHIPPEDPOT, :UNREMARKABLETEACUP, :MASTERPIECETEACUP,
        :GALARICACUFF, :GALARICAWREATH, :BLACKAUGURITE, :PEATBLOCK, :AUSPICIOUSARMOR,
        :MALICIOUSARMOR, :SCROLLOFDARKNESS, :SCROLLOFWATERS, :METALALLOY, :LEADERSCREST,
        :STRAWBERRYSWEET,
        :GENGARITE, :ALAKAZITE, :TYRANITARITE, :SALAMENCITE, :METAGROSSITE, :GARCHOMPITE,
        :BLAZIKENITE, :SWAMPERTITE, :SCEPTILITE, :PINSIRITE, :HERACRONITE, :HOUNDOOMINITE,
        :MAWILITE, :ABSOLITE, :LOPUNNITE, :AMPHAROSITE,
        :BEEDRILLITE, :PIDGEOTITE, :SLOWBRONITE, :NIDOKINGITE, :KANGASKHANITE, :AERODACTYLITE,
        :STEELIXITE, :SABLENITE, :MEDICHAMITE, :MANECTITE, :SHARPEDONITE, :CAMERUPTITE,
        :ALTARIANITE, :BANETTITE, :GLALITITE, :ABOMASITE, :GALLADITE, :AUDINITE, :FLOETTITE]
  # Casino: [objeto, fichas]
  PREMIOS = [[:LEFTOVERS, 20], [:LIFEORB, 30], [:CHOICEBAND, 25], [:CHOICESPECS, 25],
             [:CHOICESCARF, 25], [:ASSAULTVEST, 20], [:EVIOLITE, 20], [:TOXICORB, 8], [:FLAMEORB, 8],
             [:TM26, 15], [:TM75, 15], [:TM63, 15], [:TM36, 12], [:TM30, 12],
             [:TM53, 12], [:TM52, 15], [:TM38, 15], [:TM15, 18], [:TM68, 18], [:TM50, 15],
             [:TM22, 12], [:TM02, 10], [:TM59, 10], [:TM06, 10], [:TM61, 10], [:TM90, 10],
             [:TM92, 12], [:TM62, 10], [:TM65, 10],
             [:FOSSILIZEDBIRD, 10], [:FOSSILIZEDFISH, 10], [:FOSSILIZEDDRAKE, 10], [:FOSSILIZEDDINO, 10]]
  PLANTAS = { :tienda0 => ["Maite", P0, 4000], :tienda1 => ["Begoña", P1, 8000],
              :tienda2 => ["Lourdes", P2, 4000], :tienda3 => ["Rocío", P3, 5000] }
  MEGA = 50_000

  module_function

  def corte(id)
    return false if !$game_switches[202]   # Antes de acabar el primer turno, sus frases de siempre
    nombre, lista, base = PLANTAS[id]
    r = EscorialBuildeo.elige(nombre, "¿Qué querías?", ["Comprar", "Hablar", "Nada"])
    return false if r == 1
    return true if r != 0
    # Las de la galería de arte, cuando ya se ha elegido una allí (si no, se perderían)
    lista += EscorialVecinos::PIEDRAS_MEGA if id == :tienda3 && EscorialVecinos.cuenta(:trueque) >= 9
    stock = lista.select { |i| GameData::Item.exists?(i) }
    ya = $PokemonGlobal.escorial_buildeo
    interp = pbMapInterpreter
    stock.each do |i|
      it = GameData::Item.get(i)
      precio = (it.is_mega_stone?) ? MEGA : ((it.price > 0) ? it.price : base)
      interp.setPrice(i, precio) if precio != it.price
    end
    pbPokemonMart(stock, _INTL("¿Qué te pongo?"), true)
    return true
  end

  def casino
    r = EscorialBuildeo.elige(nil, "¿Qué quieres hacer?", ["Fichas", "Premios", "Nada"])
    return false if r == 0
    return true if r != 1
    loop do
      lista = PREMIOS.select { |i, _n| GameData::Item.exists?(i) }
      lista = lista.reject { |i, _n| GameData::Item.get(i).is_important? && $bag.has?(i) }
      textos = lista.map do |i, n|
        it = GameData::Item.get(i)
        nom = (it.is_machine?) ? "#{it.name} #{GameData::Move.get(it.move).name}" : it.name
        "#{nom} - #{n}"
      end
      c = EscorialBuildeo.elige(nil, "Tienes #{$bag.quantity(:FICHA)} fichas.", textos + ["Salir"])
      break if c >= lista.length
      item, coste = lista[c]
      if $bag.quantity(:FICHA) < coste
        pbMessage(_INTL("No te llegan las fichas."))
      elsif !$bag.can_add?(item)
        pbMessage(_INTL("No te cabe en la mochila."))
      else
        $bag.remove(:FICHA, coste)
        pbReceiveItem(item)
      end
    end
    return true
  end
end
