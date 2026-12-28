#===============================================================================
# Consejero de los Centros Pokémon (sustituye al Bill de la base).
# Dice si el equipo va preparado, qué toca ahora en la historia y cómo va la
# amistad de un Pokémon. Textos de Claude.
#===============================================================================
module EscorialConsejero
  module_function

  def dice(*frases)
    frases.each do |t|
      NameBox.load("Consejero")
      pbMessage(t)
      NameBox.dispose
    end
  end

  def habla
    dice(_INTL("¿Andas perdido?\nA ver qué te puedo decir."))
    loop do
      NameBox.load("Consejero")
      r = pbMessage(_INTL("¿Qué quieres saber?"),
                    [_INTL("¿Voy preparado?"), _INTL("¿Qué hago ahora?"), _INTL("Ver amistad"), _INTL("Nada")], 4)
      NameBox.dispose
      case r
      when 0 then preparado
      when 1 then historia
      when 2 then amistad
      else break
      end
    end
    dice(_INTL("Pues suerte ahí fuera."))
  end

  def preparado
    equipo = $player.able_party
    return dice(_INTL("Así no vas a ningún lado.\nCura al equipo.")) if equipo.empty?
    tope  = EscorialLevelCap.tope
    media = (equipo.sum { |p| p.level } / equipo.length.to_f).round
    dice(_INTL("Ahora tu tope es el nivel {1}.\nTu equipo va, de media, al {2}.", tope, media))
    falta = tope - media
    if falta <= 2
      dice(_INTL("Vas sobrado. Tira para adelante."))
    elsif falta <= 6
      dice(_INTL("Vas bien, pero un par de niveles\nmás no te harían daño."))
    else
      dice(_INTL("Vas justo. Yo entrenaría un poco\nantes de meterme en líos."))
    end
    dice(_INTL("Y llevas solo {1} en pie.\nMete más gente.", equipo.length)) if equipo.length < 4
  end

  def historia
    paso = EscorialMisiones.paso_historia
    return dice(_INTL("De la historia, nada más.\nDisfruta de lo que quede por ahí.")) if !paso
    dice(_INTL("{1}:\n{2}", paso[:donde], paso[:que]))
  end

  def amistad
    pbChoosePokemon(1, 3, proc { |p| !p.egg? })
    i = pbGet(1)
    return if !i.is_a?(Integer) || i < 0
    p = $player.party[i]
    frase = case p.happiness
            when 250..255 then _INTL("{1} te adora.\nNo puede quererte más.", p.name)
            when 220..249 then _INTL("{1} te quiere un montón.", p.name)
            when 160..219 then _INTL("{1} te tiene bastante cariño.\nLe falta un poco.", p.name)
            when 70..159  then _INTL("{1} está a gusto contigo,\nsin más.", p.name)
            else               _INTL("{1} no se fía mucho\nde ti todavía.", p.name)
            end
    dice(frase)
    dice(_INTL("Amistad: {1} de 255.", p.happiness))
  end
end
