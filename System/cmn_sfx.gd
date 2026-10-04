class_name CmnSfx extends AudioStreamPlayer

func play_sound(s: AudioStream) -> void:
	stop()
	stream = s
	play()
