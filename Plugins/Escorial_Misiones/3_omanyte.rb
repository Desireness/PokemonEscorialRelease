#===============================================================================
# Pokémon Escorial - Omanyte, el que da las pistas
#
# Llama él solo al móvil la primera vez que andas por la calle después de la
# reunión de La Plaza (o si hablas antes con él en La Manguilla). Desde ese
# momento sale en el Pokégear y dice qué hacer en la historia.
# Las pistas están en 1_lista.rb (:pista).
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_omanyte
end

module EscorialOmanyte
  NOMBRE = "Omanyte"
  SALUDOS = [
    "Omanyte al aparato.",
    "¿Otra vez tú? Estaba durmiendo en la concha.",
    "Dime. Rápido, que me quedo sin saldo.",
    "Millones de años de sabiduría para esto.",
    "A ver, ¿ya te has perdido?",
    "Sabía que ibas a llamar. Lo sé todo."
  ]

  module_function

  def activado?
    return $PokemonGlobal && $PokemonGlobal.escorial_omanyte == true
  end

  def toca_llamar?
    return false if !$player || !$game_switches || activado?
    return $player.has_pokegear && $game_switches[83]
  end

  def dice(*textos)
    NameBox.load(NOMBRE)
    textos.each { |t| pbMessage(_INTL(t)) }
    NameBox.dispose
  end

  def activar
    $PokemonGlobal.escorial_omanyte = true
    pbMessage(_INTL("\\me[Item get]¡Omanyte se ha añadido al Pokégear!"))
  end

  # Llamada por la calle
  def primera_llamada
    2.times do
      pbSEPlay("Itemfinder")
      pbWait(0.8)
    end
    pbMessage(_INTL("¡Te están llamando al móvil! Es un número oculto."))
    dice("¿Tú eres el de la resaca?", "Soy Omanyte, el de La Manguilla.")
    NameBox.load($player.name)
    pbMessage(_INTL("¿Un Omanyte? ¿Y cómo cojones hablas?"))
    NameBox.dispose
    dice("Eso no es lo importante.",
         "Lo importante es que andas más perdido que un guiri en la Renfe.",
         "Cuando no sepas qué hacer, llámame.",
         "Ya me he guardado yo en tu Pokégear. No preguntes cómo.")
    activar
  end

  # Al hablar con él en La Manguilla (32, ev7), después de su frase
  def en_persona
    return if !$player.has_pokegear
    if activado?
      EscorialMisiones.pista(NOMBRE)
    else
      dice("Oye, trae el Pokégear, que te apunto mi número.",
           "Cuando no sepas qué hacer, llámame.")
      activar
    end
  end
end

EventHandlers.add(:on_player_step_taken, :escorial_omanyte_llama,
  proc {
    next if !EscorialOmanyte.toca_llamar?
    next if !$game_map.metadata&.outdoor_map
    next if pbMapInterpreterRunning? || $game_temp.in_menu || $game_temp.in_battle
    next if $game_player.move_route_forcing || $PokemonGlobal.surfing || $PokemonGlobal.diving
    EscorialOmanyte.primera_llamada
  }
)

#===============================================================================
# Llamada desde el Pokégear
#===============================================================================
def pbLlamarOmanyte
  viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
  viewport.z = 99999
  sprites = {}
  sprites["background"] = IconSprite.new(0, 0, viewport)
  sprites["background"].setBitmap("Graphics/UI/Pokegear/#{$PokemonSystem.pokegear || 'Theme 1'}/bg")
  sprites["panel"] = BitmapSprite.new(Graphics.width, Graphics.height, viewport)
  b = sprites["panel"].bitmap
  b.fill_rect(136, 24, Graphics.width - 272, 236, Color.new(16, 24, 40, 208))
  pbSetSystemFont(b)
  pbDrawTextPositions(b, [[_INTL("Omanyte"), Graphics.width / 2, 36, :center,
                           Color.new(248, 248, 248), Color.new(40, 40, 40)]])
  sprites["omanyte"] = PokemonSprite.new(viewport)
  sprites["omanyte"].setOffset(PictureOrigin::CENTER)
  sprites["omanyte"].setSpeciesBitmap(:OMANYTE)
  sprites["omanyte"].x = Graphics.width / 2
  sprites["omanyte"].y = 160
  pbFadeInAndShow(sprites) { pbUpdateSpriteHash(sprites) }
  Pokemon.play_cry(:OMANYTE)
  pbMessage(_INTL(EscorialOmanyte::SALUDOS.sample)) { pbUpdateSpriteHash(sprites) }
  EscorialMisiones.trozos_pista.each { |t| pbMessage(t) { pbUpdateSpriteHash(sprites) } }
  pbFadeOutAndHide(sprites) { pbUpdateSpriteHash(sprites) }
  pbDisposeSpriteHash(sprites)
  viewport.dispose
end

MenuHandlers.add(:pokegear_menu, :omanyte, {
  "name"      => _INTL("Omanyte"),
  "icon_name" => "omanyte",
  "order"     => 25,
  "condition" => proc { next EscorialOmanyte.activado? },
  "effect"    => proc { |menu|
    pbFadeOutIn { pbLlamarOmanyte }
    next false
  }
})
