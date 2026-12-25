#===============================================================================
# Leo Lapideus: Corona Petrea (Ataque, Defensa y Defensa Especial +1)
#===============================================================================
class Battle::Move::EscorialCoronaPetrea < Battle::Move::MultiStatUpMove
  def initialize(battle, move)
    super
    @statUp = [:ATTACK, 1, :DEFENSE, 1, :SPECIAL_DEFENSE, 1]
  end
end

# Cola del Ocaso: tres golpes
class Battle::Move::EscorialColaOcaso < Battle::Move
  def multiHitMove?; return true; end
  def pbNumHits(user, targets); return 3; end
end
