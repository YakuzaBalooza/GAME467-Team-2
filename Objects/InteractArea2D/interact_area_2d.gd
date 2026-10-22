extends Area2D

@export var interaction_label: Label
@export var flash_label: Label

var player_in_range: bool = false
var flash_tween: Tween

func _ready() -> void:
	if interaction_label:
		interaction_label.text = "Press [E] to interact"
		interaction_label.visible = false
		
	if flash_label:
		flash_label.visible = false
		flash_label.modulate.a = 0.0
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		if interaction_label:
			interaction_label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		if interaction_label:
			interaction_label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	# Input map
	if player_in_range and event.is_action_pressed("Press e to interact"):
		_trigger_flash()

func _trigger_flash() -> void:
	if flash_tween:
		flash_tween.kill()
		
	if flash_label:
		flash_label.visible = true
		flash_label.modulate.a = 1.0
		
		flash_tween = create_tween()
		flash_tween.tween_interval(0.5)
		flash_tween.tween_property(flash_label, "modulate:a", 0.0, 0.5)
		flash_tween.tween_callback(func(): flash_label.visible = false)
