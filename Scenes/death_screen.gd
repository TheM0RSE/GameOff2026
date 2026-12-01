extends Node2D

@export var main_menu_scene : PackedScene
@export var score_label : Label

var death_duration = 2
var death_timer = death_duration

func _ready():
	if score_label:
		score_label.text = "Score: %s" % GameManager.get_score()
	GameManager.reset()

func _process(delta: float) -> void:
	if death_timer < 0:
		get_tree().change_scene_to_packed(main_menu_scene)
	death_timer -= delta
