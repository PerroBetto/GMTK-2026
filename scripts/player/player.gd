extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $player_anim_sprite
@onready var bubble: AnimatedSprite2D = $bubble_sprite

# variables
@export var health: int = 10

# movement variables
@export var speed: int = 1000  # how fast player gains momentum
@export var clamp_speed: int = 150  # also considered maximum speed
@export var jump_height: int = 400
@export var friction: float = .30

# movement states
var sprinting: float = 1  # speed increase if sprinting
@export var max_sprinting: float = 2  # maximum speed increase

var coyote_time: float  # allows the player to jump even after leaving platform
@export var max_coyote: float = 30  # frames allowing for coyote time
var jumping: bool = false  # detects when the player is actively jumping

# Called when the node enters the scene tree for the first time.
func _ready():
	# initialize variables
	sprinting = 1
	sprite.flip_h = false
	bubble.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float):
	# move the player
	_player_move(delta)
	# sprite.animation = "idle"

# -- getters --
func get_health():
	return health

func get_jumping():
	return jumping


func _player_move(delta: float):
	"""
	Handles player movement through inputs
	"""
	# check for player sprint
	if (Input.is_action_pressed("player_sprint") and sprinting < max_sprinting):
		sprinting += .25
	elif sprinting > 1:
		sprinting -= .25
	else: 
		sprinting = 1

	# obtain input vector
	var input_vector: Vector2 = Input.get_vector("control_left", "control_right", "player_jump", "control_up")

	# change horizontal flip
	if input_vector.x > 0:
		sprite.flip_h = false
		bubble.position = Vector2(-6, 2)
	elif input_vector.x < 0:
		sprite.flip_h = true
		bubble.position = Vector2(6, 2)

	# handle horizontal movement
	var x_vel_sign: float = sign(velocity.x)  # velocity sign for x

	# check if player rapidly switches from moving left to right
	if (input_vector.x != 0 and sign(input_vector.x) != x_vel_sign):
		# rapid switch
		self.velocity.x = self.velocity.x * .5

	# update horizontal velocity if applicable
	self.velocity.x += (input_vector.x * speed) * delta
	self.velocity.x = clamp(self.velocity.x, -clamp_speed * sprinting, clamp_speed * sprinting)

	# check if not actively moving
	if (not input_vector.x and velocity.x != 0):
		velocity.x -= (abs(self.velocity.x) * friction) * x_vel_sign
		if abs(velocity.x) < 20:
			velocity.x = 0

	if (velocity.x != 0):
		sprite.animation = "run"
		sprite.play("run", sprinting)
	if (velocity.y != 0):
		sprite.animation = "jump"

	if (velocity.is_zero_approx()):
		sprite.play("idle")

	# vertical movement
	if (Input.is_action_pressed("player_jump") and coyote_time > 0):
		self.velocity.y = -jump_height
		coyote_time = 0
		jumping = true
	if (Input.is_action_just_released("player_jump") and jumping):
		self.velocity.y = self.velocity.y * .5
		jumping = false
	if (jumping and self.velocity.y >= 0):
		jumping = false

	# update coyote time
	if (not is_on_floor() and coyote_time > 0):
		coyote_time -= 1
	elif velocity.y == 0 and is_on_floor():
		coyote_time = max_coyote

	# print("coyote_time: " + str(coyote_time) + "\njumping: " + str(jumping))
	
	self.velocity.y += get_gravity().y * delta

	# apply to move_and_slide
	move_and_slide()
