extends Node2D

var player_in_vine: Player

func _ready() -> void:
	process_physics_priority = 100
	var area: Area2D = $Area2D
	area.collision_mask = 3
	area.body_entered.connect(_on_area_2d_body_entered)
	area.body_exited.connect(_on_area_2d_body_exited)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_vine = body


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player_in_vine:
		player_in_vine = null


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player_in_vine):
		return

	if Input.is_action_pressed("Jump"):
		player_in_vine.velocity.y = -180.0
	elif Input.is_action_pressed("MoveDown"):
		player_in_vine.velocity.y = 180.0
	else:
		player_in_vine.velocity.y = 0.0
