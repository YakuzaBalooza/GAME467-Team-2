class_name Switch extends Node2D
signal state_changed(on: bool)

##The current state of this Switch.
var on : bool = false
##If true, this Switch will begin in the On position.
@export var StartOn : bool = false
##If true, this Switch will stay On and cannot be turned Off.
@export var StayOn : bool = true
##The Objects linked to this Switch. When this Switch changes state, it'll update anything in this array.
@export var LinkedObjects : Array[Node]
##The sound to play when this Switch turns On.
@export var SfxOn : AudioStream
##The sound to play when this Switch turns Off.
@export var SfxOff : AudioStream

func _ready() -> void:
	if StartOn:
		on = true
		if StayOn: $Root.modulate = Color.PINK
		else: $Root.modulate = Color.GREEN_YELLOW
		update_obj_state()
	else:
		$Root.modulate = Color.AQUA
	$Float.play("Float")

var hit_squish : Tween
func hit() -> void:
	#Don't turn off if we should Stay On.
	if StayOn:
		if on: return
	
	#Flip value of bool and handle other logic.
	on = !on
	state_changed.emit(on)
	print(name + ": " + str(on))
	
	update_obj_state()
	
	$AnimationPlayer.play("Spin")
	
	#Visuals and sounds for state change.
	if on:
		$CmnSfx.pitch_scale = 1.0
		$CmnSfx.play_sound(SfxOn)
		$Root.modulate = Color.GREEN_YELLOW
	else:
		$CmnSfx.pitch_scale = 0.8
		$CmnSfx.play_sound(SfxOff)
		$Root.modulate = Color.AQUA
	#Dim sprite if Switch should stay On (indicates no interaction).
	if StayOn and on:
		$Root.modulate = Color.PINK

func update_obj_state() -> void:
	#Loop through LinkedObjects and handle state change.
	if LinkedObjects.size() > 0:
		for obj in LinkedObjects:
			if obj.has_method("state_change"):
				obj.state_change(on)
			else:
				push_warning(name + ": Object " + obj.name + " has no state_change() method.")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Rock:
		hit()
		body.player_ref = Global.player
		body._pick_up()
