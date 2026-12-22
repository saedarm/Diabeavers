class_name Menu
extends CanvasLayer
## Title screen, settings, Esc/Start pause menu and the game-over screen.
## Everything works with mouse, keyboard (arrows + Enter) or a controller (D-pad + A, B to go back).
## Runs while the game is paused.

var main: Node3D

var _title: Control
var _pause: Control
var _over: Control
var _settings: Control
var _logo: Label
var _best: Label
var _over_text: Label
var _start_button: Button
var _resume_button: Button
var _again_button: Button
var _settings_first: Control
var _settings_back_to: Control
var _trophies: Control
var _trophy_text: Label
var _mode_button: Button
var _mode_desc: Label
var _notes: Label
var _t := 0.0


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS

	_title = _screen(Color(0.12, 0.04, 0.08, 0.8))
	_logo = _label(_title, "DIABEAVERS", 30, Vector2(0, 10))
	_label(_title, "A third-person blood sugar survival game", 8, Vector2(0, 48))
	_best = _label(_title, "", 8, Vector2(0, 62))
	_start_button = _button(_title, "START", Vector2(100, 76), _on_start)
	_mode_button = _button(_title, "", Vector2(100, 98), _cycle_mode)
	_mode_desc = _label(_title, "", 7, Vector2(0, 119))
	_button(_title, "TROPHIES", Vector2(40, 132), _open_trophies).size = Vector2(76, 20)
	_button(_title, "SETTINGS", Vector2(122, 132), func() -> void: _open_settings(_title)).size = Vector2(76, 20)
	_button(_title, "QUIT", Vector2(204, 132), func() -> void: get_tree().quit()).size = Vector2(76, 20)
	_label(_title, "WASD move  Shift sprint  Mouse aim  LMB shoot  RMB zoom\nR reload  V tail slap  1-3/wheel weapons  E buy/rebuild/snack\nQ fast pen  F long pen  Z glucose tab  X juice  Esc pause\nXbox: LS move  RS look  RT shoot  LT aim  X use  B slap  RB reload  Y swap", 7, Vector2(0, 162))

	_pause = _screen(Color(0, 0, 0, 0.65))
	_label(_pause, "PAUSED", 24, Vector2(0, 40))
	_resume_button = _button(_pause, "RESUME", Vector2(100, 90), _resume)
	_notes = _label(_pause, "", 8, Vector2(0, 170))
	_notes.size = Vector2(320, 40)
	_notes.autowrap_mode = TextServer.AUTOWRAP_WORD
	_button(_pause, "SETTINGS", Vector2(100, 114), func() -> void: _open_settings(_pause))
	_button(_pause, "QUIT TO TITLE", Vector2(100, 138), _restart)

	_over = _screen(Color(0.2, 0, 0, 0.75))
	_over_text = _label(_over, "", 10, Vector2(0, 10))
	_over_text.size = Vector2(320, 150)
	_over_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	_again_button = _button(_over, "PLAY AGAIN", Vector2(100, 172), _play_again)
	_button(_over, "TITLE", Vector2(100, 198), _restart)

	_settings = _screen(Color(0.05, 0.05, 0.1, 0.92))
	_build_settings()

	_trophies = _screen(Color(0.08, 0.05, 0.02, 0.94))
	_trophy_text = _label(_trophies, "", 7, Vector2(0, 6))
	_trophy_text.size = Vector2(320, 200)
	_button(_trophies, "BACK", Vector2(100, 212), _close_trophies)

	for screen in [_title, _pause, _over, _settings, _trophies]:
		screen.visible = false


func show_title() -> void:
	_title.visible = true
	_refresh_mode()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_start_button.grab_focus()


func show_game_over(run: Run, reason: String, epitaph: String, new_best: bool) -> void:
	_over.visible = true
	var best_line := "NEW BEST!" if new_best else "Best: round %d" % Run.best_round()
	var minutes := int(run.time) / 60
	_over_text.text = "GAME OVER\n%s\n\nYou survived %d rounds in %d:%02d\nKills %d   Headshots %d   Points %d\nPerks: %s\n%s\n\n%s" % [
		reason, run.round_num, minutes, int(run.time) % 60, run.kills, run.headshots, run.points,
		", ".join(PackedStringArray(run.perks.map(func(p: String) -> String: return Tuning.PERKS[p]["name"]))) if not run.perks.is_empty() else "none",
		best_line, epitaph]
	_again_button.grab_focus()


