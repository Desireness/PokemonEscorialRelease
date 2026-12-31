#===============================================================================
# Pokémon Escorial - Postliga, parte 2: Alex, en el búnker de Raúl
#
# Hace las dos cosas mientras faltan ellos: los IVs de Raúl y las habilidades de
# Mohsin, con los mismos precios. Frases de los menús: provisionales (Claude).
#===============================================================================
module EscorialPostliga
  module_function

  def alex
    b = EscorialBuildeo
    r = b.elige("Alex", "¿Le damos al cacharro?", ["IVs", "Habilidad", "Nada"])
    return if r == 2
    precio = (r == 0) ? b::PRECIO[:ivs] : b::PRECIO[:habilidad]
    precio = 0 if r == 0 && !b.estado[:iv_gratis]
    p = b.del_equipo
    return if !p
    (r == 0) ? alex_ivs(b, p, precio) : alex_habilidad(b, p, precio)
  end

  def alex_ivs(b, p, precio)
    return b.dice("Alex", "Ese ya lo tiene todo al máximo.") if b::STATS.all? { |s| p.iv[s[0]] >= 31 }
    return if !b.puede_pagar?("Alex", precio)
    texto = (precio == 0) ? "El primero es gratis. ¿Lo meto?" : "Son #{precio} ₽. ¿Lo meto?"
    return if b.elige("Alex", texto, ["Sí", "No"]) != 0
    b::STATS.each { |s| p.iv[s[0]] = 31 }
    p.calc_stats
    b.cobra(precio)
    b.estado[:iv_gratis] = true
    pbSEPlay("Pkmn level up")
    b.dice("Alex", "Pues ha funcionado. #{p.name} tiene todos los IVs a 31.")
  end

  def alex_habilidad(b, p, precio)
    lista = p.getAbilityList.uniq { |a| a[0] }.reject { |a| a[0] == p.ability_id }
    return b.dice("Alex", "Ese no tiene otra habilidad.") if lista.empty?
    return if !b.puede_pagar?("Alex", precio)
    textos = lista.map { |a| GameData::Ability.get(a[0]).name + ((a[1] >= 2) ? " (oculta)" : "") }
    r = b.elige("Alex", "Son #{precio} ₽. ¿Cuál le pongo?", textos + ["Nada"])
    return if r >= lista.length
    p.ability = nil
    p.ability_index = lista[r][1]
    p.calc_stats
    b.cobra(precio)
    pbSEPlay("Pkmn move learnt")
    b.dice("Alex", "Hecho. Ahora tiene #{p.ability.name}.")
  end
end

# La MT de Mohsin que no se hubiera recogido antes de que desapareciera
module EscorialPostliga
  class << self
    alias escorial_alex_servicio alex unless method_defined?(:escorial_alex_servicio)
    def alex
      b = EscorialBuildeo
      if b.medallas >= 6 && !(b.estado[:mt] || []).include?(:mohsin)
        (b.estado[:mt] ||= []).push(:mohsin)
        b.dice("Alex", "Mohsin se dejó esto por aquí. Toma.")
        b::LIDERES[:mohsin][1].each { |mt| pbReceiveItem(mt) }
      end
      escorial_alex_servicio
    end
  end
end
