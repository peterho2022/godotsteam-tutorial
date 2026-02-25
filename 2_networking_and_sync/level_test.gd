extends Node2D

@export var player_scene: PackedScene
@onready var multiplayer_spawner: MultiplayerSpawner = $MultiplayerSpawner

func _ready() -> void:
	# 這可以解決 "Unrecognized UID" 或列表失效的問題
	multiplayer_spawner.add_spawnable_scene(player_scene.resource_path)
	
	# 只有「伺服器 (Host)」負責生成玩家
	# Client 端只要負責接收同步就好
	if multiplayer.is_server():
		print("我是房主，開始初始化玩家...")
		
		# 監聽連線事件 (處理後續加入的人)
		multiplayer.peer_connected.connect(_on_peer_connected)
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		
		# 生成房主自己 (ID: 1)
		_on_peer_connected(1)
		
		# 生成已經在線上的人
		for peer_id in multiplayer.get_peers():
			_on_peer_connected(peer_id)

# 當有人連線時觸發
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
