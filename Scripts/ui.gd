extends CanvasLayer

static  var img = load("res://Assets/Images/Ball Yellow.png")
@onready var h_box_container_2: HBoxContainer = $MarginContainer2/HBoxContainer2
@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var high_score_label: Label = $MarginContainer/HBoxContainer/HighScoreLabel

func set_lives(lives: int) -> void:
	for child in h_box_container_2.get_children():
		child.queue_free()
	
	for l in lives:
		var txt_rect = TextureRect.new()
		txt_rect.texture = img
		txt_rect.stretch_mode = TextureRect.STRETCH_KEEP
		h_box_container_2.add_child(txt_rect)
	
func display_score() -> void:
	score_label.text = 'SCORE: ' + str(Global.score)
	high_score_label.text = 'HIGH SCORE: ' + str(Global.high_score)
