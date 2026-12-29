# Título y nombre con los que se anuncia a un entrenador en combate, sin tocar
# su tipo (música, sprite y VS siguen igual).
# [tipo, nombre en el PBS, versión (nil = todas)] => [título (nil = el del tipo), nombre]
ESCORIAL_TITULOS = {
  [:GYMLEADEREDU, "Eduardo", 3] => ["Culturista", "Edu"],      # torneo de Abantos
  [:LEADER_JORGE, "Jorge", 2]   => ["Director", "Jorge"],      # torneo de Abantos
  [:LEADER_ROBER, "Rober", 1]   => ["Político", "Rober"],      # torneo de Abantos
  [:LEADER_JAVI, "Javi", 1]     => ["Deportista de élite", "Javi"],   # torneo de Abantos
  [:LEADER_HERNAN, "Hernán", 1] => ["Piloto", "Hernán"],       # torneo de Abantos
  [:FEMBOY, "Félix", 2]         => ["Elfa", "Felixia"],        # torneo de la feria
  [:LEADER_JAVI, "Javi", 2]     => ["Corredor", "Javi"],       # la Herrería
  [:LEADER_HERNAN, "Hernán", 2] => ["Piloto", "Hernán"],       # el Ensanche
  [:HACKER, "Raul", nil]        => [nil, "Raúl"]               # todos sus combates (solo la tilde)
}

class NPCTrainer < Trainer
  attr_accessor :escorial_titulo

  def trainer_type_name
    return @escorial_titulo || super
  end
end

alias escorial_titulos_pbLoadTrainer pbLoadTrainer unless defined?(escorial_titulos_pbLoadTrainer)
def pbLoadTrainer(tr_type, tr_name, tr_version = 0)
  trainer = escorial_titulos_pbLoadTrainer(tr_type, tr_name, tr_version)
  return trainer if !trainer
  dato = ESCORIAL_TITULOS[[tr_type.to_sym, tr_name, tr_version]] || ESCORIAL_TITULOS[[tr_type.to_sym, tr_name, nil]]
  if dato
    trainer.escorial_titulo = dato[0]
    trainer.name = dato[1]
  end
  return trainer
end
