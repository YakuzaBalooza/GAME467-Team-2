extends StaticBody2D

@export var item_name: String = "Rock"

var player_in_range: bool = false

func _ready() -> void:
	$InteractArea/Label.visible = false
	$InteractArea/Label.text = "[E] Pick up %s" % item_name
	$InteractArea.body_entered.connect(_on_body_entered)
	$InteractArea.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		$InteractArea/Label.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		$InteractArea/Label.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		_pick_up()
		

func _pick_up() -> void:
	# hand off to  inventory potentially...
	print("Picked up ", item_name)
	queue_free()
	$Imageofrock.visible = false
	$InteractArea/Label.visible = false
