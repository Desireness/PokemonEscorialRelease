# Torneo de Abantos: el profesor Pedro lleva siempre un inicial que NO elegiste
# (el que gana al tuyo). Variable 27: 1 Chimchar, 2 Treecko, 3 Sobble.
# Versiones de [PROFEPEDRO,Pedro]: 0 Inteleon, 1 Infernape, 2 Sceptile.
def escorial_version_pedro
  elegido = $game_variables[27]
  if ![1, 2, 3].include?(elegido)
    lineas = [[:CHIMCHAR, :MONFERNO, :INFERNAPE], [:TREECKO, :GROVYLE, :SCEPTILE], [:SOBBLE, :DRIZZILE, :INTELEON]]
    mio = lineas.index { |l| l.any? { |e| $player.owned?(e) } }
    elegido = mio ? mio + 1 : 1
  end
  return elegido - 1
end

# Recompensa del torneo: Ralf regala el clon de uno de los dos legendarios.
CLON_RALF_NIVEL = 75
CLON_RALF = [
  [:LEOLAPIDEUS, [:CORONAPETREA, :COLADELOCASO, :SUNSTEELSTRIKE, :EARTHQUAKE]],
  [:URSORUM,     [:SWORDSDANCE, :HEADLONGRUSH, :ZARPAZOMADRONO, :HORNLEECH]]
]

def escorial_elige_clon
  nombres = CLON_RALF.map { |e, _m| GameData::Species.get(e).name }
  i = 0
  loop do
    i = pbMessage(_INTL("¿Qué clon te quedas?"), nombres, 0)
    break if pbConfirmMessage(_INTL("¿Seguro que quieres a {1}?", nombres[i]))
  end
  especie, movs = CLON_RALF[i]
  pkmn = Pokemon.new(especie, CLON_RALF_NIVEL)
  GameData::Stat.each_main { |s| pkmn.iv[s.id] = 31 }
  pkmn.forget_all_moves
  movs.each { |m| pkmn.learn_move(m) }
  pkmn.obtain_text = _INTL("Clon replicado por Ralf.")
  pkmn.calc_stats
  pbAddPokemon(pkmn)
end

# Al hablar con Pedro antes de tiempo, dice a quién te falta ganar.
TORNEO_ABANTOS = { 29 => "Charlie", 30 => "Raúl", 31 => "Mohsin", 32 => "Rober", 33 => "Edu",
                   34 => "Javi", 35 => "Hernán", 36 => "Jorge", 39 => "Reser" }

def escorial_faltan_torneo
  faltan = TORNEO_ABANTOS.keys.reject { |id| $game_self_switches[[250, id, "A"]] }
  return if faltan.empty?
  pbMessage(_INTL("Te falta ganar a: {1}.", faltan.map { |id| TORNEO_ABANTOS[id] }.join(", ")))
end
