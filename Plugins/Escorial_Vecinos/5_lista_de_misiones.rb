#===============================================================================
# Pokémon Escorial - Vecinos: las misiones en el Pokégear y las llamadas
# Solo salen en la lista cuando ya se han empezado.
#===============================================================================
module EscorialVecinos
  module_function

  def van(claves); return claves.count { |k| e(k) }; end

  PASOS_TRUEQUE = [nil, "Tienes una croqueta. Dásela a alguien con mala cara (Calle de en medio).",
                   "Tienes un subrayador. A un escritor le vendría bien (San Lorenzo).",
                   "Tienes un libro firmado. En las Afueras hay quien los echa de menos.",
                   "Tienes una silla coja. En Las dos calles se les ha roto un mueble.",
                   "Tienes seis tornillos. En la Calle de en medio hay una obra parada.",
                   "Tienes un casco. A un torero con miedo (Plaza de Toros).",
                   "Tienes un capote rosa. Hay una casa donde pega con todo.",
                   "Tienes una foto movida. En una galería te dirán que es arte."]

  MISIONES = [
    { :nombre => "De una croqueta a... ¿qué?", :donde => "Todo el pueblo", :premio => "Una megapiedra a elegir",
      :sale => proc { cuenta(:trueque) > 0 }, :paso => proc { PASOS_TRUEQUE[cuenta(:trueque)] }, :hecha => proc { cuenta(:trueque) >= 9 } },
    { :nombre => "El álbum del grupo", :donde => "Casas de todo el pueblo", :premio => "Un Pokémon a elegir",
      :sale => proc { e(:album) }, :paso => proc { "Tienes #{(cromos - [:omanyte]).length} de 12 cromos." }, :hecha => proc { e(:album12) } },
    { :nombre => "Dile a mi hermana", :donde => "Calle del Huerto", :premio => "3 Hiperpociones (lentejas)",
      :sale => proc { cuenta(:hermanas) > 0 }, :paso => proc { "Lleva el recado a la hermana de #{(HERMANAS[cuenta(:hermanas)] || [:abajo])[0] == :abajo ? 'arriba' : 'abajo'}." },
      :hecha => proc { e(:lentejas) } },
    { :nombre => "Libros sin devolver", :donde => "Calle de las Afueras", :premio => "MT29 Psíquico",
      :sale => proc { e(:libros) }, :paso => proc { "Llevas #{van([:libro1, :libro2, :libro3])} de 3. Dos en Las dos calles y uno en San Lorenzo." },
      :hecha => proc { e(:libros_ok) } },
    { :nombre => "Uno contra uno", :donde => "Las dos calles", :premio => "Roca del Rey",
      :sale => proc { cuenta(:ajedrez) > 0 }, :paso => proc { "Has ganado #{cuenta(:ajedrez)} de 5. Una partida por medalla." },
      :hecha => proc { cuenta(:ajedrez) >= 5 } },
    { :nombre => "El escondite", :donde => "La villa", :premio => "Tela Terrible",
      :sale => proc { e(:escondite) }, :paso => proc { "Has encontrado a #{van(NINOS)} de 5. Mira detrás de todo." }, :hecha => proc { e(:escondite_ok) } },
    { :nombre => "Seis perros sueltos", :donde => "El granero del Ensanche", :premio => "El perro que elijas",
      :sale => proc { e(:perros) }, :paso => proc { "Han vuelto #{van(PERROS.keys)} de 6." }, :hecha => proc { e(:perros_ok) } },
    { :nombre => "Los Sin Garaje", :donde => "Calle del Huerto", :premio => "Metrónomo y 4.000 ₽",
      :sale => proc { e(:grupo) },
      :paso => proc {
        next "Está todo. Busca al bajista: no puede andar lejos." if van([:guitarra, :bateria, :altavoz]) == 3 && !e(:bajista)
        next "Cuéntaselo al cantante." if e(:bajista)
        next "Falta gente. Una estudia, otro aporrea ollas y otro fue DJ."
      }, :hecha => proc { e(:grupo_ok) } },
    { :nombre => "Vuelva usted mañana", :donde => "Plaza del Ayuntamiento", :premio => "Caña Buena",
      :sale => proc { cuenta(:ventanilla) > 0 },
      :paso => proc { [nil, "Pide el sello al presidente, en la Calle de en medio.", "Consigue una fotocopia en el centro cultural.",
                       "Vuelve con el presidente.", "Llévaselo todo al funcionario."][cuenta(:ventanilla)] },
      :hecha => proc { cuenta(:ventanilla) >= 5 } },
    { :nombre => "El apagón", :donde => "Plaza del Ayuntamiento", :premio => "Cordón Unión y, tras ganar a Hernán, el Catálogo Rotom",
      :sale => proc { e(:apagon) }, :paso => proc { e(:rotom) ? "Díselo al chaval de la casa rosa." : "Sigue el cable hasta la casa roja de las Afueras." },
      :hecha => proc { e(:apagon_ok) } },
    { :nombre => "Sigue a la Misdreavus", :donde => "Calle de la Iglesia", :premio => "Misdreavus",
      :sale => proc { e(:viuda) }, :paso => proc { cuenta(:fantasma) == 0 ? "Espérala de noche delante de la iglesia." : "Síguela por el cementerio." },
      :hecha => proc { e(:fantasma_ok) } },
    { :nombre => "El autógrafo", :donde => "Calle Juan de Toledo", :premio => "5 Pluma Bella y un cromo",
      :sale => proc { e(:autografo) }, :paso => proc { e(:autografo) == :firmado ? "Lleva la servilleta a las fans." : "Habla con Hernán en su gimnasio." },
      :hecha => proc { e(:autografo_ok) } },
    { :nombre => "La compra del accidente", :donde => "Barrio de las Pozas", :premio => "5.000 ₽ y 5 Leche Mu-mu",
      :sale => proc { e(:compra) },
      :paso => proc { { :pedida => "Recoge el carro en el Ahorramas.", :llevas => "Llévale la compra a la señora.",
                        :entregada => "Haz que el conductor pida perdón.", :perdon => "Cuéntaselo a la señora." }[e(:compra)] },
      :hecha => proc { e(:compra) == :fin } },
    { :nombre => "Cinco Mareep", :donde => "Pueblo del Canal", :premio => "Imán",
      :sale => proc { e(:mareep) }, :paso => proc { "Llevas #{van(MAREEPS)} de 5: tres en el pueblo y dos en las ruinas." }, :hecha => proc { e(:mareep_ok) } },
    { :nombre => "El pez del jarrón", :donde => "Pueblo del Canal", :premio => "Escama Bella",
      :sale => proc { e(:pez) }, :paso => proc { "Enséñale un Feebas al pescador. Pican junto al jarrón roto." }, :hecha => proc { e(:pez_ok) } },
    { :nombre => "El rumor", :donde => "Casas de todo el pueblo", :premio => "Una llamada",
      :sale => proc { !(e(:rumor_en) || []).empty? }, :paso => proc { "Se lo has oído a #{(e(:rumor_en) || []).length} de #{RUMOR.length} vecinos." },
      :hecha => proc { (e(:rumor_en) || []).length >= RUMOR.length } },
    { :nombre => "Lo del fregadero", :donde => "Calle Juan de Toledo", :premio => "Lodo Negro",
      :sale => proc { e(:visto_300_1) }, :paso => proc { "Habla con lo que vive en el fregadero de los estudiantes." }, :hecha => proc { e(:muk) } },
    { :nombre => "El menú del día", :donde => "Calle Juan de Toledo", :premio => "Restos",
      :sale => proc { e(:visto_298_1) }, :paso => proc { "Tres combates seguidos en el restaurante, sin curarte." }, :hecha => proc { e(:menu) } },
    { :nombre => "El hipnotizador", :donde => "Calle Juan de Toledo", :premio => "Tu dinero y un cromo",
      :sale => proc { cuenta(:hipno) > 0 }, :paso => proc { "Gánale un combate para que te devuelva los 500." }, :hecha => proc { e(:hipno_ok) } },
    { :nombre => "El récord de los recreativos", :donde => "Bajada de San Lorenzo", :premio => "3 fichas y Mejora",
      :sale => proc { e(:visto_309_1) },
      :paso => proc { e(:record) ? "Vuelve otro día: el del récord ha mandado a su primo." : "Haz más de #{RECORD} puntos en la máquina." },
      :hecha => proc { e(:primo) } },
    { :nombre => "Lo que lleva el camión", :donde => "Barrio de las Pozas", :premio => "Snorlax",
      :sale => proc { e(:visto_324_1) }, :paso => proc { "Enséñale al camionero un Magikarp de nivel 45." }, :hecha => proc { e(:camion) } }
  ]
end

# La pantalla de Misiones lee las condiciones desde su módulo: aquí se le dice
# que las de los vecinos se leen desde el nuestro
EscorialMisiones::SECUNDARIAS.concat(EscorialVecinos::MISIONES.map { |m|
  m.transform_values { |x| (x.is_a?(Proc)) ? proc { EscorialVecinos.instance_exec(&x) } : x }
})

# Cuando el rumor ya no puede crecer más, llama Edu, el de verdad
EscorialTelefono::LLAMADAS.insert(
  EscorialTelefono::LLAMADAS.index { |l| l[:charla] } || -1,
  { :id => :v_rumor, :quien => :edu, :pasos => 40,
    :cuando => proc { (EscorialVecinos.e(:rumor_en) || []).length >= EscorialVecinos::RUMOR.length },
    :caduca => proc { false },
    :textos => ["¡Eyyyy, tío! Una pregunta rápida.", "¿Por qué me ha pedido un señor que le firme como «el otro Edu»?",
                "> Es una historia muy larga.", "Y mi madre dice que si lloré. ¿Lloré, tío?", "> No.", "Vale. Pues dilo por ahí, que ayuda."] }
)
