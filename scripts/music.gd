extends AudioStreamPlayer

var main_theme: AudioStreamWAV = preload("res://assets/music/main_theme.wav")
var made_it_far: AudioStreamWAV = preload("res://assets/music/you_made_it_far.wav")

func _ready():
	stream = main_theme
	play()

func _on_finished():
	if stream == main_theme:
		stream = made_it_far
	else:
		stream = main_theme
	play()
