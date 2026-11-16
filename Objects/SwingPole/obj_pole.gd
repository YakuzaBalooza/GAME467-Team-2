extends Node2D

##The speed of swinging on this pole.
var speed : float = 0.1
##If true, the player is currently on this swing pole.
var on_pole : bool = false
##The desired velocity when jumping off of this pole.
@export var vel : Vector2 = Vector2(0,0)

func _ready() -> void:
	%Line2D.hide()
	%Rope.hide()

func start_hook() -> void:
	call_deferred("attach")

func attach() -> void:
	Global.player.reparent(%Point)
	Global.player.on_pole = true
	Global.player.rotation = 0
	Global.player.global_position = %Point.global_position
	on_pole = true
	$AnimationPlayer.play("Swing")
	%Line2D.show()
	%Rope.show()

func _physics_process(_delta: float) -> void:
	if on_pole:
		if Input.is_action_just_pressed("Jump"):
			call_deferred("leave_rope")
			return
		
		#Try to quickly bring player into swing range. (BIT BUGGED RN)
		#Global.player.global_position = Global.player.global_position.move_toward(%Point.global_position, 20)

func _process(_delta: float) -> void:
	if on_pole:
		%Line2D.points[1] = Global.player.global_position

func leave_rope() -> void:
	Global.player.on_pole = false
	on_pole = false
	$AnimationPlayer.pause()
	Global.player.reparent(get_tree().current_scene)
	Global.player.rotation = 0
	Global.player.velocity = vel * 500
	%Line2D.hide()
	%Rope.hide()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Rock:
		start_hook()
		body.player_ref = Global.player
		body._pick_up()
