extends Control

signal restart_game

@onready var tank_time: Label = $tank_ui/label_container/time_label
@onready var tank_decimal: Label = $tank_ui/label_container/decimal_label
@onready var tank: TextureRect = $tank_ui/tanke_inline
@onready var swings_amount: Label = $swings/amount
@onready var score_time_ui: Control = $score_time
@onready var game_over_ui: Control = $gameover
@onready var dash_label: Label = $dash_label

# Called when the node enters the scene tree for the first time.
func _ready():
	game_over_ui.visible = false

enum states { CLEAR, WARN }
var state = states.CLEAR

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass;
	# if state == states.WARN:
	# 	tank.modulate = Color.RED
	# else:
	# 	tank.modulate = Color.WHITE


func update_label(new_time: float) -> void:
	# set whole value to tank_time
	var whole_time: int = int(new_time)
	tank_time.text = str(whole_time)
	tank_decimal.text = str(new_time-whole_time).substr(1, 3)
	tank.material.set_shader_parameter("liquid_level", new_time/25.0);


func update_swings_amount(new_amount: int) -> void:
	swings_amount.text = str(new_amount)

func update_time(time: float) -> void:
	score_time_ui.call("update_time", time)

func add_to_score(value: int) -> void:
	score_time_ui.call("add_score", value)

func enable_gameover() -> void:
	game_over_ui.visible = true
	game_over_ui.call("set_time", score_time_ui.call("get_time"))
	game_over_ui.call("set_score", score_time_ui.call("get_score"))


func _on_gameover_restart():
	restart_game.emit()

func update_can_dash(status: bool) -> void:
	dash_label.visible = status

func update_state(new_state: int) -> void:
	state = new_state as states
