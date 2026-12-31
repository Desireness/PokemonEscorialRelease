#===============================================================================
# Pokémon Escorial - Retos opcionales de Charlie, Reser y Raúl
#
#  Charlie: en el casino de su casa (77). Desde "Balón recuperado" (sw126).
#  Reser:   pinchando en el casino de Lorena (259). Con la medalla de Rober.
#  Raúl:    en su búnker (359). Con la medalla de Rober. Equipo de aguante.
#
# Los equipos están al final de PBS/trainers.txt. Si pierdes, tu equipo se cura
# y puedes repetir. No toca ningún mapa. Los textos son de Claude.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_retos   # { :charlie => true, ... } los ya ganados
end

module EscorialRetos
  module_function

  def ganados;       return $PokemonGlobal.escorial_retos ||= {}; end
  def ganado?(quien); return ganados[quien] == true; end

  def abierto?(quien)
    return false if !$PokemonGlobal || !$game_switches
    return $game_switches[126] == true if quien == :charlie
    return $game_switches[10] == true
  end

  def pendiente?(quien); return abierto?(quien) && !ganado?(quien); end

  def dice(*a);  EscorialBuildeo.dice(*a);  end
  def elige(*a); return EscorialBuildeo.elige(*a); end

  # Devuelve true si se gana. Si se pierde no se pierde nada.
  def combate(quien, tipo, nombre, version)
    pbMapInterpreter.pbTrainerIntro(tipo)
    evento = pbMapInterpreter.get_self
    pbNoticePlayer(evento) if evento
    setBattleRule("canLose")
    gana = TrainerBattle.start(tipo, nombre, version)
    ganados[quien] = true if gana
    pbMapInterpreter.pbTrainerEnd
    return gana
  end

  # true = ya está atendido; false = sigue lo de siempre (cambiar fichas)
  def charlie
    return false if !pendiente?(:charlie)
    r = elige("Charlie", "¡Manín! ¿Echamos una apuesta?", ["Combatir", "Cambiar fichas", "Nada"])
    return false if r == 1
    return true if r != 0
    dice("Charlie", "Venga, manín, una apuesta.\nSi me ganas, invita la casa.")
    if combate(:charlie, :CHARLIE, "Charlie", 1)
      dice("Charlie", "Un trato es un trato. Toma.")
      pbReceiveItem(:FICHA_ORO, 3)
      pbReceiveItem(:LIFEORB)
    else
      dice("Charlie", "La casa siempre gana.\nCuando quieras la revancha, aquí estoy.")
    end
    return true
  end

  def reser
    if ganado?(:reser)
      dice("Reser", "Ve pensando qué canción quieres.")
      return
    end
    return if elige("Reser", "¿Que baje la música?\nEso me lo tienes que ganar.", ["Combatir", "Nada"]) != 0
    if combate(:reser, :DJ, "Reser", 4)
      dice("Reser", "Toma, para que tus bichos canten\ncomo los míos.")
      pbReceiveItem(:THROATSPRAY)
    else
      dice("Reser", "Pues sigue sonando la mía.")
    end
  end

  # true = ya está atendido; false = sigue el Raúl de siempre (IVs)
  def raul
    return false if !abierto?(:raul)
    repite = ganado?(:raul)   # Se puede repetir, pero el premio es solo la primera vez
    texto = (repite) ? "¿Otra ronda, o vienes a lo otro?" : "¿Vienes a pelear o a lo otro?"
    r = elige("Ralf", texto, ["Combatir", "Lo otro", "Nada"])
    return false if r == 1
    return true if r != 0
    dice("Ralf", "Aquí abajo no hay prisa.\nYo tengo toda la noche, ¿y tú?")
    if combate(:raul, :HACKER, "Raul", 2)
      if repite
        dice("Ralf", "Otra vez... Se me acaban las excusas.")
      else
        dice("Ralf", "Te lo has ganado. Toma.")
        pbReceiveItem(:ABILITYPATCH)
      end
    else
      dice("Ralf", "Vuelve cuando tengas paciencia.")
    end
    return true
  end
end

