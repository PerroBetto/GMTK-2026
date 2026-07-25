extends Control

signal restart

@onready var time_label: Label = $v_box/time
@onready var score_label: Label = $v_box/score

func set_time(time: String) -> void:
	time_label.text = time

func set_score(score: String) -> void:
	score_label.text = score

func _on_button_pressed():
	restart.emit()
