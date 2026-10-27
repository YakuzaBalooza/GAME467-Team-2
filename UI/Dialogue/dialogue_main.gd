extends CanvasLayer

signal on_start
signal on_finished

@export var SfxStart : AudioStream

var cur_res : DialogueData
var id : int = 0

func _ready() -> void:
	hide()

func start(res: DialogueData) -> void:
	reset()
	cur_res = res
	show()
	$Anim.play("Show")
	$Boil.play("Boil")
	update()
	try_loop()
	on_start.emit()
	SfxMgr.play_sound(SfxStart, 0.8, 1.0)

var type_tween : Tween
func update() -> void:
	if get_cur_step().Portrait:
		%Portrait.show()
		%Portrait.texture = get_cur_step().Portrait
		%Text.show()
		%TextCenter.hide()
	else:
		%Portrait.hide()
		%Text.hide()
		%TextCenter.show()
	%Text.text = get_cur_step().Text
	%TextCenter.text = %Text.text
	%Text.modulate = get_cur_step().TextColor
	%TextCenter.modulate = %Text.modulate
	%Speaker.modulate = %Text.modulate
	%Speaker.text = get_cur_step().Speaker
	%ChangeDelay.wait_time = get_cur_step().BoxDuration
	
	#Logic for typewriter effect
	if type_tween: type_tween.kill()
	%Text.visible_characters = 0
	%TextCenter.visible_characters = 0
	type_tween = create_tween()
	if %TextCenter.visible:
		type_tween.tween_property(%TextCenter, "visible_characters", %TextCenter.text.length(), get_cur_step().TypewriterTime)
	else:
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
		print(id)

func exit() -> void:
	$Anim.play("Hide")
	await $Anim.animation_finished
	hide()
	on_finished.emit()

func reset() -> void:
	%ChangeDelay.stop()
	id = 0
	if type_tween: type_tween.kill()
	%Speaker.modulate = Color.WHITE
	%Text.modulate = Color.WHITE
	%TextCenter.modulate = Color.WHITE

func get_cur_step() -> DialogueStepData:
	return cur_res.Steps[id]
