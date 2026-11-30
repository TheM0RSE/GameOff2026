extends Node
## Autoload. Add in Project Settings > Globals > Autoload with the name "Settings".
## Holds all player settings, applies them, and saves/loads them to disk.

signal changed

const SAVE_PATH = "user://settings.cfg"
const FPS_OPTIONS = [30, 60, 120, 144, 240, 0] # 0 = unlimited

# --- Controls ---
var sensitivity_level: float = 50.0 # 1-100, 50 = your old 0.005
var invert_y: bool = false

# --- Graphics ---
var fullscreen: bool = false
var vsync: bool = true
var max_fps: int = 0
var render_scale: float = 1.0 # 0.5 - 1.0, lower = faster but blurrier
var msaa: int = 0 # 0 = off, 1 = 2x, 2 = 4x, 3 = 8x

# --- Camera ---
var fov: float = 75.0
var screen_shake: float = 1.0 # 0.0 - 1.0
var camera_fx: float = 1.0 # tilt + FOV kick, 0.0 - 1.0

# --- Audio ---
var master_volume: float = 1.0 # 0.0 - 1.0
var music_volume: float = 1.0
var sfx_volume: float = 1.0

# Which settings get saved, per section in the file
const SAVED = {
	"controls": ["sensitivity_level", "invert_y"],
	"graphics": ["fullscreen", "vsync", "max_fps", "render_scale", "msaa"],
	"camera": ["fov", "screen_shake", "camera_fx"],
	"audio": ["master_volume", "music_volume", "sfx_volume"],
}

var _defaults := {}

func _ready() -> void:
	_ensure_bus("Music")
	_ensure_bus("SFX")

	# Remember defaults so "Reset to defaults" works
	for section in SAVED:
		for key in SAVED[section]:
			_defaults[key] = get(key)

	load_settings()
	apply()

func get_mouse_sensitivity() -> float:
	return sensitivity_level * 0.0001

func apply() -> void:
	# --- Audio ---
	_set_bus_volume("Master", master_volume)
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("SFX", sfx_volume)

	# --- Window mode (only change it if it actually needs changing) ---
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if fullscreen and not is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not fullscreen and is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	# --- VSync & FPS cap ---
	if vsync:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = max_fps

	# --- 3D quality (root viewport, so it carries over between scenes) ---
	var vp := get_tree().root
	vp.scaling_3d_scale = render_scale
	vp.msaa_3d = msaa

	changed.emit()

func reset_to_defaults() -> void:
	for key in _defaults:
		set(key, _defaults[key])
	apply()
	save_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	for section in SAVED:
		for key in SAVED[section]:
			cfg.set_value(section, key, get(key))
	cfg.save(SAVE_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return # No save yet, keep defaults
	for section in SAVED:
		for key in SAVED[section]:
			set(key, cfg.get_value(section, key, get(key)))

# Creates an audio bus (sent to Master) if the project doesn't have it yet
func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, bus_name)
	AudioServer.set_bus_send(i, "Master")

func _set_bus_volume(bus_name: String, linear: float) -> void:
	var i := AudioServer.get_bus_index(bus_name)
	if i == -1:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(max(linear, 0.0001)))
	AudioServer.set_bus_mute(i, linear <= 0.0)
