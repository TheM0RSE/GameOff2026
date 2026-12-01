extends Control

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Main buttons
	$Menu/Play.pressed.connect(_on_play)
	$Menu/Settings.pressed.connect(_on_settings)
	$Menu/Quit.pressed.connect(_on_quit)

	# Settings start hidden
	$SettingsMenu.hide()

	# Show the saved values
	$SettingsMenu/SensitivitySlider.value = Settings.sensitivity_level
	$SettingsMenu/ScreenShakeSlider.value = Settings.screen_shake
	$SettingsMenu/VolumeSlider.value = Settings.master_volume
	$SettingsMenu/FullscreenButton.button_pressed = Settings.fullscreen

	# React when the player changes something
	$SettingsMenu/SensitivitySlider.value_changed.connect(_on_sensitivity_changed)
	$SettingsMenu/ScreenShakeSlider.value_changed.connect(_on_shake_changed)
	$SettingsMenu/VolumeSlider.value_changed.connect(_on_volume_changed)
	$SettingsMenu/FullscreenButton.toggled.connect(_on_fullscreen_toggled)
	$SettingsMenu/Button.pressed.connect(_on_back)

func _on_play():
	get_tree().change_scene_to_file("res://Scenes/Arena.tscn")

func _on_quit():
	get_tree().quit()

# --- Settings ---

func _on_settings():
	$Menu.hide()
	$SettingsMenu.show()

func _on_back():
	Settings.save_settings()
	$SettingsMenu.hide()
	$Menu.show()

func _on_sensitivity_changed(value):
	Settings.sensitivity_level = value
	Settings.apply()

func _on_shake_changed(value):
	Settings.screen_shake = value
	Settings.apply()

func _on_volume_changed(value):
	Settings.master_volume = value
	Settings.apply()

func _on_fullscreen_toggled(on):
	Settings.fullscreen = on
	Settings.apply()
