"""
algae control node.

Place a new algae on an interval.
hold algae data.
"""
extends Node

# algae scene
var algae_scene: PackedScene = preload("res://scenes/tiles/algae.tscn")

@onready var sound_growth: AudioStreamPlayer = $algae_grow
@onready var sound_death: AudioStreamPlayer = $algae_death

# timing values
@export var next_algae_time: float = 15
@export var update_algae_time: float = 4

@onready var next_timer: Timer = $next_algae
@onready var update_timer: Timer = $update_algae

# rng
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

@export var algae_bounds: Array[int] = [36, 14]  # tile bounds for algae
@export var unit_value: int = 16  # size of a single algae unit
@export var top_left: Array[int] = [32, 128]  # top left of first tile

@export var max_algae: int = 150

enum states {SPAWNING, PAUSED_NEXT, PAUSED_ALL}
@export var state: int = states.SPAWNING

var algae_in_play: Dictionary  # dictionary containing all algae on field

# Called when the node enters the scene tree for the first time.
func _ready():
	next_timer.start(next_algae_time)
	update_timer.start(update_algae_time)

func create_algae() -> void:
	"""
	Create a single algae on the field. Ensure there are no algae at play.
	"""

	if len(algae_in_play) == algae_bounds[0] * algae_bounds[1]:
		# print("cant create more algae")
		return

	var algae_grid_pos: Array[int]
	
	for i in range(2):
			algae_grid_pos.append(rng.randi_range(1, algae_bounds[i]))

	var check = 0
	while check < 5:
		for i in range(2):
			algae_grid_pos[i] = rng.randi_range(1, algae_bounds[i])
		
		if create_algae_at(algae_grid_pos):
			break
		
		check += 1
	
	if check >= 5:
		# print("didnt find a spot")
		return

func create_algae_at(algae_pos: Array) -> bool:
	"""
	attempt to create algae at a position. returns true if success
	"""

	# check if one already exists there
	if algae_in_play.has(str(algae_pos)):
			return false
	
	# check that requested algae is within bounds
	for i in range(2):  # two checks, both in x and y
		if algae_pos[i] > algae_bounds[i] or algae_pos[i] < 1:
			return false
	
	# create algae
	var algae_instance_pos: Array[int]
	for i in range(2):
		algae_instance_pos.append(algae_pos[i])
		algae_instance_pos[i] = algae_instance_pos[i] * unit_value + top_left[i] - 8
	
	var algae_instance: StaticBody2D = algae_scene.instantiate()
	algae_instance.position = Vector2(algae_instance_pos[0], algae_instance_pos[1])
	algae_instance.call("set_grid_pos", algae_pos)
	algae_in_play.set(str(algae_pos), algae_instance)

	add_child(algae_instance)
	sound_growth.call("play_sound", "growth")
	return true


func destroy_algae(algae_pos: Array):
	"""
	check if algae exists there and if it does, free it.
	"""

	if algae_in_play.has(str(algae_pos)):
		algae_in_play[str(algae_pos)].queue_free()
		algae_in_play.erase(str(algae_pos))
		sound_death.call("play_sound", "death")

func get_algae_neighbors(algae_pos: Array) -> int:
	"""
	returns the total amount of neighbors for an algae.

	returns -1 if algae doesn't exist.
	"""

	# check that the algae even exists
	if not algae_in_play.has(str(algae_pos)):
		return -1  # algae doesn't exist

	var total_neighbors: int = 0
	for i in range(3):
		for j in range(3):
			var neighbor: String = str([algae_pos[0] + (i-1), algae_pos[1] + (j-1)])
			if neighbor == str(algae_pos):
				continue
			if algae_in_play.has(neighbor):
				total_neighbors += 1

	return total_neighbors

func update_algae() -> void:
	"""
	update all algae at play. 

	Rules: 
		grow if there are less than 4 neighbors.
		die if there are 6 or more neighbors.
	"""

	# dictionary to not affect the original
	var items: Dictionary = algae_in_play.duplicate(true)

	for algae_key in items:
		# convert key to array, and gather neighbors
		var algae_array: Array = str_to_var(algae_key)
		var neighbors: int = get_algae_neighbors(algae_array)

		if neighbors <= 5:
			# grow
			for i in range(2):
				algae_array[i] += rng.randi_range(-1, +1)
			create_algae_at(algae_array)

		elif neighbors >= 7:
			destroy_algae(algae_array)
	
	# check algae at play and change timing accordingly
	var algae_count: int = get_algae()
	if algae_count > max_algae:
		state = states.PAUSED_ALL
	elif algae_count > max_algae * .5:
		state = states.PAUSED_NEXT
	update_timer.start(update_algae_time + (20 * float(algae_count)/max_algae))

func get_algae() -> int:
	return len(algae_in_play)

func get_update_timer() -> float:
	return update_timer.time_left

func _on_next_algae_timeout():
	if state == states.SPAWNING:
		create_algae()

func _on_update_algae_timeout():
	if state == states.SPAWNING or state == states.PAUSED_NEXT:
		update_algae()
	elif get_algae() < max_algae:
		state = states.PAUSED_NEXT

# timer funcitons

func stop_next_timer() -> void:
	next_timer.stop()

func stop_update_timer() -> void:
	update_timer.stop()