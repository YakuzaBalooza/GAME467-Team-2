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
		$Sprite2D.frame = 1

var hit_squish : Tween
func hit() -> void:
	#Don't turn off if we should Stay On.
	if StayOn:
		if on: return
	
	#Flip value of bool and handle other logic.
	on = !on
	state_changed.emit(on)
	print(name + ": " + str(on))
	
	#Loop through LinkedObjects and handle state change.
	if LinkedObjects.size() > 0:
		for obj in LinkedObjects:
			if obj.has_method("state_change"):
				obj.state_change(on)
			else:
				push_warning(name + ": Object " + obj.name + " has no state_change() method.")
	
	#Visuals and sounds for state change.
	if on:
		$CmnSfx.play_sound(SfxOn)
		$Sprite2D.frame = 1
	else:
		$CmnSfx.play_sound(SfxOff)
		$Sprite2D.frame = 0
	#Dim sprite if Switch should stay On (indicates no interaction).
	if StayOn and on:
		$Sprite2D.modulate = Color.WEB_GRAY
	#Squish tween of sprite (for extra visual flair).
	if hit_squish: hit_squish.kill()
	hit_squish = create_tween()
	$Sprite2D.scale = Vector2(1.2, 0.4)
	hit_squish.tween_property($Sprite2D, "scale", Vector2(1,1), 0.2)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Rock:
		hit()
		body.player_ref = Global.player
		body._pick_up()
