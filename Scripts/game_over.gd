extends CanvasLayer

@onready var score_label: Label = $VBoxContainer/ScoreLabel
@onready var high_score: Label = $VBoxContainer/HighScore

func _ready() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	
	score_label.text = 'SCORE: ' + str(Global.score)
	high_score.text = 'HIGH SCORE: ' + str(Global.high_score)

func _on_button_pressed() -> void:
	Global.score = 0
	Global.lives = 3
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
