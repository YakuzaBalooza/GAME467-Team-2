class_name CmnSfx extends AudioStreamPlayer
#Simple script to play the given sound effect on this AudioStreamPlayer.
#Useful for having one audio source be able to play multiple sounds with one function.

##Plays the given sound, stopping a previously played sound from this source.
func play_sound(s: AudioStream) -> void:
	stop()
	stream = s
	play()
