# Al bajar del agua o de la bici en un mapa SIN musica propia, el juego dejaba
# sonando la cancion de surf/bici. Se guarda la que sonaba antes y se recupera.
class PokemonGlobalMetadata
  attr_accessor :escorial_bgm_antes
end

def escorial_bgm_de_vehiculo?(bgm)
  return false if !bgm
  md = GameData::Metadata.get
  [md.surf_BGM, md.bicycle_BGM].include?(bgm.name)
end

def escorial_guardar_bgm
  actual = $game_system.playing_bgm
  return if escorial_bgm_de_vehiculo?(actual)
  $PokemonGlobal.escorial_bgm_antes = actual&.clone
end

alias escorial_start_surfing pbStartSurfing unless defined?(escorial_start_surfing)
def pbStartSurfing
  escorial_guardar_bgm
  escorial_start_surfing
end

alias escorial_mount_bike pbMountBike unless defined?(escorial_mount_bike)
def pbMountBike
  escorial_guardar_bgm
  escorial_mount_bike
end

class Game_Map
  alias escorial_autoplay_as_cue autoplayAsCue unless method_defined?(:escorial_autoplay_as_cue)
  def autoplayAsCue
    escorial_autoplay_as_cue
    return if @map.autoplay_bgm
    return if !escorial_bgm_de_vehiculo?($game_system.playing_bgm)
    antes = $PokemonGlobal.escorial_bgm_antes
    antes ? pbCueBGM(antes, 1.0) : pbBGMFade(1.0)
  end
end
