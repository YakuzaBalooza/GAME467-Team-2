extends CanvasLayer
#DialogueMain is the main way of doing cutscenes.
#Call start() with provided data to begin a cutscene.
#Signals also exist for extended functionality, allowing for actions between start()'s.

##Emitted when a cutscene starts.
signal on_start
##Emitted when a cutscene has finished, including the exit animation.
signal on_finished

##The sound to play when a cutscene begins.
@export var SfxStart : AudioStream

##Current dialogue data being used in current cutscene.
var cur_res : DialogueData
##Current step (index) into dialogue step array.
var id : int = 0
##Whether a cutscene is active or not, used for processing text advance input.
var active : bool = false

func _ready() -> void:
	#Initialize by hiding itself
	%Arrow.hide()
	$Arrow.play("Arrow")
	hide()

##Begins a cutscene, using provided DialougeData.
func start(res: DialogueData) -> void:
	#Initialize by resetting values (prevent data carry over) and setting res ref
	reset()
	cur_res = res
	
	#Show and play animations
	show()
	$Anim.play("Show")
	$Boil.play("Boil")
	
	#Initialize further with first text box, sound effects, etc.
	update()
	on_start.emit()
	SfxMgr.play_sound(SfxStart, 0.8, 1.0)
	
	#Set cutscene as being active when everything about initializing one is done
	active = true

##Current tween used for typewriter effect.
var type_tween : Tween
##Updates text box to show current cutscene step's information (portrait, text, etc.).
func update() -> void:
	#Portrait set logic
	if get_cur_step().Portrait: #If Portrait is valid, set it and hide center text.
		%Portrait.show()
		%Portrait.texture = get_cur_step().Portrait
		%Text.show()
		%TextCenter.hide()
	else: #Otherwise, hide portrait and show center text (as if it were just narrator or unknown speaker)
		%Portrait.hide()
		%Text.hide()
		%TextCenter.show()
	
	#Set text strings
	%Text.text = get_cur_step().Text
	%TextCenter.text = %Text.text
	%Speaker.text = get_cur_step().Speaker
	
	#Set colors of text labels, body text gets arbitrary value increase (improves readability)
	%Text.modulate = get_cur_step().TextColor
	%Text.modulate.v += 0.5
	%TextCenter.modulate = %Text.modulate
	%Speaker.modulate = get_cur_step().TextColor
	
	#Timer is unused, from when text auto advanced
	%ChangeDelay.wait_time = get_cur_step().BoxDuration
	
	#Hide arrow indicating text can be advanced, to prep for typewriter effect
	%Arrow.hide()
	
	#Logic for typewriter effect
	if type_tween: #Kill tween if another already exists (mostly a safety check)
		type_tween.kill()
	type_tween = create_tween()
	#Reset text visible characters to show nothing
	%Text.visible_characters = 0
	%TextCenter.visible_characters = 0
	#Do tween of visible characters on visible text label
	if %TextCenter.visible:
		type_tween.tween_property(%TextCenter, "visible_characters", %TextCenter.text.length(), get_cur_step().TypewriterTime)
	else:
		type_tween.tween_property(%Text, "visible_characters", %Text.text.length(), get_cur_step().TypewriterTime)
	await type_tween.finished
	#Kill type tween when done, show arrow indicating text can be advanced
	type_tween.kill()
	type_tween = null
	%Arrow.show()

#Logic for text advance input
func _input(_event: InputEvent) -> void:
	#Only process input if cutscene is active.
	if active:
		#Jump and Throw are both checked so both spacebar and left click can advance text
		if Input.is_action_just_pressed("Jump") or Input.is_action_just_pressed("Throw"):
			if type_tween: #If type tween is active, kill it and run logic as if it ended
				type_tween.kill()
				type_tween = null
				if %TextCenter.visible:
					%TextCenter.visible_characters = -1
				else:
					%Text.visible_characters = -1
				%Arrow.show()
			else:
				try_loop() #If no type tween, then try for next cutscene step

##Checks and performs the next cutscene step, if it exists. Exits cutscene if at end of steps.
func try_loop() -> void:
	id += 1 #Increment step index
	if id >= cur_res.Steps.size():
		exit() #Exit cutscene if next step doesn't exist (would be array OoB)
	else:
		update() #Do next step if it does exist

##Stop the cutscene and exit with an animation.
func exit() -> void:
	active = false
	$Anim.play("Hide")
	await $Anim.animation_finished
	hide()
	on_finished.emit()

##Resets cutscene data to defaults (reset index, kill tweens, etc.).
func reset() -> void:
	%ChangeDelay.stop()
	id = 0
	if type_tween: type_tween.kill()
	%Speaker.modulate = Color.WHITE
	%Text.modulate = Color.WHITE
	%TextCenter.modulate = Color.WHITE

##Gets the current cutscene step's information.
func get_cur_step() -> DialogueStepData:
	return cur_res.Steps[id]
