extends TextureRect
#Main script for Bark UI scene, handles logic for animations and timer.

func _ready() -> void:
	#Initialize boil animation
	$Boil.play("Boil")

##Displays the given message for the given time in a small speech bubble.
func do_bark(s: String, t: float) -> void:
	$Label.text = s
	$AnimationPlayer.play("Show")
	$Timer.start(t)
	await $Timer.timeout
	$AnimationPlayer.play("Hide")
