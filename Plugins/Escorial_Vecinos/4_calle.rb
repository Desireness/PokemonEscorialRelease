#===============================================================================
# Pokémon Escorial - Vecinos: los que aparecen por la calle durante las misiones
#===============================================================================
module EscorialVecinos
  # --- El escondite (empieza en Las dos calles, casa 352) ---
  busca = proc { |k| proc { e(:escondite) && !e(k) } }
  v 140, 25, 14, 2, "NPC 02", "Niña", ["¡Jo! ¿Cómo me has visto?", "Aquí detrás no mira ni el cura."],
    :id => :nino1, :hace => :nino, :si => busca.call(:nino1)
  v 79, 34, 11, 2, "NPC 02", "Niño", ["Soy un árbol.", "...", "Vale, no soy un árbol."],
    :id => :nino2, :hace => :nino, :si => busca.call(:nino2)
  v 189, 45, 12, 2, "NPC 02", "Niño", ["Shhh. Aquí están todos escondidos.", "Y no sale ninguno. Son buenísimos."],
    :id => :nino3, :hace => :nino, :si => busca.call(:nino3)
  v 48, 3, 24, 2, "NPC 02", "Niño", ["Llevo aquí desde antes de la feria.", "¿Han quitado ya las barras?"],
    :id => :nino4, :hace => :nino, :si => busca.call(:nino4)
  v 188, 36, 27, 2, "NPC 02", "Niña", ["¿Ya ha terminado de contar?", "¿No? Pues me da tiempo a merendar."],
    :id => :nino5, :hace => :nino, :si => busca.call(:nino5)

  # --- Los seis perros (empieza en el granero del Ensanche, 333) ---
  suelto = proc { |k| proc { e(:perros) && !e(k) } }
  v 139, 14, 4, 2, "Followers/SNUBBULL", "Snubbull", ["(Un Snubbull escondido. Le han hecho burla por ser rosa.)"],
    :id => :snubbull, :hace => :perro, :vivo => true, :si => suelto.call(:snubbull)
  v 84, 21, 31, 2, "Followers/YAMPER", "Yamper", ["(Un Yamper. Persigue trenes. Todavía no ha pillado ninguno.)"],
    :id => :yamper, :hace => :perro, :vivo => true, :si => suelto.call(:yamper)
  v 207, 30, 13, 2, "Followers/ROCKRUFF", "Rockruff", ["(Un Rockruff vigila una piedra. Es SU piedra.)"],
    :id => :rockruff, :hace => :perro, :vivo => true, :si => suelto.call(:rockruff)
  v 189, 9, 13, 2, "Followers/HOUNDOUR", "Houndour", ["(Un Houndour hace guardia entre las tumbas.)"],
    :id => :houndour, :hace => :perro, :vivo => true, :si => suelto.call(:houndour)
  v 187, 37, 4, 2, "Followers/LILLIPUP", "Lillipup", ["(Un Lillipup corre en círculos en el solar.)"],
    :id => :lillipup, :hace => :perro, :vivo => true, :si => suelto.call(:lillipup)
  v 166, 27, 33, 2, "Followers/GROWLITHE", "Growlithe", ["(Un Growlithe con chaleco. Disimula fatal.)"],
    :id => :growlithe, :hace => :perro, :vivo => true, :si => suelto.call(:growlithe)

  # --- La Misdreavus (la viuda, 353) ---
  va = proc { |n| proc { e(:viuda) && cuenta(:fantasma) == n && (n > 0 || noche?) } }
  v 140, 15, 21, 2, "Followers/MISDREAVUS", "Misdreavus", ["(Sale de la iglesia sin abrir la puerta.)", "(Se gira a ver si la sigues. Va hacia el cementerio.)"],
    :id => :fant0, :hace => :fantasma, :paso => 0, :vivo => true, :si => va.call(0)
  v 189, 25, 44, 8, "Followers/MISDREAVUS", "Misdreavus", ["(Te estaba esperando en la entrada. Sigue hacia dentro.)"],
    :id => :fant1, :hace => :fantasma, :paso => 1, :vivo => true, :si => va.call(1)
  v 189, 26, 27, 8, "Followers/MISDREAVUS", "Misdreavus", ["(Da una vuelta al panteón. Conoce el camino de memoria.)", "(Va hacia arriba a la izquierda.)"],
    :id => :fant2, :hace => :fantasma, :paso => 2, :vivo => true, :si => proc { e(:viuda) && [1, 2].include?(cuenta(:fantasma)) }
  v 189, 9, 12, 2, "Followers/MISDREAVUS", "Misdreavus", ["(Se para delante de una tumba con flores recién puestas.)"],
    :id => :fant3, :hace => :fantasma, :paso => 3, :ultimo => true, :vivo => true, :si => proc { e(:viuda) && cuenta(:fantasma).between?(1, 3) }

  # --- Las Mareep (la pastora, 338) ---
  oveja = proc { |k| proc { e(:mareep) && !e(k) } }
  v 237, 30, 28, 2, "Followers/MAREEP", "Mareep", ["(Una Mareep entre los surcos. El espantapájaros no puede con ella.)"],
    :id => :mareep1, :hace => :mareep, :vivo => true, :si => oveja.call(:mareep1)
  v 237, 9, 36, 2, "Followers/MAREEP", "Mareep", ["(Una Mareep. Ha encontrado comida y no piensa moverse.)"],
    :id => :mareep2, :hace => :mareep, :vivo => true, :si => oveja.call(:mareep2)
  v 237, 38, 17, 2, "Followers/MAREEP", "Mareep", ["(Una Mareep. Se ha perdido y le da igual.)"],
    :id => :mareep3, :hace => :mareep, :vivo => true, :si => oveja.call(:mareep3)
  v 238, 13, 20, 2, "Followers/MAREEP", "Mareep", ["(Una Mareep posa delante de las ruinas. Sale en el corto.)"],
    :id => :mareep4, :hace => :mareep, :vivo => true, :si => oveja.call(:mareep4)
  v 238, 33, 27, 2, "Followers/MAREEP", "Mareep", ["(Una Mareep. Espera a que alguien diga «acción».)"],
    :id => :mareep5, :hace => :mareep, :vivo => true, :si => oveja.call(:mareep5)

  # --- El pez del jarrón (el pescador, 337) ---
  v 237, 33, 45, 2, "Botellas", "Jarrón", ["(Hay un jarrón roto en la orilla del estanque.)"],
    :id => :jarron, :hace => :jarron, :si => proc { e(:pez) && !e(:pez_ok) }
end
