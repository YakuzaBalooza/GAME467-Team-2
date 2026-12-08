extends State
##The Normal state is for any "normal" gameplay movement and actions.
##This includes walking and jumping.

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

func enter() -> void:
	pass #Pass to bypass inherit animation logic, since Normal handles multiple states itself.

func process_physics(delta: float) -> State:
	if !parent.on_pole: #Don't do anything if on pole, as pole controls player position/velocity itself
		#Handle gravity force.
		if !parent.is_on_floor():
			var s : float = GravityScale
			if (Input.is_action_pressed("Jump") or Input.is_action_pressed("MoveUp")) and !parent.on_jumppad: s = GravityScaleJump
			if Input.is_action_pressed("MoveDown"): s *= 1.5
			parent.velocity += parent.get_gravity() * delta * s
		
		#Handle jump force, if jumping is allowed.
		if can_wall_jump():
			parent.velocity.y = parent.get_jump_height()
			%WallJumpLock.start()
			if %WallCast1.is_colliding():
				parent.velocity.x = MaxWalkSpeed * -1 * 1.2
			else:
				parent.velocity.x = MaxWalkSpeed * 1.2
		elif can_jump():
			parent.velocity.y = parent.get_jump_height()
			SfxMgr.play_sound(parent.SfxJump, 0.5, 1.0)
		
		if can_move():
			#Handle movement (accel + decel).
			var direction := Input.get_axis("MoveLeft", "MoveRight")
			if direction:
				parent.velocity.x = direction * MaxWalkSpeed
			elif !is_zero_approx(parent.velocity.x):
				parent.velocity.x = move_toward(parent.velocity.x, 0, DecelRate)
		
		if !is_zero_approx(parent.velocity.x):
			%Sprite2D.flip_h = parent.velocity.x < 0
		
		parent.move_and_slide()
	return null

##Returns if player can move or not.
func can_move() -> bool:
	return %WallJumpLock.is_stopped() #Effectively always true, since we removed wall jump
##Returns if player can jump or not.
func can_jump() -> bool:
	return parent.is_on_floor() and Input.is_action_just_pressed("Jump")
##Returns if player can wall jump or not.
func can_wall_jump() -> bool:
	#return Input.is_action_just_pressed("Jump") and parent.is_on_wall_only() and (%WallCast1.is_colliding() or %WallCast2.is_colliding())
	return false #Always false, since we removed wall jump
