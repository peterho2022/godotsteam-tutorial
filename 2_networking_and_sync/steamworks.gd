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
	# Steam 的 _response 為 1 代表成功進入大廳
	if _response == 1:
		lobby_id = l_id
		
		# 取得這間房間房主的 Steam ID，以及自己的 Steam ID
		var host_id = Steam.getLobbyOwner(l_id)
		var my_id = Steam.getSteamID()
		
		# 核心判斷：如果大廳的房主「不是我」，代表我是來作客的 Client
		if host_id != my_id:
			print("我是 Client，正在嘗試連接房主 (Steam ID: %s)..." % host_id)
			
			var peer = SteamMultiplayerPeer.new()
			var err = peer.create_client(host_id, 0) # 0 是預設的通訊通道
			
			if err == OK:
				multiplayer.multiplayer_peer = peer
				print("Client：連線請求已發出！")
			else:
				print("Client：建立連線失敗，錯誤碼: ", err)
		else:
			print("我是 Host，不需要建立 Client 連線。")
		
		# 最後才切換到大廳畫面
		_go_to_lobby()
		
func _process(delta: float) -> void:
	if use_steam:
		Steam.run_callbacks()

func _go_to_lobby():
	get_tree().change_scene_to_file("res://2_networking_and_sync/lobby_room.tscn")
