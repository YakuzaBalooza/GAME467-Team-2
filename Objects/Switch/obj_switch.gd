class_name Switch extends Node2D
#Switch can be hit with Rock to flip its state, activating LinkedObjects.

##Emitted when this Switch changes states.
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
	#StartOn initialization logic
	if StartOn:
		on = true
		if StayOn: $Root.modulate = Color.PINK
		else: $Root.modulate = Color.GREEN_YELLOW
		update_obj_state()
	else:
		$Root.modulate = Color.AQUA
	#Start float animation (cosmetic, no change to collision)
	$Float.play("Float")

##Attempts to flip state and call logic and cosmetic effects.
func hit() -> void:
	#Don't turn off if we should Stay On.
	if StayOn:
		if on: return
	
	#Flip value of bool and handle other logic.
	on = !on
	state_changed.emit(on)
	print(name + ": " + str(on))
	
	update_obj_state() #Update LinkedObjects with new state
	
	#Visuals and sounds for state change.
	$AnimationPlayer.play("Spin")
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

##Updates the state of LinkedObjects, via method state_change().
func update_obj_state() -> void:
	#Loop through LinkedObjects and handle state change.
	if LinkedObjects.size() > 0:
		for obj in LinkedObjects:
			if obj.has_method("state_change"):
				obj.state_change(on)
			else:
				#Push warning if object has no state_change() method
				push_warning(name + ": Object " + obj.name + " has no state_change() method.")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Rock: #Only do hit logic if body was Rock
		hit()
		#Force pick up Rock on hit
		body.player_ref = Global.player
		body._pick_up()
