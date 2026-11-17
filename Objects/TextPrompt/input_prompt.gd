class_name InputPrompt extends Control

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

func setup() -> void:
	$Root.offset_transform_scale = Vector2(1,0)
	%Title.text = Title
	%Action.text = Action
	
	if Title.is_empty():
		%Title.hide()
		%Icon.offset_transform_scale = Vector2(1,1)

func _process(_delta: float) -> void:
	if Global.usingPad:
		if Icon_pad: %Icon.texture = Icon_pad
		else: %Icon.hide()
	else:
		if Icon_kbm: %Icon.texture = Icon_kbm
		else: %Icon.hide()

var tween : Tween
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
