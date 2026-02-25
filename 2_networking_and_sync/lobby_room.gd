extends CanvasLayer

@onready var member_list = $MemberList
@onready var title_label = $LobbyTitle
@onready var start_button = $StartButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_button_pressed)
	#leave_button.pressed.connect(_on_leave_button_pressed)
	
	# Steam 模式下的成員變動訊號
	if Steamworks.use_steam:
		Steam.lobby_chat_update.connect(_on_lobby_chat_update)
	
	# Godot 原生訊號 (本地測試 & Steam Peer 都通用)
	multiplayer.peer_connected.connect(_on_network_changed)
	multiplayer.peer_disconnected.connect(_on_network_changed)
	
	_update_lobby_display()

# --- 訊號處理區 ---

func _on_network_changed(_id = 0):
	# 當有人連線或斷線時更新介面
	_update_lobby_display()

func _on_lobby_chat_update(_lobby_id, _changed_id, _making_change_id, _chat_state):
	# 當 Steam 大廳有人進出時更新介面
	_update_lobby_display()

func _update_lobby_display():
	# 更新標題
	if Steamworks.use_steam:
		var lobby_name = Steam.getLobbyData(Steamworks.lobby_id, "name")
		title_label.text = "Steam 大廳: " + str(lobby_name)
	else:
		title_label.text = "本地測試模式"
	
	# 更新成員名單
	_update_member_list()
	
	# 檢查是否為房主 (決定是否顯示開始按鈕)
	# multiplayer.is_server() 在本地 Host 和 Steam Host 都會回傳 true
	start_button.visible = multiplayer.is_server()

func _update_member_list():
	# 清空舊名單
	for child in member_list.get_children():
		child.queue_free()
	
	if Steamworks.use_steam:
		# 從 Steam API 抓取
		var members = Steam.getNumLobbyMembers(Steamworks.lobby_id)
		for i in range(members):
			var steam_id = Steam.getLobbyMemberByIndex(Steamworks.lobby_id, i)
			var member_name = Steam.getFriendPersonaName(steam_id)
			
			# 如果是自己，確保名字正確顯示
			if steam_id == Steam.getSteamID():
				member_name = Steam.getPersonaName()
				
			_add_member_label(member_name)
	else:
		# 從 High-Level Peer 抓取
		# 顯示自己
		_add_member_label("我 (ID: %d)" % multiplayer.get_unique_id())
		
		# 顯示其他連線者
		for peer_id in multiplayer.get_peers():
			_add_member_label("隊友 (ID: %d)" % peer_id)

func _add_member_label(text_content: String):
	var label = Label.new()
	label.text = " " + text_content
	member_list.add_child(label)

# --- [關鍵] 遊戲開始與場景同步 ---

func _on_start_button_pressed():
	# 使用 rpc 呼叫 start_game 函式
	rpc("start_game")

@rpc("any_peer", "call_local", "reliable")
func start_game():
	print("收到開始指令，正在進入遊戲世界...")
	get_tree().change_scene_to_file("res://2_networking_and_sync/LevelTest.tscn")
