extends Node2D
#Pole is the swing pole object that the player can swing on it (when Rock is thrown at it).

##The speed of swinging on this pole.
var speed : float = 0.1
##If true, the player is currently on this swing pole.
var on_pole : bool = false
##The desired velocity when jumping off of this pole.
@export var vel : Vector2 = Vector2(0,0)

func _ready() -> void:
	#Initialize by hiding rope visuals
	%Line2D.hide()
	%Rope.hide()

#Call deferred logic for beginning swing logic.
func start_hook() -> void:
	call_deferred("attach")

##Attach the player to this swing pole and begin swing process.
func attach() -> void:
	Global.player.reparent(%Point) #Attach by reparenting to Point child and matching position
	Global.player.on_pole = true
	Global.player.rotation = 0
	Global.player.global_position = %Point.global_position
	on_pole = true
	#Begin swing animation (we fake the swing with an animation)
	$AnimationPlayer.play("Swing")
	#Show rope visuals for pole
	%Line2D.show()
	%Rope.show()

#Input logic for leaving rope via Jump
func _physics_process(_delta: float) -> void:
	if on_pole: #Only run if player is on this swing pole
		if Input.is_action_just_pressed("Jump"):
			call_deferred("leave_rope")
			return
		
		#Try to quickly bring player into swing range. (BIT BUGGED RN)
		#Global.player.global_position = Global.player.global_position.move_toward(%Point.global_position, 20)

func _process(_delta: float) -> void:
	if on_pole: #Update rope line points if on pole
		%Line2D.points[1] = Global.player.global_position

##Leave this swing pole, applying velocity gotten from animation curves.
func leave_rope() -> void:
	Global.player.on_pole = false
	on_pole = false
	$AnimationPlayer.pause()
	Global.player.reparent(get_tree().current_scene) #Detach and reparent to scene root (original parent)
	Global.player.rotation = 0
	Global.player.velocity = vel * 500
	#Hide rope visuals of pole
	%Line2D.hide()
	%Rope.hide()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Rock: #Only attach if body was Rock
		start_hook()
		body.player_ref = Global.player
		body._pick_up()
