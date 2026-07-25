extends Node

@onready var enemy_timer: Timer = $enemy_timer

var enemy: PackedScene = preload("res://scenes/enemy/enemy.tscn")

@export var player: CharacterBody2D

@export var max_enemies: int = 3
@export var enemy_spawn_timer: float = 10

var enemies_in_play: int = 0

enum states { ACTIVE, INACTIVE }
var state: int

# Called when the node enters the scene tree for the first time.
func _ready():
	state = states.INACTIVE
	enemy_timer.start(enemy_spawn_timer)

func create_enemy() -> void:
	"""
	check we can still make an enemy and if we can, make one
	"""

	# if not enemies_in_play < max_enemies:
	# 	return
	if state == states.INACTIVE:
		return

	var enemy_instance: Area2D = enemy.instantiate()
	enemy_instance.position.y = -16
	add_child(enemy_instance)

func get_player_y() -> float:
	return player.position.y

func _on_enemy_timer_timeout():
	create_enemy()

func set_state(new_state: int) -> void:
	state = new_state
