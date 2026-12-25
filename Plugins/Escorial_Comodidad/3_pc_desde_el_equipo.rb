#===============================================================================
# Pokémon Escorial - Cajas del PC desde el equipo
#
# Charlie lo activa con una llamada después de la 1ª medalla (la llamada es
# :charlie_pc, en Escorial_Telefono/1_agenda.rb). En los gimnasios no funciona.
#===============================================================================
module EscorialPC
  SIN_PC = [80, 89, 131, 218, 232, 233, 234, 235, 236, 257, 258, 260, 261]

  module_function

  def activa
    $player.has_box_link = true
  end

  # Tecla con la que se abre, según los controles de cada uno
  def aviso
    tecla = KeybindingReader.key_name(:SPECIAL) rescue "D"
    return "(En tu equipo, pulsa #{tecla} para abrir las Cajas del PC.)"
  end
end

class Player
  def has_box_link
    return false if $game_map && EscorialPC::SIN_PC.include?($game_map.map_id)
    return @has_box_link
  end
end
