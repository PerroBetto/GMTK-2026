extends RigidBody2D

signal collect


# Called when the node enters the scene tree for the first time.
func _ready():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	pass


func _on_collect_detect_body_entered(body: Node2D):
	if body is Player:
		collect.emit()
		call_deferred("queue_free")
