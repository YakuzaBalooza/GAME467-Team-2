extends CanvasLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Anim.play("FadeOut")

func switch_scenes(scene: String) -> void:
	#global_position = Global.camera.global_position - (Vector2(1280,720) * .5)
	$Anim.play("FadeIn")
	await $Anim.animation_finished
	get_tree().change_scene_to_file(scene)
	#global_position = Global.camera.global_position - (Vector2(1280,720) * .5)
	$Anim.play("FadeOut")
