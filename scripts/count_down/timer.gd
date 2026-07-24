extends Timer

@export var max_tank_life: float = 30 : get = get_max_tank_life
@export var true_max: float = 35 : get = get_true_max

# Called when the node enters the scene tree for the first time.
func _ready():
	start(max_tank_life/2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func update_timer(added_time: float) -> void:
	# check to make sure we dont surpass true_max
	if (time_left + added_time > true_max):
		start(true_max)
	else:
		start(time_left + added_time)

# --- getters ---

func get_max_tank_life() -> float:
	return max_tank_life

func get_true_max() -> float:
	return true_max