extends Node2D

@export var player_scene: PackedScene
@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner

# 記錄已經成功載入場景的玩家 ID
var loaded_players = []

func _ready() -> void:
	# 註冊可生成的場景給 MultiplayerSpawner
	multiplayer_spawner.add_spawnable_scene(player_scene.resource_path)
	
	if multiplayer.is_server():
		print("我是房主，等待所有玩家載入場景...")
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		
		# 房主自己也宣告載入完成
		player_loaded.rpc_id(1, multiplayer.get_unique_id())
	else:
		# Client 告訴房主自己已經載入完成
		player_loaded.rpc_id(1, multiplayer.get_unique_id())

@rpc("any_peer", "call_local", "reliable")
func player_loaded(id: int):
	# 這個 RPC 只有房主會收到並處理 (因為 rpc_id(1, ...))
	if multiplayer.is_server():
		print("玩家 %s 已經進入場景" % id)
		if not id in loaded_players:
			loaded_players.append(id)
		
		check_all_players_loaded()

func check_all_players_loaded():
	if not multiplayer.is_server():
		return
	
	# 預期人數 = 目前連線中的對手 + 房主自己(1)
	var expected_players = multiplayer.get_peers().size() + 1
	
	# 全部都在的話就開始生成
	if loaded_players.size() == expected_players:
		print("所有人載入完成！開始生成角色...")
		for peer_id in loaded_players:
			# 確保還沒被生成過 (中途不要重複生成)
			if not has_node(str(peer_id)):
				_on_peer_connected(peer_id)
		
		# 處理後續中途加入的玩家
		if not multiplayer.peer_connected.is_connected(_on_peer_connected):
			multiplayer.peer_connected.connect(_on_peer_connected)

# 當有人連線時觸發 (或中途加入)
func _on_peer_connected(id: int):
	print("生成玩家 ID: ", id)
	var player = player_scene.instantiate()
	
	# 將節點名稱設為 ID
	# 這樣 Player.gd 裡的 set_multiplayer_authority(name.to_int()) 才會生效
	player.name = str(id)
	
	# 設定一個隨機位置避免重疊 (X: 100~800, Y: 300)
	player.position = Vector2(randf_range(100, 800), 300)
	
	# 將玩家加入場景
	# 因為 MultiplayerSpawner 的 Spawn Path 預設是 "." (根節點)，所以直接 add_child 即可
	add_child(player)

# 當有人斷線時觸發
func _on_peer_disconnected(id: int):
	print("玩家斷線 ID: ", id)
	# 找到對應 ID 的節點並刪除
	# Server 刪除後，Spawner 會自動同步刪除 Client 端對應的節點
	if has_node(str(id)):
		get_node(str(id)).queue_free()
		
	# 如果還在等待所有人載入的階段，斷線了就踢出陣列，否則可能會永遠等不到
	if id in loaded_players:
		loaded_players.erase(id)
		check_all_players_loaded()
