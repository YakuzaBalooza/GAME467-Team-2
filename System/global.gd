extends Node
#This is a Global script and holds a variety of data needed by a variety of objects.

##Current reference to Player object.
var player : Player
##Current reference to GameCamera object.
var camera : GameCamera
##Current Screen the player is on/in, to prevent weird re-entry that might happen.
var cur_screen : Screen
