extends CanvasLayer

signal on_start
signal on_finished

@export var SfxStart : AudioStream

var cur_res : DialogueData
var id : int = 0
var active : bool = false

func _ready() -> void:
	%Arrow.hide()
	$Arrow.play("Arrow")
	hide()

func start(res: DialogueData) -> void:
	reset()
	cur_res = res
	show()
	$Anim.play("Show")
	$Boil.play("Boil")
	update()
	on_start.emit()
	SfxMgr.play_sound(SfxStart, 0.8, 1.0)
	active = true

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
	%Text.modulate.v += 0.5
	%TextCenter.modulate = %Text.modulate
	%Speaker.modulate = get_cur_step().TextColor
	%Speaker.text = get_cur_step().Speaker
	%ChangeDelay.wait_time = get_cur_step().BoxDuration
	%Arrow.hide()
	
	#Logic for typewriter effect
	if type_tween: type_tween.kill()
	%Text.visible_characters = 0
	%TextCenter.visible_characters = 0
	type_tween = create_tween()
	if %TextCenter.visible:
		type_tween.tween_property(%TextCenter, "visible_characters", %TextCenter.text.length(), get_cur_step().TypewriterTime)
	else:
		type_tween.tween_property(%Text, "visible_characters", %Text.text.length(), get_cur_step().TypewriterTime)
	await type_tween.finished
	type_tween.kill()
	type_tween = null
	%Arrow.show()

func _input(_event: InputEvent) -> void:
	if active:
		if Input.is_action_just_pressed("Jump") or Input.is_action_just_pressed("Throw"):
			if type_tween:
				type_tween.kill()
				type_tween = null
				if %TextCenter.visible:
					%TextCenter.visible_characters = -1
				else:
					%Text.visible_characters = -1
				%Arrow.show()
			else:
				try_loop()

func try_loop() -> void:
	id += 1
	if id >= cur_res.Steps.size():
		exit()
	else:
		update()
		print(id)

func exit() -> void:
	active = false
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
