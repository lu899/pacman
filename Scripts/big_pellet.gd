extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.name == 'Pacman':
		get_tree().current_scene.go_frightened_mode()
		get_tree().current_scene.update_score(100)
		queue_free()
