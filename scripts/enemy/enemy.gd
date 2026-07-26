class_name Enemy
extends Area2D

@onready var sprite: AnimatedSprite2D = $enemy_sprite
@onready var sounds: AudioStreamPlayer = $bird_sounds

@export var edge_bounds: Array[int] = [16, 624]
@export var swoop_duration: float = 3
@export var speed: int = 10
@export var max_speed: int = 2

var direction_facing: bool = false  # false = right, true = left
var velocity_y: float = 0.0

enum states { FIND, SWOOP, DEAD}
var state: int

var tween

# Called when the node enters the scene tree for the first time.
func _ready():
	# set at correct direciton
	sprite.play()
	state = states.FIND
	direction_facing = false
	position = Vector2(edge_bounds[0], position.y)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if state == states.FIND:
		go_to_player(delta)
	elif state == states.SWOOP and not tween.is_running():
		state = states.FIND
	elif state == states.DEAD and not sounds.playing:
		call_deferred("queue_free")

func swoop() -> void:
	"""
	using tweens, swoop from on side of the screen to the other

	check if resting, and then check direction. 
	swoop from one side to the other with direcion.
	"""

	if tween and tween.is_running():
		return  # playing
	elif tween:
		tween.kill()

	tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_IN_OUT)

	var next_position: Vector2
	if direction_facing:
		next_position = Vector2(edge_bounds[0], position.y)
	else:
		next_position = Vector2(edge_bounds[1], position.y)
	
	direction_facing = not direction_facing

	tween.tween_property(self, "position", next_position, swoop_duration)
	sounds.call("play_sound", "attack_2")

func destroy() -> void:
	state = states.DEAD
	if tween:
		tween.kill()
	position = Vector2(-16, -16)
	sounds.call("play_sound", "death")

func go_to_player(delta: float) -> void:
	"""
	move in y direction to player y
	"""

	var player_y = get_parent().call("get_player_y")
	# var player_y = get_global_mouse_position().y

	if player_y > position.y:
		velocity_y += speed * delta
	else:
		velocity_y -= speed * delta
	
	if abs(velocity_y) > max_speed + abs(position.y - player_y):
		velocity_y = sign(velocity_y) * max_speed
	
	position.y += velocity_y


func _on_next_swoop_timeout():
	state = states.SWOOP
	swoop()
