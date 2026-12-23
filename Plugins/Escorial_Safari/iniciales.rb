#===============================================================================
# Pokémon Escorial - Safari: zona de iniciales (mapa 252)
#
# Solo salen Pokémon iniciales, de la generación que se haya pagado en la entrada.
# La rareza decide la etapa: Común, la primera; Rara, la segunda; Épica, la última.
# El sitio decide el tipo: bosque, Planta; ladera, Fuego; laguna, Agua. En cada
# uno sale el de su tipo casi siempre (PROB) y, a veces, otro.
#===============================================================================
module EscorialSafari
  ZONA_INICIALES = 252

  module Iniciales
    PROB = 75
    LISTA = {   # generación => [Planta, Fuego, Agua], de la primera etapa a la última
      1 => [[:BULBASAUR, :IVYSAUR, :VENUSAUR], [:CHARMANDER, :CHARMELEON, :CHARIZARD], [:SQUIRTLE, :WARTORTLE, :BLASTOISE]],
      2 => [[:CHIKORITA, :BAYLEEF, :MEGANIUM], [:CYNDAQUIL, :QUILAVA, :TYPHLOSION], [:TOTODILE, :CROCONAW, :FERALIGATR]],
      3 => [[:TREECKO, :GROVYLE, :SCEPTILE], [:TORCHIC, :COMBUSKEN, :BLAZIKEN], [:MUDKIP, :MARSHTOMP, :SWAMPERT]],
      4 => [[:TURTWIG, :GROTLE, :TORTERRA], [:CHIMCHAR, :MONFERNO, :INFERNAPE], [:PIPLUP, :PRINPLUP, :EMPOLEON]],
      5 => [[:SNIVY, :SERVINE, :SERPERIOR], [:TEPIG, :PIGNITE, :EMBOAR], [:OSHAWOTT, :DEWOTT, :SAMUROTT]],
      6 => [[:CHESPIN, :QUILLADIN, :CHESNAUGHT], [:FENNEKIN, :BRAIXEN, :DELPHOX], [:FROAKIE, :FROGADIER, :GRENINJA]],
      7 => [[:ROWLET, :DARTRIX, :DECIDUEYE], [:LITTEN, :TORRACAT, :INCINEROAR], [:POPPLIO, :BRIONNE, :PRIMARINA]],
      8 => [[:GROOKEY, :THWACKEY, :RILLABOOM], [:SCORBUNNY, :RABOOT, :CINDERACE], [:SOBBLE, :DRIZZILE, :INTELEON]],
      9 => [[:SPRIGATITO, :FLORAGATO, :MEOWSCARADA], [:FUECOCO, :CROCALOR, :SKELEDIRGE], [:QUAXLY, :QUAXWELL, :QUAQUAVAL]]
    }

    # 0 = bosque (Planta), 1 = ladera (Fuego), 2 = laguna (Agua)
    def self.sitio(x, y)
      return 1 if x >= 33 && y <= 23
      return 2 if x >= 26 && y >= 24
      return 0
    end

    def self.elegir
      n = EscorialSafari.version - 1
      gen = (n / 3) + 1
      etapa = n % 3
      tipo = sitio($game_player.x, $game_player.y)
      tipo = ([0, 1, 2] - [tipo]).sample if rand(100) >= PROB
      return LISTA[gen][tipo][etapa]
    end
  end
end

EventHandlers.add(:on_wild_species_chosen, :escorial_safari_iniciales,
  proc { |encounter|
    next if !encounter || !$game_map || $game_map.map_id != EscorialSafari::ZONA_INICIALES
    encounter[0] = EscorialSafari::Iniciales.elegir
  }
)
