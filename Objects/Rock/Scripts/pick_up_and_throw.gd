class_name Rock extends RigidBody2D

@export var item_name: String = "Rock"
@export var throw_speed: float = 1300.0
@export_range(200.0, 3000.0, 50.0) var max_pickup_distance: float = 1000.0 

@export var growth_sub : float = 0.2

@export_group("Physics Tuning")
@export_range(0.1, 5.0, 0.1) var friction_val: float = 1.0
@export_range(0.0, 1.0, 0.05) var bounce_val: float = 0.0
@export_range(1.0, 30.0, 1.0) var angular_damp_val: float = 8.0
@export_range(0.0, 10.0, 0.1) var linear_damp_val: float = 1.0
@export_range(1.0, 50.0, 1.0) var controller_aim_smoothing: float = 15.0
@export_range(0.5, 5.0, 0.1) var gravity_scale_val: float = 2.2
@export_range(1.0, 5.0, 0.1) var fall_gravity_multiplier: float = 1.8
@export_range(0.0, 1.0, 0.05) var initial_gravity_mult: float = 0.25
@export_range(0.0, 1.0, 0.05) var gravity_ramp_time: float = 0.35
@export var increase_throw_distance_with_mouse: bool = false
@export_range(0.0, 1000.0, 25.0) var min_aim_distance: float = 400.0
@export_range(100.0, 1000.0, 25.0) var max_aim_distance: float = 500.0
@export_range(0.1, 1.0, 0.05) var min_throw_power_mult: float = 0.3
@export_range(1.0, 2.5, 0.05) var max_throw_power_mult: float = 1.5
@export var aim_line_color: Color = Color(1.0, 1.0, 1.0, 1.0)

@export_group("Settlement Thresholds")
@export_range(1.0, 20.0, 0.5) var max_settled_linear_speed: float = 5.0
@export_range(0.05, 1.0, 0.05) var max_settled_angular_speed: float = 0.2
@export_range(-1.0, 0.0, 0.05) var min_floor_normal_y: float = -0.7 
@export var switch_label: Label

@export_group("Sound")
@export var SfxThrow : AudioStream
@export var SfxGet : AudioStream
@export var SfxHit : AudioStream

@export_group("Tether Rope")
@export_range(16, 40, 2) var tether_points: int = 24
@export_range(200.0, 3000.0, 50.0) var tether_gravity: float = 1400.0
@export_range(0.7, 0.98, 0.01) var tether_damping: float = 0.92
#Controls how stretchy vs. rigid the rope feels by setting how many times per frame the code loops through all 24 segments (tether_points) to pull neighboring points back to their target segment_length
@export_range(4, 20, 1) var tether_stiffness_iterations: int = 12
@export_range(1.0, 2.0, 0.05) var tether_slack_factor: float = 1.18
@export_range(40.0, 300.0, 10.0) var tether_min_length: float = 120.0
@export_range(1.0, 20.0, 0.5) var tether_width: float = 4.5
@export_range(0, 100, 1) var tether_z_index: int = 10
@export var tether_collide_with_world: bool = true
@export_range(10.0, 30.0, 1.0) var tether_collision_margin: float = 14.0
@export var tether_rock_anchor_offset: Vector2 = Vector2(0, -10)
@export_range(0.0, 0.95, 0.05) var tether_surface_friction: float = 0.75
@export var tether_slack_color: Color = Color(0.98, 0.92, 0.78, 1.0)
@export var tether_taut_color: Color = Color(1.0, 0.45, 0.35, 1.0)
@export var tether_shadow_color: Color = Color(0.18, 0.12, 0.08, 0.55)
@export var tether_shadow_offset: Vector2 = Vector2(2.0, 4.0)
@export_range(400.0, 5000.0, 100.0) var recall_speed: float = 1600.0

