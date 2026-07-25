extends Node

@export var player: CharacterBody2D
@export var countdown: Timer
@export var interface: Control
@export var algae_control: Node
@export var sfx_countdown: AudioStreamPlayer
@export var music_player: AudioStreamPlayer

# bobble emitter
@export var boble_emitter: Resource

# swing emitter
@export var swing_emitter: Node2D

var debug: Label  # debug for easier making

# Called when the node enters the scene tree for the first time.
func _ready():
	# add debug to testing room
	debug = Label.new()
	debug.visible_characters = 0
	add_child(debug)

	# create first boble
	var boble = boble_emitter.create_boble()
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

	if countdown.time_left <= 10 and not sfx_countdown.playing:
		sfx_countdown.call("play_sound", "warning")
		music_player.volume_db = -15
	elif countdown.time_left > 10:
		sfx_countdown.stop()
		music_player.volume_db = 0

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
		can_dash=" + str(player.call("get_can_dash")) + "
		swings=" + str(player.call("get_available_swings")) + "
		invinc=" + str(player.call("get_inv_timer"))

	# var countdown_debug: String = "\nCountdown:
	# 	max_life=" + str(countdown.call("get_max_tank_life")) + "
	# 	time=" + str(countdown.time_left)

	var algae_debug: String = "\nAlgae:
		amount=" + str(algae_control.call("get_algae"))

	# compile debug
	debug.text += player_debug + algae_debug

func interface_update() -> void:
	interface.call("update_label", countdown.time_left)
	interface.call("update_swings_amount", player.call("get_available_swings"))

func player_update() -> void:
	# check if the player can dash
	if (countdown.time_left > countdown.max_tank_life):
		player.can_dash = true
	else:
		player.can_dash = false

# --- signals ---

func boble_collected(time_value: float):
	# print("boble collected")
	countdown.call("update_timer", time_value)

	# create new boble
	var boble = boble_emitter.call("create_boble")
	boble.boble_collected.connect(boble_collected)
	add_child.call_deferred(boble)

	swing_emitter.call("decrease_timer", .5)

func _on_player_body_damage(damage: float):
	countdown.call("update_timer", -damage)

func _on_countdown_timeout():
	get_tree().paused = true


func _on_swing_emit_swing_collect():
	# add to player swings
	player.call("add_swing")
