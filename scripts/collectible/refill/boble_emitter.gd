class_name  BobleEmitter
extends Resource

var boble: PackedScene = preload("res://scenes/collectible/refill/boble.tscn")
var rng = RandomNumberGenerator.new()

# set bounds for spawning
@export var unit_bounds: Array[int] = [16, 7]  # first value x, second y
@export var unit_value: int = 32  # size of a unit in pixels
@export var top_left: Array[int] = [64, 128]  # top left of generation area

func create_boble() -> Area2D:
	# spawn a boble in a random position available.
	var boble_pos: Array[int]

	for i in range(2):
		boble_pos.append(rng.randi_range(1, unit_bounds[i]))
		boble_pos[i] = boble_pos[i] * 32 + top_left[i] - 16
	
	# instantiate and move boble into position
	var boble_instance: Node = boble.instantiate()
	boble_instance.position = Vector2(boble_pos[0], boble_pos[1])
	
	# print("made")
	return boble_instance