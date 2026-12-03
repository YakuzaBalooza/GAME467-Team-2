extends TextureRect

func _ready() -> void:
	$Boil.play("Boil")

func do_bark(s: String, t: float) -> void:
	$Label.text = s
	$AnimationPlayer.play("Show")
	$Timer.start(t)
	await $Timer.timeout
	$AnimationPlayer.play("Hide")
