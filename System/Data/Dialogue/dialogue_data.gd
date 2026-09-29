class_name DialogueData extends Resource

##The dialogue to show on screen. Each element is shown sequentially.
@export_multiline var Text : Array[String]
##The portraits to show on screen. Should match with the intended speaker at the same index in Text.
@export var Portraits : Array[Texture]
