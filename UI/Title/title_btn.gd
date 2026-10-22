class_name TitleBtn extends TextureButton

@export var Text : String = "Start Game"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = Text
	$Boil.play("Boil")
