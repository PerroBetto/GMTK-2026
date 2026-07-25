"""
Machete item

can be collected, and cuts down enemies.
"""
extends Node2D

signal hit
signal reset

@onready var sprite: Sprite2D = $machete_sprite
@onready var attack_box: Area2D = $attack_box
@onready var sounds: AudioStreamPlayer = $sound_manager


# positional values
var offset_pos: Vector2 = Vector2(0, 6)
var orientation: bool = false

# rotation values
var tween
@export var top_swing: float = 0
@export var bottom_swing: float = PI
@export var swing_duration: float = 1  # measured in seconds

# machete state
enum states {GROUNDED, EQUIPPED, SWINGING}
var state: int

# machete swing cooldown
@export var swing_cooldown: int = 10  # measured in frames
var swing_timer: int

var swing_state: bool = true  # true for top, false for bottom

# Called when the node enters the scene tree for the first time.
func _ready():
	# set state
	self.rotation = top_swing
	self.modulate.a = 0
	attack_box.monitoring = false
	state = states.EQUIPPED
	swing_timer = swing_cooldown
	position = offset_pos


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if (state == states.SWINGING and not tween.is_running()):
		self.rotation = top_swing
		attack_box.monitoring = false
		self.modulate.a = 0
		state = states.EQUIPPED
		reset.emit()

# animation
func swing_machete() -> void:
	"""kill previous animation"""
	if tween:
		tween.kill()
	
	tween = create_tween()

	# set base tween properties
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)

	sprite.flip_h = orientation
	self.rotation = top_swing
	tween.tween_property(self, "rotation", -bottom_swing if orientation else bottom_swing, swing_duration)
	sounds.call("play_sound", "slash")


# change orientation when player does
func _on_player_body_orient_shift(shift: bool):
	"""
	false = facing right
	true = facing left

	this is really bad lol
	"""
	if orientation != shift:
		if tween:
			tween.kill()
		rotation = -rotation

	orientation = shift
	# if orientation:
	# 	offset_pos.x = -5
	# else:
	# 	offset_pos.x = 5

	# position.x = offset_pos.x
	sprite.flip_h = orientation

# detect algae
func _on_attack_box_body_entered(body: Node2D):
	if body is Algae:
		body.call("destroy")
		hit.emit(1)

func _on_player_body_action_a():
	state = states.SWINGING
	attack_box.monitoring = true
	self.modulate.a = 1
	swing_machete()


func _on_attack_box_area_entered(area: Area2D):
	if area is Enemy:
		area.call("destroy")
		hit.emit(10)
