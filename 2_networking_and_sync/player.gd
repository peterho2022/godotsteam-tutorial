extends CharacterBody2D

func _ready() -> void:
	set_multiplayer_authority(name.to_int())
	$Label.text = "Player: " + name
	
	if is_multiplayer_authority():
		$Sprite2D.modulate = Color.GREEN
		
func _physics_process(delta: float) -> void:
	if is_multiplayer_authority():
		var dir = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		velocity = dir * 300
		move_and_slide()
