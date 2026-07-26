extends Area2D

signal boble_collected

@onready var sounds: AudioStreamPlayer = $collect_sound

@export var value: float = 5

enum states { ALIVE, DEAD }
var state = states.ALIVE

var original_pos: Vector2

# Called when the node enters the scene tree for the first time.
func _ready():
	original_pos = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	position.x = original_pos.x + sin(Time.get_ticks_msec() * .01)
	position.y = original_pos.y + sin(Time.get_ticks_msec() * .005)
	rotation+=PI * 2 * delta

	if state == states.DEAD:
		if not sounds.playing:
			call_deferred("queue_free")

# detect when the player collects this node
func _on_body_entered(_body: Node2D):
	if state == states.DEAD:
		return
	boble_collected.emit(value)
	sounds.call("play_sound", "collect")
	state = states.DEAD
	original_pos = Vector2(-36, -36)
