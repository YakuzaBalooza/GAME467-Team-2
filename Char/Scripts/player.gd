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

@export_group("States")
@export var StateNormal : State
@export var StateTransition : State

##The StateMachine for this Player.
@onready var state_machine : StateMachine = %StateMachine

##If the player is on a swing pole or not.
var on_pole : bool = false

#Animation vars
var throw : bool = false
var on_vine : bool = false

func _ready() -> void:
	Global.player = self
	
	##Initialize StateMachine
	state_machine.init(self)

func _process(delta: float) -> void:
	state_machine.process_frame(delta)

func _physics_process(delta: float) -> void:
	state_machine.process_physics(delta)

func _unhandled_input(event: InputEvent) -> void:
	state_machine.process_input(event)

func do_throw_anim() -> void:
	throw = true
	await %Sprite2D.animation_finished
	throw = false
