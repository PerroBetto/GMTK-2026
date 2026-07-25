extends Control

@onready var time_label: Label = $v_box/time
@onready var score_label: Label = $v_box/score

var minutes: int = 0
var seconds: int = 0
var milliseconds: int = 0
var score: int = 0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	time_label.text = str(minutes) + ":" + str(seconds) + "." + str(milliseconds)
	score_label.text = "score: " + str(score)

func update_time(time: float) -> void:
	"""
	update the total time
	"""
	minutes = int(time) / 60
	seconds = int(time) % 60
	milliseconds = (time - seconds) * 10


func add_score(value: int) -> void:
	"""
	add value to total score
	"""
	score += value

func get_time() -> String:
	return time_label.text

func get_score() -> String:
	return score_label.text
