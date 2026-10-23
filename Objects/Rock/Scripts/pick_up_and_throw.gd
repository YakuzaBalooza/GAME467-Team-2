class_name Rock extends RigidBody2D

@export var item_name: String = "Rock"
@export var throw_speed: float = 900.0
@export var max_pickup_distance: float = 1000.0 

@export_group("Physics Tuning")
@export var friction_val: float = 1.0
@export var bounce_val: float = 0.0
@export var angular_damp_val: float = 8.0
@export var linear_damp_val: float = 1.0
@export var controller_aim_smoothing: float = 15.0

@export_group("Settlement Thresholds")
@export var max_settled_linear_speed: float = 5.0
@export var max_settled_angular_speed: float = 0.2
@export var min_floor_normal_y: float = -0.7 
@export var switch_label: Label

@export_group("Sound")
@export var SfxThrow : AudioStream
@export var SfxGet : AudioStream
@export var SfxHit : AudioStream

var label_tween: Tween
var player_in_range: bool = false
var held: bool = false
var is_aiming: bool = false
var can_be_picked_up: bool = true
var player_ref: Player = null
var last_aim_dir: Vector2 = Vector2.RIGHT
var is_using_controller: bool = false

@onready var orig_layer: int = collision_layer
@onready var orig_mask: int = collision_mask
@onready var trajectory: Line2D = $Trajectory_Line

func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 4
	
	continuous_cd = CCD_MODE_CAST_RAY
	
	angular_damp = angular_damp_val
	linear_damp = linear_damp_val
	
	player_ref = get_tree().get_first_node_in_group("player")
	
	var mat = PhysicsMaterial.new()
	mat.friction = friction_val
	mat.bounce = bounce_val
	physics_material_override = mat 
	
	$Rock_Interactable_Area.body_entered.connect(_on_area_body_entered)
	$Rock_Interactable_Area.body_exited.connect(_on_area_body_exited)
	
	body_entered.connect(func(body):
		if body.name == "Switch":
			player_ref = get_tree().get_first_node_in_group("player")
			_pick_up()
			_flash_switch_label())

func _on_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		player_ref = body
		
		add_collision_exception_with(body)
		
		if not held and can_be_picked_up:
			_pick_up()

func _on_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		if not held:
			_show_player_prompt(false)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		if abs(event.axis_value) > 0.2:
			is_using_controller = true
	elif event is InputEventJoypadButton:
		is_using_controller = true
	elif event is InputEventMouseMotion or event is InputEventMouseButton or event is InputEventKey:
		is_using_controller = false

	if held:
		if event.is_action_pressed("Cancel throw"):
			is_aiming = false
		elif event.is_action_pressed("Throw"):
			is_aiming = true
		elif event.is_action_released("Throw") and is_aiming:
			_throw()

func _show_player_prompt(visible_state: bool) -> void:
	if not is_instance_valid(player_ref):
		return
		
	if player_ref.has_node("Interaction_Prompt_Text"):
		var prompt = player_ref.get_node("Interaction_Prompt_Text")
		prompt.visible = visible_state
		if visible_state:
			prompt.text = "[E] Pick up %s" % item_name

func _pick_up() -> void:
	if not is_instance_valid(player_ref):
		return
		
	held = true
	is_aiming = false
	can_be_picked_up = false
	_show_player_prompt(false)
	
	collision_layer = 0
	collision_mask = 0
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	SfxMgr.play_sound(SfxGet, 0.75, 1.0)

func _physics_process(_delta: float) -> void:
	if held and is_instance_valid(player_ref):
		if player_ref.has_node("Held_Rock_Position"):
			global_position = player_ref.get_node("Held_Rock_Position").global_position
		else:
			global_position = player_ref.global_position + Vector2(0, -50)
	elif not held and is_instance_valid(player_ref):
		if global_position.distance_to(player_ref.global_position) > max_pickup_distance:
			_pick_up()

func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if held or can_be_picked_up:
		return
	
	for i in range(state.get_contact_count()):
		var contact_normal = state.get_contact_local_normal(i)
		
		var is_stable_floor = contact_normal.y < min_floor_normal_y
		var is_not_moving = linear_velocity.length() < max_settled_linear_speed
		var is_not_rolling = abs(angular_velocity) < max_settled_angular_speed
	
		if is_stable_floor and is_not_moving and is_not_rolling:
			can_be_picked_up = true
			if player_in_range:
				_pick_up() 
			break

#mouse cursor kept messing with controller aiming 
func _get_aim_direction(delta: float = 0.016) -> Vector2:
	if is_using_controller:
		var joy_dir = Input.get_vector("Aim Left", "Aim Right", "Aim Up", "Aim Down")
		if joy_dir.length() > 0.2:
			var target_angle = joy_dir.angle()
			last_aim_dir = Vector2.from_angle(lerp_angle(last_aim_dir.angle(), target_angle, controller_aim_smoothing * delta))
		return last_aim_dir
	else:
		var mouse_dir = (get_global_mouse_position() - global_position).normalized()
		if mouse_dir.length() > 0:
			last_aim_dir = mouse_dir
		return last_aim_dir

func _throw() -> void:
	held = false
	is_aiming = false
	can_be_picked_up = false
	
	collision_layer = orig_layer
	collision_mask = orig_mask
	
	var throw_dir: Vector2 = _get_aim_direction()
	linear_velocity = throw_dir * throw_speed
	
	Input.start_joy_vibration(0, 0.5, 0.0, 0.15)
	
	player_ref.do_throw_anim()
	SfxMgr.play_sound(SfxThrow, 0.75, 1.0)

func _process(_delta: float) -> void:
	trajectory.top_level = true
	trajectory.global_position = Vector2.ZERO
	trajectory.clear_points()
	
	if not held or not is_aiming:
		return

	var pos: Vector2 = global_position
	var vel: Vector2 = _get_aim_direction(_delta) * throw_speed
	var gravity: Vector2 = ProjectSettings.get_setting("physics/2d/default_gravity_vector") * ProjectSettings.get_setting("physics/2d/default_gravity") * gravity_scale
	var dt := 1.0 / 60.0

	for i in 60:
		trajectory.add_point(pos)
		vel += gravity * dt
		vel *= clampf(1.0 - linear_damp * dt, 0.0, 1.0)
		pos += vel * dt

func _flash_switch_label() -> void:
	if not switch_label:
		return
		
	if label_tween:
		label_tween.kill()
	switch_label.modulate.a = 1.0
	label_tween = create_tween()
	label_tween.tween_interval(0.5)
	label_tween.tween_property(switch_label, "modulate:a", 0.0, 1.0)
