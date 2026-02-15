extends Node2D

func _ready() -> void:
	initialize_steam()

func initialize_steam() -> void:
	# 設定 App ID，480 是開發用的 Spacewar
	OS.set_environment("SteamAppId", str(480))
	OS.set_environment("SteamGameId", str(480))
	
	# 嘗試初始化 Steam API
	var initialize_response: Dictionary = Steam.steamInitEx()
	print("Steam 初始化回應: %s" % initialize_response)
	
	# 確認成功後，再讀取並印出玩家資料
	var steam_id = Steam.getSteamID()
	var steam_name = Steam.getPersonaName()
	
	print("Steam 登入成功！")
	print("玩家 ID: ", steam_id)
	print("玩家名稱: ", steam_name)
	if initialize_response['status'] > Steam.STEAM_API_INIT_RESULT_OK:
		print("Failed to initialize Steam, shutting down: %s" % initialize_response)
