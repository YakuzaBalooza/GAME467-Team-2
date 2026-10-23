class_name TitleBtn extends TextureButton

@export var Text : String = "Start Game"
@export var SfxHover : AudioStream
@export var SfxClick : AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = Text
	$Boil.play("Boil")

func _on_mouse_entered() -> void:
	$CmnSfx.play_sound(SfxHover)

func _on_pressed() -> void:
	$CmnSfx.play_sound(SfxClick)
