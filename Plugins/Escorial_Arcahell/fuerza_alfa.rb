#===============================================================================
# Pokémon Escorial - Fuerza de los alfas
#
# Todos los alfas tienen, además del doble de PS, sus otras cinco estadísticas
# multiplicadas por FUERZA. Para hacerlos más o menos duros, cambiar el número.
#===============================================================================
module EscorialAlfaFuerza
  FUERZA = 1.25   # 1 = normal; 1.25 = un 25 % más

  module_function

  def dar(pkmn, barras = 2)
    pkmn.escorial_alfa = FUERZA
    pkmn.hp_level = barras
    pkmn.calc_stats
    pkmn.hp = pkmn.totalhp
    return pkmn
  end
end

class Pokemon
  attr_accessor :escorial_alfa

  alias escorial_alfa_calc_stats calc_stats unless method_defined?(:escorial_alfa_calc_stats)
  def calc_stats
    escorial_alfa_calc_stats
    return if !@escorial_alfa
    @attack  = (@attack  * @escorial_alfa).floor
    @defense = (@defense * @escorial_alfa).floor
    @spatk   = (@spatk   * @escorial_alfa).floor
    @spdef   = (@spdef   * @escorial_alfa).floor
    @speed   = (@speed   * @escorial_alfa).floor
  end
end

class Battle
  alias escorial_alfa_entran pbOnAllBattlersEnteringBattle unless method_defined?(:escorial_alfa_entran)
  def pbOnAllBattlersEnteringBattle
    allBattlers(true).each do |b|
      next if !b.opposes? || !b.pokemon&.escorial_alfa
      pbCommonAnimation("StatUp", b)
      pbDisplay(_INTL("¡Es un Pokémon alfa! Su fuerza es descomunal."))
    end
    return escorial_alfa_entran
  end
end

# Araterrand del claro (mapa 124): el primer alfa. Las reglas del combate están en el evento.
def pbCombateAraterrand(nivel = 26)
  pkmn = Pokemon.new(:ARATERRAND, nivel)
  GameData::Stat.each_main { |s| pkmn.iv[s.id] = Pokemon::IV_STAT_LIMIT }
  pkmn.shiny = false
  EscorialAlfaFuerza.dar(pkmn)
  return WildBattle.start(pkmn)
end
