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
		player_in_vine.on_pole = true
		player_in_vine.velocity = Vector2.ZERO


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player_in_vine:
		player_in_vine.on_pole = false
		player_in_vine = null


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player_in_vine):
		return

	var direction := Input.get_axis("MoveLeft", "MoveRight")
	if direction:
		player_in_vine.velocity.x = direction * player_in_vine.MaxWalkSpeed
	else:
		player_in_vine.velocity.x = move_toward(
			player_in_vine.velocity.x,
			0.0,
			player_in_vine.DecelRate
		)

	var vertical_speed := 0.0
	if Input.is_action_pressed("Jump"):
		vertical_speed = -180.0
	elif Input.is_action_pressed("MoveDown"):
		vertical_speed = 180.0

	player_in_vine.velocity.y = vertical_speed
	player_in_vine.move_and_slide()
