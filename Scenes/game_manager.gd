extends Node

func _ready():
	reset()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
		reset()
		
	if Input.is_action_just_pressed("Exit"):
		get_tree().quit()

# Gear-States
enum GearState {ONE, TWO, THREE, FOUR, FIVE}
const GEAR_DATA: Dictionary = {
	GearState.ONE: {
		"speed_mult": 1,
		"jump_mult": 1,
		"damage_mult": 1,
		"scaling_factor": 1,
	},
	GearState.TWO: {
		"speed_mult": 1.2,
		"jump_mult": 1.2,
		"damage_mult": 1.2,
		"scaling_factor": 0.5,
	},
	GearState.THREE: {
		"speed_mult": 1.4,
		"jump_mult": 1.4,
		"damage_mult": 1.4,
		"scaling_factor": 0.25,
	},
	GearState.FOUR: {
		"speed_mult": 1.6,
		"jump_mult": 1.6,
		"damage_mult": 1.6,
		"scaling_factor": 0.10,
	},
	GearState.FIVE: {
		"speed_mult": 2,
		"jump_mult": 2,
		"damage_mult": 2,
		"scaling_factor": 0.05,
	},
}

var start_gear = GearState.ONE
var current_gear : GearState
var gearmeter_value : int
var score = 0
signal score_changed(score)

func update_gear_state(gear: GearState):
	current_gear = gear
func get_gear_state() -> GearState:
	return current_gear
func update_gearmeter_value(value: int):
	gearmeter_value = value
func get_gearmeter_value() -> int:
	return gearmeter_value
func get_speed_mult() -> float:
	return GEAR_DATA[current_gear]["speed_mult"]
func get_jump_mult() -> float:
	return GEAR_DATA[current_gear]["jump_mult"]
func get_damage_mult() -> float:
	return GEAR_DATA[current_gear]["damage_mult"]
func get_scaling_factor() -> float:
	return GEAR_DATA[current_gear]["scaling_factor"]
func add_score(value: int):
	score += value
	score_changed.emit(score)
func get_score() -> int:
	return score
	
func reset():
	current_gear = start_gear
	gearmeter_value = 0
	score = 0
