#===============================================================================
# Pokémon Escorial - Zonas del Safari
# Las cuatro zonas (nieve, ruinas, pantano y volcán) son un solo mapa cada una.
# Los Pokémon salvajes dependen de la generación y la rareza que se pagaron en la
# entrada: pbSafariNPC guarda en la variable 31 el mapa de la pradera (93 a 119).
# En encounters.txt, la tabla [zona,N] es la de la sala 92 + N.
#===============================================================================
module EscorialSafari
  ZONAS         = [242, 243, 244, 245, 252]   # nieve, ruinas, pantano, volcán, iniciales
  PRIMERA_SALA  = 93
  NUMERO_SALAS  = 27
  VAR_SALA      = 31
  VAR_X         = 32
  VAR_Y         = 33

  # Sala de la pradera que se ha pagado (si no hay ninguna, la primera).
  def self.sala
    ret = ($game_variables) ? $game_variables[VAR_SALA] : 0
    ret = 0 if !ret.is_a?(Integer)
    return ret if ret.between?(PRIMERA_SALA, PRIMERA_SALA + NUMERO_SALAS - 1)
    return PRIMERA_SALA
  end

  # Versión de la tabla de encuentros (1 a 27).
  def self.version
    return sala - PRIMERA_SALA + 1
  end

  # Prepara la vuelta a la pradera por la salida que toca.
  def self.volver_a(x, y)
    $game_variables[VAR_SALA] = sala
    $game_variables[VAR_X] = x
    $game_variables[VAR_Y] = y
  end
end

module GameData
  class Encounter
    class << self
      alias escorial_safari_get get unless method_defined?(:escorial_safari_get)

      def get(map_id, map_version = 0)
        map_version = EscorialSafari.version if EscorialSafari::ZONAS.include?(map_id)
        return escorial_safari_get(map_id, map_version)
      end
    end
  end
end
