extends CanvasLayer

@onready var lobby_list_container: VBoxContainer = $LobbyListContainer
@onready var refresh_button: Button = $RefreshButton
@onready var create_lobby_button: Button = $CreateLobbyButton

func _ready() -> void:
	if Steamworks.use_steam:
		Steam.lobby_match_list.connect(_on_lobby_match_list)
		refresh_button.pressed.connect(_find_lobbies)
		create_lobby_button.pressed.connect(Steamworks.host_game)
	else:
		refresh_button.text = "本地加入"
		refresh_button.pressed.connect(func(): Steamworks.join_game())
		create_lobby_button.pressed.connect(Steamworks.host_game)
			
func _find_lobbies():
	for child in lobby_list_container.get_children():
		child.queue_free()
	
	Steam.addRequestLobbyListDistanceFilter(Steam.LOBBY_DISTANCE_FILTER_WORLDWIDE)
	Steam.addRequestLobbyListStringFilter("game", "Peter's Game", Steam.LOBBY_COMPARISON_EQUAL)
	Steam.requestLobbyList()

func _on_lobby_match_list(lobbies: Array):
	for l_id in lobbies:
		var lobby_name = Steam.getLobbyData(l_id, "name")
		var btn = Button.new()
		btn.text = "房間: %s" % lobby_name
		btn.pressed.connect(func(): Steamworks.join_game(l_id))
		lobby_list_container.add_child(btn)
