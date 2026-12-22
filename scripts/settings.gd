class_name Settings
## Player settings, saved to user://diabeavers.cfg under [settings].

const PATH := "user://diabeavers.cfg"
const DEFAULTS := {
	"master": 0.8,
	"music": 0.6,
	"sfx": 0.8,
	"music_track": "theme",   # theme (your song if it exists, else synth), synth, off
	"mouse_sens": 1.0,
	"stick_sens": 1.0,
	"invert_y": false,
	"aim_assist": true,
	"fov": 70.0,
	"screen_shake": true,
	"pixel_look": true,
	"fullscreen": false,
	"cutscenes": true,
	"tips": true,
	"voice": true,
	"voice_volume": 0.8,
	"mode": "normal",
}

static var _cache := {}


static func value(key: String) -> Variant:
	if _cache.is_empty():
		_load()
	return _cache.get(key, DEFAULTS[key])


static func set_value(key: String, v: Variant) -> void:
	if _cache.is_empty():
		_load()
	_cache[key] = v
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("settings", key, v)
	cfg.save(PATH)


static func reset() -> void:
	_cache = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	for key in DEFAULTS:
		cfg.set_value("settings", key, DEFAULTS[key])
	cfg.save(PATH)


static func _load() -> void:
	_cache = DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	for key in DEFAULTS:
		_cache[key] = cfg.get_value("settings", key, DEFAULTS[key])


## Applies audio, window and look settings.
static func apply(tree: SceneTree) -> void:
	for bus in ["Master", "Music", "SFX"]:
		var idx := AudioServer.get_bus_index(bus)
		if idx >= 0:
			var vol: float = value({"Master": "master", "Music": "music", "SFX": "sfx"}[bus])
			AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(vol, 0.0001)))
			AudioServer.set_bus_mute(idx, vol <= 0.001)
	var window := tree.root
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if value("pixel_look") else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if value("fullscreen") else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
