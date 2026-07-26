class_name Player
extends CharacterBody2D

signal orient_shift
signal action_a
signal damage

@onready var sprite: AnimatedSprite2D = $player_anim_sprite
@onready var bubble: AnimatedSprite2D = $bubble_sprite
@onready var sounds: AudioStreamPlayer = $reg_sounds
@onready var dash_sound: AudioStreamPlayer = $dash_sound
@onready var death_sounds: AudioStreamPlayer = $death_sounds
@onready var dash_particles: GPUParticles2D = $dash_particles
@onready var particles: GPUParticles2D = $particles

var previous_frame: int

# movement variables
@export var speed: int = 1000  # how fast player gains momentum
@export var max_speed: int = 150  # also considered maximum speed
@export var jump_height: int = 400
@export var friction: float = .30

# dash speed
@export var dash_speed: int = 500

# movement states
var sprinting: float = 1  # speed increase if sprinting
@export var max_sprinting: float = 2  # maximum speed increase

var coyote_time: float  # allows the player to jump even after leaving platform
@export var max_coyote: float = 30  # frames allowing for coyote time
var jumping: bool = false: get = get_jumping  # detects when the player is actively jumping

@export var max_dash_time: int = 10  # 10 frames
var dash_timer: int
var dashing: bool = false  # set when player is dashing
var can_dash: bool = false: set = set_can_dash  # set when the player can dash during overtime

@export var available_swings: int = 0  # amount of swings the player can use

# invincibility
@export var max_invincibility: int = 30
var inv_timer: int

var machete_deplete: bool = true

# Called when the node enters the scene tree for the first time.
func _ready():
	# initialize variables
	sprinting = 1
	sprite.flip_h = false
	bubble.play()
	dash_timer = max_dash_time
	inv_timer = max_invincibility

	previous_frame = sprite.frame

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float):
	# move the player
	player_move(delta)
	# sprite.animation = "idle"
	update_player_animations()
	# check for swings
	swing_machete()

	# wrap
	if position.x > 656:
		position.x = -16
	if position.x < -16:
		position.x = 656

	# check invincibility
	if inv_timer > 0:
		inv_timer -= 1

	if can_dash and dashing:
		dash_particles.restart()
		dash_particles.emitting = true
	elif can_dash:
		particles.emitting = true
		dash_particles.emitting = false
	else:
		particles.emitting = false
		dash_particles.emitting = false

func player_move(delta: float):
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
	var input_vector: Vector2 = Input.get_vector("control_left", "control_right", "control_up", "control_down")

	# change horizontal flip
	if input_vector.x > 0:
		orient_shift.emit(false)
		sprite.flip_h = false
		bubble.position = Vector2(-6, 2)
	elif input_vector.x < 0:
		orient_shift.emit(true)
		sprite.flip_h = true
		bubble.position = Vector2(6, 2)

	player_dash(input_vector)

	# early return if dashing
	if dashing:
		move_and_slide()
		return

	# handle horizontal movement
	var x_vel_sign: float = sign(velocity.x)  # velocity sign for x

	# check if player rapidly switches from moving left to right
	if (input_vector.x != 0 and sign(input_vector.x) != x_vel_sign):
		# rapid switch
		self.velocity.x = self.velocity.x * .5

	# update horizontal velocity if applicable
	self.velocity.x += (input_vector.x * speed) * delta
	# self.velocity.x = clamp(self.velocity.x, -clamp_speed * sprinting, clamp_speed * sprinting)
	if abs(velocity.x) > max_speed * sprinting:
		self.velocity.x -= x_vel_sign * speed*2 * delta


	# check if not actively moving
	if (not input_vector.x and velocity.x != 0):
		velocity.x -= (abs(self.velocity.x) * friction) * x_vel_sign
		if abs(velocity.x) < 20:
			velocity.x = 0

	# vertical movement
	if (Input.is_action_pressed("control_down") and is_on_floor()):
		self.position.y += 1
		coyote_time = 0
		jumping = true

	if (Input.is_action_pressed("player_jump") and coyote_time > 0):
		self.velocity.y = -jump_height
		coyote_time = 0
		jumping = true
		sounds.call("play_sound", "jump")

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
		dash_timer = max_dash_time

	# print("coyote_time: " + str(coyote_time) + "\njumping: " + str(jumping))
	
	self.velocity.y += get_gravity().y * delta

	# apply to move_and_slide
	move_and_slide()

func update_player_animations() -> void:
	"""
	Update the player animations every frame.
	"""
	if (abs(velocity.x) > 20):
		sprite.animation = "run"
		sprite.play("run", sprinting)
	if (velocity.y != 0):
		sprite.animation = "jump"

	if (velocity.is_zero_approx()):
		sprite.play("idle")
	
	# check if we should play footstep sound
	if sprite.animation == "run" and (sprite.frame == 1 or sprite.frame == 3) and sprite.frame != previous_frame:
		sounds.call("play_sound", "footstep")
	
	previous_frame = sprite.frame

func player_dash(input_vector: Vector2) -> void:
	"""
	Player dash mechanic.

	check if in air. If so, the next jump executes a dash in the direction
	corresponding to the input vector.
	"""

	# check if the player can dash
	if can_dash and not dashing and dash_timer > 0:
		# check if the player is in air and they press the jump button
		if (Input.is_action_just_pressed("player_jump") and velocity.y != 0):
			# set dash true
			dashing = true
			dash_timer = max_dash_time
			dash_sound.call("play_sound", "dash")
	
	if dashing:
		velocity = input_vector * dash_speed
		dash_timer-=1

		# check for collisions
		# if is_on_wall() or is_on_ceiling() or is_on_floor():
		# 	dashing = false

	if dashing and dash_timer <= 0:
		dashing = false

func swing_machete() -> void:
	"""
	check for input and available swings >= 0.
	"""

	if (Input.is_action_just_pressed("player_action_a") and available_swings > 0):
		action_a.emit()
	
func damage_tank(amount: float) -> void:
	"""
	emit damage, and begin ticking down invincibility
	"""

	# not invincible
	if inv_timer <= 0:
		inv_timer = max_invincibility
		damage.emit(amount)

func add_swing() -> void:
	# add a single swing
	available_swings += 1

# --- getters ---

func get_jumping():
	return jumping

func get_can_dash():
	return can_dash

func get_available_swings():
	return available_swings

func get_inv_timer():
	return inv_timer

# --- setters ---

func set_can_dash(status: bool) -> void:
	can_dash = status


func _on_stuck_check_body_entered(body: Node2D):
	if body is Algae:
		if not death_sounds.playing:
			death_sounds.call("play_sound", "algae")
		damage_tank(5)

func _on_machete_hit(_value: int):
	if machete_deplete:
		available_swings -= 1
		machete_deplete = false


func _on_machete_reset():
	machete_deplete = true


func _on_stuck_check_area_entered(area: Area2D):
	if area is Enemy:
		damage_tank(5)
