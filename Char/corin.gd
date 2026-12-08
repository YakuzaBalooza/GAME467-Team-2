class_name Corin extends CharacterBody2D
#Corin is the rock's original human form.
#This script handles animations for Corin in the final cutscene, including fade/flash and walk.

##Emitted when Corin's fade in animation is half-way finished.
signal fade_in_half
##Emitted when Corin's fade in animation is finished.
signal fade_in_done

##If true, automatically walk off to the right.
var walk : bool = false
##Speed value that matches with Leif's walk speed.
const SPEED = 280.0

func _ready() -> void:
	#Hide Corin on start to prevent him possibly being visible.
	hide()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	#If walk, walk off to the side of the screen
	if walk: velocity.x = SPEED
	
	move_and_slide()

##Begins the final cutscene walk off sequence.
func start_final_walk() -> void:
	walk = true
	$Sprite.play("walk")

##Fades Corin in.
func fade_in() -> void:
	show()
	$AnimationPlayer.play("fade_in")
	await $AnimationPlayer.animation_finished
	fade_in_done.emit()

##Emits the matching signal, called when animation is halfway finished.
func fade_half() -> void:
	fade_in_half.emit()