var label_tween: Tween
var player_in_range: bool = false
var held: bool = false
var is_aiming: bool = false
var can_be_picked_up: bool = true
var player_ref: Player = null
var last_aim_dir: Vector2 = Vector2.RIGHT
var is_using_controller: bool = false
var tether_line: Line2D
var tether_shadow_line: Line2D
var rope_pos: PackedVector2Array = []
var rope_prev_pos: PackedVector2Array = []
var was_tether_active: bool = false
var has_been_collected: bool = false
var is_recalling: bool = false
var flight_timer: float = 0.0

@onready var orig_layer: int = collision_layer
@onready var orig_mask: int = collision_mask
@onready var trajectory: Line2D = $Trajectory_Line

func change_scale() -> void:
	scale = Vector2(1,1) * (1 + (growth_sub * 0.5 * Global.player.rock_growth))

func _ready() -> void:
	#Save reference to self to Global reference
	Global.rock = self
	
	contact_monitor = true
	max_contacts_reported = 4
	
	continuous_cd = CCD_MODE_CAST_RAY
	
	angular_damp = angular_damp_val
	linear_damp = linear_damp_val
	gravity_scale = gravity_scale_val
	
	player_ref = get_tree().get_first_node_in_group("player")
	
	var mat = PhysicsMaterial.new()
	mat.friction = friction_val
	mat.bounce = bounce_val
	physics_material_override = mat 
	
	$Rock_Interactable_Area.body_entered.connect(_on_area_body_entered)
	$Rock_Interactable_Area.body_exited.connect(_on_area_body_exited)
	
	body_entered.connect(func(body):
		gravity_scale = gravity_scale_val
		flight_timer = gravity_ramp_time
		if body.name == "Switch":
			player_ref = get_tree().get_first_node_in_group("player")
			_pick_up()
			_flash_switch_label())
	
	_setup_tether_line()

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

	if event.is_action_pressed("Hide cursor"):
		if Input.mouse_mode == Input.MOUSE_MODE_HIDDEN:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

	if held:
		if event.is_action_pressed("Cancel throw"):
			is_aiming = false
		elif event.is_action_pressed("Throw"):
			is_aiming = true
		elif event.is_action_released("Throw") and is_aiming:
			_throw()
			
	#Lets the player manually reel the rock back in as long as they've picked it up at least once, turning off collisions so it doesn't get stuck on walls on the way back
	if event.is_action_pressed("Recall") and has_been_collected and not held:
		is_recalling = true
		collision_layer = 0
		collision_mask = 0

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
	has_been_collected = true
	is_recalling = false
	is_aiming = false
	can_be_picked_up = false
	_show_player_prompt(false)
	
	collision_layer = 0
	collision_mask = 0
	gravity_scale = gravity_scale_val
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	SfxMgr.play_sound(SfxGet, 0.75, 1.0)

func _physics_process(delta: float) -> void:
	if held and is_instance_valid(player_ref):
		if player_ref.has_node("Held_Rock_Position"):
			global_position = player_ref.get_node("Held_Rock_Position").global_position
		else:
			global_position = player_ref.global_position + Vector2(0, -50)
	elif not held and is_instance_valid(player_ref):
		if not is_recalling:
			flight_timer += delta
			var ramp_t: float = clampf(flight_timer / maxf(gravity_ramp_time, 0.001), 0.0, 1.0)
			gravity_scale = gravity_scale_val * lerpf(initial_gravity_mult, 1.0, ramp_t * ramp_t)
			if linear_velocity.y > 0.0:
				var gravity: Vector2 = ProjectSettings.get_setting("physics/2d/default_gravity_vector") * ProjectSettings.get_setting("physics/2d/default_gravity") * gravity_scale
				linear_velocity += gravity * (fall_gravity_multiplier - 1.0) * delta

		var dist: float = global_position.distance_to(player_ref.global_position)
		
		#Only starts checking max_pickup_distance after the first pickup so the rock can sit in the level ahead of time without auto-recalling to the player
		if has_been_collected and dist > max_pickup_distance and not is_recalling:
			is_recalling = true
			collision_layer = 0
			collision_mask = 0
			
		if is_recalling:
			var target_pos: Vector2 = player_ref.global_position
			if player_ref.has_node("Held_Rock_Position"):
				target_pos = player_ref.get_node("Held_Rock_Position").global_position
				
			var dir: Vector2 = global_position.direction_to(target_pos)
			linear_velocity = dir * recall_speed
			
			if global_position.distance_to(target_pos) < 60.0:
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
		var mouse_dir: Vector2 = (get_global_mouse_position() - global_position).normalized()
		if mouse_dir.length() > 0:
			last_aim_dir = mouse_dir
		return last_aim_dir

