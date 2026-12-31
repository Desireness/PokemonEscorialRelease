#===============================================================================
# Pokémon Escorial - Buscapelea
#
# Al usarlo, los entrenadores normales ya derrotados que estén en pantalla
# vuelven a querer combatir. En la revancha su equipo sube de nivel según tu
# progreso (nivel medio de tu equipo, con un tope por medallas) y evoluciona
# si ha pasado el nivel de evolución.
#
# No funciona con jefes, personajes de historia ni gimnasios.
# Se recarga andando 100 pasos.
#===============================================================================
module EscorialBuscapelea
  PASOS_RECARGA = 100

  # Tope de nivel medio del equipo rival según medallas (0, 1, 2, ...)
  TOPE_POR_MEDALLAS = [14, 21, 28, 36, 44, 52, 60, 68, 80]

  # Mapas de gimnasio: nada de revanchas aquí
  MAPAS_EXCLUIDOS = [80, 89, 131, 233, 234, 235, 236, 257, 260]

  # Tipos de entrenador de jefes, historia y gimnasios
  TIPOS_EXCLUIDOS = [
    :SEGARRO, :ALAA, :DJ, :HITBOY, :HACKER, :MILFLOVER, :DISCORDLEGEND,
    :ALTORANGOBILAL, :RECLUTAMAGREB, :RECLUTAMAGREB2, :RECLUTAMAGREBF, :OSAMA, :POLICIA, :LEADER_JORGE, :LEADER_ROBER, :LEADER_CACHUNDRA, :LEADER_LORENA,
    :GYMLEADEREDU, :LEADER_JAVI, :LEADER_GERAL, :LEADERJAVIERANDGERAL,
    :LEADER_HERNAN, :LEADER_DUNA, :GYMBRO, :GYMBRO2, :FALSOGYMBRO, :FEMBOY, :VIRTUOSO,
    :ESBIRROFRIKI, :ESBIRROFRIKI2, :HITA, :CHATGPT,
    :JINETE_FELIX, :JINETE_WAEL, :JINETE_HITA, :JINETE_MISTER
  ]

  RANGO_X = 8   # casillas a cada lado del jugador
  RANGO_Y = 6

  module_function

  def pasos
    $PokemonGlobal.escorial_buscapelea_pasos ||= PASOS_RECARGA
    return $PokemonGlobal.escorial_buscapelea_pasos
  end

  def cargado?
    return pasos >= PASOS_RECARGA
  end

  def revanchas
    $PokemonGlobal.escorial_revanchas ||= []
    return $PokemonGlobal.escorial_revanchas
  end

  # Devuelve [tipo, nombre] del combate del evento, o nil si no vale
  def datos_combate(event)
    return nil if !event.name[/trainer\(\d+\)/i]
    event.instance_variable_get(:@event).pages.each do |page|
      page.list.each_with_index do |cmd, i|
        next if ![111, 355].include?(cmd.code)
        texto = cmd.parameters.find { |p| p.is_a?(String) }
        next if !texto || !texto[/TrainerBattle\.start\(\s*:(\w+)\s*,\s*"([^"]+)"/]
        tipo = $1.to_sym
        nombre = $2
        return nil if TIPOS_EXCLUIDOS.include?(tipo)
        # Si la victoria toca interruptores o variables globales, no se repite
        j = i + 1
        while j < page.list.length && page.list[j].indent > cmd.indent
          return nil if [121, 122].include?(page.list[j].code)
          j += 1
        end
        return [tipo, nombre]
      end
    end
    return nil
  end

  def candidatos
    return [] if MAPAS_EXCLUIDOS.include?($game_map.map_id)
    ret = []
    $game_map.events.each_value do |event|
      next if (event.x - $game_player.x).abs > RANGO_X
      next if (event.y - $game_player.y).abs > RANGO_Y
      next if !$game_self_switches[[$game_map.map_id, event.id, "A"]]
      datos = datos_combate(event)
      next if !datos
      ret.push([event, datos])
    end
    return ret
  end

  def usar
    lista = candidatos
    $PokemonGlobal.escorial_buscapelea_pasos = 0
    pbSEPlay("Battle ball shake") rescue nil
    pbMessage(_INTL("¡El Buscapelea empieza a vibrar!"))
    if lista.empty?
      pbMessage(_INTL("...Parece que por aquí nadie quiere revancha."))
      return
    end
    lista.each do |event, datos|
      $game_self_switches[[$game_map.map_id, event.id, "A"]] = false
      revanchas.push(datos) if !revanchas.include?(datos)
    end
    pbExclaim(lista.map { |e, _| e })
    pbWait(0.5)
    $game_map.need_refresh = true
    pbMessage(_INTL("¡Algunos entrenadores quieren revancha!"))
  end

  # Sube el equipo rival al nivel que toca y lo evoluciona si procede
  def ajustar_equipo(trainer, datos_pbs)
    party = $player.able_party
    return if party.empty? || trainer.party.empty?
    media_jugador = (party.sum { |p| p.level } / party.length.to_f).round
    tope = TOPE_POR_MEDALLAS[[$player.badge_count, TOPE_POR_MEDALLAS.length - 1].min]
    tope = [tope, EscorialLevelCap.tope].min   # con las 8 medallas manda el level cap
    media_rival = (trainer.party.sum { |p| p.level } / trainer.party.length.to_f).round
    objetivo = [[media_jugador, tope].min, media_rival].max
    subida = objetivo - media_rival
    return if subida <= 0
    trainer.party.each_with_index do |pkmn, i|
      pkmn.level = [[pkmn.level + subida, 1].max, GameData::GrowthRate.max_level].min
      3.times do
        nueva = pkmn.check_evolution_on_level_up
        break if !nueva
        pkmn.species = nueva
      end
      datos = datos_pbs&.pokemon&.[](i)
      pkmn.reset_moves if !datos || !datos[:moves] || datos[:moves].empty?
      pkmn.calc_stats
      pkmn.heal
    end
  end
