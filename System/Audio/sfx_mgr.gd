extends Node
#SfxMgr handles playing a new sound effect instance with provided params.

##Players the given sound, at the given volume, at the given pitch, independent of other sounds.
func play_sound(stream: AudioStream, volume: float, pitch: float) -> void:
	var audio = AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_linear = volume
	audio.pitch_scale = pitch
	add_child(audio)
	audio.play()
