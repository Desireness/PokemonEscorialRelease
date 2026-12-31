# encoding: utf-8
#===============================================================================
# Salvajes y entrenadores que se han quedado atrás suben con las medallas, hasta
# unos 10 niveles por debajo del level cap. Nunca se baja a nadie.
#   Medallas:  0  1   2   3   4   5   6   7+
#   Suben a:   5  14  20  28  35  42  50  58   (con 8: 62 a 69 según la Liga; 75 tras el campeón)
#===============================================================================
module EscorialNiveles
  MARGEN = 10

  module_function

  def suelo
    # Tras el campeón el tope es 100, pero los atrasados no pasan de 75
    return [EscorialLevelCap.tope, 85].min - MARGEN
  end

  # Niveles con los que sale de verdad un salvaje que en la tabla va de minimo a
  # maximo. Lo usa el PokéNav.
  def rango(minimo, maximo)
    s = suelo
    return [minimo, maximo] if minimo >= s - 2
    return [s - 2, [maximo, s + 2].max]
  end

  # Cambia el nivel; si llevaba los ataques propios de su nivel, se le ponen los del nuevo.
  def subir(pkmn, nivel)
    antes = pkmn.moves.map(&:id)
    copia = pkmn.clone
    copia.reset_moves
    de_serie = (copia.moves.map(&:id) == antes)
    pkmn.level = [nivel, GameData::GrowthRate.max_level].min
    pkmn.reset_moves if de_serie
    pkmn.calc_stats
    pkmn.heal
  end
end

EventHandlers.add(:on_wild_pokemon_created, :escorial_salvajes_por_medallas,
  proc { |pkmn|
    suelo = EscorialNiveles.suelo
    # Con un margen de -2 a +2 para que no salgan todos iguales
    EscorialNiveles.subir(pkmn, suelo - 2 + rand(5)) if pkmn.level < suelo - 2
  }
)

# En los entrenadores se sube a todo el equipo lo mismo, hasta que el más fuerte llegue.
EventHandlers.add(:on_trainer_load, :escorial_entrenadores_por_medallas,
  proc { |trainer|
    next if !trainer || trainer.party.empty?
    # El Rattata de Wael en la primera escena se queda al 1 (Raúl, 29 dic)
    next if trainer.trainer_type == :SEGARRO && trainer.party.length == 1 && trainer.party[0].species == :RATTATA
    # Los retos de Raúl van siempre al 30 y al 68 (reto_raul.rb)
    next if trainer.trainer_type == :HACKER && trainer.party.map(&:level).max <= 68
    falta = EscorialNiveles.suelo - trainer.party.map(&:level).max
    next if falta <= 0
    trainer.party.each { |pkmn| EscorialNiveles.subir(pkmn, pkmn.level + falta) }
  }
)
