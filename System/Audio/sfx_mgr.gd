extends Node

func play_sound(stream: AudioStream, volume: float, pitch: float) -> void:
	var audio = AudioStreamPlayer.new()
	audio.stream = stream
	audio.volume_linear = volume
	audio.pitch_scale = pitch
	add_child(audio)
	audio.play()
