extends Control

var cur_res : DialogueData
var id : int = 0

func _ready() -> void:
	hide()

func start(res: DialogueData) -> void:
	reset()
	cur_res = res
	show()
	$Anim.play("Show")
	update()
	try_loop()

func update() -> void:
	%Portrait.texture = cur_res.Portraits[id]
	%Text.text = cur_res.Text[id]

func try_loop() -> void:
	%ChangeDelay.stop()
	%ChangeDelay.start()
	await %ChangeDelay.timeout
	id += 1
	if id >= cur_res.Text.size():
		exit()
	else:
		update()
		try_loop()

func exit() -> void:
	$Anim.play("Hide")
	await $Anim.animation_finished
	hide()

func reset() -> void:
	%ChangeDelay.stop()
	id = 0
