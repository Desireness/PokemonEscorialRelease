# La sombra se quedaba en el suelo al quitarle el grafico a un personaje por script:
# se recalcula en cuanto cambia el grafico.
class Game_Event
  def character_name=(value)
    super
    @shows_shadow = shows_shadow?(true) if $game_map && defined?(OWShadowSettings)
  end
end
