extends Camera2D

@export var shake_strength_max: float = 10
@export var shake_fade: float = 5
var shake_strength: float

var rng = RandomNumberGenerator.new()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0, shake_fade * delta)

	offset = Vector2(rng.randf_range(-shake_strength, shake_strength), rng.randf_range(-shake_strength, shake_strength))


func _on_player_body_damage(amount: int):
	screen_shake(amount)

func screen_shake(added: int) -> void:
	"""
	apply screenshake
	"""
	shake_strength = shake_strength_max + added
	print(shake_strength)