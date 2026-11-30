extends Area3D

signal triggered

func _on_entered(body):
	triggered.emit()
	set_deferred("monitoring",false)
	queue_free()
