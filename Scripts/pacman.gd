extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@export var game_over_scene : PackedScene
const SPEED = 250.0

func _physics_process(_delta: float) -> void:
	# Get the input direction and handle the movement/deceleration.
	var direction = Input.get_vector("left", "right", 'up', "down")
	if direction:
		rotation = direction.angle()
		velocity = direction * SPEED
	move_and_slide()
	
	for i in range(get_slide_collision_count()):
		var collider := get_slide_collision(i).get_collider()
		
		if collider is CharacterBody2D:
			get_tree().change_scene_to_packed(game_over_scene)
