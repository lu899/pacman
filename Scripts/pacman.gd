extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
const SPEED = 250.0

var starting_pos := Vector2.ZERO
var can_take_damage = true

func _ready() -> void:
	starting_pos = global_position
	
func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("left", "right", 'up', "down")
	if direction:
		rotation = direction.angle()
		velocity = direction * SPEED
	move_and_slide()
	
	if can_take_damage:
		for i in range(get_slide_collision_count()):
			var collider := get_slide_collision(i).get_collider()
			
			if collider is CharacterBody2D:
				decrease_life()
				break

func decrease_life() -> void:
	can_take_damage = false
	set_physics_process(false)
	get_tree().current_scene.stop_enemies()
	
	Global.lives -= 1
	get_tree().current_scene.check_game_over()
	$ResetTimer.start()
	
func reset_position() -> void:
	global_position = starting_pos
	rotation = 0
	velocity = Vector2.ZERO
	can_take_damage = true
	set_physics_process(true)
	
func _on_reset_timer_timeout() -> void:
	if Global.lives > 0:
		reset_position()
		get_tree().current_scene.release_enemies()
