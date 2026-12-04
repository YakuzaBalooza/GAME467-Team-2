class_name Corin extends CharacterBody2D

signal fade_in_half
signal fade_in_done

var walk : bool = false
const SPEED = 280.0

func _ready() -> void:
	hide()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if walk: velocity.x = SPEED
	
	move_and_slide()

func start_final_walk() -> void:
	walk = true
	$Sprite.play("walk")

func fade_in() -> void:
	show()
	$AnimationPlayer.play("fade_in")
	await $AnimationPlayer.animation_finished
	fade_in_done.emit()

func fade_half() -> void:
	fade_in_half.emit()
