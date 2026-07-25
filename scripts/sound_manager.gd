extends AudioStreamPlayer

@export var sound_effects: Dictionary[String, AudioStream]

func play_sound(sound: String) -> void:
	# play the sound if it exists

	if sound_effects.has(sound):
		if stream == sound_effects[sound]:
			play()
			return
		stream = sound_effects[sound]
		play()
