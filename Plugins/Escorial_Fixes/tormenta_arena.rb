#===============================================================================
# Pokémon Escorial - La tormenta de arena no se repite sin parar
#
# El script "ContinuousWeatherAnimations" vuelve a lanzar la animación del clima,
# con su sonido, cada vez que termina, también en los menús. Con la tormenta de
# arena era muy pesado: ahora se ve una sola vez, al levantarse. Al final de cada
# turno solo sale el texto. Los demás climas siguen igual.
#===============================================================================
class Battle::Scene
  alias escorial_arena_pbStartContinuousWeather pbStartContinuousWeather
  def pbStartContinuousWeather(battleWeather)
    if battleWeather == :Sandstorm
      pbStopContinuousWeather   # por si había otro clima en marcha
      return
    end
    escorial_arena_pbStartContinuousWeather(battleWeather)
  end
end

class Battle
  alias escorial_arena_pbEOREndWeather pbEOREndWeather
  def pbEOREndWeather(priority)
    @escorial_fin_de_turno = true
    escorial_arena_pbEOREndWeather(priority)
  ensure
    @escorial_fin_de_turno = false
  end

  alias escorial_arena_pbCommonAnimation pbCommonAnimation
  def pbCommonAnimation(animName, user = nil, targets = nil)
    return if @escorial_fin_de_turno && animName.to_s == "Sandstorm"
    escorial_arena_pbCommonAnimation(animName, user, targets)
  end
end
