extends Node2D

@onready var player: CharacterBody2D = $player_body

var debug: Label  # debug for easier making

# Called when the node enters the scene tree for the first time.
func _ready():
	# add debug to testing room
	debug = Label.new()
	add_child(debug)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	# handle debug
	debug_handle()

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
	var player_debug: String = "Player:
	    velocity=" + str(player.velocity) + "
	    health=" + str(player.call("get_health")) + "
	    jumping=" + str(player.call("get_jumping"))

	# compile debug
	debug.text += player_debug