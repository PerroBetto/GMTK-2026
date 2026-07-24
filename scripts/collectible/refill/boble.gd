extends Area2D

signal boble_collected

@export var value: float = 5

var original_pos: Vector2

# Called when the node enters the scene tree for the first time.
func _ready():
	original_pos = position


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	position.x = original_pos.x + sin(Time.get_ticks_msec() * .01)
	position.y = original_pos.y + sin(Time.get_ticks_msec() * .005)

# detect when the player collects this node
func _on_body_entered(body: Node2D):
	boble_collected.emit(value)
	call_deferred("queue_free")
