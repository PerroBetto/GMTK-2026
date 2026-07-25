"""
Algae spawns and grows out slowly over time.
"""
class_name algae
extends StaticBody2D

@onready var collision_box: CollisionShape2D = $algae_collision
@onready var sprite: AnimatedSprite2D = $algae_sprite

@export var grid_pos: Array: set = set_grid_pos

enum states {GROWTH, PULSE}
var state: int = states.GROWTH


# Called when the node enters the scene tree for the first time.
func _ready():
	# disable collision
	# collision_box.disabled = true
	set_collision_layer_value(2, false)
	
	# grow out
	grow()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	
	if state == states.GROWTH:
		if sprite.frame == 4:
			state = states.PULSE
			sprite.animation = "pulse"
			sprite.play()
			set_collision_layer_value(2, true)
			# collision_box.disabled = false


func grow() -> void:
	"""
	When created, grow out slowly without collision.
	"""

	sprite.animation = "growth"
	sprite.play()

func set_grid_pos(pos: Array) -> void:
	grid_pos = pos

func destroy() -> void:
	self.get_parent().call("destroy_algae", grid_pos)