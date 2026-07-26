extends Node2D

@onready var line_1: Sprite2D = $line_sprite_1
@onready var line_2: Sprite2D = $line_sprite_2

@export var line_speed: int = 10

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	line_1.position.y += line_speed * delta
	line_2.position.y += line_speed * delta

	if line_1.position.y >= 560:
		line_1.position.y = -208
	
	if line_2.position.y >= 560:
		line_2.position.y = -208
