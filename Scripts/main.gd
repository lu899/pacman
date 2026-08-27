extends Node2D

@onready var ui: CanvasLayer = $UI
@onready var blinky: CharacterBody2D = $Blinky
@onready var pinky: CharacterBody2D = $Pinky
@onready var inky: CharacterBody2D = $Inky
@onready var clyde: CharacterBody2D = $Clyde
@onready var path_layer: TileMapLayer = $PathLayer
@onready var score_label : Label = $UI/MarginContainer/HBoxContainer/ScoreLabel
@onready var high_score_label : Label = $UI/MarginContainer/HBoxContainer/HighScoreLabel

@export var pellet_scene : PackedScene
@export var big_pellet_scene : PackedScene
@export var game_over_scene : PackedScene

const INACTIVITY_LIMIT := 4.0
const SAVE_PATH = 'user://pacman_save.cfg'

var personal_dot_counters = {'Pinky': 20, 'Inky': 60, 'Clyde': 100}
var release_order = []
var inactivity_timer := 0.0
var curr_dot_eaten = 0

func _ready() -> void:
	load_high_score()
	ui.set_lives(Global.lives)
	ui.display_score()
	release_order = [pinky, inky, clyde]
	
	spawn_pellet_cells()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not release_order.is_empty():
		inactivity_timer += delta
		if inactivity_timer >= INACTIVITY_LIMIT:
			release_next_ghost()

func spawn_pellet_cells() -> void:
	var path_cells = path_layer.get_used_cells()
	var pellet
	
	for cell in path_cells:
		if is_bigPellet_zone(cell):
			pellet = big_pellet_scene.instantiate()
		else:
			pellet = pellet_scene.instantiate()
		pellet.position = path_layer.map_to_local(cell)
		add_child(pellet)
		
func is_bigPellet_zone(cell: Vector2i) -> bool:
	var tiles = [Vector2i(3, 7), Vector2i(3, 65), Vector2i(14, 15), Vector2i(52, 7), Vector2i(52, 65), Vector2i(27, 23)]
	if cell in tiles:
		return true
	return false

func on_dot_eaten() -> void:
	curr_dot_eaten += 1
	inactivity_timer = 0.0
	check_dot_release()
	
func release_next_ghost() -> void:
	if release_order.is_empty():
		return
	
	var ghost_to_release = release_order.pop_front()
	ghost_to_release.release_from_house()
	inactivity_timer = 0.0

func check_dot_release() -> void:
	if release_order.is_empty():
		return
	
	var nxt_ghost = release_order[0]
	var ghost_name = nxt_ghost.name
	
	if personal_dot_counters.has(ghost_name):
		if curr_dot_eaten >= personal_dot_counters[ghost_name]:
			release_next_ghost()

func go_frightened_mode() -> void:
	for ghost in get_tree().get_nodes_in_group('ghosts'):
		ghost.curr_mode = ghost.GHOST_MODE.FRIGHTENED
		$Timer.start()

func update_score(points: int) -> void:
	Global.score += points
	score_label.text = str(Global.score)
	
	if Global.score > Global.high_score:
		Global.high_score = Global.score
		high_score_label.text = 'High Score: ' + str(Global.high_score)

func check_game_over() -> void:
	ui.set_lives(Global.lives)
	
	if Global.lives <= 0:
		save_high_score()
		get_tree().change_scene_to_packed(game_over_scene)

func stop_enemies() -> void:
	for ghost in get_tree().get_nodes_in_group('ghosts'):
		ghost.set_physics_process(false)

func release_enemies() -> void:	
	release_order = [pinky, inky, clyde]
	curr_dot_eaten = 0
	inactivity_timer = 0.0
	
	for ghost in get_tree().get_nodes_in_group('ghosts'):
		ghost.reset_position()
	
func save_high_score() -> void:
	var config_file = ConfigFile.new()
	config_file.set_value('PlayerData', 'high_score', Global.high_score)
	config_file.save(SAVE_PATH)

func load_high_score() -> void:
	var config_file = ConfigFile.new()
	var error = config_file.load(SAVE_PATH)
	
	if error == OK:
		Global.high_score = config_file.get_value('PlayerData', 'high_score', 0)
	else:
		Global.high_score = 0.125
		
func _on_timer_timeout() -> void:
	for ghost in get_tree().get_nodes_in_group('ghosts'):
		ghost.curr_mode = ghost.GHOST_MODE.CHASE
