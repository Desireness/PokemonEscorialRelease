#===============================================================================
# Pokémon Escorial - Scovillain de Geral: Dos Cabezas (Raúl, 28 dic 2026)
# Dos golpes: la cabeza roja pega de tipo Fuego y la verde, de tipo Planta
#===============================================================================
class Battle::Move::EscorialDosCabezas < Battle::Move
  CABEZAS = [:FIRE, :GRASS]
  ANIMS   = [:EMBER, :MAGICALLEAF]   # animación de cada golpe

  def multiHitMove?;            return true; end
  def pbNumHits(user, targets); return CABEZAS.length; end

  # Antes de cada golpe se cambia el tipo y se vuelve a mirar la eficacia
  def pbInitialEffect(user, targets, hitNum)
    @calcType = CABEZAS[hitNum] || CABEZAS.last
    targets.each do |b|
      next if b.damageState.unaffected
      b.damageState.typeMod = pbCalcTypeMod(@calcType, user, b)
      next if hitNum == 0 || b.fainted?
      b.damageState.unaffected = true if pbImmunityByAbility(user, b, true)   # Herbívoro
    end
  end

  def pbShowAnimation(id, user, targets, hitNum = 0, showAnimation = true)
    return if targets.all? { |b| b.damageState.unaffected }
    super(ANIMS[hitNum] || id, user, targets, 0, showAnimation)
  end

  # La eficacia se dice en cada golpe, porque puede ser distinta, y no al final
  def pbHitEffectivenessMessages(user, target, numTargets = 1)
    super   # va primero: el Battle Kit prepara aquí sus avisos
    return if target.damageState.substitute
    @diciendo_golpe = true
    pbEffectivenessMessage(user, target, numTargets)
    @diciendo_golpe = false
  end

  def pbEffectivenessMessage(user, target, numTargets = 1)
    super if @diciendo_golpe
  end
end

Battle::AI::Handlers::MoveBasePower.add("EscorialDosCabezas",
  proc { |power, move, user, target, ai, battle|
    fuego, planta = [:FIRE, :GRASS].map { |t| target.effectiveness_of_type_against_battler(t, user) }
    next power * 2 if fuego <= 0
    next (power * (fuego + planta) / fuego).round
  }
)
Battle::AI::Handlers::MoveEffectAgainstTargetScore.copy("HitTwoTimes", "EscorialDosCabezas")
