#===============================================================================
# Pokémon Escorial - Level cap fuera de los combates
#
# El tope de los combates está en el script Battle_ExpAndMoveLearning. Aquí se
# aplica el mismo a los Caramelos Raros y a los de experiencia.
# Si se cambia la tabla de los combates, hay que cambiar también esta.
#===============================================================================
module EscorialLevelCap
  POR_MEDALLAS = [15, 24, 30, 38, 45, 52, 60, 68]   # 0, 1, 2... medallas

  # Con las 8 medallas: [interruptor ya activado, tope]. Manda el primero que lo esté.
  # 280-282 Félix, Wael y Hita (orden libre), 283 Mister, 284 campeón.
  # Postgame: 80, y +1 por cada incursión defendida (Raúl, 31 dic), contando cuántas
  # y no cuáles: EscorialPostliga::INCURSIONES, en Escorial_Postliga/3_incursiones.rb
  LIGA = [[284, 80], [283, 79],
          [278, 75],   # torneo de Abantos ganado, Liga abierta
          [274, 74]]   # Aron derrotado
  CON_OCHO = 72
  EN_LIGA = [280, 281, 282]   # Félix, Wael, Hita en cualquier orden: 76, 77, 78

  module_function

  def tope
    maximo = GameData::GrowthRate.max_level
    medallas = $player.badge_count
    return [POR_MEDALLAS[medallas], maximo].min if medallas < POR_MEDALLAS.length
    hechos = EN_LIGA.count { |sw| $game_switches && $game_switches[sw] }
    if hechos > 0 && !($game_switches[283] || $game_switches[284])
      return [75 + hechos, maximo].min
    end
    paso = LIGA.find { |sw, _| $game_switches && $game_switches[sw] }
    extra = ($game_switches && $game_switches[284]) ? EscorialPostliga.incursiones : 0   # +1 por incursión defendida
    return [(paso ? paso[1] : CON_OCHO) + extra, maximo].min
  end

  # Experiencia con la que se llega justo al nivel del tope
  def exp_tope(pkmn)
    return pkmn.growth_rate.minimum_exp_for_level(tope)
  end

  def en_el_tope?(pkmn)
    return pkmn.level >= tope
  end

  def avisa(pkmn, scene)
    if tope >= GameData::GrowthRate.max_level
      scene.pbDisplay(_INTL("No tendría ningún efecto."))
    elsif $player.badge_count >= POR_MEDALLAS.length
      scene.pbDisplay(_INTL("{1} no puede pasar del Nv. {2} por ahora.", pkmn.name, tope))
    else
      scene.pbDisplay(_INTL("{1} no puede pasar del Nv. {2} hasta que consigas otra medalla.", pkmn.name, tope))
    end
  end
end

#-------------------------------------------------------------------------------
# Caramelo Raro
#-------------------------------------------------------------------------------
ESCORIAL_CARAMELO_RARO = ItemHandlers::UseOnPokemon[:RARECANDY] unless defined?(ESCORIAL_CARAMELO_RARO)

ItemHandlers::UsableOnPokemon.add(:RARECANDY, proc { |item, pkmn|
  next !EscorialLevelCap.en_el_tope?(pkmn)
})

ItemHandlers::UseOnPokemonMaximum.add(:RARECANDY, proc { |item, pkmn|
  next [EscorialLevelCap.tope - pkmn.level, 0].max
})

ItemHandlers::UseOnPokemon.add(:RARECANDY, proc { |item, qty, pkmn, scene|
  if pkmn.shadowPokemon?
    scene.pbDisplay(_INTL("No tendría ningún efecto."))
    next false
  end
  if pkmn.level >= GameData::GrowthRate.max_level   # A nivel 100, como siempre
    next ESCORIAL_CARAMELO_RARO.call(item, qty, pkmn, scene)
  end
  if EscorialLevelCap.en_el_tope?(pkmn)
    EscorialLevelCap.avisa(pkmn, scene)
    next false
  end
  pbSEPlay("Pkmn level up")
  pbChangeLevel(pkmn, [pkmn.level + qty, EscorialLevelCap.tope].min, scene)
  scene.pbHardRefresh
  next true
})

#-------------------------------------------------------------------------------
# Caramelos de experiencia
#-------------------------------------------------------------------------------
{
  :EXPCANDYXS => 100,
  :EXPCANDYS  => 800,
  :EXPCANDYM  => 3_000,
  :EXPCANDYL  => 10_000,
  :EXPCANDYXL => 30_000
}.each do |caramelo, cantidad|
  ItemHandlers::UsableOnPokemon.add(caramelo, proc { |item, pkmn|
    next !EscorialLevelCap.en_el_tope?(pkmn)
  })
  ItemHandlers::UseOnPokemonMaximum.add(caramelo, proc { |item, pkmn|
    falta = EscorialLevelCap.exp_tope(pkmn) - pkmn.exp
    next [(falta / cantidad.to_f).ceil, 0].max
  })
end

alias escorial_cap_pbGainExpFromExpCandy pbGainExpFromExpCandy unless defined?(escorial_cap_pbGainExpFromExpCandy)
def pbGainExpFromExpCandy(pkmn, base_amt, qty, scene)
  if !pkmn.shadowPokemon? && EscorialLevelCap.en_el_tope?(pkmn)
    EscorialLevelCap.avisa(pkmn, scene)
    return false
  end
  falta = EscorialLevelCap.exp_tope(pkmn) - pkmn.exp
  if !pkmn.shadowPokemon? && base_amt * qty > falta
    (qty - 1).times { pkmn.changeHappiness("vitamin") }
    base_amt = falta
    qty = 1
  end
  return escorial_cap_pbGainExpFromExpCandy(pkmn, base_amt, qty, scene)
end
