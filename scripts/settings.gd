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
	"retro_pixels": false,  # old 320x240 look; off = native resolution
	"render_scale": 1.0,
	"antialiasing": "msaa4",  # off, fxaa, msaa2, msaa4, msaa8
	"vsync": true,
	"fullscreen": false,
	"cutscenes": true,
	"tips": true,
	"voice": true,
	"voice_volume": 0.8,
	"mode": "normal",
	"difficulty": "normal",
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
	var retro: bool = value("retro_pixels")
	# canvas_items: the 3D world renders at the window's full resolution and only the
	# UI is scaled up. viewport: everything renders at 320x240 (the retro look).
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if retro else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var scale := clampf(float(value("render_scale")), 0.5, 1.0)
	window.scaling_3d_scale = 1.0 if retro else scale
	window.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if scale < 0.99 and not retro else Viewport.SCALING_3D_MODE_BILINEAR
	var aa: String = value("antialiasing")
	window.msaa_3d = Viewport.MSAA_DISABLED
	window.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	if not retro:
		match aa:
			"fxaa":
				window.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
			"msaa2":
				window.msaa_3d = Viewport.MSAA_2X
			"msaa4":
				window.msaa_3d = Viewport.MSAA_4X
			"msaa8":
				window.msaa_3d = Viewport.MSAA_8X
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if value("vsync") else DisplayServer.VSYNC_DISABLED)
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if value("fullscreen") else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
