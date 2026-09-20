extends CharacterBody2D

@export_group("Physics Vars")
##The maximum walk speed of the player.
@export var MaxWalkSpeed : float = 450.0
##Rate at which player decelerates horizontal speed to 0.
@export var DecelRate : float = 1.0
##The upwards force applied to the player when jumping.
@export var JumpForce : float = -500
##Scale of gravity force when jumping.
@export var GravityScale : float = 2.0
##Scale of gravity force when not jumping.
@export var GravityScaleJump : float = 1.0
##The maximum number of jumps the player can perform.
@export var MaxJumpCount : int = 1

func _physics_process(delta: float) -> void:
	#Handle gravity force.
	if !is_on_floor():
		var s : float = GravityScale
		if Input.is_action_pressed("Jump"): s = GravityScaleJump
		if Input.is_action_pressed("MoveDown"): s *= 1.5
		velocity += get_gravity() * delta * s
	
	#Handle jump force, if jumping is allowed.
	if can_wall_jump():
		velocity.y = JumpForce
		%WallJumpLock.start()
		if %WallCast1.is_colliding():
			velocity.x = MaxWalkSpeed * -1 * 1.2
		else:
			velocity.x = MaxWalkSpeed * 1.2
	elif can_jump():
		velocity.y = JumpForce
	
	if can_move():
		#Handle movement (accel + decel).
		var direction := Input.get_axis("MoveLeft", "MoveRight")
		if direction:
			velocity.x = direction * MaxWalkSpeed
		elif !is_zero_approx(velocity.x):
			velocity.x = move_toward(velocity.x, 0, DecelRate)
	
	move_and_slide()

func can_move() -> bool:
	return %WallJumpLock.is_stopped()
func can_jump() -> bool:
	return is_on_floor() and Input.is_action_just_pressed("Jump")
func can_wall_jump() -> bool:
	return Input.is_action_just_pressed("Jump") and is_on_wall_only() and (%WallCast1.is_colliding() or %WallCast2.is_colliding())