end

class PokemonGlobalMetadata
  attr_accessor :escorial_buscapelea_pasos
  attr_accessor :escorial_revanchas
end

alias escorial_buscapelea_pbLoadTrainer pbLoadTrainer
def pbLoadTrainer(tr_type, tr_name, tr_version = 0)
  trainer = escorial_buscapelea_pbLoadTrainer(tr_type, tr_name, tr_version)
  return trainer if !trainer || !$PokemonGlobal
  tipo = GameData::TrainerType.try_get(tr_type)&.id
  if EscorialBuscapelea.revanchas.include?([tipo, tr_name])
    datos = GameData::Trainer.try_get(tipo, tr_name, tr_version)
    EscorialBuscapelea.ajustar_equipo(trainer, datos)
  end
  return trainer
end

EventHandlers.add(:on_player_step_taken, :escorial_buscapelea,
  proc {
    next if !$PokemonGlobal
    pasos = EscorialBuscapelea.pasos
    $PokemonGlobal.escorial_buscapelea_pasos = pasos + 1 if pasos < EscorialBuscapelea::PASOS_RECARGA
  }
)

ItemHandlers::UseFromBag.add(:VSSEEKER, proc { |item, bag_screen|
  if !EscorialBuscapelea.cargado?
    faltan = EscorialBuscapelea::PASOS_RECARGA - EscorialBuscapelea.pasos
    pbMessage(_INTL("La batería del Buscapelea se está cargando. Faltan {1} pasos.", faltan))
    next 0
  end
  next 2
})

ItemHandlers::UseInField.add(:VSSEEKER, proc { |item|
  if !EscorialBuscapelea.cargado?
    faltan = EscorialBuscapelea::PASOS_RECARGA - EscorialBuscapelea.pasos
    pbMessage(_INTL("La batería del Buscapelea se está cargando. Faltan {1} pasos.", faltan))
    next false
  end
  EscorialBuscapelea.usar
  next true
})
