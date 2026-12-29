#===============================================================================
# Pokémon Escorial - Modo Normal y modo Difícil (como el Heroico de Pokémon Z)
#
# Se elige al empezar partida y se cambia cuando se quiera en Opciones.
# Cada partida guarda el suyo; las que ya existían están en Normal.
#
# En Difícil:
#  - Los rivales llevan 31 IV y más EV (nivel x2,5 en cada una, máximo 85).
#    Si en trainers.txt tienen EV puestos a mano, se respetan.
#  - Si un entrenador tiene en trainers.txt la misma versión + 100, sale ese
#    equipo. Ejemplo: [LEADER_DUNA,Duna] normal, [LEADER_DUNA,Duna,100] difícil.
#  - Combate siempre en "Fijo".
#  - No se pueden usar objetos de curar en combate. Los rivales sí pueden.
# Los compañeros, el online y los Pokémon salvajes no cambian.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_dificultad   # nil o 0 = Normal, 1 = Difícil
end

module EscorialDificultad
  VERSION_DIFICIL = 100
  CURAN_PP = [:ELIXIR, :MAXELIXIR]      # Estos sí se pueden usar

  module_function

  def dificil?
    return !$PokemonGlobal.nil? && $PokemonGlobal.escorial_dificultad == 1
  end

  def poner(modo)
    $PokemonGlobal.escorial_dificultad = modo if $PokemonGlobal
  end

  def preguntar
    modo = pbMessage(_INTL("¿En qué modo quieres jugar?"), [_INTL("Normal"), _INTL("Difícil")], 0)
    poner(modo)
    if modo == 1
      pbMessage(_INTL("Los rivales van con todo y no puedes curarte en combate."))
    end
    pbMessage(_INTL("Puedes cambiarlo cuando quieras en Opciones."))
  end

  # Sin tocar a los compañeros
  def con_companero
    @companero = true
    yield
  ensure
    @companero = false
  end

  def rivales_fuertes?
    return dificil? && !@companero
  end

  def reforzar(trainer)
    trainer.party.each do |pkmn|
      sin_ev = pkmn.ev.values.uniq.length == 1   # Todos iguales: nadie los ha repartido
      GameData::Stat.each_main do |s|
        pkmn.iv[s.id] = Pokemon::IV_STAT_LIMIT
        pkmn.ev[s.id] = [pkmn.level * 5 / 2, Pokemon::EV_LIMIT / 6].min if sin_ev
      end
      pkmn.calc_stats
      pkmn.heal
    end
  end

  def objeto_prohibido?(item, pkmn, battle)
    return false if !dificil? || !battle.is_a?(Battle) || !battle.internalBattle
    return false if GameData::Item.get(item).battle_use != 1 || CURAN_PP.include?(item)
    return $player.party.any? { |p| p.equal?(pkmn) }
  end
end

#-------------------------------------------------------------------------------
# Equipos
#-------------------------------------------------------------------------------
class GameData::Trainer
  alias escorial_dificultad_to_trainer to_trainer unless method_defined?(:escorial_dificultad_to_trainer)
  def to_trainer
    return escorial_dificultad_to_trainer if !EscorialDificultad.rivales_fuertes?
    dificil = GameData::Trainer.try_get(@trainer_type, @real_name, @version + EscorialDificultad::VERSION_DIFICIL)
    trainer = (dificil || self).escorial_dificultad_to_trainer
    trainer.version = @version if trainer.respond_to?(:version=)
    EscorialDificultad.reforzar(trainer)
    return trainer
  end
end

alias escorial_dificultad_pbRegisterPartner pbRegisterPartner unless defined?(escorial_dificultad_pbRegisterPartner)
def pbRegisterPartner(*args)
  EscorialDificultad.con_companero { escorial_dificultad_pbRegisterPartner(*args) }
end

#-------------------------------------------------------------------------------
# Combate: siempre "Fijo" y sin curarse con la mochila
#-------------------------------------------------------------------------------
module BattleCreationHelperMethods
  class << self
    alias escorial_dificultad_prepare_battle prepare_battle unless method_defined?(:escorial_dificultad_prepare_battle)
    def prepare_battle(battle)
      ret = escorial_dificultad_prepare_battle(battle)
      battle.rules[:no_switch_style] = true if EscorialDificultad.dificil? && battle.is_a?(Battle)
      return ret
    end
  end
end

module ItemHandlers
  class << self
    alias escorial_dificultad_triggerCanUseInBattle triggerCanUseInBattle unless method_defined?(:escorial_dificultad_triggerCanUseInBattle)
    def triggerCanUseInBattle(item, pkmn, battler, move, firstAction, battle, screen, showMessages = true, *resto)
      if EscorialDificultad.objeto_prohibido?(item, pkmn, battle)
        screen.pbDisplay(_INTL("¡En modo Difícil no puedes curarte en combate!")) if showMessages
        return false
      end
      return escorial_dificultad_triggerCanUseInBattle(item, pkmn, battler, move, firstAction, battle, screen, showMessages, *resto)
    end
  end
end

#-------------------------------------------------------------------------------
# Al empezar partida (después de poner el nombre) y en Opciones
#-------------------------------------------------------------------------------
alias escorial_dificultad_pbTrainerName pbTrainerName unless defined?(escorial_dificultad_pbTrainerName)
def pbTrainerName(*args)
  ret = escorial_dificultad_pbTrainerName(*args)
  EscorialDificultad.preguntar
  return ret
end

MenuHandlers.add(:options_menu, :dificultad, {
  "page"        => :gameplay,
  "name"        => _INTL("Dificultad"),
  "order"       => 15,
  "type"        => :array,
  "parameters"  => proc { [_INTL("Normal"), _INTL("Difícil")] },
  "description" => _INTL("Difícil: rivales más fuertes, combate Fijo y sin curarte en combate."),
  "condition"   => proc { next !$PokemonGlobal.nil? && !$player.nil? },
  "get_proc"    => proc { next EscorialDificultad.dificil? ? 1 : 0 },
  "set_proc"    => proc { |value, _screen| EscorialDificultad.poner(value) }
})
