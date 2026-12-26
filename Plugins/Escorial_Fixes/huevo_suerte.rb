# encoding: utf-8
#===============================================================================
# Los dos Huevos Suerte de Gerardo (sala de entrenamiento).
#  1: al quinto entrenamiento.  2: llevar un huevo a la Ermitaña sin que se
# debilite ningún Pokémon (desde que se ha pisado la Lonja, mapa 126).
#===============================================================================
class PokemonGlobalMetadata
  attr_writer :escorial_huevo
  def escorial_huevo
    @escorial_huevo ||= { :entrenos => 0, :primero => false, :recado => nil }
  end
end

module EscorialHuevo
  module_function

  def datos; return $PokemonGlobal.escorial_huevo; end

  def ruta_abierta?; return !!$PokemonGlobal.visitedMaps[126]; end

  def dice(quien, *frases)
    NameBox.load(quien)
    frases.each { |f| pbMessage(f) }
    NameBox.dispose
  end

  def recibe_encargo
    pbMessage(_INTL("¡{1} recibe el huevo de Gerardo!", $player.name))
    datos[:recado] = :llevando
  end

  # Al hablar con Gerardo. true = ya se ha dicho algo y no se ofrece entrenar.
  def gerardo
    d = datos
    case d[:recado]
    when :roto
      dice("Gerardo", _INTL("¿Qué has hecho con mi huevo?\nToma otro, y con cuidado."))
      recibe_encargo
      return true
    when :entregado
      dice("Gerardo", _INTL("Toma, esto es para ti.\nCon esto tus bichos aprenden antes."))
      d[:recado] = :hecho if pbReceiveItem(:LUCKYEGG)
      return true
    end
    return premio if d[:entrenos] >= 5 && (!d[:primero] || (d[:recado].nil? && ruta_abierta?))
    return false
  end

  # Primer huevo y, si se puede, el recado
  def premio
    d = datos
    if !d[:primero]
      dice("Gerardo", _INTL("Cinco veces ya, tú vas en serio.\nToma, te lo has ganado."))
      d[:primero] = true if pbReceiveItem(:LUCKYEGG)
      return true if !d[:primero]
    end
    if d[:recado].nil? && ruta_abierta?
      dice("Gerardo", _INTL("¿Me haces un recado?"),
           _INTL("Lleva este huevo a mi amiga de la Ermita.\nNi un golpe, ¿eh?"))
      recibe_encargo
    end
    return true
  end

  def entreno
    datos[:entrenos] += 1
    premio if datos[:entrenos] == 5
  end

  # Al hablar con la Ermitaña. true = era la entrega.
  def amiga
    return false if datos[:recado] != :llevando
    dice("Ermitaña", _INTL("Entero y calentito.\nDile que se lo ha ganado."))
    datos[:recado] = :entregado
    return true
  end

  def rompe?
    return false if !$PokemonGlobal || datos[:recado] != :llevando
    datos[:recado] = :roto
    return true
  end
end

class Battle::Battler
  alias escorial_huevo_pbFaint pbFaint
  def pbFaint(showMessage = true)
    mio = fainted? && !@fainted && @battle.pbOwnedByPlayer?(@index)
    escorial_huevo_pbFaint(showMessage)
    @battle.pbDisplayBrief(_INTL("¡El huevo se ha roto!")) if mio && EscorialHuevo.rompe?
  end
end
