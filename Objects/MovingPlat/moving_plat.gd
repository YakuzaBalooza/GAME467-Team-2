class_name MovingPlat extends Node2D
#MovingPlat is a general node class that can move between a start and end position (Marker2D's).
#It does not have to be a platform the player stands on; anything can be a child of it.

##The time (in seconds) it takes this Platform to move to its End position.
@export var EndMoveTime : float = 1.0
##The time (in seconds) it takes this Platform to move to its Start position.
@export var StartMoveTime : float = 1.0
##The "start" position of this Platform, marked using a Marker2D.
@export var start_marker : Marker2D
##The "end" position of this Platform, marked using a Marker2D.
@export var end_marker : Marker2D
##The current "state" of this Platform. If true, we are "at" our end position.
var state : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if start_marker == null:
		push_warning(name + ": Missing assignment for start position.")
	if end_marker == null:
		push_warning(name + ": Missing assignment for end position.")

##Changes the state of this platform, to move either to the end marker or the start marker.
func state_change(b: bool) -> void:
	state = b
	if state:
		do_move(end_marker.position, EndMoveTime)
	else:
		do_move(start_marker.position, StartMoveTime)

##Current movement tween
var move_tween : Tween
##Moves this platform to the given target position in the given time.
func do_move(target: Vector2, time: float) -> void:
	if move_tween:
		move_tween.kill() #Kill and make new tween if one exists
	move_tween = create_tween()
	#Transition easing
	move_tween.set_trans(Tween.TRANS_QUART)
	move_tween.set_ease(Tween.EASE_OUT)
	#Do tween
	move_tween.tween_property(self, "position", target, time)
