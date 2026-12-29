#===============================================================================
# Pokémon Escorial - El Reproductor sin spoilers
#
# En "Personalizado" solo salen los temas que ya han sonado en tu partida. Se
# apuntan solos en cuanto suenan, en el mapa o en combate: al meter música
# nueva no hay que tocar nada aquí.
# Para quitarlo: borrar esta carpeta y recompilar.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_temas_oidos
end

module EscorialMusica
  # Ni son temas para escuchar ni hacen falta en la lista
  FUERA = ["Battle low HP", "SEQ_FLD_TENSION"]

  module_function

  def limpio(nombre)
    return File.basename(nombre.to_s, ".*") if nombre.to_s[/\.(ogg|wav|mid|midi|mp3)\z/i]
    return File.basename(nombre.to_s)
  end

  def oidos
    if !$PokemonGlobal.escorial_temas_oidos
      $PokemonGlobal.escorial_temas_oidos = {}
      recuerda
    end
    return $PokemonGlobal.escorial_temas_oidos
  end

  def apunta(nombre)
    n = limpio(nombre)
    oidos[n] = true if n != ""
  end

  def lista
    temas = Dir.children("Audio/BGM").select { |f| f[/\.(ogg|wav|mid|midi)\z/i] }.map { |f| limpio(f) }.uniq
    return temas.select { |t| oidos[t] && !FUERA.include?(t) }.sort_by { |t| t.downcase }
  end

  #-----------------------------------------------------------------------------
  # Partidas de antes: lo que se sabe seguro que ya ha sonado. Una sola vez
  #-----------------------------------------------------------------------------
  def recuerda
    o = $PokemonGlobal.escorial_temas_oidos
    ["Battle wild", "Battle trainer"].each { |t| o[t] = true } if $player && $player.party.length > 0
    ($PokemonGlobal.visitedMaps || []).each_with_index do |visto, id|
      next if !visto
      begin
        mapa = load_data(sprintf("Data/Map%03d.rxdata", id))
      rescue StandardError
        next
      end
      o[limpio(mapa.bgm.name)] = true if mapa.autoplay_bgm && mapa.bgm.name != ""
      mapa.events.each { |ev, e| e.pages.each { |p| rivales(id, ev, p.list).each { |t| o[t] = true } } }
    end
  end

  # Temas de los entrenadores de este evento, si ya se les ha ganado: algo que se
  # enciende después del combate está encendido
  def rivales(mapa, evento, lista)
    ret = []
    tipos = []
    lista.each do |c|
      if [111, 355, 655].include?(c.code)
        texto = c.parameters.grep(String).join
        tipos += texto.scan(/:([A-Z][A-Za-z0-9_]+),\s*"/).flatten if texto.include?("TrainerBattle.start")
      end
      next if tipos.empty?
      hecho = (c.code == 121 && c.parameters[2] == 0 && $game_switches[c.parameters[0]] == true) ||
              (c.code == 123 && c.parameters[1] == 0 && $game_self_switches[[mapa, evento, c.parameters[0]]] == true)
      next if !hecho
      tipos.each do |t|
        d = GameData::TrainerType.try_get(t.to_sym)
        ret.push(limpio(d.battle_BGM)) if d && d.battle_BGM && d.battle_BGM != ""
        ret.push(limpio(d.victory_BGM)) if d && d.victory_BGM && d.victory_BGM != ""
      end
      tipos = []
    end
    return ret
  end
end

class Game_System
  alias escorial_musica_bgm_play bgm_play unless method_defined?(:escorial_musica_bgm_play)
  def bgm_play(bgm, *args)
    EscorialMusica.apunta(bgm.name) if bgm && bgm.name && $PokemonGlobal && $game_switches && $game_self_switches
    return escorial_musica_bgm_play(bgm, *args)
  end
end

# Igual que la de la base, menos la línea que saca la lista de archivos
class PokemonJukeboxScreen
  def pbStartScreen
    commands = []
    cmdMarch   = -1
    cmdLullaby = -1
    cmdOak     = -1
    cmdCustom  = -1
    cmdTurnOff = -1
    commands[cmdMarch = commands.length]   = _INTL("Play: Marcha Pokémon")
    commands[cmdLullaby = commands.length] = _INTL("Play: Nana Pokémon")
    commands[cmdOak = commands.length]     = _INTL("Play: Oak")
    commands[cmdCustom = commands.length]  = _INTL("Play: Personalizado...")
    commands[cmdTurnOff = commands.length] = _INTL("Stop")
    commands[commands.length]              = _INTL("Salir")
    @scene.pbStartScene(commands)
    loop do
      cmd = @scene.pbScene
      if cmd < 0
        pbPlayCloseMenuSE
        break
      elsif cmdMarch >= 0 && cmd == cmdMarch
        pbPlayDecisionSE
        pbBGMPlay(HIGHER_ENCOUNTER_RATE_BGM, 100, 100)
        if $PokemonMap
          $PokemonMap.lower_encounter_rate = false
          $PokemonMap.higher_encounter_rate = true
        end
      elsif cmdLullaby >= 0 && cmd == cmdLullaby
        pbPlayDecisionSE
        pbBGMPlay(LOWER_ENCOUNTER_RATE_BGM, 100, 100)
        if $PokemonMap
          $PokemonMap.lower_encounter_rate = true
          $PokemonMap.higher_encounter_rate = false
        end
      elsif cmdOak >= 0 && cmd == cmdOak
        pbPlayDecisionSE
        pbBGMPlay(NORMAL_ENCOUNTER_RATE_BGM, 100, 100)
        if $PokemonMap
          $PokemonMap.lower_encounter_rate = false
          $PokemonMap.higher_encounter_rate = false
        end
      elsif cmdCustom >= 0 && cmd == cmdCustom
        pbPlayDecisionSE
        files = EscorialMusica.lista
        @scene.pbSetCommands(files, 0)
        loop do
          cmd2 = @scene.pbScene
          if cmd2 < 0
            pbPlayCancelSE
            break
          end
          pbPlayDecisionSE
          $game_system.setDefaultBGM(files[cmd2])
          if $PokemonMap
            $PokemonMap.lower_encounter_rate = false
            $PokemonMap.higher_encounter_rate = false
          end
        end
        @scene.pbSetCommands(nil, cmdCustom)
      elsif cmdTurnOff >= 0 && cmd == cmdTurnOff
        pbPlayDecisionSE
        $game_system.setDefaultBGM(nil)
        pbBGMPlay(pbResolveAudioFile($game_map.bgm_name, $game_map.bgm.volume, $game_map.bgm.pitch))
        if $PokemonMap
          $PokemonMap.lower_encounter_rate = false
          $PokemonMap.higher_encounter_rate = false
        end
      else   # Exit
        pbPlayCloseMenuSE
        break
      end
    end
    @scene.pbEndScene
  end
end
