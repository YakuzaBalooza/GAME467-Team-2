extends CanvasLayer
#Transition fades the screen to black, switches scenes, then fades out.
#It is a Global scene, meaning anything can call switch_scenes().

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Anim.play("FadeOut")

##Fade to black, switch to the given scene (res path), then fade out after transition.
func switch_scenes(scene: String) -> void:
	$Anim.play("FadeIn")
	await $Anim.animation_finished
	get_tree().change_scene_to_file(scene)
	$Anim.play("FadeOut")
