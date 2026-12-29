#===============================================================================
# Escorial_Textos: pasa a español los mensajes que salían en inglés.
#
# Casi todos son del Deluxe Battle Kit; unos pocos, del motor y del online.
# No cambia ningún archivo de ellos: mira el texto justo antes de mostrarlo y,
# si está en la lista, pone el de la derecha.
#
# Para cambiar una frase: toca SOLO la parte de la derecha. {1}, {2}... son los
# nombres (Pokémon, ataque, objeto) y se pueden poner en otro orden.
# Para quitarlo todo: borra esta carpeta y recompila.
#===============================================================================
module EscorialTextos
  LISTA = {
    #--- Lo que más se ve ------------------------------------------------------
    "But it failed!" => "¡Pero ha fallado!",
    "{1} is damaged by recoil!" => "¡{1} se ha dañado por el retroceso!",
    "{1} learned {2}!" => "¡{1} ha aprendido {2}!",
    "{1}'s HP was restored." => "¡{1} ha recuperado PS!",
    "{1} restored its health using its {2}!" => "¡{1} ha recuperado PS con {2}!",
    "{1} restored a little HP using its {2}!" => "¡{1} ha recuperado unos pocos PS con {2}!",
    "{1} used the {2} on {3}." => "{1} ha usado {2} con {3}.",
    "{1} used the {2}." => "{1} ha usado {2}.",
    "But it had no effect!" => "¡Pero no tuvo efecto!",
    "There's no PP left for this move!" => "¡No quedan PP para este movimiento!",
    "{1} has been sent to Box \"{2}\"!" => "¡{1} se ha enviado a la Caja \"{2}\"!",
    "{1} radiates with Mega energy!" => "¡{1} rebosa energía Mega!",
    "{1}'s {2} radiates with Mega energy!" => "¡{2} de {1} rebosa energía Mega!",

    #--- Ataques, habilidades y objetos ----------------------------------------
    "{1} was alerted to {2}!" => "¡Alerta de {1} ha detectado {2}!",
    "{1}'s Forewarn alerted it to {2}!" => "¡Alerta de {1} ha detectado {2}!",
    "{1} is hurt!" => "¡{1} se ha hecho daño!",
    "{1} is hurt by {2}'s {3}!" => "¡{1} se ha hecho daño por {3} de {2}!",
    "{1}'s type changed to {2}!" => "¡{1} ha cambiado a tipo {2}!",
    "{1}'s type changed to {2} because of its {3}!" => "¡{1} ha cambiado a tipo {2} por {3}!",
    "{1} changed back to its regular type!" => "¡{1} ha recuperado su tipo!",
    "Both Pokémon will faint in three turns!" => "¡Ambos Pokémon se debilitarán en tres turnos!",
    "Both Pokémon will faint in three turns because of {1}'s {2}!" =>
      "¡Ambos Pokémon se debilitarán en tres turnos por la habilidad {2} de {1}!",
    "The battlers shared their pain!" => "¡Los dos se han repartido el daño!",
    "It reduced the PP of {1}'s {2} by {3}!" => "¡El movimiento {2} de {1} ha perdido {3} PP!",
    "{1} stole and ate its target's {2}!" => "¡{1} le ha robado {2} a su objetivo y se la ha comido!",
    "{1}'s {2} was incinerated!" => "¡El objeto {2} de {1} ha sido incinerado!",
    "{1} is unaffected!" => "No afecta a {1}...",
    "{1} is completely immune to being copied!" => "¡No se puede copiar a {1}!",
    "{1} can only use {2} due to its Encore!" => "¡{1} solo puede usar {2} por Otra Vez!",
    "{1} is protected from {2}'s {3} by Mist!" => "¡Neblina ha protegido a {1} de {3} de {2}!",
    "{1}'s {2} prevented {3}'s {4} from working!" => "¡{2} de {1} ha anulado {4} de {3}!",
    "{1} is protected from {2}'s {3} by {4}'s {5}!" => "¡{5} de {4} ha protegido a {1} de {3} de {2}!",
    "But it's not where this item can be used!" => "¡Aquí no se puede usar ese objeto!",
    "Items can't be used in this battle." => "No se pueden usar objetos en este combate.",
    "{1} transformed!" => "¡{1} se transformó!",
    "{1} transformed into the {2}-type!" => "¡{1} se transformó en tipo {2}!",
    "{1} put on its {2}!" => "¡{1} se ha puesto {2}!",
    "{1} fled!" => "¡{1} ha huido!",
    "{1} fled from battle!" => "¡{1} ha huido del combate!",
    "{1} moved across!" => "¡{1} ha cambiado de lado!",
    "{1} moved to the center!" => "¡{1} se movió al centro!",

    #--- Safari y online -------------------------------------------------------
    "Wild {1} appeared!" => "¡Un {1} salvaje apareció!",
    "{1} threw some bait at the {2}!" => "¡{1} lanzó un poco de cebo a {2}!",
    "{1} threw a rock at the {2}!" => "¡{1} lanzó una roca a {2}!",
    "{1} is eating!" => "¡{1} está comiendo!",
    "{1} is angry!" => "¡{1} está enfadado!",
    "{1} is watching carefully!" => "¡{1} te mira atentamente!",
    "You got away safely!" => "¡Has escapado sin problemas!",
    "PA: You have no Safari Balls left! Game over!" => "Altavoz: ¡No te quedan Safari Ball! ¡Se acabó!",
    "The boxes are full! You can't catch any more Pokémon!" =>
      "¡Las Cajas están llenas! ¡No puedes atrapar más Pokémon!",
    "{1} has disconnected..." => "{1} se ha desconectado...",

    #--- Menú del Battle Kit (hoy lo tapa el menú dibujado) --------------------
    "What will\n{1} do?" => "¿Qué hará\n{1}?",
    "Fight" => "Luchar", "Bag" => "Mochila", "Run" => "Huir", "Call" => "Llamar",
    "Cancel" => "Cancelar", "Cheer" => "Animar", "Launch" => "Lanzar",

    #--- Frases en español que salían con las palabras cambiadas de sitio ------
    "¡{1} copió {2} del {3}!" => "¡{1} ha copiado {3} de {2}!",
    "¡{1} ha copiado la habilidad {2} de {3}!" => "¡{1} ha copiado la habilidad {3} de {2}!",
    "¡La habilidad {2} de {1} hizo que se mueva más rápido!" =>
      "¡La habilidad {1} de {2} hizo que se mueva más rápido!",
    "¡{1} de {2} fue deshabilitado!" => "¡{2} de {1} fue deshabilitado!",
    "¡{1} de {2} fue deshabilitado por la habilidad {4} de {3}!" =>
      "¡{2} de {1} fue deshabilitado por la habilidad {4} de {3}!",
    "¡{1} de {2} ha explotado!" => "¡{2} de {1} ha explotado!",
    "¡{1} enemigo no puede usar objetos!" => "¡{1} no puede usar objetos!",
    "¡{1} enemigo se ha liberado de Caída Libre!" => "¡{1} se ha liberado de Caída Libre!",
    "¡{1} enemigo ha absorbido el lodo líquido!" => "¡{1} ha absorbido el lodo líquido!",
    "¡Truco defensa protegió a {1}!" => "¡Truco Defensa protegió a {1}!",
    "!{1} echó raíces!" => "¡{1} echó raíces!",

    #--- Existen, pero hoy no salen en el juego --------------------------------
    "What?" => "¿Eh?",
    "{1} is evolving!" => "¡{1} está evolucionando!",
    "{1} evolved into {2}!" => "¡{1} ha evolucionado a {2}!",
    "Capture {1}?" => "¿Capturar a {1}?",
    "But there is no room left in the PC!" => "¡Pero no queda sitio en el PC!",
    "{1} is completely immune to being put to sleep!" => "¡No se puede dormir a {1}!",
    "{1} is completely immune to poisoning!" => "¡No se puede envenenar a {1}!",
    "{1} is completely immune to burns!" => "¡No se puede quemar a {1}!",
    "{1} is completely immune to paralysis!" => "¡No se puede paralizar a {1}!",
    "{1} is completely immune to being frozen!" => "¡No se puede congelar a {1}!",
    "{1} is completely immune to frostbite!" => "¡{1} es inmune a la congelación!",
    "{1} is completely immune to becoming drowsy!" => "¡{1} es inmune a la somnolencia!",
    "{1} is completely immune to confusion!" => "¡No se puede confundir a {1}!",
    "{1} is completely immune to infatuation!" => "¡No se puede enamorar a {1}!",
    "{1} is completely immune to having its stats lowered!" =>
      "¡No se pueden bajar las estadísticas de {1}!",
    "{1} is completely immune to indirect damage!" => "¡{1} es inmune al daño indirecto!",
    "{1} is completely immune to effects that may disable its moves!" =>
      "¡No se pueden anular los movimientos de {1}!",
    "{1}'s emotions rose to a fever pitch!\nIt entered Hyper Mode!" =>
      "¡{1} no puede controlar sus emociones!\n¡Ha entrado en modo hiper!",
    "{1} acquired {2}!" => "¡{1} ha adquirido {2}!",
    "{1} obtained {2} {3}!" => "¡{1} ha obtenido {3}!",
    "{1}'s held {2} was removed!" => "¡{1} se ha quedado sin {2}!",
    "{1} made a wish!" => "¡{1} ha pedido un deseo!",
    "{1} was dragged out!" => "¡{1} ha sido arrastrado al combate!",
    "{1} went back to {2}!" => "¡{1} ha vuelto con {2}!",
    "{1} reverted to its original typing!" => "¡{1} ha recuperado su tipo!",
    "{1} couldn't stay airborne because of gravity!" =>
      "¡{1} no puede seguir en el aire por la gravedad!",
    "{1}'s stat changes returned to normal!" => "¡Las estadísticas de {1} han vuelto a la normalidad!",
    "{1}'s raised stats returned to normal!" => "¡{1} ha perdido sus mejoras de estadísticas!",
    "{1}'s lowered stats returned to normal!" => "¡{1} ha recuperado las estadísticas perdidas!",
    "The sunlight faded." => "El sol ya no brilla tanto.",
    "The rain stopped." => "Ha dejado de llover.",
    "The sandstorm subsided." => "La tormenta de arena ha amainado.",
    "The hail stopped." => "Ha dejado de granizar.",
    "The snow stopped." => "Ha dejado de nevar.",
    "The hailstorm ended." => "La tormenta de granizo ha amainado.",
    "The shadow sky faded." => "El cielo ya no está oscuro.",
    "The weather cleared." => "El tiempo se ha despejado.",
    "The electricity disappeared from the battlefield." =>
      "El campo de corriente eléctrica ha desaparecido.",
    "The grass disappeared from the battlefield." => "La hierba ha desaparecido.",
    "The mist disappeared from the battlefield." => "La niebla ha desaparecido.",
    "The weirdness disappeared from the battlefield." =>
      "Ha desaparecido la extraña sensación que se percibía en el terreno de combate.",
    "The battlefield returned to normal." => "El terreno de combate ha vuelto a la normalidad."
  }

  # Estas llevan delante el color de quien habla (\b chico, \r chica)
  { "You don't have enough Pokémon in your party that can participate..." =>
      "No tienes suficientes Pokémon en el equipo que puedan participar...",
    "Come back when you have enough Pokémon to battle with." =>
      "Vuelve cuando tengas suficientes Pokémon para combatir.",
    "Huh? Changed your mind?" => "¿Eh? ¿Has cambiado de idea?",
    "Come back when you have the right Pokéméon you want to battle with." =>
      "Vuelve cuando sepas con qué Pokémon quieres combatir."
  }.each { |en, es| ["", "\\b", "\\r"].each { |c| LISTA[c + en] = c + es } }

  RIVAL = /\A[Ee]l (.+ (?:rival|salvaje|enemigo|aliado))\z/m

  module_function

  # Arregla "de el X rival" -> "del X rival", "a el" -> "al", "del el" -> "del"
  # y "en el tu equipo" -> "en tu equipo". Solo mira los nombres que pone el
  # combate, así que "de El Escorial" se queda como está.
  def articulos(args)
    (1...args.length).each do |i|
      a = args[i]
      next if !a.is_a?(String) || !a.start_with?("el ", "El ", "tu equipo", "Tu equipo")
      m = "\\{#{i}\\}"
      if a =~ RIVAL
        nombre = $1
        toca = false
        t = args[0].gsub(/\b([Dd]el|[Aa]l|[Ee]l|[Dd]e|[Aa]) #{m}(?: (?:rival|enemigo|salvaje|aliado)\b)?/) do
          toca = true
          art = $1
          art += "l" if art =~ /\A(?:[Dd]e|[Aa])\z/
          "#{art} {#{i}}"
        end
        next if !toca
        # si el mismo nombre sale dos veces, solo se le quita el artículo donde toca
        t = t.gsub(/\b([Dd]el|[Aa]l|[Ee]l) #{m}/) { "#{$1} #{nombre}" }
        args[0] = t
      elsif a =~ /\A[Tt]u equipo\z/
        args[0] = args[0].gsub(/\b([Dd]el|[Aa]l|[Ee]l) #{m}/) do
          { "del" => "de ", "Del" => "De ", "al" => "a ", "Al" => "A " }[$1].to_s + "tu equipo"
        end
      end
    end
    args
  end
end

unless Object.private_method_defined?(:escorial_textos_intl) || Object.method_defined?(:escorial_textos_intl)
  alias escorial_textos_intl _INTL
end

def _INTL(*arg)
  es = EscorialTextos::LISTA[arg[0]]
  arg[0] = es if es
  EscorialTextos.articulos(arg) if arg.length > 1 && arg[0].is_a?(String)
  escorial_textos_intl(*arg)
end
