extends Node2D

signal swing_collect

@onready var swing_timer: Timer = $swing_timer

@export var swing_emitter: Resource
var rng = RandomNumberGenerator.new()

@export var max_time: float = 12.5

func _ready():
	swing_timer.start(max_time)

func _on_swing_timer_timeout():
	swing_emitter.direction_speed = rng.randf_range(5, 20)
	var swing = swing_emitter.call("create_refill")
	swing.collect.connect(swing_collected)
	add_child.call_deferred(swing)

	swing_timer.start(max_time)

func swing_collected() -> void:
	swing_collect.emit()

func decrease_timer(amount: float) -> void:
	if swing_timer.time_left - amount <= 0:
		swing_timer.start(0.001)
	else:
		swing_timer.start(swing_timer.time_left - amount)
