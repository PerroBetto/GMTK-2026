extends RigidBody2D

signal collect

@onready var sounds: AudioStreamPlayer = $collect_sound

func _on_collect_detect_body_entered(body: Node2D):
	if body is Player:
		collect.emit()
		call_deferred("queue_free")
