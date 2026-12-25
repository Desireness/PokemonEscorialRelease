#===============================================================================
# Pokémon Escorial - Alfas nuevos: Furret y Ceruledge
#
# Todavía no salen en ningún mapa. Para ponerlos, en un evento:
#   pbCombateAlfa(:FURRET)          pbCombateAlfa(:CERULEDGE)
# o con otro nivel: pbCombateAlfa(:FURRET, 55)
# Como los demás alfas: se derrota, pero no se captura ni se huye. Devuelve true
# solo si el jugador gana.
#===============================================================================
module EscorialAlfas
  DATOS = {
    :UNFEZANT => {
      :forma => 2, :nivel => 66, :barras => 2, :habilidad => :SUPERLUCK,
      :ataques => [:BRAVEBIRD, :NIGHTSLASH, :UTURN, :ROOST]
    },
    :FURRET => {
      :forma => 1, :nivel => 57, :barras => 2, :habilidad => :HURTOESPECIALIZADO,
      :ataques => [:LATIGAZOSALVAJE, :DOUBLEEDGE, :SUCKERPUNCH, :UTURN]
    },
    :CERULEDGE => {
      :forma => 1, :nivel => 65, :barras => 2, :habilidad => :CAMINANTEDELOSARIO,
      :ataques => [:LANZADELOSARIO, :BITTERBLADE, :SHADOWCLAW, :SHADOWSNEAK]
    }
  }

  module_function

  def crear(especie, nivel = nil)
    d = DATOS[especie]
    pkmn = Pokemon.new(especie, nivel || d[:nivel])
    pkmn.form_simple = d[:forma]
    pkmn.ability = d[:habilidad]
    GameData::Stat.each_main { |s| pkmn.iv[s.id] = Pokemon::IV_STAT_LIMIT }
    pkmn.shiny = false
    pkmn.item = nil
    pkmn.forget_all_moves
    d[:ataques].each { |m| pkmn.learn_move(m) }
    pkmn.hp_level = d[:barras]
    pkmn.calc_stats
    pkmn.hp = pkmn.totalhp
    return pkmn
  end
end

def pbCombateAlfa(especie, nivel = nil)
  pkmn = EscorialAlfas.crear(especie, nivel)
  setBattleRule("disablePokeBalls")
  setBattleRule("cannotRun")
  setBattleRule("battleBGM", "Battle roaming")
  return WildBattle.start_core(pkmn) == Battle::Outcome::WIN
end
