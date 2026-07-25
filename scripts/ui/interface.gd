extends Control

@onready var tank_time: Label = $tank_ui/label_container/time_label
@onready var tank_decimal: Label = $tank_ui/label_container/decimal_label
@onready var swings_amount: Label = $swings/amount

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass

func update_label(new_time: float) -> void:
	# set whole value to tank_time
	var whole_time: int = int(new_time)
	tank_time.text = str(whole_time)
	tank_decimal.text = str(new_time-whole_time).substr(1, 3)

func update_swings_amount(new_amount: int) -> void:
	swings_amount.text = str(new_amount)