extends CharacterBody2D

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

enum AI_Type { BLICKY, PINKY, INKY, CLYDE }
enum GHOST_MODE {CHASE, SCATTER, FRIGHTENED }

@export var curr_ai := AI_Type.BLICKY
@export var curr_mode := GHOST_MODE.CHASE

@export var target : CharacterBody2D
@export var blinky_ref : CharacterBody2D

@export var ghost_sprite_frame : SpriteFrames
@export var tile_map_Layer : TileMapLayer
@export var tile_size : Vector2i
@export var is_inside_house = true

const SPEED = 100.0 
var curr_direction := Vector2.RIGHT
var target_position : Vector2
var start_pos = Vector2.ZERO

func _ready() -> void:
	if not tile_map_Layer:
		push_error('Please assign a tile map layer')
		return
		
	if ghost_sprite_frame:
		animated_sprite_2d.sprite_frames = ghost_sprite_frame
	
	tile_size = tile_map_Layer.tile_set.tile_size
	target_position = snap_to_grid_center(global_position)
	global_position = target_position
	
	curr_direction = choose_next_direction()
	target_position = global_position + (curr_direction * Vector2(tile_size))
	start_pos = global_position
	
func _physics_process(delta: float) -> void:
	if not is_inside_house:
		if not target or not tile_map_Layer:
			return
		
		var distance_to_target = global_position.distance_to(target_position)
		var move_distance = SPEED * delta
		
		if move_distance >= distance_to_target:
			global_position = target_position
			
			# Pick the next tile to target
			curr_direction = choose_next_direction()
			target_position = global_position + (curr_direction * Vector2(tile_size))
		else:
			global_position += curr_direction * move_distance

func snap_to_grid_center(pos: Vector2) -> Vector2:
	var map_coord = tile_map_Layer.local_to_map(pos)
	return tile_map_Layer.map_to_local(map_coord)

func choose_next_direction() -> Vector2:
	var directions = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	var valid_directions = []
	
	for dir in directions:
		if dir == -curr_direction:
			continue
		
		if not is_tile_blocked(dir):
			valid_directions.append(dir)
	
	if valid_directions.is_empty():
		return -curr_direction
	
	if valid_directions.size() == 1:
		return valid_directions[0]
	
	if curr_mode == GHOST_MODE.FRIGHTENED:
		return valid_directions.pick_random()
	
	if curr_mode == GHOST_MODE.SCATTER:
		return evaluate_closest_tile(valid_directions, get_target_scatter_tile())
		
	return ai_type_movement(valid_directions)

func is_tile_blocked(dir: Vector2) -> bool:
	var curr_map_coord = tile_map_Layer.local_to_map(global_position)
	var target_map_coord = curr_map_coord + Vector2i(dir)
	
	return tile_map_Layer.get_cell_source_id(target_map_coord) != -1

func ai_type_movement(valid_directions: Array) -> Vector2:
	var target_tile := Vector2i.ZERO
	
	match curr_ai:
		AI_Type.BLICKY:
			target_tile = get_blinky_target()
		AI_Type.PINKY:
			target_tile = get_pinky_target()
		AI_Type.INKY:
			target_tile = get_inky_target()
		AI_Type.CLYDE:
			target_tile = get_clyde_target()
			
	return evaluate_closest_tile(valid_directions, target_tile)
	
func evaluate_closest_tile(valid_directions: Array, target_tile: Vector2i) -> Vector2:
	var curr_grid_coord = tile_map_Layer.local_to_map(global_position)	
	var best_direction = curr_direction
	var shortest_distance = INF
	
	for dir in valid_directions:
		var test_tile_coord = curr_grid_coord + Vector2i(dir)
		var distance = test_tile_coord.distance_to(target_tile)
		
		if distance < shortest_distance:
			shortest_distance = distance
			best_direction = dir
	
	return best_direction

func get_pacman_grid_direction() -> Vector2i:
	var pacman_dir = Vector2i.ZERO
	if target.velocity.x > 0: pacman_dir = Vector2i.RIGHT
	elif target.velocity.x < 0: pacman_dir = Vector2i.LEFT
	elif target.velocity.y > 0: pacman_dir = Vector2i.DOWN
	elif target.velocity.y < 0: pacman_dir = Vector2i.UP
	
	return pacman_dir
	
func get_blinky_target() -> Vector2i:
	return tile_map_Layer.local_to_map(target.global_position)

func get_pinky_target() -> Vector2i:
	var pacman_grid_coord = tile_map_Layer.local_to_map(target.global_position)
	var pacman_dir = get_pacman_grid_direction() * 4	
	
	if get_pacman_grid_direction() == Vector2i.UP:
		pacman_dir += Vector2i.LEFT * 4
	
	return pacman_dir + pacman_grid_coord

func get_inky_target() -> Vector2i:
	if not blinky_ref:
		return get_blinky_target()
	
	var pacman_grid = tile_map_Layer.local_to_map(target.global_position)
	var blinky_grid = tile_map_Layer.local_to_map(blinky_ref.global_position)
	var intermediate_point = pacman_grid + (get_pacman_grid_direction() * 2)
	
	if get_pacman_grid_direction() == Vector2i.UP:
		intermediate_point += Vector2i.LEFT * 2
	
	var vector_to_intermediate = intermediate_point - blinky_grid
	return blinky_grid + (vector_to_intermediate * 2)

func get_clyde_target() -> Vector2i:
	var pacman_grid = tile_map_Layer.local_to_map(target.global_position)
	var curr_grid = tile_map_Layer.local_to_map(global_position)
	var distance_to_pacman = curr_grid.distance_to(pacman_grid)
	
	if distance_to_pacman > 8.0:
		return pacman_grid
	
	return get_target_scatter_tile()

func get_target_scatter_tile() -> Vector2i:
	match curr_ai:
		AI_Type.BLICKY: return Vector2i(25, -3)
		AI_Type.PINKY: return Vector2i(2, -3)
		AI_Type.INKY: return Vector2i(27, 31)
		AI_Type.CLYDE: return Vector2i(0, 31)
	return Vector2i.ZERO
	
func release_from_house() -> void:
	is_inside_house = false

func reset_position() -> void:
	global_position = start_pos
	set_physics_process(true)
	
	target_position = snap_to_grid_center(start_pos)
	curr_mode = GHOST_MODE.CHASE
	
	if curr_ai != AI_Type.BLICKY:
		is_inside_house = true	
