#===============================================================================
# Pokémon Escorial - Logros: la lista
#
# Aquí solo hay textos y condiciones. Para cambiar un nombre o una frase se toca
# lo que va entre comillas. NO cambiar los :id (con ellos se guarda la partida).
#
#   :hecho  condición para conseguirlo
#   NUMEROS: :cuenta es el número que se mira y :metas las tres cifras
#            (bronce, plata y oro). En :que, {1} es la cifra que toca.
#
# Atajos: sw(80) interruptor, medallas, st (estadísticas del juego),
#         c(:shinies) contadores propios (los apunta 2_motor.rb)
#===============================================================================
module EscorialLogros
  # Fichas de gacha que da cada uno
  PREMIO_HISTORIA = 3
  PREMIO_RETO     = 5
  PREMIO_OCULTO   = 3
  PREMIO_NUMEROS  = [1, 3, 5]   # bronce, plata, oro
  FICHAS_DORADAS  = 1           # al completar un grupo entero

  HISTORIA = [
    { :id => :manguilla, :nombre => "Resaca superada", :que => "Sal de La Manguilla.", :hecho => proc { sw(80) } },
    { :id => :med1, :nombre => "Socio del VivaGym", :que => "Gana a Edu.", :hecho => proc { medallas >= 1 } },
    { :id => :med2, :nombre => "Dos por el precio de uno", :que => "Gana a Javi y Geral.", :hecho => proc { medallas >= 2 } },
    { :id => :med3, :nombre => "Aterrizaje forzoso", :que => "Gana a Hernán.", :hecho => proc { medallas >= 3 } },
    { :id => :med4, :nombre => "Tinta permanente", :que => "Gana a Duna.", :hecho => proc { medallas >= 4 } },
    { :id => :med5, :nombre => "¡Corten!", :que => "Gana a Jorge.", :hecho => proc { medallas >= 5 } },
    { :id => :med6, :nombre => "Devolución sin tique", :que => "Gana a Mohsin en El Corte Inglés.", :hecho => proc { medallas >= 6 } },
    { :id => :med7, :nombre => "Descanse en paz", :que => "Gana a Rober en las catacumbas.", :hecho => proc { medallas >= 7 } },
    { :id => :med8, :nombre => "La banca pierde", :que => "Gana a Lorena en el casino.", :hecho => proc { medallas >= 8 } },
    { :id => :aron, :nombre => "Fin de la partida", :que => "Derrota a Aron en la nave friki.", :hecho => proc { sw(274) } },
    { :id => :torneo, :nombre => "El rey de la montaña", :que => "Gana el torneo de Abantos.", :hecho => proc { sw(278) } },
    { :id => :jinetes, :nombre => "El apocalipsis, otro día", :que => "Derrota a los cuatro Jinetes.", :hecho => proc { sw(283) } },
    { :id => :campeon, :nombre => "Desconectado", :que => "Conviértete en campeón.", :hecho => proc { sw(284) } }
  ]

  NUMEROS = [
    { :id => :pasos, :nombre => "Peregrino de Abantos", :que => "Da {1} pasos.",
      :metas => [10_000, 50_000, 150_000], :cuenta => proc { st.distance_walked } },
    { :id => :entrenadores, :nombre => "Matón de barrio", :que => "Gana a {1} entrenadores.",
      :metas => [25, 100, 250], :cuenta => proc { st.trainer_battles_won } },
    { :id => :salvajes, :nombre => "Terror de la hierba", :que => "Vence a {1} Pokémon salvajes.",
      :metas => [50, 250, 750], :cuenta => proc { st.wild_battles_won } },
    { :id => :racha, :nombre => "Sin despeinarse", :que => "Gana a {1} entrenadores seguidos sin perder.",
      :metas => [10, 30, 75], :cuenta => proc { c(:mejor_racha) } },
    { :id => :especies, :nombre => "Hazte con unos cuantos", :que => "Consigue {1} especies distintas.",
      :metas => [25, 100, 250], :cuenta => proc { $player.pokedex.owned_count } },
    { :id => :evoluciones, :nombre => "Crecen muy rápido", :que => "Haz evolucionar a {1} Pokémon.",
      :metas => [5, 25, 60], :cuenta => proc { st.evolution_count } },
    { :id => :huevos, :nombre => "Tortilla no", :que => "Abre {1} huevos.",
      :metas => [1, 5, 15], :cuenta => proc { st.eggs_hatched } },
    { :id => :pesca, :nombre => "Caña y paciencia", :que => "Pesca {1} Pokémon.",
      :metas => [10, 50, 150], :cuenta => proc { st.fishing_battles } },
    { :id => :misiones, :nombre => "Buen vecino", :que => "Completa {1} misiones secundarias.",
      :metas => [5, 15, 30], :cuenta => proc { misiones_hechas } },
    { :id => :ganado, :nombre => "Vivir del cuento", :que => "Gana {1} ₽ peleando.",
      :metas => [50_000, 250_000, 1_000_000], :cuenta => proc { st.battle_money_gained } },
    { :id => :gastado, :nombre => "Cliente del mes", :que => "Gasta {1} ₽ en tiendas.",
      :metas => [20_000, 100_000, 500_000], :cuenta => proc { st.money_spent_at_marts } },
    { :id => :gacha, :nombre => "Una más y lo dejo", :que => "Tira {1} veces del gacha.",
      :metas => [5, 25, 75], :cuenta => proc { c(:gacha) } },
    { :id => :horas, :nombre => "Sal un rato, anda", :que => "Juega {1} horas.",
      :metas => [5, 15, 40], :cuenta => proc { (st.play_time / 3600).to_i } }
  ]

  RETOS = [
    { :id => :a_pelo, :nombre => "A pelo", :que => "Gana a un líder sin usar objetos de la mochila.", :hecho => proc { c(:a_pelo) > 0 } },
    { :id => :solo, :nombre => "Yo solo puedo", :que => "Gana a un líder llevando un único Pokémon.", :hecho => proc { c(:solo) > 0 } },
    { :id => :todos_vivos, :nombre => "Aquí no cae nadie", :que => "Gana a un líder sin que se debilite ninguno de los tuyos.", :hecho => proc { c(:todos_vivos) > 0 } },
    { :id => :monotipo, :nombre => "Fiel a los colores", :que => "Gana a un líder con cuatro o más Pokémon, todos del mismo tipo.", :hecho => proc { c(:monotipo) > 0 } },
    { :id => :goliat, :nombre => "David contra Goliat", :que => "Gana a un entrenador cuyo mejor Pokémon le saque 5 niveles al mejor tuyo.", :hecho => proc { c(:goliat) > 0 } },
    { :id => :shiny, :nombre => "Con purpurina", :que => "Captura un Pokémon shiny.", :hecho => proc { c(:shinies) > 0 } },
    { :id => :jinetes_invicto, :nombre => "Uno detrás de otro", :que => "Gana a los cuatro Jinetes sin perder ni una vez.", :hecho => proc { sw(283) && c(:jinetes) > 0 && c(:jinetes_perdidas) == 0 } },
    { :id => :reto_charlie, :nombre => "La casa invita", :que => "Gana la apuesta de Charlie.", :hecho => proc { EscorialRetos.ganado?(:charlie) } },
    { :id => :reto_reser, :nombre => "Sube el volumen", :que => "Gana a Reser en el casino.", :hecho => proc { EscorialRetos.ganado?(:reser) } },
    { :id => :reto_raul, :nombre => "Paciencia infinita", :que => "Gana a Raúl en el búnker.", :hecho => proc { EscorialRetos.ganado?(:raul) } },
    { :id => :bunker_a_pelo, :nombre => "Ni una pocioncita", :que => "Gana a Raúl en el búnker sin usar objetos de la mochila.", :hecho => proc { c(:bunker_a_pelo) > 0 } },
    { :id => :fosiles, :nombre => "Museo viviente", :que => "Revive los 15 Pokémon fósiles.", :hecho => proc { EscorialFosiles.completo? } },
    { :id => :alcalde, :nombre => "Alcalde honorario", :que => "Completa todas las misiones secundarias.", :hecho => proc { EscorialMisiones::SECUNDARIAS.all? { |m| m[:perdible] || EscorialMisiones.cumple?(m[:hecha]) } } }
  ]

  # Hasta que se consiguen salen como "???"
  OCULTOS = [
    { :id => :pared, :nombre => "Eso era una pared", :que => "Chócate 500 veces.", :hecho => proc { st.bump_count >= 500 } },
    { :id => :policia, :nombre => "Documentación, por favor", :que => "Pierde contra la policía.", :hecho => proc { c(:policia_perdidas) > 0 } },
    { :id => :karp, :nombre => "Dos por ciento", :que => "Encuéntrate al Magikarp del 100.", :hecho => proc { c(:karp) > 0 } },
    { :id => :derrotas, :nombre => "¿Tú no tenías casa?", :que => "Pierde 20 combates.", :hecho => proc { st.trainer_battles_lost + st.wild_battles_lost >= 20 } },
    { :id => :cabezon, :nombre => "Cabezón", :que => "Pierde tres veces contra el mismo líder.", :hecho => proc { c(:cabezon) >= 3 } },
    { :id => :noche, :nombre => "El último bar", :que => "Habla diez veces con la gente de la noche.", :hecho => proc { charlas_de_noche >= 10 } },
    { :id => :fin_de_mes, :nombre => "Fin de mes", :que => "Quédate con menos de 100 ₽ teniendo ya una medalla.", :hecho => proc { medallas >= 1 && $player.money < 100 } },
    { :id => :no_evoluciones, :nombre => "Quédate así", :que => "Cancela 10 evoluciones.", :hecho => proc { st.evolutions_cancelled >= 10 } },
    { :id => :bolas, :nombre => "Casi, casi", :que => "Falla 100 Poké Balls.", :hecho => proc { st.failed_poke_ball_count >= 100 } },
    { :id => :por_los_pelos, :nombre => "Por los pelos", :que => "Gana a un entrenador con un solo Pokémon en pie y casi sin vida.", :hecho => proc { c(:por_los_pelos) > 0 } },
    { :id => :tabaco, :nombre => "Me voy a por tabaco", :que => "Aguanta 50 turnos contra Raúl en el búnker.", :hecho => proc { c(:bunker_turnos) >= 50 } }
  ]

  GRUPOS = [[:historia, "Historia", HISTORIA], [:numeros, "Números", NUMEROS],
            [:retos, "Retos", RETOS], [:ocultos, "Ocultos", OCULTOS]]

  #-----------------------------------------------------------------------------
  # La pestaña de estadísticas. Un texto suelto es un título; lo demás,
  # [nombre, valor]
  #-----------------------------------------------------------------------------
  ESTADISTICAS = [
    "Combates",
    ["Combates ganados", proc { st.trainer_battles_won + st.wild_battles_won }],
    ["Combates perdidos", proc { st.trainer_battles_lost + st.wild_battles_lost }],
    ["Porcentaje de victorias", proc { porcentaje }],
    ["Entrenadores enfrentados", proc { st.trainer_battles_won + st.trainer_battles_lost }],
    ["Entrenadores derrotados", proc { st.trainer_battles_won }],
    ["Salvajes derrotados", proc { st.wild_battles_won }],
    ["Huidas", proc { st.wild_battles_fled }],
    ["Racha de ahora", proc { c(:racha) }],
    ["Mejor racha", proc { c(:mejor_racha) }],
    ["Megaevoluciones", proc { st.mega_evolution_count }],
    ["Encontronazos con la policía", proc { c(:policia_ganadas) + c(:policia_perdidas) }],
    "Pokémon",
    ["Especies vistas", proc { $player.pokedex.seen_count }],
    ["Especies conseguidas", proc { $player.pokedex.owned_count }],
    ["Capturas", proc { c(:capturas) }],
    ["Shinies capturados", proc { c(:shinies) }],
    ["Poké Balls falladas", proc { st.failed_poke_ball_count }],
    ["Evoluciones", proc { st.evolution_count }],
    ["Huevos abiertos", proc { st.eggs_hatched }],
    "Aventura",
    ["Tiempo de juego", proc { tiempo }],
    ["Pasos", proc { st.distance_walked }],
    ["Choques contra cosas", proc { st.bump_count }],
    ["Visitas al Centro Pokémon", proc { st.poke_center_count }],
    ["Misiones secundarias", proc { "#{misiones_hechas} de #{EscorialMisiones::SECUNDARIAS.length}" }],
    "Dinero",
    ["Ganado peleando", proc { "#{puntos(st.battle_money_gained)} ₽" }],
    ["Perdido peleando", proc { "#{puntos(st.battle_money_lost)} ₽" }],
    ["Gastado en tiendas", proc { "#{puntos(st.money_spent_at_marts)} ₽" }],
    ["Tiradas del gacha", proc { c(:gacha) }]
  ]
end
