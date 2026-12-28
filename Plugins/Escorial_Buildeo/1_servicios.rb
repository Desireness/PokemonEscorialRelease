#===============================================================================
# Pokémon Escorial - Buildear Pokémon: servicios de cada colega
# Edu (EVs), Reser (tutor), Duna (naturaleza), Mohsin (habilidad), Raúl (IVs).
# Las frases son provisionales (Claude). Precios y desbloqueos, aquí abajo.
# No toca ningún mapa: se engancha al entrar en cada uno. Sin interruptores.
#===============================================================================
class PokemonGlobalMetadata
  attr_accessor :escorial_buildeo
end

module EscorialBuildeo
  PRECIO = { :evs => 2000, :tutor => 3000, :naturaleza => 5000, :habilidad => 10000, :ivs => 20000 }
  STATS  = [[:HP, "PS"], [:ATTACK, "Ataque"], [:DEFENSE, "Defensa"], [:SPECIAL_ATTACK, "At. Esp."],
            [:SPECIAL_DEFENSE, "Def. Esp."], [:SPEED, "Velocidad"]]

  module_function

  def estado; return $PokemonGlobal.escorial_buildeo ||= {}; end
  def medallas; return $player.badge_count; end

  def abierto?(quien)
    case quien
    when :edu     then return medallas >= 2
    when :reser   then return $game_switches[183] == true   # Ganado en el plató de Jorge
    when :duna    then return $game_switches[7] == true     # 4ª medalla
    when :mohsin  then return $game_switches[9] == true     # 6ª medalla
    when :ralf    then return medallas >= 6
    end
    return true
  end

  def dice(nombre, *frases)
    frases.flatten.each do |t|
      if t.start_with?("(")
        pbMessage(_INTL(t))
        next
      end
      NameBox.load(nombre)
      pbMessage(_INTL(t))
      NameBox.dispose
    end
  end

  def elige(nombre, texto, opciones)
    NameBox.load(nombre) if nombre
    r = pbMessage(_INTL(texto), opciones.map { |o| _INTL(o) }, opciones.length)
    NameBox.dispose if nombre
    return r
  end

  def del_equipo
    pbChoosePokemon(1, 3, proc { |p| !p.egg? && !p.shadowPokemon? })
    i = pbGet(1)
    return (i.is_a?(Integer) && i >= 0) ? $player.party[i] : nil
  end

  def puede_pagar?(nombre, precio)
    return true if $player.money >= precio
    dice(nombre, "Son #{precio} ₽. No te llega.")
    return false
  end

  def cobra(precio)
    return if precio <= 0
    $player.money -= precio
    pbSEPlay("Mart buy item")
  end

  # Lo llaman los eventos. true = ya está atendido; false = sigue el diálogo normal
  def atiende(quien)
    return false if !$player || !$PokemonGlobal
    case quien
    when :tienda0, :tienda1, :tienda2, :tienda3 then return EscorialTiendas.corte(quien)
    when :casino then return EscorialTiendas.casino
    end
    premio_lider(quien)
    return false if !abierto?(quien) || !$player.party.any?
    case quien
    when :edu    then return servicio("Edu", "Ponerlo mazado (EVs)") { evs }
    when :reser  then return servicio("Reser", "Remezclar ataques") { tutor }
    when :duna   then return servicio("Duna", "Tatuar (naturaleza)") { naturaleza }
    when :mohsin then return servicio("Mohsin", "Cámara (habilidad)") { habilidad }
    when :ralf   then return servicio("Ralf", "Hackear (IVs)") { ivs }
    end
    return false
  end

  def servicio(nombre, opcion)
    r = elige(nombre, "Dime.", [opcion, "Hablar", "Nada"])
    return false if r == 1
    yield if r == 0
    return true
  end

  #-----------------------------------------------------------------------------
  def evs
    precio = PRECIO[:evs]
    r = elige("Edu", "¿Qué hacemos?", ["Entrenar (#{precio} ₽)", "Borrar (gratis)", "Nada"])
    return if r == 2
    p = del_equipo
    return if !p
    if r == 1
      GameData::Stat.each_main { |s| p.ev[s.id] = 0 }
      p.calc_stats
      return dice("Edu", "Hecho. Como nuevo.")
    end
    return if !puede_pagar?("Edu", precio)
    a = elige("Edu", "Primero, ¿qué le ponemos a tope?", STATS.map { |x| x[1] } + ["Nada"])
    return if a >= STATS.length
    resto = STATS.reject { |x| x[0] == STATS[a][0] }
    b = elige("Edu", "¿Y lo segundo?", resto.map { |x| x[1] } + ["Nada"])
    return if b >= resto.length
    GameData::Stat.each_main { |s| p.ev[s.id] = 0 }
    p.ev[STATS[a][0]] = 252
    p.ev[resto[b][0]] = 252
    p.calc_stats
    cobra(precio)
    pbSEPlay("Pkmn level up")
    dice("Edu", "Mira qué brazo. #{p.name} está mazado.")
  end

  #-----------------------------------------------------------------------------
  def tutor
    precio = PRECIO[:tutor]
    p = del_equipo
    return if !p
    lista = p.species_data.tutor_moves.uniq.select { |m| GameData::Move.exists?(m) && !p.hasMove?(m) }
    return dice("Reser", "A este no le puedo remezclar nada.") if lista.empty?
    return if !puede_pagar?("Reser", precio)
    antes = p.moves.map { |m| m.id }
    pbFadeOutIn do
      pantalla = TutorScreen.new(p, mode: :single)
      pantalla.main
    end
    return if p.moves.map { |m| m.id } == antes
    cobra(precio)
    dice("Reser", "Temazo. Eso suena mucho mejor.")
  end

  #-----------------------------------------------------------------------------
  def naturaleza
    precio = PRECIO[:naturaleza]
    p = del_equipo
    return if !p
    return if !puede_pagar?("Duna", precio)
    ids = []
    textos = []
    cortos = { :ATTACK => "Atq", :DEFENSE => "Def", :SPECIAL_ATTACK => "AtE",
               :SPECIAL_DEFENSE => "DfE", :SPEED => "Vel" }
    GameData::Nature.each do |n|
      sube = n.stat_changes.find { |c| c[1] > 0 }
      baja = n.stat_changes.find { |c| c[1] < 0 }
      ids.push(n.id)
      textos.push((sube && baja) ? "#{n.name} (+#{cortos[sube[0]]} -#{cortos[baja[0]]})" : "#{n.name} (neutra)")
    end
    r = elige("Duna", "#{p.name} ahora es de carácter #{p.nature.name}. ¿Qué le tatúo?", textos + ["Nada"])
    return if r >= ids.length
    p.nature = ids[r]
    p.nature_for_stats = nil
    p.calc_stats
    cobra(precio)
    pbSEPlay("Pkmn move learnt")
    dice("Duna", "Listo. Le queda mejor que a muchos.")
  end

  #-----------------------------------------------------------------------------
  def habilidad
    precio = PRECIO[:habilidad]
    p = del_equipo
    return if !p
    lista = p.getAbilityList.uniq { |a| a[0] }.reject { |a| a[0] == p.ability_id }
    return dice("Mohsin", "Ese no tiene otra, bro.") if lista.empty?
    return if !puede_pagar?("Mohsin", precio)
    textos = lista.map { |a| GameData::Ability.get(a[0]).name + ((a[1] >= 2) ? " (oculta)" : "") }
    r = elige("Mohsin", "¿Cómo quieres que salga?", textos + ["Nada"])
    return if r >= lista.length
    p.ability = nil
    p.ability_index = lista[r][1]
    p.calc_stats
    cobra(precio)
    pbSEPlay("Pkmn move learnt")
    dice("Mohsin", "(Sale de la cámara tiritando.)", "Ahora tiene #{p.ability.name}.")
  end

  #-----------------------------------------------------------------------------
  def ivs
    gratis = !estado[:iv_gratis]
    precio = gratis ? 0 : PRECIO[:ivs]
    demo if !estado[:demo]
    p = del_equipo
    return if !p
    if STATS.all? { |s| p.iv[s[0]] >= 31 }
      return dice("Ralf", "Ese ya está perfecto. No toco lo que funciona.")
    end
    return if !puede_pagar?("Ralf", precio)
    texto = gratis ? "El primero te sale gratis. ¿Le meto mano?" : "Son #{precio} ₽. ¿Le meto mano?"
    return if elige("Ralf", texto, ["Sí", "No"]) != 0
    STATS.each { |s| p.iv[s[0]] = 31 }
    p.calc_stats
    cobra(precio)
    estado[:iv_gratis] = true
    pbSEPlay("Pkmn level up")
    dice("Ralf", "(Tecleo. Mucho tecleo.)", "Hecho. #{p.name} tiene todos los IVs a 31.")
  end

  def demo
    estado[:demo] = true
    dice("Ralf", "Tengo aquí MUCHÍSIMA technoloogia. Mira.",
         "(Ralf enchufa un Magikarp a tres ordenadores.)",
         "(PS: 31. Ataque: 31. Defensa: 31. Todo 31...)")
    pbSEPlay("Battle damage super")
    $game_screen.start_tone_change(Tone.new(-255, -255, -255, 0), 4)
    pbWait(1.5)
    $game_screen.start_tone_change(Tone.new(0, 0, 0, 0), 20)
    pbWait(0.6)
    dice("Ralf", "(Se ha ido la luz de toda la casa.)", "Vale. Perdón. El primero te sale gratis.")
  end

  #-----------------------------------------------------------------------------
  # Ver IVs y EVs desde el equipo
  def potencial(p)
    lineas = STATS.map { |s| "#{s[1]}: IV #{p.iv[s[0]]} · EV #{p.ev[s[0]]}" }
    pbMessage(_INTL("#{lineas[0]}\n#{lineas[1]}\n\1"))
    pbMessage(_INTL("#{lineas[2]}\n#{lineas[3]}\n\1"))
    pbMessage(_INTL("#{lineas[4]}\n#{lineas[5]}"))
  end

  #-----------------------------------------------------------------------------
  # La MT que te da cada líder al hablarle después de ganarle
  LIDERES = {
    :edu    => [1, [:TM31]], :javigeral => [2, [:TM49, :TM35]], :hernan => [3, [:TM89]],
    :duna   => [4, [:TM66]], :jorge     => [5, [:TM43]],        :mohsin => [6, [:TM14]],
    :rober  => [7, [:TM91]], :lorena    => [8, [:TM04]]
  }
  NOMBRES = { :edu => "Edu", :javigeral => "Javi", :hernan => "Hernán", :duna => "Duna",
              :jorge => "Jorge", :mohsin => "Mohsin", :rober => "Rober", :lorena => "Lorena" }

  def premio_lider(quien)
    d = LIDERES[quien]
    return if !d || medallas < d[0]
    estado[:mt] ||= []
    return if estado[:mt].include?(quien)
    estado[:mt].push(quien)
    dice(NOMBRES[quien], "Toma, que se me olvidaba.")
    d[1].each { |mt| pbReceiveItem(mt) }
  end
end

class EscorialBuildeo::TutorScreen < UI::MoveReminder
  def generate_move_list
    @moves = []
    return if !@pokemon || @pokemon.egg?
    @pokemon.species_data.tutor_moves.uniq.each do |m|
      @moves.push([m, _INTL("Tutor")]) if GameData::Move.exists?(m) && !@pokemon.hasMove?(m)
    end
    @moves.sort_by! { |m| GameData::Move.get(m[0]).name }
  end
end

MenuHandlers.add(:party_menu, :escorial_potencial, {
  "name"      => _INTL("Potencial"),
  "order"     => 15,
  "condition" => proc { |screen, party, party_idx| next !party[party_idx].egg? },
  "effect"    => proc { |screen, party, party_idx| EscorialBuildeo.potencial(party[party_idx]) }
})
