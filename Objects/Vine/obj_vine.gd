class_name Vine extends Node2D

var player_in_vine: Player
var player_attached: bool = false

@onready var climb_audio: AudioStreamPlayer = $ClimbAudio

# Sets up vine collision and player detection.
func _ready() -> void:
	process_physics_priority = 100
	var area: Area2D = $Area2D
	area.collision_mask = 3
	area.body_entered.connect(_on_area_2d_body_entered)
	area.body_exited.connect(_on_area_2d_body_exited)


# Records the player when they enter the vine area.
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Player:
		player_in_vine = body

# Detaches the player and stops climbing audio when they leave.
func _on_area_2d_body_exited(body: Node2D) -> void:
	if body == player_in_vine:
		if player_attached:
			player_in_vine.on_pole = false
		player_attached = false
		Global.player.climb = false
		climb_audio.stop()
		player_in_vine = null

# Attaches the player to the vine and handles climbing movement.
func _physics_process(_delta: float) -> void:
	# Skip climbing logic if no player is inside the vine area.
	if not is_instance_valid(player_in_vine):
		return
	
	# Wait for an up or down input before attaching the player.
	if not player_attached:
		if not Input.is_action_pressed("MoveUp") and not Input.is_action_just_pressed("MoveDown"):
			return
	
		player_attached = true
		Global.player.climb = true
		player_in_vine.on_pole = true
		climb_audio.play()
	
	# Detach and move normally when the player presses left or right.
	var horizontal_direction := Input.get_axis("MoveLeft", "MoveRight")
	if player_attached and horizontal_direction != 0.0:
		player_in_vine.on_pole = false
		player_attached = false
		Global.player.climb = false
		climb_audio.stop()
		player_in_vine.velocity.x = horizontal_direction * player_in_vine.MaxWalkSpeed
		return
	
	# Keep the player aligned with the vine and apply vertical input.
	player_in_vine.global_position.x = to_global(Vector2.ZERO).x
	player_in_vine.velocity.x = 0.0
	var vertical_speed := 0.0
	if Input.is_action_pressed("MoveUp"):
		vertical_speed = -360.0
	elif Input.is_action_pressed("MoveDown"):
		vertical_speed = 360.0
	
	player_in_vine.velocity.y = vertical_speed
	player_in_vine.move_and_slide()
