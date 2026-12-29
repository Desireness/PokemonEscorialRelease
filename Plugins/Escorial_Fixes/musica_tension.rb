# Musica de tension durante las incursiones. Suena SOLO mientras el asalto no ha
# terminado (su interruptor apagado); al volver despues, la musica normal del mapa.
# Para otra incursion, anadir una linea: mapa => interruptor que la da por acabada.
ESCORIAL_TENSION_BGM = "SEQ_FLD_TENSION"
ESCORIAL_TENSION = {
  226 => 274,   # base del Team Friki, hasta ganar a Aron
  227 => 274,
  228 => 274
}

ESCORIAL_TENSION_EMPIEZA = 137   # "Nave friki: abierta", tras la llamada de Aron

def escorial_tension?(map_id)
  sw = ESCORIAL_TENSION[map_id]
  return false if !sw || !$game_switches
  # Antes del asalto (escena de Hita entrando en la banda) suena la musica normal
  return false if !$game_switches[ESCORIAL_TENSION_EMPIEZA]
  return !$game_switches[sw]
end

class Game_Map
  alias escorial_tension_autoplay autoplay unless method_defined?(:escorial_tension_autoplay)
  def autoplay
    return escorial_tension_autoplay if !escorial_tension?(@map_id)
    pbBGMPlay(ESCORIAL_TENSION_BGM, 80, 100)
    pbBGSPlay(@map.bgs) if @map.autoplay_bgs
  end

  alias escorial_tension_autoplay_cue autoplayAsCue unless method_defined?(:escorial_tension_autoplay_cue)
  def autoplayAsCue
    return escorial_tension_autoplay_cue if !escorial_tension?(@map_id)
    pbCueBGM(ESCORIAL_TENSION_BGM, 1.0, 80, 100)
    pbBGSPlay(@map.bgs) if @map.autoplay_bgs
  end
end

# Para que no se corte y empiece de cero al subir o bajar escaleras
class Scene_Map
  alias escorial_tension_autofade autofade unless method_defined?(:escorial_tension_autofade)
  def autofade(mapid)
    playing = $game_system.playing_bgm
    return if playing && playing.name == ESCORIAL_TENSION_BGM && escorial_tension?(mapid)
    escorial_tension_autofade(mapid)
  end
end
