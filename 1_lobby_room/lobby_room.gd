extends CanvasLayer
@onready var lobby_list_container: VBoxContainer = $LobbyListContainer
@onready var refresh_button: Button = $RefreshButton
@onready var create_lobby_button: Button = $CreateLobbyButton

func _ready() -> void:
	# 初始化 Steam (建議在專案啟動時就全域執行，但寫在這裡方便教學演示)
	# 設定 App ID，480 是開發用的 Spacewar
	OS.set_environment("SteamAppId", str(480))
	OS.set_environment("SteamGameId", str(480))
	var initialize_response: Dictionary = Steam.steamInitEx()
	
	Steam.lobby_match_list.connect(_on_lobby_match_list)
	Steam.lobby_created.connect(_on_lobby_created)
	
	refresh_button.pressed.connect(_find_lobbies)
	create_lobby_button.pressed.connect(_create_lobby)

func _process(_delta: float) -> void:
	Steam.run_callbacks()

func _find_lobbies():
	for child in lobby_list_container.get_children():
		child.queue_free()
	
	Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	Steam.addRequestLobbyListStringFilter("game", "Peter's Game", Steam.LOBBY_COMPARISON_EQUAL)
	Steam.requestLobbyList()

func _on_lobby_match_list(lobbies: Array):
	for lobby_id in lobbies:
		var lobby_name = Steam.getLobbyData(lobby_id, "name")
		var btn = Button.new()
		btn.text = "房間: %s" % lobby_name
		btn.pressed.connect(Steam.joinLobby.bind(lobby_id))
		lobby_list_container.add_child(btn)

func _create_lobby():
	Steam.createLobby(Steam.LOBBY_TYPE_PUBLIC, 4)

func _on_lobby_created(connect_result: int, lobby_id: int):
	if connect_result == 1:
		Steam.setLobbyData(lobby_id, "name", Steam.getPersonaName())
		Steam.setLobbyData(lobby_id, "game", "Peter's Game")
	
