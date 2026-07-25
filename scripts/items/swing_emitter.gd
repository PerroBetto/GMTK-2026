"""
Emmits swing refills from its position.
"""
class_name SwingEmitter
extends Resource

var swing_refill: PackedScene = preload("res://scenes/items/collect_swing.tscn")

# direction to throw the collectible
@export var direction_to_throw: Vector2 = Vector2(1, 0)
@export var direction_speed: int = 10

func create_refill() -> PhysicsBody2D:
	# create a new refill and return it
	var swing_instance: Node = swing_refill.instantiate()
	swing_instance.apply_impulse(direction_to_throw * direction_speed)

	return swing_instance