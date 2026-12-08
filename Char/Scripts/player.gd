class_name Player extends CharacterBody2D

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
##Percentage of jump height lost with each stage of Rock's growth.
@export var JumpRockLoss : float = 0.2

@export_group("States")
@export var StateNormal : State
@export var StateTransition : State
@export var StateCutscene : State

@export_group("Sound")
@export var SfxJump : AudioStream
@export var FootstepGrass : Array[AudioStream]

##The StateMachine for this Player.
@onready var state_machine : StateMachine = %StateMachine

##Whether the player is on a Swing Pole or not.
var on_pole : bool = false

##Whether to play the throw animation or not.
var throw : bool = false
##Whether to play the climb animation or not.
var climb : bool = false

##Current index/stage of rock's growth.
var rock_growth : int = 0 : set = growth_set
##Sets rock_growth to i, and updates Rock's scale and other properties.
func growth_set(i: int) -> void:
	rock_growth = i
	$"../Rock".change_scale()

##Whether the player touched a jumppad or not, used as a fix for gravity bugs.
var on_jumppad : bool = false

func _ready() -> void:
	#Save global reference to self
	Global.player = self
	
	#Initialize StateMachine
	state_machine.init(self)

func _process(delta: float) -> void:
	#Process state machine logic
	state_machine.process_frame(delta)
	
	#Animation speed scales for climb animation (based on if moving or not)
	if climb:
		if velocity:
			%Sprite2D.speed_scale = 1.0
		else:
			%Sprite2D.speed_scale = 0.0
	else:
		%Sprite2D.speed_scale = 1.0

##Whether to play land sound (effectively a DoOnce, to prevent sound always playing)
var do_sound : bool = false
func _physics_process(delta: float) -> void:
	#Process state machine logic
	state_machine.process_physics(delta)
	
	#Resets on_jumppad to false if true and velocity is falling
	if on_jumppad and velocity.y > 0.0:
		on_jumppad = false
	
	#Logic for playing land sound, if do_sound is true
	if is_on_floor() and do_sound:
		SfxMgr.play_sound(FootstepGrass.pick_random(), 0.5, 1.0)
		do_sound = false
	elif !is_on_floor() and !do_sound:
		do_sound = true

func _unhandled_input(event: InputEvent) -> void:
	state_machine.process_input(event)
	#Below are old input actions for debug controls, intended for back in playtest 3
	#if Input.is_action_just_pressed("Grow+"):
		#rock_growth += 1
	#if Input.is_action_just_pressed("Grow-"):
		#rock_growth -= 1
	#if Input.is_action_just_pressed("ResetRoom"):
		#global_position = Global.cur_screen.global_position

##Plays the throw animation.
func do_throw_anim() -> void:
	throw = true
	await %Sprite2D.animation_finished
	throw = false

func _on_sprite_2d_frame_changed() -> void:
	#Logic for playing walk sound effects on certain frames of walk cycle
	match %Sprite2D.animation:
		"walk":
			match %Sprite2D.frame:
				1, 3:
					SfxMgr.play_sound(FootstepGrass.pick_random(), 0.5, 1.0)

##Gets the player's intended jump force, factoring in rock growth.
func get_jump_height() -> float:
	return JumpForce * (1 - (JumpRockLoss * rock_growth))

##Displays the given message for the given time in a small speech bubble.
func do_bark(s: String, t: float) -> void:
	$Bark.do_bark(s, t)

##Begins the final walk off, for use in the final cutscene.
func start_final_walk() -> void:
	if state_machine.state_cur == StateCutscene:
		state_machine.state_cur.final_walk = true
