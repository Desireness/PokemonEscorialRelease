#===============================================================================
# Pokémon Escorial - Interfaz de combate (3): aviso de eficacia
# Solo mira tipos: no chiva las habilidades del rival.
#===============================================================================
module EscorialInterfaz
  AVISOS = {
    :fuerte => ["¡Supereficaz!", Color.new(120, 248, 120)],
    :flojo  => ["Poco eficaz", Color.new(255, 136, 120)],
    :nada   => ["No le afecta", Color.new(190, 190, 200)],
    :normal => ["Daño normal", Color.new(248, 248, 248)],
    :estado => ["Ataque de estado", Color.new(200, 200, 216)],
    :varios => ["Según el rival", Color.new(248, 232, 120)]
  }

  module_function

  # :fuerte, :flojo, :nada, :normal o :estado, de un ataque contra un rival
  def eficacia(move, user, target)
    return :estado if move.statusMove?
    tipo = move.pbCalcType(user)
    return :normal if !tipo
    falso = target.displayPokemon
    if falso && falso != target.pokemon
      mod = Effectiveness.calculate(tipo, *falso.types)
    else
      mod = move.pbCalcTypeMod(tipo, user, target)
    end
    return :nada if Effectiveness.ineffective?(mod)
    return :normal if move.is_a?(Battle::Move::FixedDamageMove) || move.is_a?(Battle::Move::OHKO)
    return :fuerte if Effectiveness.super_effective?(mod)
    return :flojo if Effectiveness.not_very_effective?(mod)
    return :normal
  rescue StandardError
    return :normal   # ante la duda no se dice nada raro, y el combate sigue
  end

  # Contra todos los rivales a la vez: si no coinciden, :varios
  def eficacia_general(move, user)
    rivales = user.battle.allOtherSideBattlers(user.index).reject(&:fainted?)
    return :normal if rivales.empty?
    todas = rivales.map { |r| eficacia(move, user, r) }.uniq
    return (todas.length == 1) ? todas[0] : :varios
  end
end