func _get_throw_speed() -> float:
	var base_speed: float = throw_speed * (1 - (growth_sub * Global.player.rock_growth))
	var min_dist: float = minf(min_aim_distance, max_aim_distance)
	var clamped_dist: float = min_dist
	if increase_throw_distance_with_mouse and not is_using_controller:
		var mouse_dist: float = global_position.distance_to(get_global_mouse_position())
		clamped_dist = clampf(mouse_dist, min_dist, max_aim_distance)
	var t: float = clamped_dist / 1000.0
	return base_speed * lerpf(min_throw_power_mult, max_throw_power_mult, t)

func _throw() -> void:
	held = false
	is_aiming = false
	can_be_picked_up = false
	
	collision_layer = orig_layer
	collision_mask = orig_mask
	
	flight_timer = 0.0
	gravity_scale = gravity_scale_val * initial_gravity_mult
	
	var throw_dir: Vector2 = _get_aim_direction()
	linear_velocity = throw_dir * _get_throw_speed()
	
	Input.start_joy_vibration(0, 0.5, 0.0, 0.15)
	
	player_ref.do_throw_anim()
	SfxMgr.play_sound(SfxThrow, 0.75, 1.0)

func _process(_delta: float) -> void:
	_update_tether_line(_delta)
	
	trajectory.top_level = true
	trajectory.global_position = Vector2.ZERO
	trajectory.default_color = aim_line_color
	trajectory.clear_points()
	
	if not held or not is_aiming:
		return
	
	var pos: Vector2 = global_position
	var vel: Vector2 = _get_aim_direction(_delta) * _get_throw_speed()
	var base_gravity: Vector2 = ProjectSettings.get_setting("physics/2d/default_gravity_vector") * ProjectSettings.get_setting("physics/2d/default_gravity") * gravity_scale_val
	var dt: float = 1.0 / float(Engine.physics_ticks_per_second)
	var total_damp: float = linear_damp
	if linear_damp_mode == RigidBody2D.DAMP_MODE_COMBINE:
		total_damp += ProjectSettings.get_setting("physics/2d/default_linear_damp")
	
	for i in 60:
		trajectory.add_point(pos)
		var sim_time: float = float(i + 1) * dt
		var ramp_t: float = clampf(sim_time / maxf(gravity_ramp_time, 0.001), 0.0, 1.0)
		var current_gravity: Vector2 = base_gravity * lerpf(initial_gravity_mult, 1.0, ramp_t * ramp_t)
		var step_gravity: Vector2 = current_gravity * fall_gravity_multiplier if vel.y > 0.0 else current_gravity
		vel += step_gravity * dt
		vel *= clampf(1.0 - total_damp * dt, 0.0, 1.0)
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

func _setup_tether_line() -> void:
	if has_node("Tether_Shadow_Line"):
		tether_shadow_line = $Tether_Shadow_Line
	else:
		tether_shadow_line = Line2D.new()
		tether_shadow_line.name = "Tether_Shadow_Line"
		add_child(tether_shadow_line)
		
	tether_shadow_line.top_level = true
	tether_shadow_line.global_position = tether_shadow_offset
	tether_shadow_line.z_index = tether_z_index - 1
	tether_shadow_line.width = tether_width + 1.5
	tether_shadow_line.default_color = tether_shadow_color
	tether_shadow_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	tether_shadow_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	tether_shadow_line.joint_mode = Line2D.LINE_JOINT_ROUND

	if has_node("Tether_Line"):
		tether_line = $Tether_Line
	else:
		tether_line = Line2D.new()
		tether_line.name = "Tether_Line"
		add_child(tether_line)
	
	tether_line.top_level = true
	tether_line.global_position = Vector2.ZERO
	tether_line.z_index = tether_z_index
	tether_line.width = tether_width
	tether_line.default_color = tether_slack_color
	tether_line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	tether_line.end_cap_mode = Line2D.LINE_CAP_ROUND
	tether_line.joint_mode = Line2D.LINE_JOINT_ROUND

