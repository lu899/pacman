extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == 'Pacman':
		get_tree().current_scene.on_dot_eaten()
		queue_free()
		
