# Boton de Victoria: solo para probar el juego (modo Debug, al lanzarlo desde RMXP).
#  - Desde la mochila: activa o desactiva ganar solo todos los combates de entrenador.
#  - Dentro de un combate: lo gana en el acto (tambien contra salvajes).
class PokemonGlobalMetadata
  attr_accessor :escorial_autowin
end

module BattleCreationHelperMethods
  class << self
    unless method_defined?(:escorial_autowin_skip_battle?)
      alias escorial_autowin_skip_battle? skip_battle?
    end
    def skip_battle?
      return true if $DEBUG && $PokemonGlobal&.escorial_autowin && $game_temp&.escorial_en_entrenador
      return escorial_autowin_skip_battle?
    end
  end
end

class Game_Temp
  attr_accessor :escorial_en_entrenador
end

class TrainerBattle
  class << self
    unless method_defined?(:escorial_autowin_start_core)
      alias escorial_autowin_start_core start_core
    end
    def start_core(*args)
      $game_temp.escorial_en_entrenador = true
      return escorial_autowin_start_core(*args)
    ensure
      $game_temp.escorial_en_entrenador = false
    end
  end
end

ItemHandlers::UseInField.add(:BOTONVICTORIA, proc { |item|
  if !$DEBUG
    pbMessage("Solo funciona en modo de prueba.")
    next false
  end
  $PokemonGlobal.escorial_autowin = !$PokemonGlobal.escorial_autowin
  if $PokemonGlobal.escorial_autowin
    pbMessage("Victoria automática ACTIVADA.")
  else
    pbMessage("Victoria automática DESACTIVADA.")
  end
  next true
})

ItemHandlers::CanUseInBattle.add(:BOTONVICTORIA, proc { |item, pokemon, battler, move, firstAction, battle, scene, showMessages|
  next $DEBUG ? true : false
})

ItemHandlers::UseInBattle.add(:BOTONVICTORIA, proc { |item, battler, battle|
  battle.decision = Battle::Outcome::WIN
})

# Aparece solo en la mochila al cargar la partida o cambiar de mapa.
EventHandlers.add(:on_enter_map, :escorial_boton_victoria, proc { |_old|
  next if !$DEBUG || !$bag || !GameData::Item.exists?(:BOTONVICTORIA)
  $bag.add(:BOTONVICTORIA) if !$bag.has?(:BOTONVICTORIA)
})
EventHandlers.add(:on_game_load, :escorial_boton_victoria, proc {
  next if !$DEBUG || !$bag || !GameData::Item.exists?(:BOTONVICTORIA)
  $bag.add(:BOTONVICTORIA) if !$bag.has?(:BOTONVICTORIA)
})
