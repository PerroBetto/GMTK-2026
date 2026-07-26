extends Node2D

signal swing_collect

@onready var swing_timer: Timer = $swing_timer

@export var swing_emitter: Resource
var rng = RandomNumberGenerator.new()

@export var max_time: float = 12.5

var bounds: Array[int] = [-16, 656]
var direction: int = 0
var position_x: int = 0

func _ready():
	swing_timer.start(max_time)

func _on_swing_timer_timeout():
	# decide random spot for direction
	if rng.randi() % 2 == 0:
		direction = 1
		position_x = bounds[0]
	else:
		direction = -1
		position_x = bounds[1]

	swing_emitter.direction_speed = rng.randf_range(5, 20)
	swing_emitter.direction_to_throw = Vector2(direction, 0)
	var swing = swing_emitter.call("create_refill")
	swing.position.x = position_x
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
