class_name InputPrompt extends Control
#InputPrompt is a UI element that shows a button and text describing the input's action.

##The title text to show for this InputPrompt. Leave blank to hide it.
@export var Title : String
##The input action for this InputPrompt.
@export var Action : String
##The button to press for this action, for KBM.
@export var Icon_kbm : Texture
##The button to press for this action, for Gamepad.
@export var Icon_pad : Texture

func _ready() -> void:
	setup()

##Initialize display information.
func setup() -> void:
	$Root.offset_transform_scale = Vector2(1,0)
	%Title.text = Title
	%Action.text = Action
	
	if Title.is_empty(): #Hide title text if not set (making it optional)
		%Title.hide()
		%Icon.offset_transform_scale = Vector2(1,1)
	
	if Icon_kbm: #Set input icon, if set (optional)
		%Icon.texture = Icon_kbm
	else:
		%Icon.hide()

##Tween used for show/hide animation.
var tween : Tween
##Changes the visibility state of this InputPrompt (true for visible, false for hidden).
func set_state(b: bool) -> void:
	if tween:
		tween.kill()
	tween = create_tween()
	tween.set_trans(Tween.TRANS_QUART)
	tween.set_ease(Tween.EASE_OUT)
	if b:
		tween.tween_property($Root, "offset_transform_scale", Vector2(1,1), 0.5)
	else:
		tween.tween_property($Root, "offset_transform_scale", Vector2(1,0), 0.5)