func _init_rope_nodes(start_pos: Vector2, end_pos: Vector2) -> void:
	rope_pos.resize(tether_points + 1)
	rope_prev_pos.resize(tether_points + 1)
	for i in range(tether_points + 1):
		var t: float = float(i) / float(tether_points)
		var p: Vector2 = start_pos.lerp(end_pos, t)
		rope_pos[i] = p
		rope_prev_pos[i] = p

func _update_tether_line(delta: float) -> void:
	if not is_instance_valid(tether_line) or not is_instance_valid(tether_shadow_line):
		return
		
	tether_line.top_level = true
	tether_line.global_position = Vector2.ZERO
	tether_line.clear_points()
	
	tether_shadow_line.top_level = true
	tether_shadow_line.global_position = tether_shadow_offset
	tether_shadow_line.clear_points()
	
	if held or not is_instance_valid(player_ref) or not has_been_collected:
		was_tether_active = false
		return
		
	var start_pos: Vector2 = player_ref.global_position
	if player_ref.has_node("Held_Rock_Position"):
		start_pos = player_ref.get_node("Held_Rock_Position").global_position
	var end_pos: Vector2 = global_position + tether_rock_anchor_offset
	
	if not was_tether_active or rope_pos.size() != tether_points + 1:
		_init_rope_nodes(start_pos, end_pos)
		was_tether_active = true
		
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var exclude_rids: Array[RID] = [get_rid(), player_ref.get_rid()]
	var los_q := PhysicsRayQueryParameters2D.create(start_pos, end_pos, orig_mask, exclude_rids)
	los_q.hit_from_inside = false
	var is_obstructed: bool = tether_collide_with_world and orig_mask != 0 and not is_recalling and not space_state.intersect_ray(los_q).is_empty()
	
	var dist: float = start_pos.distance_to(end_pos)
	var tension: float = 1.0 if is_recalling else clampf(dist / max_pickup_distance, 0.0, 1.0)
	
	# Give the rope extra slack length when close, and pull it to a 1:1 straight line at whatever max_pickup_distance is set to
	var slack_multiplier: float = lerpf(tether_slack_factor, 1.0, pow(tension, 1.5))
	var total_rope_length: float = maxf(dist * slack_multiplier, tether_min_length * (1.0 - tension))
	#If a wall is between the player and the rock, measure the actual bent length of the rope so the distance solver doesn't try to shrink it to a shorter straight line and pull it through corners
	if is_obstructed:
		var wrapped_len: float = 0.0
		for i in range(tether_points):
			wrapped_len += rope_pos[i].distance_to(rope_pos[i + 1])
		total_rope_length = maxf(total_rope_length, minf(wrapped_len * 0.985, max_pickup_distance * 1.35))
	var segment_length: float = total_rope_length / float(tether_points)
	
	var dt: float = minf(delta, 0.033)
	var gravity_step: Vector2 = Vector2.DOWN * tether_gravity * dt * dt
	var pre_step_pos: PackedVector2Array = rope_pos.duplicate()
	
	# Move each point on the rope using Verlet integration by getting velocity from (current - previous position), applying damping, and adding gravity
	for i in range(1, tether_points):
		var current: Vector2 = rope_pos[i]
		var velocity: Vector2 = (current - rope_prev_pos[i]) * tether_damping
		rope_prev_pos[i] = current
		rope_pos[i] = current + velocity + gravity_step
		
	var shape_rid: RID = PhysicsServer2D.circle_shape_create()
	PhysicsServer2D.shape_set_data(shape_rid, tether_collision_margin)
	var shape_query := PhysicsShapeQueryParameters2D.new()
	shape_query.shape_rid = shape_rid
	shape_query.collision_mask = orig_mask
	shape_query.exclude = exclude_rids
	var node_colliding := PackedByteArray()
	node_colliding.resize(tether_points + 1)
	
	# Pin endpoints and solve distance constraints between neighboring nodes
	for _iter in range(tether_stiffness_iterations):
		rope_pos[0] = start_pos
		rope_pos[tether_points] = end_pos
		
		for i in range(tether_points):
			var p1: Vector2 = rope_pos[i]
			var p2: Vector2 = rope_pos[i + 1]
			var diff: Vector2 = p2 - p1
			var d: float = diff.length()
			
			if d > segment_length and d > 0.0001:
				var correction: Vector2 = diff.normalized() * (d - segment_length)
				if i == 0:
					rope_pos[i + 1] -= correction
				elif i + 1 == tether_points:
					rope_pos[i] += correction
				else:
					rope_pos[i] += correction * 0.5
					rope_pos[i + 1] -= correction * 0.5
					
		#world Collision Pass (drapes the rope/chain/whatever it is over ledges and actually allows it to rest on floors)
		if tether_collide_with_world and orig_mask != 0 and not is_recalling:
			for i in range(1, tether_points):
				shape_query.transform = Transform2D(0.0, rope_pos[i])
				var contacts: PackedVector2Array = space_state.collide_shape(shape_query, 8)
				if not contacts.is_empty():
					var total_push := Vector2.ZERO
					var count: int = contacts.size() / 2
					for c in range(count):
						var shape_pt: Vector2 = contacts[c * 2]
						var world_pt: Vector2 = contacts[c * 2 + 1]
						total_push += world_pt - shape_pt
					rope_pos[i] += (total_push / float(count)) * 0.75
					node_colliding[i] = 1
					
			for i in range(tether_points):
				var mid_pt: Vector2 = (rope_pos[i] + rope_pos[i + 1]) * 0.5
				shape_query.transform = Transform2D(0.0, mid_pt)
				var mid_contacts: PackedVector2Array = space_state.collide_shape(shape_query, 4)
				if not mid_contacts.is_empty():
					var mid_push := Vector2.ZERO
					var m_count: int = mid_contacts.size() / 2
					for c in range(m_count):
						mid_push += mid_contacts[c * 2 + 1] - mid_contacts[c * 2]
					var push_vec: Vector2 = (mid_push / float(m_count)) * 0.4
					if i > 0:
						rope_pos[i] += push_vec
						node_colliding[i] = 1
					if i + 1 < tether_points:
						rope_pos[i + 1] += push_vec
						node_colliding[i + 1] = 1
						
	if tether_collide_with_world and orig_mask != 0 and not is_recalling:
		for i in range(1, tether_points):
			if node_colliding[i]:
				var move_delta: Vector2 = rope_pos[i] - pre_step_pos[i]
				if move_delta.length_squared() < 0.25:
					rope_pos[i] = pre_step_pos[i]
					rope_prev_pos[i] = pre_step_pos[i]
				else:
					rope_prev_pos[i] = rope_pos[i] - move_delta * tether_surface_friction
					
	PhysicsServer2D.free_rid(shape_rid)
	
	#Subdivides the 24 physics points into a smooth curve so the tether looks like an actual bendy rope instead of a rigid 24-segment chain
	var visual_pts := PackedVector2Array()
	for i in range(tether_points):
		var p0: Vector2 = rope_pos[max(i - 1, 0)]
		var p1: Vector2 = rope_pos[i]
		var p2: Vector2 = rope_pos[i + 1]
		var p3: Vector2 = rope_pos[min(i + 2, tether_points)]
		for sub in range(4):
			var t: float = float(sub) * 0.25
			var t2: float = t * t
			var t3: float = t2 * t
			var pt: Vector2 = 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			visual_pts.append(pt)
	visual_pts.append(rope_pos[tether_points])
					
	tether_line.default_color = tether_slack_color.lerp(tether_taut_color, pow(tension, 3.0))
	tether_line.points = visual_pts
	tether_shadow_line.points = visual_pts