#-------------------------------------------------------------------------------
# Colocarlos
#-------------------------------------------------------------------------------
class Game_Map
  alias escorial_retos_setup setup unless method_defined?(:escorial_retos_setup)
  def setup(map_id)
    escorial_retos_setup(map_id)
    return if !$PokemonGlobal || !$player
    r = EscorialRetos
    if map_id == 77 && r.pendiente?(:charlie) && @map.events[7]
      # El Charlie del salón se va al casino mientras dure la apuesta
      ev = Marshal.load(Marshal.dump(@map.events[7]))
      ev.id   = 910
      ev.name = "Charlie apuesta"
      ev.x, ev.y = 48, 12
      ev.pages.each do |pag|
        pag.list.unshift(
          RPG::EventCommand.new(111, 0, [12, "EscorialRetos.charlie"]),
          RPG::EventCommand.new(115, 1, []),
          RPG::EventCommand.new(0, 1, []),
          RPG::EventCommand.new(412, 0, [])
        )
      end
      @events.delete(7)
      escorial_nuevo(910, ev)
    elsif map_id == 259 && r.pendiente?(:reser)
      escorial_nuevo(911, EscorialBuildeo.nuevo(911, 35, 14, "Reser pinchando", "Dj Reser", "EscorialRetos.reser"))
    end
  end
end

module EscorialBuildeo
  class << self
    alias escorial_retos_ralf_bunker ralf_bunker unless method_defined?(:escorial_retos_ralf_bunker)
    def ralf_bunker
      return if EscorialRetos.raul
      escorial_retos_ralf_bunker
    end
  end
end

#-------------------------------------------------------------------------------
# Avisos por teléfono y lista de misiones
#-------------------------------------------------------------------------------
[
  { :id => :reto_charlie, :quien => :charlie, :pasos => 200,
    :cuando => proc { EscorialRetos.pendiente?(:charlie) }, :caduca => proc { EscorialRetos.ganado?(:charlie) },
    :textos => ["¡Manín! Que tengo el casino muerto de risa.", "Pásate por casa y nos jugamos algo."] },
  { :id => :reto_reser, :quien => :reser, :pasos => 200,
    :cuando => proc { EscorialRetos.pendiente?(:reser) }, :caduca => proc { EscorialRetos.ganado?(:reser) },
    :textos => ["Estoy pinchando en un casino de los caros.", "Si te pasas por allí, te enseño lo nuevo."] },
  { :id => :reto_raul, :quien => :ralf, :pasos => 600,
    :cuando => proc { EscorialRetos.pendiente?(:raul) }, :caduca => proc { EscorialRetos.ganado?(:raul) },
    :textos => ["He montado un equipo nuevo. Da mucho asco.", "Ven al búnker y tráete la cena, que va para largo."] }
].each do |l|
  EscorialTelefono::LLAMADAS.unshift(l) if EscorialTelefono::LLAMADAS.none? { |x| x[:id] == l[:id] }
end

[
  { :nombre => "La apuesta de Charlie",
    :donde  => "Casa de Charlie",
    :premio => "3 Fichas doradas y Vidasfera",
    :sale   => proc { EscorialRetos.abierto?(:charlie) },
    :paso   => proc { "Gana a Charlie en su casino." },
    :hecha  => proc { EscorialRetos.ganado?(:charlie) } },
  { :nombre => "Que baje la música",
    :donde  => "Casino",
    :premio => "Espray Bucal",
    :sale   => proc { EscorialRetos.abierto?(:reser) },
    :paso   => proc { "Gana a Reser, junto al piano." },
    :hecha  => proc { EscorialRetos.ganado?(:reser) } },
  { :nombre => "El aguante de Raúl",
    :donde  => "Búnker de Raúl",
    :premio => "Parche Habilidad",
    :sale   => proc { EscorialRetos.abierto?(:raul) && !$game_switches[309] },   # Desaparecido en la postliga
    :paso   => proc { "Gana a Raúl. Lleva mucha paciencia." },
    :hecha  => proc { EscorialRetos.ganado?(:raul) } }
].each do |m|
  EscorialMisiones::SECUNDARIAS.push(m) if EscorialMisiones::SECUNDARIAS.none? { |x| x[:nombre] == m[:nombre] }
end
