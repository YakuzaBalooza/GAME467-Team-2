class_name DialogueStepData extends Resource

##The dialogue to show on screen for this dialogue step.
@export_multiline var Text : String = "MISSING DIALOGUE TEXT."
##The speaker for this text box.
@export var Speaker : String = "Leif"
##The portrait to show on screen.
@export var Portrait : Texture
##The time (in seconds) it takes for Text to typewriter display on screen.
@export var TypewriterTime : float = 1.0
##The time (in seconds) this text box will be on screen for.
@export var BoxDuration : float = 2.0
##The color of text for this text box.
@export var TextColor : Color = Color.WHITE
