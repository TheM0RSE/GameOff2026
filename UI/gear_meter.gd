extends TextureProgressBar

enum GearState {ONE, TWO, THREE, FOUR, FIVE}

var gear_data: Dictionary = {
	GearState.ONE: {
		"speed_mult": 1,
		"jump_mult": 1,
		"scaling_factor": 1,
	},
	GearState.TWO: {
		"speed_mult": 1.2,
		"jump_mult": 1.2,
		"scaling_factor": 0.5,
	},
	GearState.THREE: {
		"speed_mult": 1.4,
		"jump_mult": 1.4,
		"scaling_factor": 0.25,
	},
	GearState.FOUR: {
		"speed_mult": 1.6,
		"jump_mult": 1.6,
		"scaling_factor": 0.10,
	},
	GearState.FIVE: {
		"speed_mult": 2,
		"jump_mult": 2,
		"scaling_factor": 0.05,
	},
}

@export var animation_player: AnimationPlayer
@export var gear_label: Label
@export var gear_sfx: AudioStreamPlayer

const max_gear: int = 5
var current_gear: GearState = GearState.ONE
var current_value: int = 0 # Current gear-meter value (max 100)

var animation_time = 0.5

var decay_amount = 20 # Round down to nearest 'decay_amount' when decaying. Example if decay amount is 20, then decay_value(50) will become 40.
var time_until_decay = 2
var time_until_geardown = 2
var decay_timer = time_until_decay
var geardown_timer = time_until_geardown

func _physics_process(delta: float) -> void:
	# Decay timer goes down from 'time_until_decay' seconds. When it goes below 0, gear-meter begins to decay
	if decay_timer < 0:
		if geardown_timer < 0 and current_gear != GearState.ONE:
			geardown_timer = time_until_geardown
			gear(true)
			update_bar(100, 90)
		else:
			if current_value <= 0:
				geardown_timer -= delta
			else:
				geardown_timer = time_until_geardown
				decay_timer = time_until_decay
				update_bar(current_value, decay_value(current_value))
	decay_timer -= delta

func add_value(value: int):
	decay_timer = time_until_decay
	value *= gear_data[current_gear]["scaling_factor"]
	var new_value = current_value + value
	if new_value >= 100:
		if current_gear == GearState.FIVE:
			update_bar(current_value, 100)
		else:
			gear()
			update_bar(current_value, new_value, true)
	else:
		update_bar(current_value, new_value)

func decay_value(value: int) -> int:
	if value % decay_amount == 0:
		return value - decay_amount
	return floor(value / decay_amount) * decay_amount

func update_bar(old_value: int, new_value: int, geared_up: int = false):
	current_value = new_value
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if geared_up:
		tween.tween_method(_update_wrapped_value, old_value, new_value, animation_time)
	else:
		tween.tween_property(self, "value", new_value, animation_time).from(old_value)
	
func gear(gear_down: bool = false):
	var gears = GearState.values()
	var next_index: int
	if gear_down:
		next_index = gears.find(current_gear) - 1
	else:
		next_index = gears.find(current_gear) + 1
	current_gear = gears[next_index] as GearState
	animation_player.stop()
	animation_player.play("gear_spin")
	gear_label.text = str(next_index + 1)
	if gear_sfx:
		gear_sfx.stop()
		gear_sfx.play()
	
func _update_wrapped_value(raw_val: float):
	current_value = fmod(raw_val, 100)
	self.value = current_value
