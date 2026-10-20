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

var type_tween : Tween
func update() -> void:
	if get_cur_step().Portrait:
		%Portrait.texture = get_cur_step().Portrait
	%Text.text = get_cur_step().Text
	%ChangeDelay.wait_time = get_cur_step().BoxDuration
	
	#Logic for typewriter effect
	if type_tween: type_tween.kill()
	%Text.visible_characters = 0
	type_tween = create_tween()
	type_tween.tween_property(%Text, "visible_characters", %Text.text.length(), get_cur_step().TypewriterTime)

func try_loop() -> void:
	%ChangeDelay.stop()
	%ChangeDelay.start()
	await %ChangeDelay.timeout
	id += 1
	if id >= cur_res.Steps.size():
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

func get_cur_step() -> DialogueStepData:
	return cur_res.Steps[id]
