class_name TitleBtn extends TextureButton
#TitleBtn is a general button used across menus, mostly just Title and End.
#It has logic for hover sounds, click sounds, and a boil animation for the paper texture.

##The text to display on this button.
@export var Text : String = "Start Game"
##The sound to play when this button is hovered.
@export var SfxHover : AudioStream
##The sound to play when this button is clicked.
@export var SfxClick : AudioStream

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Initialize text display and boil animation
	$Label.text = Text
	$Boil.play("Boil")

#Logic for hover sound
func _on_mouse_entered() -> void:
	$CmnSfx.play_sound(SfxHover)

#Logic for click sound
func _on_pressed() -> void:
	$CmnSfx.play_sound(SfxClick)
