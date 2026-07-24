extends Node

@export var player: CharacterBody2D
@export var countdown: Timer
@export var interface: Control

# bobble emitter
@export var emitter: Resource

var debug: Label  # debug for easier making

# Called when the node enters the scene tree for the first time.
func _ready():
	# add debug to testing room
	debug = Label.new()
	add_child(debug)

	# create first boble
	var boble = emitter.create_boble()
	boble.boble_collected.connect(boble_collected)
	add_child(boble)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	# handle debug
	debug_handle()

	# update interface
	interface_update()

	# update player if necessary
	player_update()

# called every frame.
func debug_handle():
	# check if we should show the debug menu
	if (Input.is_action_just_pressed("ui_debug")):
		if debug.visible_characters == 0:
			debug.visible_characters = -1
		else:
			debug.visible_characters = 0

	# reset debug
	debug.text = ""

	# set debug player values
	var player_debug: String = "\nPlayer:
		velocity=" + str(player.velocity) + "
		jumping=" + str(player.call("get_jumping")) + "
		can_dash=" + str(player.call("get_can_dash"))

	var countdown_debug: String = "\nCountdown:
		max_life=" + str(countdown.call("get_max_tank_life")) + "
		time=" + str(countdown.time_left)

	# compile debug
	debug.text += player_debug

func interface_update() -> void:
	interface.call("update_label", countdown.time_left)

func player_update() -> void:
	# check if the player can dash
	if (countdown.time_left > countdown.max_tank_life):
		player.can_dash = true
	else:
		player.can_dash = false

# --- signals ---

func boble_collected(time_value: float):
	# print("boble collected")
	countdown.start(countdown.time_left + time_value)
	countdown.call("update_timer", time_value)

	# create new boble
	var boble = emitter.call("create_boble")
	boble.boble_collected.connect(boble_collected)
	add_child.call_deferred(boble)

func _on_countdown_timeout():
	get_tree().paused = true
