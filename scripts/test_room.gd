extends Node

@export var player: CharacterBody2D
@export var countdown: Timer
@export var interface: Control
@export var algae_control: Node
@export var sfx_countdown: AudioStreamPlayer
@export var music_player: AudioStreamPlayer
@export var other_sfx: AudioStreamPlayer

# bobble emitter
@export var boble_emitter: Resource

# swing emitter
@export var swing_emitter: Node2D

# enemy spawner
@export var enemy_spawner: Node

var debug: Label  # debug for easier making

# game state
enum game_state { RUNNING, GAMEOVER }
var curr_state: int  # current state of the game

# own timer for total time
var total_time: float = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	# add debug to testing room
	curr_state = game_state.RUNNING  # playing
	debug = Label.new()
	debug.visible_characters = 0
	add_child(debug)

	# create first boble
	var boble = boble_emitter.create_boble()
	boble.boble_collected.connect(boble_collected)
	add_child(boble)

	get_tree().paused = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	total_time += _delta
	# handle debug
	debug_handle()

	# update interface
	interface_update()

	# update player if necessary
	player_update()

	if countdown.time_left <= 10 and not sfx_countdown.playing:
		sfx_countdown.call("play_sound", "warning")
		music_player.volume_db = -15
		interface.call("update_state", 1)
	elif countdown.time_left > 10:
		sfx_countdown.stop()
		interface.call("update_state", 0)
		music_player.volume_db = 0

	if Input.is_action_just_pressed("ui_close_dialog"):
		get_tree().quit()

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
		amount=" + str(algae_control.call("get_algae")) + "
		update_time=" + str(algae_control.call("get_update_timer"))

	# compile debug
	debug.text += player_debug + algae_debug

func interface_update() -> void:
	interface.call("update_label", countdown.time_left)
	interface.call("update_swings_amount", player.call("get_available_swings"))

	interface.call("update_time", total_time)

	# update can dash
	interface.call("update_can_dash", player.call("get_can_dash"))

func player_update() -> void:
	# check if the player can dash
	if (countdown.time_left > countdown.max_tank_life):
		player.can_dash = true
		enemy_spawner.call("set_state", 0)
	else:
		player.can_dash = false
		enemy_spawner.call("set_state", 1)

# --- signals ---

func boble_collected(time_value: float):
	# print("boble collected")
	interface.call("add_to_score", 5)
	countdown.call("update_timer", time_value)

	# create new boble
	var boble = boble_emitter.call("create_boble")
	boble.boble_collected.connect(boble_collected)
	add_child.call_deferred(boble)

	swing_emitter.call("decrease_timer", .5)

func _on_player_body_damage(damage: float):
	countdown.call("update_timer", -damage)
	other_sfx.call("play_sound", "damage")

# game over
func _on_countdown_timeout():
	get_tree().paused = true
	curr_state = game_state.GAMEOVER
	interface.call("enable_gameover")


func _on_swing_emit_swing_collect():
	# add to player swings
	player.call("add_swing")
	other_sfx.call("play_sound", "collect")


func _on_machete_hit(score: int):
	interface.call("add_to_score", score)


func _on_interface_restart_game():
	get_tree().reload_current_scene()
