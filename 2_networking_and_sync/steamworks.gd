extends Node

var lobby_id: int = 0
var use_steam: bool = false

func _init() -> void:
	# Set your game's Steam app ID here
	OS.set_environment("SteamAppId", str(480))
	OS.set_environment("SteamGameId", str(480))

func _ready() -> void:
	if use_steam:
		initialize_steam()
		
func initialize_steam() -> void:
	var initialize_response: Dictionary = Steam.steamInitEx()
	var steam_id = Steam.getSteamID()
	var steam_name = Steam.getPersonaName()
	if initialize_response['status'] > Steam.STEAM_API_INIT_RESULT_OK:
		print("Failed to initialize Steam, shutting down: %s" % initialize_response)
		get_tree().quit()
	Steam.lobby_joined.connect(_on_lobby_joined)

func host_game():
	if use_steam:
		Steam.createLobby(Steam.LOBBY_TYPE_PUBLIC, 4)
	else:
		var peer = ENetMultiplayerPeer.new()
		peer.create_server(12345)
		multiplayer.multiplayer_peer = peer
		_go_to_lobby()

func join_game(steam_lobby_id: int = 0, ip: String = "127.0.0.1"):
	if use_steam:
		Steam.joinLobby(steam_lobby_id)
	else:
		var peer = ENetMultiplayerPeer.new()
		peer.create_client(ip, 12345)
		multiplayer.multiplayer_peer = peer
		_go_to_lobby()

func _on_lobby_created(result: int, l_id: int):
	if result == 1:
		lobby_id = l_id
		Steam.setLobbyData(lobby_id, "name", Steam.getPersonaName())
		Steam.setLobbyData(lobby_id, "game", "Peter's Game")

		# 建立 Steam High-level Peer
		var peer = SteamMultiplayerPeer.new()
		peer.create_host()
		multiplayer.multiplayer_peer = peer
		_go_to_lobby()

func _on_lobby_joined(l_id: int, _permissions: int, _locked: bool, _response: int):
	if _response == 1:
		lobby_id = l_id
		if not multiplayer.is_server():
			var peer = SteamMultiplayerPeer.new()
			var host_id = Steam.getLobbyOwner(l_id)
			peer.create_client(host_id, 0)
			multiplayer.multiplayer_peer = peer
		_go_to_lobby()
		
func _process(delta: float) -> void:
	if use_steam:
		Steam.run_callbacks()

func _go_to_lobby():
	get_tree().change_scene_to_file("res://2_networking_and_sync/lobby_room.tscn")
