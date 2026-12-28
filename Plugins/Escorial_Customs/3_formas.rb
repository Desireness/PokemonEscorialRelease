#===============================================================================
# Pokémon Escorial - Formas custom: Spinda y la Piedra Escorial
#===============================================================================

# El Spinda de Cachundra lleva su dibujo: no se le pintan las manchas al azar
MultipleForms.register(:SPINDA, {
  "alterBitmap" => proc { |pkmn, bitmap|
    next if pkmn.form > 0
    pbSpindaSpots(pkmn, bitmap)
  }
})

# Piedra Escorial: ya no hace falta, el inicial evoluciona solo (5_inicial.rb).
# No se consigue en ningún sitio, a propósito.
module EscorialCustoms
  INICIALES = {   # especie => [número de forma, movimiento propio]
    :SCEPTILE  => [2, :CHUSTADECENIZA],
    :INFERNAPE => [1, :NAVAJAZOMAGREBI],
    :INTELEON  => [1, :ASCENSOGULFSTREAM]
  }
end

ItemHandlers::UsableOnPokemon.add(:PIEDRAESCORIAL, proc { |item, pkmn|
  next !pkmn.egg? && EscorialCustoms::INICIALES[pkmn.species] && pkmn.form_simple == 0
})

ItemHandlers::UseOnPokemon.add(:PIEDRAESCORIAL, proc { |item, qty, pkmn, scene|
  datos = EscorialCustoms::INICIALES[pkmn.species]
  if !datos || pkmn.egg? || pkmn.form_simple != 0
    scene.pbDisplay(_INTL("No tendría efecto."))
    next false
  end
  pkmn.setForm(datos[0]) do
    scene.pbRefresh
    scene.pbDisplay(_INTL("¡{1} ha adoptado la Forma Escorial!", pkmn.name))
  end
  pbLearnMove(pkmn, datos[1])
  scene.pbRefresh
  next true
})
