#===============================================================================
# Pokémon Escorial - Hall de la Fama y créditos al ganar a ChatGPT (mapa 364)
#===============================================================================
class HallOfFame_Scene
  # El script de la base busca "Salón de la Fama", que no existe en Audio/BGM
  remove_const(:HALL_OF_FAME_BGM) if const_defined?(:HALL_OF_FAME_BGM, false)
  HALL_OF_FAME_BGM = "Hall of Fame"
end

module EscorialLiga
  module_function

  # Cinta de campeón, estadísticas y pantalla con el equipo
  def hall_de_la_fama
    $player.pokemon_party.each { |pkmn| pkmn.giveRibbon(:CHAMPION) }
    $stats.hall_of_fame_entry_count += 1
    $stats.set_time_to_hall_of_fame
    pbHallOfFameEntry
  end

  # Los créditos se escriben en credits.txt, en la carpeta del juego. Mientras
  # esté vacío, no salen y se vuelve directamente a la Lonja.
  def creditos
    return if creditos_propios.empty?
    $scene = Scene_Credits.new
  end

  def creditos_propios
    return [] if !File.exist?("credits.txt")
    lineas = File.read("credits.txt", encoding: "bom|utf-8").scrub("").split(/\r?\n/)
    return (lineas.all? { |t| t.strip.empty? }) ? [] : lineas
  end
end

module Settings
  class << self
    # Primero los de credits.txt, tal cual, y después los de la base, sin la
    # línea de ejemplo.
    alias escorial_game_credits game_credits unless method_defined?(:escorial_game_credits)
    def game_credits
      todos = escorial_game_credits
      base = todos.first(todos.size - read_credits_from_file.size)
      base = base.reject { |t| t.to_s.include?("PON AQUÍ TUS CRÉDITOS") }
      propios = EscorialLiga.creditos_propios
      return (propios.empty?) ? base : propios + ["", "", ""] + base
    end
  end
end
