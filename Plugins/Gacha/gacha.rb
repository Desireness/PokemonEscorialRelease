#===============================================================================
# Gacha (plugin propio para Essentials v21.1)
#
# Uso desde un evento (comando Script):
#   Gacha.pull                -> tirada con fichas normales (cuesta COSTE)
#   Gacha.pull(true)          -> tirada con ficha dorada (rara o epica seguro)
#   Gacha.pull(true, true)    -> tirada dorada GRATIS (regalo de un personaje).
#                                Devuelve true si el premio se entrego.
#   Gacha.buy(1000)           -> compra una ficha normal por 1000
#   Gacha.buy(15000, :FICHA_ORO) -> compra una ficha dorada por 15000
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :gacha_pity
  attr_accessor :gacha_pokemon_oro   # Pokemon que ya han salido con fichas doradas
end

module Gacha
  TOKEN      = :FICHA
  TOKEN_ORO  = :FICHA_ORO
  COSTE      = 10   # fichas normales que cuesta cada tirada
  COSTE_ORO  = 1    # fichas doradas que cuesta cada tirada
  PITY_LIMIT = 30   # a la tirada 30 sin premio raro o epico, la siguiente es epica

  # Probabilidades de cada rareza (son pesos, no hace falta que sumen 100)
  TIER_WEIGHTS     = { :comun => 78, :raro => 19, :epico => 3 }
  TIER_WEIGHTS_ORO = { :raro => 88, :epico => 12 }   # la dorada nunca da comun

  # Tabla de premios. Cada linea: [peso, tipo, dato, extra]
  #   :money   -> [peso, :money, cantidad]
  #   :item    -> [peso, :item, :ID_OBJETO, cantidad]
  #   :pokemon -> [peso, :pokemon, :ESPECIE, nivel]
  # IMPORTANTE: cambia estos IDs por los que existan en tus PBS.
  REWARDS = {
  :comun => [
    [25, :money, 800],
    [20, :item, :POTION, 5],
    [15, :item, :SUPERPOTION, 3],
    [10, :item, :POKEBALL, 10],
    [10, :item, :GREATBALL, 5],
    [8,  :item, :ANTIDOTE, 3],
    [5,  :item, :REVIVE, 2],
    [4,  :item, :REPEL, 3],
    [2,  :item, :HONEY, 2],
    [1,  :pokemon, :PIKACHU, 10]
  ],
  :raro => [
    [20, :money, 5000],
    [15, :item, :HYPERPOTION, 5],
    [12, :item, :ULTRABALL, 5],
    [10, :item, :MAXREVIVE, 2],
    [8,  :item, :FULLRESTORE, 3],
    [8,  :item, :RARECANDY, 1],
    [6,  :item, :FIRESTONE, 1],
    [6,  :item, :WATERSTONE, 1],
    [5,  :item, :THUNDERSTONE, 1],
    [5,  :item, :LEAFSTONE, 1],
    [3,  :pokemon, :DRATINI, 20],
    [3,  :pokemon, :LARVITAR, 20],
    [3,  :pokemon, :BAGON, 20],
    [2,  :pokemon, :GIBLE, 20],
    [2,  :pokemon, :EEVEE, 15],
    [2,  :pokemon, :RIOLU, 15]
  ],
  :epico => [
    [15, :item, :RARECANDY, 3],
    [4,  :item, :MASTERBALL, 1],
    [10, :item, :ABILITYCAPSULE, 1],
    [8,  :item, :ABILITYPATCH, 1],
    [8,  :item, :LIFEORB, 1],
    [6,  :item, :CHOICEBAND, 1],
    [6,  :item, :CHOICESPECS, 1],
    [6,  :item, :CHOICESCARF, 1],
    [5,  :item, :LEFTOVERS, 1],
    [5,  :item, :ASSAULTVEST, 1],
    [5,  :item, :EVIOLITE, 1],
    [3,  :pokemon, :LARVITAR, 30],
    [3,  :pokemon, :BAGON, 30],
    [3,  :pokemon, :DRATINI, 30],
    [2,  :pokemon, :GIBLE, 30],
    [2,  :pokemon, :BELDUM, 30],
    [1,  :pokemon, :LAPRAS, 25],
    [1,  :pokemon, :SNORLAX, 30],
    [1,  :money, 30000]
  ]
}

  def self.pick(list)
    total = list.inject(0) { |sum, e| sum + e[0] }
    roll = rand(total)
    list.each do |e|
      roll -= e[0]
      return e if roll < 0
    end
    return list.last
  end

  def self.esperar(frames)
    frames.times do
      Graphics.update
      Input.update
      pbUpdateSceneMap
    end
  end

  # Destello de pantalla segun la rareza
  def self.efecto(tier)
    case tier
    when :epico then $game_screen.start_flash(Color.new(255, 215, 0), 30)
    when :raro  then $game_screen.start_flash(Color.new(80, 160, 255), 30)
    end
    esperar(35)
  end

  def self.give(reward)
    case reward[1]
    when :money
      $player.money = [$player.money + reward[2], Settings::MAX_MONEY].min
      pbMessage(_INTL("¡Has ganado ${1}!", reward[2].to_s_formatted))
      return true
    when :item
      return pbReceiveItem(reward[2], reward[3])
    when :pokemon
      return pbAddPokemon(reward[2], reward[3])
    end
    return false
  end

  # Con la ficha dorada: como mucho un Pokemon por cada medalla que tengas, y
  # nunca uno que ya hayas tenido. Si no toca, sale dinero u objeto.
  def self.premios(tier, oro)
    lista = REWARDS[tier]
    return lista if !oro
    quedan = $player.badge_count - ($PokemonGlobal.gacha_pokemon_oro || 0)
    return lista.reject { |r| r[1] == :pokemon && (quedan <= 0 || $player.owned?(r[2])) }
  end

  def self.apunta_pokemon(premio)
    return if premio[1] != :pokemon
    $PokemonGlobal.gacha_pokemon_oro = ($PokemonGlobal.gacha_pokemon_oro || 0) + 1
  end

  # oro    = true  -> usa la ficha dorada
  # gratis = true  -> no gasta ficha (regalo de un personaje)
  def self.pull(oro = false, gratis = false)
    ficha = oro ? TOKEN_ORO : TOKEN
    coste = oro ? COSTE_ORO : COSTE
    if !gratis
      if !$bag.has?(ficha, coste)
        if oro
          pbMessage(_INTL("No tienes ninguna ficha dorada."))
        else
          pbMessage(_INTL("Cada tirada cuesta {1} fichas. Tienes {2}.", coste, $bag.quantity(ficha)))
        end
        return false
      end
      $bag.remove(ficha, coste)
    end
    $PokemonGlobal.gacha_pity = ($PokemonGlobal.gacha_pity || 0) + 1
    if $PokemonGlobal.gacha_pity >= PITY_LIMIT
      tier = :epico
    else
      pesos = oro ? TIER_WEIGHTS_ORO : TIER_WEIGHTS
      tier = pick(pesos.map { |k, v| [v, k] })[1]
    end
    pbMessage(_INTL("..."))
    efecto(tier)
    pbMessage(_INTL("¡Premio épico!")) if tier == :epico
    pbMessage(_INTL("¡Premio raro!")) if tier == :raro
    premio = pick(premios(tier, oro))
    if give(premio)
      apunta_pokemon(premio) if oro
      $PokemonGlobal.gacha_pity = 0 if tier != :comun
      return true
    end
    # Si el premio no cabia (mochila o PC llenos): se devuelven las fichas
    $bag.add(ficha, coste) if !gratis
    $PokemonGlobal.gacha_pity -= 1
    return false
  end

  def self.buy(price, token = TOKEN, qty = 1)
    if $player.money < price
      pbMessage(_INTL("No tienes suficiente dinero."))
      return false
    end
    $player.money -= price
    if !pbReceiveItem(token, qty)
      $player.money += price
      return false
    end
    return true
  end
end
