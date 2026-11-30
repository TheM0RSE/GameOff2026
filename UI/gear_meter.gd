extends TextureProgressBar

@export var animation_player: AnimationPlayer
@export var gear_label: Label
@export var gear_sfx: AudioStreamPlayer
@export var player: CharacterBody3D

const max_gear: int = 5
const GearState = GameManager.GearState
const GEAR_DATA = GameManager.GEAR_DATA

var animation_time = 0.5

var decay_amount = 20 # Round down to nearest 'decay_amount' when decaying. Example if decay amount is 20, then decay_value(50) will become 40.
var time_until_decay = 2
var time_until_geardown = 2
var decay_timer = time_until_decay
var geardown_timer = time_until_geardown

func _physics_process(delta: float) -> void:
	# Decay timer goes down from 'time_until_decay' seconds. When it goes below 0, gear-meter begins to decay
	if decay_timer < 0:
		if geardown_timer < 0 and GameManager.get_gear_state() != GearState.ONE:
			geardown_timer = time_until_geardown
			gear(true)
			update_bar(100, 90)
		else:
			if GameManager.get_gearmeter_value() <= 0:
				geardown_timer -= delta
			else:
				geardown_timer = time_until_geardown
				decay_timer = time_until_decay
				update_bar(GameManager.get_gearmeter_value(), decay_value(GameManager.get_gearmeter_value()))
	decay_timer -= delta

func add_value(value: int):
	decay_timer = time_until_decay
	value *= GameManager.get_scaling_factor()
	var new_value = GameManager.get_gearmeter_value() + value
	if new_value >= 100:
		if GameManager.get_gear_state() == GearState.FIVE:
			update_bar(GameManager.get_gearmeter_value(), 100)
		else:
			gear()
			update_bar(GameManager.get_gearmeter_value(), new_value, true)
	else:
		update_bar(GameManager.get_gearmeter_value(), new_value)

func decay_value(value: int) -> int:
	if value % decay_amount == 0: # If value is divisable by decay_amount, remove that amount from value
		return value - decay_amount
	return floor(value / decay_amount) * decay_amount # Else, floor down to the nearest number divisable by decay_amount

func update_bar(old_value: int, new_value: int, geared_up: int = false):
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if geared_up:
		GameManager.update_gearmeter_value(new_value-100)
		tween.tween_method(_update_wrapped_value, old_value, new_value, animation_time)
	else:
		GameManager.update_gearmeter_value(new_value)
		tween.tween_property(self, "value", new_value, animation_time).from(old_value)
	
func gear(gear_down: bool = false):
	var gears = GearState.values()
	var next_index: int
	if gear_down:
		next_index = gears.find(GameManager.get_gear_state()) - 1
	else:
		next_index = gears.find(GameManager.get_gear_state()) + 1
	GameManager.update_gear_state(gears[next_index] as GearState)
	animation_player.stop()
	animation_player.play("gear_spin")
	gear_label.text = str(next_index + 1)
	if gear_sfx:
		gear_sfx.stop()
		gear_sfx.play()
	
func _update_wrapped_value(raw_val: float):
	self.value = fmod(raw_val, 100)
