module VMS
  # Toggle to display or hide player messages. (Set to false to disable)
  SHOW_PLAYER_MESSAGES = true

  # ===========
  # Errors
  # ===========
  # Message displayed when the server is inactive.
  SERVER_INACTIVE_MESSAGE = _INTL("Parece que el servidor no está activo...")
  # Message displayed when the player is not connected to the server.
  NOT_CONNECTED_MESSAGE = _INTL("Ahora mismo no estás conectado al servidor.")
  # Message displayed when the server is using a different game.
  DIFFERENT_GAME_MESSAGE = _INTL("El servidor al que intentas conectarte parece ser de otro juego...")
  # Message displayed when the server is using a different version.
  DIFFERENT_VERSION_MESSAGE = _INTL("El servidor al que intentas conectarte tiene otra versión del juego. ¡Actualizad los dos!")
  # Message displayed for a connection issue.
  CONNECTION_ISSUE_MESSAGE = _INTL("Parece que hay un problema de conexión...\\wtnp[20]")
  # Basic error message.
  BASIC_ERROR_MESSAGE = _INTL("Se ha producido un error.")

  # ===========
  # General
  # ===========
  # Message displayed when disconnected from the server. (Set to "" to disable)
  DISCONNECTED_MESSAGE = _INTL("Te has desconectado.")
  # Message displayed upon server disconnection.
  SERVER_DISCONNECT_MESSAGE = _INTL("El servidor te ha desconectado...")
  # Message displayed when attempting to connect to a full cluster.
  CLUSTER_FULL_MESSAGE = _INTL("La sala a la que intentas entrar está llena...")
  # Message displayed when asking for confirmation to disconnect from the server.
  DISCONNECT_CONFIRMATION_MESSAGE = _INTL("¿Seguro que quieres desconectarte?")

  # ===========
  # Interaction
  # ===========
  # Message displayed when another player wants to interact. {1} is the name of the player initiating the interaction.
  INTERACT_MESSAGE = _INTL("¡{1} quiere hablar contigo!\\wtnp[20]")
  # Message displayed when waiting for the player to say something during interaction. {1} is the name of the player waiting.
  INTERACTION_WAITING_FOR_YOU_MESSAGE = _INTL("{1} espera pacientemente a que digas algo...")
  # Message displayed during interaction, prompting for a choice.
  INTERACTION_CHOICE = _INTL("¿Qué quieres hacer?")
  # Message displayed when waiting for the player to say something during interaction. {1} is the name of the player waiting.
  INTERACTION_WAIT_MESSAGE = _INTL("Esperando a que {1} diga algo...")
  # Message displayed when waiting for the player to respond during interaction. {1} is the name of the player waiting.
  INTERACTION_WAIT_RESPONSE_MESSAGE = _INTL("Esperando la respuesta de {1}...")
  # Message displayed when waiting for the player to start talking during interaction. {1} is the name of the player waiting.
  INTERACTION_WAIT_SWITCH_MESSAGE = _INTL("Esperando a que {1} empiece a hablar...")
  # Message displayed when the other player wants to trade during interaction. {1} is the name of the other player.
  INTERACTION_TRADE_MESSAGE = _INTL("{1} quiere intercambiar contigo. \\wt[10]¿Aceptas?")
  # Message displayed when the other player wants to battle during interaction. {1} is the name of the other player, {2} is the battle type.
  INTERACTION_BATTLE_MESSAGE = _INTL("{1} quiere tener un {2} contigo. \\wt[10]¿Aceptas?", "{1}", "{2}")
  # Message displayed when selecting a battle type.
  SELECT_BATTLE_TYPE_MESSAGE = _INTL("Elige el tipo de combate:")
  # Battle type names.
  BATTLE_TYPE_SINGLE = _INTL("Combate individual")
  BATTLE_TYPE_DOUBLE = _INTL("Combate doble")
  # Message displayed when selecting a party size.
  SELECT_PARTY_SIZE_MESSAGE = _INTL("¿Con cuántos Pokémon queréis luchar?")
  # Party size options.
  PARTY_SIZE_3 = _INTL("3 Pokémon")
  PARTY_SIZE_4 = _INTL("4 Pokémon")
  PARTY_SIZE_6 = _INTL("6 Pokémon")
  # Message displayed when a player doesn't have enough Pokémon for the selected size.
  NOT_ENOUGH_POKEMON_MESSAGE = _INTL("Uno de los dos no tiene suficientes Pokémon para este combate.")

  # ===========
  # Interaction (Errors)
  # ===========
  # Message displayed when the interaction is canceled. {1} is the name of the player canceling the interaction.
  INTERACTION_CANCEL_MESSAGE = _INTL("{1} ya no quiere hablar contigo. Qué pena...")
  # Message shown when attempting to interact with someone already interacting with another player. {1} represents the name of the player you are trying to interact with.
  ALREADY_INTERACTING_MESSAGE = _INTL("{1} ya está hablando con otra persona.")
  # Message displayed when the other player is busy. {1} is the name of the other player.
  INTERACTION_BUSY_MESSAGE = _INTL("{1} está ocupado ahora mismo.")
  # Tag appended to a player's name tag while they are busy.
  INTERACTION_BUSY_TAG = _INTL("(Ocupado)")
  # Message displayed when a player is engaged in a battle. {1} is the name of the other player.
  IN_A_BATTLE_MESSAGE = _INTL("{1} está en un combate.")
  # Message displayed when a player is engaged in a trade. {1} is the name of the other player.
  IN_A_TRADE_MESSAGE = _INTL("{1} está en un intercambio.")
  # Message displayed when a player disconnects during an interaction. {1} is the name of the player who disconnected.
  PLAYER_DISCONNECT_MESSAGE = _INTL("{1} se ha desconectado...")
  # Message displayed when a player does not respond. {1} is the name of the player who did not respond.
  PLAYER_NO_RESPONSE_MESSAGE = _INTL("{1} no ha respondido.")
  # Message displayed when you or the other player are not able to battle.
  INTERACTION_NO_BATTLE_MESSAGE = _INTL("Tú o el otro jugador no podéis combatir.")

  # ===========
  # Trading
  # ===========
  # Message displayed when the player has no tradable Pokémon.
  NO_TRADABLE_MESSAGE = _INTL("No tienes ningún Pokémon que se pueda intercambiar.")
  # Message displayed when the trade is canceled by the other player. {1} is the name of the player canceling the trade.
  TRADE_CANCEL_MESSAGE = _INTL("{1} ha decidido no intercambiar. Qué pena...")
  # Message displayed when the other player has no tradable Pokémon. {1} is the name of the other player.
  OTHER_NO_TRADABLE_MESSAGE = _INTL("{1} no tiene Pokémon que se puedan intercambiar.")
  # Message displayed when waiting for the other player to confirm a trade. {1} is the name of the player waiting.
  TRADE_WAIT_CONFIRM_MESSAGE = _INTL("Esperando a que {1} elija un Pokémon...")
  # Message displayed when confirming a trade. {1} is the name of the Pokémon you are offering, and {2} is the name of the Pokémon the other player is offering.
  TRADE_CONFIRMATION_MESSAGE = _INTL("¿Seguro que quieres cambiar a {1} por {2}?")
  # Message displayed when waiting for the other player to accept a trade. {1} is the name of the player waiting.
  TRADE_WAIT_ACCEPT_MESSAGE = _INTL("Esperando a que {1} acepte.")

  # ===========
  # Gifting
  # ===========
  # Message displayed when a player is engaged in a gift exchange. {1} is the name of the other player.
  IN_A_GIFT_MESSAGE = _INTL("{1} está intercambiando un regalo.")
  # Message displayed when choosing what type of gift to give.
  GIFT_TYPE_CHOICE = _INTL("¿Qué quieres regalar?")
  # Message displayed when choosing how many of an item to gift. {1} is the name of the item.
  GIFT_ITEM_QUANTITY_MESSAGE = _INTL("¿Cuántos {1} quieres dar?")
  # Message displayed when choosing how much money to gift.
  GIFT_MONEY_AMOUNT_MESSAGE = _INTL("¿Cuánto dinero quieres dar?")
  # Message displayed when the player has no money to gift.
  NO_GIFTABLE_MONEY_MESSAGE = _INTL("No tienes dinero para dar.")
  # Message displayed when the other player offers a gift. {1} is the name of the other player, {2} is a description of the gift.
  GIFT_OFFER_MESSAGE = _INTL("{1} quiere darte {2}. ¿Aceptas?")
  # Message displayed when the receiving player's Bag is full.
  GIFT_BAG_FULL_MESSAGE = _INTL("No te cabe en la Mochila.")
  # Message displayed when the sending player no longer has enough of what they offered to give.
  GIFT_INSUFFICIENT_MESSAGE = _INTL("Ya no tienes suficiente para dar.")
  # Message displayed to the sender when a gift is successfully given. {1} is a description of the gift, {2} is the name of the recipient.
  GIFT_SENT_MESSAGE = _INTL("Le has dado {1} a {2}.\\wtnp[30]")
  # Message displayed to the recipient when a gift is successfully received. {1} is a description of the gift, {2} is the name of the sender.
  GIFT_RECEIVED_MESSAGE = _INTL("¡{2} te ha dado {1}!\\wtnp[30]")

  # ===========
  # Swap
  # ===========
  # Message displayed when initiating a swap during interaction. {1} is the name of the player being swapped to.
  SWAP_INITIATION_MESSAGE = _INTL("¡Vas a hablar con {1}!\\wtnp[20]")
  # Message displayed when the other player wants you to talk to them during interaction. {1} is the name of the other player.
  INTERACTION_SWAP_MESSAGE = _INTL("{1} quiere que le hables tú.\\wtnp[20]")

  # ===========
  # Menu
  # ===========
  # Message displayed for menu choices.
  MENU_CHOICES_MESSAGE = _INTL("¿Qué quieres hacer?")
  # Message displayed when entering a cluster ID in the menu.
  MENU_ENTER_CLUSTER_ID_MESSAGE = _INTL("Escribe el número de sala:")
  # Message displayed for an invalid cluster ID in the menu.
  MENU_INVALID_CLUSTER_MESSAGE = _INTL("Número de sala no válido.")
  # Message displayed when a cluster is not found, and a new one is created instead.
  MENU_CLUSTER_NOT_FOUND_MESSAGE = _INTL("No existe esa sala; se creará una nueva.")
  # Message displayed when no clusters are available.
  NO_CLUSTERS_AVAILABLE_MESSAGE = _INTL("No hay salas disponibles. ¿Crear una nueva?")
  # Message displayed when selecting a cluster to join.
  SELECT_CLUSTER_MESSAGE = _INTL("Elige una sala:")

  # ===========
  # Multi Battle
  # ===========
  # Title shown above the lobby browser list.
  MB_MENU_TITLE = _INTL("Salas de combate múltiple")
  # Label for the "create new lobby" option.
  MB_CREATE_LOBBY_OPTION = _INTL("Crear sala nueva")
  # Shown when no lobbies exist; asks if the player wants to create one.
  MB_NO_LOBBIES_MESSAGE = _INTL("No hay salas de combate múltiple. ¿Crear una?")
  # Prompt asking the player to choose a team.
  MB_SELECT_TEAM_MESSAGE = _INTL("Elige tu equipo:")
  # Team and slot label options.
  MB_TEAM_0_SLOT_0 = _INTL("Equipo 1 (puesto A)")
  MB_TEAM_0_SLOT_1 = _INTL("Equipo 1 (puesto B)")
  MB_TEAM_1_SLOT_0 = _INTL("Equipo 2 (puesto A)")
  MB_TEAM_1_SLOT_1 = _INTL("Equipo 2 (puesto B)")
  # Shown when the chosen lobby is already full.
  MB_LOBBY_FULL_MESSAGE = _INTL("Esa sala ya está llena.")
  # Shown when the lobby wait times out.
  MB_LOBBY_TIMEOUT_MESSAGE = _INTL("Se acabó el tiempo de la sala.")
  # Shown while waiting for all players to ready up.
  MB_READY_WAIT_MESSAGE = _INTL("Esperando a que todos estén listos...")
  # Shown while waiting for all players to select their Pokémon.
  MB_SELECTION_WAIT_MESSAGE = _INTL("Esperando a que todos elijan Pokémon...")
  # Shown when auto-reassigned to a different slot. {1} is the new slot label.
  MB_SLOT_CONFLICT_MESSAGE = _INTL("Puesto ocupado; te han movido a {1}.")
  # Shown when a player disconnects mid-battle. {1} is their name.
  MB_DISCONNECT_BATTLE_MESSAGE = _INTL("{1} se ha desconectado. El combate ha terminado.")
  # Shown to indicate that you must already be connected to use Multi Battle.
  MB_NOT_CONNECTED_MESSAGE = _INTL("Tienes que estar conectado para el combate múltiple.")
  # Prompt asking the player to confirm they are ready.
  MB_READY_CONFIRM_MESSAGE = _INTL("¿Listo para combatir?")
  # Shown when a player has no eligible Pokémon for the multibattle.
  MB_NO_ELIGIBLE_POKEMON = _INTL("No tienes suficientes Pokémon en condiciones de luchar.")

  # ===========
  # Matchmaking
  # ===========
  # Shown when trying to use matchmaking while not connected.
  MM_NOT_CONNECTED_MESSAGE = _INTL("Tienes que estar conectado para buscar rival.")
  # Shown while searching for a battle matchmaking opponent.
  MM_QUEUE_WAIT_MESSAGE = _INTL("Buscando rival...")
  # Shown while searching for a trade matchmaking partner.
  MM_TRADE_QUEUE_WAIT_MESSAGE = _INTL("Buscando con quién intercambiar...")
  # Shown when the matchmaking queue times out without finding a match.
  MM_QUEUE_TIMEOUT_MESSAGE = _INTL("No se ha encontrado a nadie a tiempo.")
  # Shown when the player cancels matchmaking manually.
  MM_QUEUE_CANCELLED_MESSAGE = _INTL("Has salido de la búsqueda.")
  # Shown once a match is found and mutually confirmed. {1} is the opponent/partner's name.
  MM_MATCH_FOUND_MESSAGE = _INTL("¡Emparejado con {1}!")

  # ===========
  # Chat
  # ===========
  # Prompt shown in the text-entry box when composing a chat message.
  CHAT_INPUT_PROMPT = _INTL("Escribe tu mensaje:")

  # ===========
  # GTS
  # ===========
  # Shown when trying to use the GTS while not connected.
  GTS_NOT_CONNECTED_MESSAGE = _INTL("Tienes que estar conectado para usar la GTS.")
  # Shown when the GTS is disabled, or its listings file failed to load
  # server-side (so all GTS operations are being refused).
  GTS_UNAVAILABLE_MESSAGE = _INTL("La GTS no está disponible ahora mismo.")
  # Title/prompt shown for the main GTS menu.
  GTS_MENU_TITLE = _INTL("¡Bienvenido a la GTS! ¿Qué quieres hacer?")
  # Main GTS menu option labels.
  GTS_MENU_BROWSE = _INTL("Ver ofertas")
  GTS_MENU_LIST_POKEMON = _INTL("Ofrecer un Pokémon")
  GTS_MENU_LIST_ITEM = _INTL("Ofrecer un objeto")
  GTS_MENU_MY_LISTINGS = _INTL("Mis ofertas y cobros")
  # Shown above the browse list.
  GTS_BROWSE_TITLE = _INTL("Elige una oferta, o Cancelar para volver:")
  # Shown when there are no active listings to browse.
  GTS_BROWSE_EMPTY_MESSAGE = _INTL("Ahora mismo no hay ofertas en la GTS.")
  # Shown for a single listing's details, alongside the View Summary/
  # Claim-or-Take-Back/Back choice menu. {1} is the summary, {2} is the
  # seller's name, {3} is the price.
  GTS_LISTING_DETAILS_MESSAGE = _INTL("{1}\\nVendedor: {2}\\nPrecio: ${3}", "{1}", "{2}", "{3}")
  # Listing-details menu option labels.
  GTS_MENU_VIEW_SUMMARY = _INTL("Ver datos del Pokémon")
  GTS_MENU_TAKE_BACK = _INTL("Retirar")
  GTS_MENU_CLAIM = _INTL("Comprar")
  # Shown to confirm claiming someone else's listing. {1} is the summary,
  # {2} is the price.
  GTS_CLAIM_CONFIRM_MESSAGE = _INTL("¿Comprar {1} por ${2}?", "{1}", "{2}")
  # Shown when choosing which Pokémon to list.
  GTS_CHOOSE_POKEMON_MESSAGE = _INTL("Elige un Pokémon para ofrecer en la GTS.")
  # Shown when the player has no listable Pokémon (would empty their party).
  GTS_NO_LISTABLE_POKEMON_MESSAGE = _INTL("No te quedaría ningún otro Pokémon sano en el equipo.")
  # Shown when choosing which item to list.
  GTS_CHOOSE_ITEM_MESSAGE = _INTL("Elige un objeto para ofrecer en la GTS.")
  # Shown when the player has no listable items.
  GTS_NO_LISTABLE_ITEMS_MESSAGE = _INTL("No tienes objetos que ofrecer.")
  # Shown when choosing how many of an item to list. {1} is the item's name.
  GTS_ITEM_QUANTITY_MESSAGE = _INTL("¿Cuántos {1} quieres ofrecer?")
  # Shown when choosing a price for a new listing.
  GTS_PRICE_MESSAGE = _INTL("¿A qué precio lo pones?")
  # Shown to confirm a new listing before it's sent to the server. {1} is
  # the summary, {2} is the price.
  GTS_CONFIRM_LISTING_MESSAGE = _INTL("¿Ofrecer {1} por ${2}?", "{1}", "{2}")
  # Shown when a listing is created successfully.
  GTS_CREATE_SUCCESS_MESSAGE = _INTL("Tu oferta ya está en la GTS.")
  # Shown when a listing fails to be created. {1} is the server's reason.
  GTS_CREATE_FAILURE_MESSAGE = _INTL("No se ha podido publicar la oferta: {1}")
  # Shown when the player has reached the maximum number of active listings.
  GTS_MAX_LISTINGS_MESSAGE = _INTL("Ya tienes el máximo de ofertas activas en la GTS.")
  # Shown when a listing is claimed successfully.
  GTS_CLAIM_SUCCESS_MESSAGE = _INTL("¡Compra realizada!")
  # Shown when a claim fails because someone else claimed it first.
  GTS_CLAIM_UNAVAILABLE_MESSAGE = _INTL("Esa oferta ya no está disponible; puede que otro la haya comprado.")
  # Shown when a claim fails for another reason. {1} is the server's reason.
  GTS_CLAIM_FAILURE_MESSAGE = _INTL("No se ha podido comprar: {1}")
  # Shown when the player can't afford the listing they're trying to claim.
  GTS_CANT_AFFORD_MESSAGE = _INTL("No tienes dinero suficiente.")
  # Shown when the player's Bag has no room for a claimed item.
  GTS_BAG_FULL_MESSAGE = _INTL("No te cabe en la Mochila.")
  # Shown when the player's party is full and can't receive a claimed/
  # cancelled Pokémon.
  GTS_PARTY_FULL_MESSAGE = _INTL("Tu equipo está completo.")
  # Title shown above the "My Listings" browser.
  GTS_MY_LISTINGS_TITLE = _INTL("Elige una de tus ofertas:")
  # Shown when the player has no listings of their own.
  GTS_MY_LISTINGS_EMPTY_MESSAGE = _INTL("No tienes ofertas en la GTS.")
  # Status labels shown next to each of the player's own listings.
  GTS_STATUS_ACTIVE = _INTL("Activa")
  GTS_STATUS_SOLD = _INTL("Vendida; cobro pendiente")
  GTS_STATUS_COLLECTED = _INTL("Cobrada")
  # Shown for one of the player's own active listings, asking to cancel it.
  GTS_CANCEL_CONFIRM_MESSAGE = _INTL("¿Retirar la oferta y recuperar {1}?", "{1}")
  # Shown for one of the player's own sold listings, asking to collect payment.
  GTS_COLLECT_CONFIRM_MESSAGE = _INTL("¿Cobrar ${1} por esta oferta?", "{1}")
  # Shown when payment is collected successfully. {1} is the amount.
  GTS_COLLECT_SUCCESS_MESSAGE = _INTL("Has cobrado ${1}.", "{1}")
  # Shown when collecting payment fails. {1} is the server's reason.
  GTS_COLLECT_FAILURE_MESSAGE = _INTL("No se ha podido cobrar: {1}")
  # Shown when a listing is cancelled successfully.
  GTS_CANCEL_SUCCESS_MESSAGE = _INTL("Has retirado la oferta y te la han devuelto.")
  # Shown when cancelling a listing fails. {1} is the server's reason.
  GTS_CANCEL_FAILURE_MESSAGE = _INTL("No se ha podido retirar la oferta: {1}")
end
