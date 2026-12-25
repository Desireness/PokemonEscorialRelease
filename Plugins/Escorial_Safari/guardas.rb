#===============================================================================
# Pokémon Escorial - Apertura de las zonas del Safari por medallas
#
# Cada paso tiene un guarda que no deja entrar hasta tener las medallas. Para
# cambiar una cantidad hay que tocarla aquí y en el nombre del interruptor
# (154 Nieve, 155 Pantano, 156 Volcán), que es el que abre el paso.
# Ruinas se abre con la llamada del guarda tras ganar a Arcahell (interruptor 153).
#===============================================================================
module EscorialSafari
  MEDALLAS_ZONA = { :nieve => 2, :ruinas => 4, :pantano => 6, :volcan => 7 }
  NOMBRE_ZONA   = { :nieve => "la Nieve", :ruinas => "las Ruinas",
                    :pantano => "el Pantano", :volcan => "el Volcán" }
  SW_RUINAS     = 153
  # Zona => interruptor "ya ha llamado"
  LLAMADAS      = { :pantano => 157, :volcan => 158 }

  # Lo que dice el guarda (o la valla) que tapa el paso.
  def self.guarda(zona)
    faltan = MEDALLAS_ZONA[zona] - $player.badge_count
    NameBox.load("Guarda del Safari")
    pbMessage(_INTL("Alto ahí. La zona de {1} está cerrada.", NOMBRE_ZONA[zona]))
    if faltan > 1
      pbMessage(_INTL("Vuelve con {1} medallas. Te faltan {2}.", MEDALLAS_ZONA[zona], faltan))
    elsif faltan == 1
      pbMessage(_INTL("Vuelve con {1} medallas. Solo te falta una.", MEDALLAS_ZONA[zona]))
    else
      pbMessage(_INTL("La estamos preparando. Te llamaremos cuando esté lista."))
    end
    NameBox.dispose
    EscorialTelefono.guarda_safari if defined?(EscorialTelefono)   # Te pide el número
  end

  # Zona que toca anunciar por teléfono, o nil.
  def self.llamada_pendiente
    return nil if !$player || !$game_switches || !$game_switches[SW_RUINAS]
    LLAMADAS.each do |zona, sw|
      return zona if $player.badge_count >= MEDALLAS_ZONA[zona] && !$game_switches[sw]
    end
    return nil
  end

  def self.llamar(zona)
    $game_switches[LLAMADAS[zona]] = true
    pbSEPlay("Itemfinder")
    pbWait(0.8)
    pbSEPlay("Itemfinder")
    pbWait(0.8)
    pbMessage(_INTL("¡Te están llamando al móvil!"))
    NameBox.load("Guarda del Safari")
    pbMessage(_INTL("Buenas, te llamo del Safari."))
    pbMessage(_INTL("Ya hemos abierto la zona de {1}.", NOMBRE_ZONA[zona]))
    pbMessage(_INTL("Se entra desde las Ruinas. Pásate cuando quieras."))
    NameBox.dispose
    pbSEPlay("GUI save choice")
  end
end

# La llamada llega andando por la calle, nunca en mitad de una escena.
EventHandlers.add(:on_player_step_taken, :escorial_safari_llamadas,
  proc {
    next if !$game_map.metadata&.outdoor_map
    next if pbMapInterpreterRunning? || $game_temp.in_menu || $game_temp.in_battle
    next if $game_player.move_route_forcing || $PokemonGlobal.surfing || $PokemonGlobal.diving
    zona = EscorialSafari.llamada_pendiente
    EscorialSafari.llamar(zona) if zona
  }
)