func _process(delta: float) -> void:
	_t += delta
	if _title.visible:
		_logo.add_theme_color_override("font_color", Color.from_hsv(fmod(_t * 0.3, 1.0), 0.8, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if _trophies.visible and event.is_action_pressed("ui_cancel"):
		_close_trophies()
		get_viewport().set_input_as_handled()
		return
	if _settings.visible and event.is_action_pressed("ui_cancel"):
		_close_settings()
		get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("pause"):
		return
	if _settings.visible:
		_close_settings()
	elif _pause.visible:
		_resume()
	elif main.is_playing():
		get_tree().paused = true
		_pause.visible = true
		_notes.text = "NOTES: " + main.quest.note()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_resume_button.grab_focus()
	get_viewport().set_input_as_handled()


func _on_start() -> void:
	_title.visible = false
	main.start_game()


func _cycle_mode() -> void:
	var keys := Tuning.MODES.keys()
	var i := (keys.find(Settings.value("mode")) + 1) % keys.size()
	Settings.set_value("mode", keys[i])
	_refresh_mode()


func _refresh_mode() -> void:
	var mode: String = Settings.value("mode")
	_mode_button.text = "MODE: " + Tuning.MODES[mode]["name"].to_upper()
	_mode_desc.text = Tuning.MODES[mode]["desc"]
	var best := Run.best_round(mode)
	_best.text = ("Best: round %d" % best if best > 0 else "Gary has never survived a round. Yet.") + \
		"   Trophies %d/%d" % [Achievements.count(), Achievements.LIST.size()]


func _open_trophies() -> void:
	var lines: Array[String] = ["TROPHIES  %d/%d" % [Achievements.count(), Achievements.LIST.size()], ""]
	for id in Achievements.LIST:
		var got := Achievements.has(id)
		lines.append("%s %s - %s" % ["[X]" if got else "[ ]", Achievements.LIST[id][0], Achievements.LIST[id][1]])
	_trophy_text.text = "\n".join(PackedStringArray(lines))
	_title.visible = false
	_trophies.visible = true
	for child in _trophies.get_children():
		if child is Button:
			(child as Button).grab_focus()


func _close_trophies() -> void:
	_trophies.visible = false
	_title.visible = true
	_start_button.grab_focus()


func _resume() -> void:
	_pause.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _restart() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()


## Reloads straight into a new run, skipping the title.
func _play_again() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().set_meta("autostart", true)
	get_tree().reload_current_scene()


# ---------------------------------------------------------------- settings

func _open_settings(from: Control) -> void:
	_settings_back_to = from
	from.visible = false
	_settings.visible = true
	_settings_first.grab_focus()


func _close_settings() -> void:
	_settings.visible = false
	_settings_back_to.visible = true
	Sfx.play("menu", 0.0)
	for child in _settings_back_to.get_children():
		if child is Button:
			(child as Button).grab_focus()
			break


func _build_settings() -> void:
	_label(_settings, "SETTINGS", 14, Vector2(0, 2))
	# 18 rows don't fit at 320x240, so the list scrolls (and follows controller focus).
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(14, 22)
	scroll.size = Vector2(296, 214)
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_settings.add_child(scroll)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(280, 0)
	box.add_theme_constant_override("separation", 1)
	scroll.add_child(box)

	_settings_first = _slider(box, "Master volume", "master", 0.0, 1.0, 0.05)
	_slider(box, "Music volume", "music", 0.0, 1.0, 0.05)
	_slider(box, "Sound effects", "sfx", 0.0, 1.0, 0.05)
	var tracks := ["theme", "synth", "off"]
	var track_names := ["Theme song" + ("" if Sfx.has_theme_file() else " (no file yet)"), "Synth", "Off"]
	_choice(box, "Music", "music_track", tracks, track_names)
	_slider(box, "Mouse sensitivity", "mouse_sens", 0.2, 3.0, 0.1)
	_slider(box, "Stick sensitivity", "stick_sens", 0.2, 3.0, 0.1)
	_slider(box, "Field of view", "fov", 55.0, 100.0, 1.0)
	_toggle(box, "Invert Y", "invert_y")
	_toggle(box, "Controller aim assist", "aim_assist")
	_toggle(box, "Screen shake", "screen_shake")
	_choice(box, "Render scale", "render_scale", [1.0, 0.85, 0.75, 0.5], ["100% (sharpest)", "85%", "75%", "50% (fastest)"])
	_choice(box, "Anti-aliasing", "antialiasing", ["msaa4", "msaa8", "msaa2", "fxaa", "off"], ["MSAA 4x", "MSAA 8x", "MSAA 2x", "FXAA", "Off"])
	_toggle(box, "VSync", "vsync")
	_toggle(box, "Retro 320x240 pixels", "retro_pixels")
	_toggle(box, "Fullscreen", "fullscreen")
	var diffs := Tuning.DIFFICULTY.keys()
	var diff_names: Array = []
	for d in diffs:
		diff_names.append(Tuning.DIFFICULTY[d]["name"])
	_choice(box, "Difficulty", "difficulty", diffs, diff_names)
	_toggle(box, "Dr. Heron cutscenes", "cutscenes")
	_toggle(box, "Tips", "tips")
	_toggle(box, "Voice lines", "voice")
	_slider(box, "Voice volume", "voice_volume", 0.0, 1.0, 0.05)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	var back := _button(row, "BACK", Vector2.ZERO, _close_settings)
	back.custom_minimum_size = Vector2(80, 14)
	var reset := _button(row, "DEFAULTS", Vector2.ZERO, func() -> void:
		Settings.reset()
		Settings.apply(get_tree())
		for c in _settings.get_children():
			if not c is ColorRect:
				c.queue_free()
		_build_settings()
		_settings_first.call_deferred("grab_focus"))
	reset.custom_minimum_size = Vector2(80, 14)


func _row(parent: Control, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(280, 12)
	parent.add_child(row)
	var l := Label.new()
	l.text = text
	l.custom_minimum_size = Vector2(130, 12)
	l.add_theme_font_size_override("font_size", 8)
	row.add_child(l)
	return row


func _slider(parent: Control, text: String, key: String, lo: float, hi: float, step: float) -> HSlider:
	var row := _row(parent, text)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = float(Settings.value(key))
	s.custom_minimum_size = Vector2(110, 12)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(s)
	var readout := Label.new()
	readout.add_theme_font_size_override("font_size", 8)
	readout.text = _fmt(key, s.value)
	row.add_child(readout)
	s.value_changed.connect(func(v: float) -> void:
		Settings.set_value(key, v)
		Settings.apply(get_tree())
		readout.text = _fmt(key, v)
		Sfx.play("menu", 0.0))
	return s


func _toggle(parent: Control, text: String, key: String) -> CheckButton:
	var row := _row(parent, text)
	var c := CheckButton.new()
	c.button_pressed = bool(Settings.value(key))
	c.add_theme_font_size_override("font_size", 8)
	row.add_child(c)
	c.toggled.connect(func(on: bool) -> void:
		Settings.set_value(key, on)
		Settings.apply(get_tree())
		Sfx.play("menu", 0.0))
	return c


func _choice(parent: Control, text: String, key: String, values: Array, names: Array) -> OptionButton:
	var row := _row(parent, text)
	var o := OptionButton.new()
	o.add_theme_font_size_override("font_size", 8)
	for i in names.size():
		o.add_item(names[i], i)
	o.selected = maxi(values.find(Settings.value(key)), 0)
	row.add_child(o)
	o.item_selected.connect(func(i: int) -> void:
		Settings.set_value(key, values[i])
		Settings.apply(get_tree())
		Sfx.set_music("title" if not main.is_playing() else "game")
		Sfx.play("menu", 0.0))
	return o


static func _fmt(key: String, v: float) -> String:
	if key == "fov":
		return "%d" % int(v)
	if key.ends_with("sens"):
		return "%.1fx" % v
	return "%d%%" % int(v * 100.0)


## A full-screen backdrop with a 320x240 column centered in it. Screens lay their
## contents out in that column, so they stay centered on 4:3, 16:9 or ultrawide.
func _screen(color: Color) -> Control:
	var col := Control.new()
	col.anchor_left = 0.5
	col.anchor_right = 0.5
	col.anchor_bottom = 1.0
	col.offset_left = -160.0
	col.offset_right = 160.0
	add_child(col)
	var bg := ColorRect.new()
	bg.color = color
	bg.show_behind_parent = true
	bg.position = Vector2(-1200, -200)
	bg.size = Vector2(2720, 800)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bg)
	return col


func _label(parent: Control, text: String, font_size: int, pos: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.size = Vector2(320, font_size * 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, pos: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(120, 20)
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(action)
	b.pressed.connect(func() -> void: Sfx.play("menu", 0.0))
	b.focus_entered.connect(func() -> void: Sfx.play("menu", 0.0, -10.0))
	parent.add_child(b)
	return b
