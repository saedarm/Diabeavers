class_name Hud
extends CanvasLayer
## Zombies-style HUD at 320x240: round number, points with +popups, weapon and
## ammo, hits, perks, power-up timers, blood sugar meter, prompts, crosshair,
## hitmarker, hurt/sugar screen effects, and Dr. Heron's subtitles + CRT graph.

const FONT := 10

const SCREEN_SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur = 0.0;
uniform float dark = 0.0;
uniform float hurt = 0.0;
uniform float rage = 0.0;
void fragment() {
	vec4 c = textureLod(screen_tex, SCREEN_UV, blur * 2.5);
	float d = distance(SCREEN_UV, vec2(0.5));
	float edge = smoothstep(0.15, 0.7, d);
	c.rgb *= 1.0 - dark * edge;
	c.rgb = mix(c.rgb, vec3(0.8, 0.0, 0.0), hurt * edge * 0.8);
	c.rgb = mix(c.rgb, vec3(1.0, 0.45, 0.0), rage * edge * 0.5);
	COLOR = vec4(c.rgb, 1.0);
}
"""


class SugarGraph:
	extends Control
	var values: Array[float] = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.1, 0.02))
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.3, 0.8, 0.3), false, 1.0)
		var y_low := _y(Tuning.SUGAR_LOW)
		var y_high := _y(Tuning.SUGAR_HIGH)
		draw_rect(Rect2(0, y_high, size.x, y_low - y_high), Color(0.2, 0.6, 0.2, 0.25))
		if values.size() < 2:
			return
		var pts := PackedVector2Array()
		for i in values.size():
			pts.append(Vector2(size.x * i / float(values.size() - 1), _y(values[i])))
		draw_polyline(pts, Color(0.5, 1.0, 0.5), 1.0)

	func _y(v: float) -> float:
		return size.y * (1.0 - (v - Tuning.SUGAR_MIN) / (Tuning.SUGAR_MAX - Tuning.SUGAR_MIN))


## Zombies-style round counter: chalk tally marks for 1-5, a big number after.
class RoundTally:
	extends Control
	var round_num := 0

	func _draw() -> void:
		var red := Color(0.75, 0.05, 0.05)
		if round_num <= 0 or round_num > 5:
			return
		for i in mini(round_num, 4):
			var x := 4.0 + i * 7.0
			draw_line(Vector2(x, 2), Vector2(x + 1, 26), red, 3.0)
		if round_num == 5:
			draw_line(Vector2(0, 22), Vector2(32, 6), red, 3.0)


## Perk icons: a colored can with the perk's tag.
class PerkIcons:
	extends Control
	var perks: Array[String] = []
	var font: Font

	func _draw() -> void:
		for i in perks.size():
			var col: Color = Tuning.PERK_COLORS.get(perks[i], Color.GRAY)
			var r := Rect2(i * 18.0, 0, 15, 15)
			draw_rect(r, col)
			draw_rect(r, Color.BLACK, false, 1.0)
			if font:
				draw_string(font, Vector2(i * 18.0 + 1, 11), Tuning.PERKS[perks[i]]["tag"], HORIZONTAL_ALIGNMENT_LEFT, 14, 7, Color.BLACK)


var main: Node3D

var _game: Control
var _tally: RoundTally
var _perk_icons: PerkIcons
var _logs_label: Label
var _rage_bar: ProgressBar
var _rage_fill: StyleBoxFlat
var _tip: Label
var _tip_time := 0.0
var _pancreas_label: Label
var _pancreas_bar: ProgressBar
var _trophy: Label
var _trophy_time := 0.0
var _fx: ShaderMaterial
var _sugar_label: Label
var _sugar_bar: ProgressBar
var _sugar_fill: StyleBoxFlat
var _hits_label: Label
var _perks_label: Label
var _round_label: Label
var _points_label: Label
var _popup: Label
var _popup_time := 0.0
var _popup_total := 0
var _weapon_label: Label
var _kit_label: Label
var _powerups_label: Label
var _prompt: Label
var _progress: ProgressBar
var _crosshair: Label
var _message: Label
var _message_time := 0.0
var _banner: Label
var _banner_time := 0.0
var _callout: Label
var _callout_time := 0.0
var _subtitle: Label
var _graph: SugarGraph
var _mid: Control
var _right: Control
var _mid_top: Control


func _ready() -> void:
	var fx_rect := ColorRect.new()
	fx_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = SCREEN_SHADER
	_fx = ShaderMaterial.new()
	_fx.shader = shader
	fx_rect.material = _fx
	add_child(fx_rect)

	_game = Control.new()
	_game.set_anchors_preset(Control.PRESET_FULL_RECT)
	_game.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_game)
	# The UI is laid out in a 320x240 space. On wider screens the left stack stays
	# left, the ammo stack hugs the right edge and the middle stuff stays centered.
	_mid = _column(_game, 0.5, -160.0)
	_right = _column(_game, 1.0, -320.0)
	_mid_top = _column(self, 0.5, -160.0)

	# Top left: sugar, hits, perks.
	_sugar_label = _label(_game, Vector2(4, 2), FONT)
	_sugar_fill = StyleBoxFlat.new()
	_sugar_bar = _bar(Vector2(4, 15), _sugar_fill, Tuning.SUGAR_MAX)
	_hits_label = _label(_game, Vector2(4, 25), FONT)
	_logs_label = _label(_game, Vector2(4, 62), 8)
	_rage_fill = StyleBoxFlat.new()
	_rage_fill.bg_color = Color(1.0, 0.45, 0.0)
	_rage_bar = _bar(Vector2(4, 74), _rage_fill, 100.0)
	_rage_bar.size = Vector2(60, 5)
	_pancreas_label = _label(_game, Vector2(4, 82), 7)
	var pancreas_fill := StyleBoxFlat.new()
	pancreas_fill.bg_color = Color(0.9, 0.1, 0.1)
	_pancreas_bar = _bar(Vector2(4, 92), pancreas_fill, 100.0)
	_pancreas_bar.size = Vector2(60, 4)
	_perks_label = _label(_game, Vector2(4, 37), 8)
	_perks_label.visible = false
	_perk_icons = PerkIcons.new()
	_perk_icons.position = Vector2(4, 172)
	_perk_icons.size = Vector2(170, 16)
	_perk_icons.font = _game.get_theme_default_font()
	_game.add_child(_perk_icons)
	_powerups_label = _label(_game, Vector2(4, 40), 8)
	_powerups_label.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))

	# Bottom left: round (big red tally) and points.
	_tally = RoundTally.new()
	_tally.position = Vector2(6, 192)
	_tally.size = Vector2(40, 30)
	_game.add_child(_tally)
	_round_label = _label(_game, Vector2(4, 190), 26)
	_round_label.add_theme_color_override("font_color", Color(0.8, 0.05, 0.05))
	_points_label = _label(_game, Vector2(60, 200), 12)
	_points_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	_popup = _label(_game, Vector2(60, 186), 9)
	_popup.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))

	# Bottom right: weapon, ammo, supplies.
	_weapon_label = _label(_right, Vector2(170, 200), FONT)
	_weapon_label.size = Vector2(146, 30)
	_weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_kit_label = _label(_right, Vector2(150, 4), 8)
	_kit_label.size = Vector2(166, 20)
	_kit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# Center.
	_crosshair = _label(_mid, Vector2(155, 110), 12)
	_crosshair.text = "+"
	_prompt = _label(_mid, Vector2(40, 150), 9)
	_prompt.size = Vector2(240, 24)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.autowrap_mode = TextServer.AUTOWRAP_WORD
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(1.0, 0.85, 0.2)
	_progress = _bar(Vector2(110, 176), fill, 1.0)
	_progress.reparent(_mid, false)

	_tip = _label(_mid_top, Vector2(20, 56), 8)
	_tip.size = Vector2(280, 30)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.autowrap_mode = TextServer.AUTOWRAP_WORD
	_tip.add_theme_color_override("font_color", Color(0.6, 0.9, 1.0))

	_callout = _label(_mid, Vector2(0, 70), 12)
	_callout.size = Vector2(320, 16)
	_callout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_callout.add_theme_color_override("font_color", Color(1.0, 0.6, 0.9))

	_trophy = _label(_mid_top, Vector2(0, 22), 9)
	_trophy.size = Vector2(320, 14)
	_trophy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_trophy.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))

	_banner = _label(_mid_top, Vector2(0, 40), 22)
	_banner.size = Vector2(320, 60)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_color_override("font_color", Color(0.85, 0.05, 0.05))

	_message = _label(_mid_top, Vector2(10, 92), 11)
	_message.size = Vector2(300, 60)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD

	_subtitle = _label(_mid_top, Vector2(10, 190), 11)
	_subtitle.size = Vector2(300, 46)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD
	_subtitle.visible = false

	_graph = SugarGraph.new()
	_graph.position = Vector2(170, 20)
	_graph.size = Vector2(140, 90)
	_graph.visible = false
	_mid_top.add_child(_graph)


func _process(delta: float) -> void:
	var gary: Gary = main.gary
	var run: Run = main.run
	var playing: bool = main.is_playing()
	_game.visible = playing and run != null
	var s := gary.sugar
	_fx.set_shader_parameter("blur", s.high_amount() if playing else 0.0)
	_fx.set_shader_parameter("dark", s.low_amount() if playing else 0.0)
	_fx.set_shader_parameter("hurt", gary.hurt_flash if playing else 0.0)
	_fx.set_shader_parameter("rage", 1.0 if playing and gary.rage_left > 0.0 else 0.0)
	_tick_timers(delta)
	if not _game.visible:
		return

	_sugar_label.text = "SUGAR %d %s%s" % [int(s.value), s.band_name(), " (HELD)" if s.hold_time > 0.0 else ""]
	_sugar_bar.value = s.value
	match s.band():
		BloodSugar.Band.IN_RANGE:
			_sugar_fill.bg_color = Color(0.2, 0.85, 0.3)
		BloodSugar.Band.HIGH:
			_sugar_fill.bg_color = Color(1.0, 0.5, 0.1)
		_:
			_sugar_fill.bg_color = Color(0.3, 0.5, 1.0)
	_hits_label.text = "HIDE " + "#".repeat(maxi(gary.hits, 0)) + "-".repeat(maxi(gary.max_hits() - gary.hits, 0))

	var rage_key := "Back" if gary.using_pad else "H"
	var rage_text := ""
	if gary.rage_left > 0.0:
		rage_text = "  RAGE %d" % int(gary.rage_left)
	elif gary.rage >= 100.0:
		rage_text = "  RAGE READY (%s)" % rage_key
	_logs_label.text = "LOGS %d/%d%s" % [gary.logs, Tuning.MAX_LOGS, rage_text]
	_rage_bar.value = gary.rage if gary.rage_left <= 0.0 else gary.rage_left / Tuning.RAGE_TIME * 100.0
	if _perk_icons.perks != run.perks:
		_perk_icons.perks = run.perks.duplicate()
		_perk_icons.queue_redraw()
	var ups: Array[String] = []
	for p in ["insta_chill", "double_dose", "generic_sale", "chomp_machine"]:
		if run.active(p):
			ups.append("%s %d" % [Puns.POWERUP_NAMES[p], int(run.time_left(p))])
	_powerups_label.text = "\n".join(PackedStringArray(ups))

	if _tally.round_num != run.round_num:
		_tally.round_num = run.round_num
		_tally.queue_redraw()
	_round_label.text = str(run.round_num) if run.round_num > 5 else ""
	_points_label.text = str(run.points)

	var cured := run.quest_step >= 4
	_pancreas_label.text = "PANCREAS %s" % ("100%" if cured else "3%")
	_pancreas_bar.value = 100.0 if cured else 3.0
	var w := gary.current()
	var reload := "  RELOADING" if gary.reload_left > 0.0 else ""
	if run.mode == "tail_only" and gary.chomp == null:
		_weapon_label.text = "TAIL ONLY%s" % ("\nBIG TOOTH" if gary.big_tooth else "")
	else:
		_weapon_label.text = "%s\n%d / %d%s" % [w.display_name(), w.mag, w.reserve, reload]
	var k := gary.supplies
	var kit_fmt := "Up pen %d  Rt long %d  Dn tab %d  Lt juice %d" if gary.using_pad else "Q pen %d  F long %d  Z tab %d  X juice %d"
	_kit_label.text = kit_fmt % [
		k.count("fast_pen"), k.count("long_pen"), k.count("glucose_tab"), k.count("juice_box")]

	_prompt.text = pad_text(gary.prompt) if gary.using_pad else gary.prompt
	_progress.visible = gary.chew_progress >= 0.0
	_progress.value = clampf(gary.chew_progress, 0.0, 1.0)
	_crosshair.text = "x" if gary.hitmarker > 0.0 else "+"
	_crosshair.add_theme_color_override("font_color", Color.RED if gary.hitmarker > 0.0 else Color.WHITE)


func _tick_timers(delta: float) -> void:
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0:
			_message.text = ""
	if _banner_time > 0.0:
		_banner_time -= delta
		_banner.modulate.a = clampf(_banner_time, 0.0, 1.0)
	if _callout_time > 0.0:
		_callout_time -= delta
		_callout.modulate.a = clampf(_callout_time, 0.0, 1.0)
	if _popup_time > 0.0:
		_popup_time -= delta
		_popup.modulate.a = clampf(_popup_time * 2.0, 0.0, 1.0)
		_popup.position.y = 186.0 - (1.0 - _popup_time) * 10.0
		if _popup_time <= 0.0:
			_popup_total = 0
	if _trophy_time > 0.0:
		_trophy_time -= delta
		_trophy.modulate.a = clampf(_trophy_time, 0.0, 1.0)
	if _tip_time > 0.0:
		_tip_time -= delta
		_tip.modulate.a = clampf(_tip_time, 0.0, 1.0)


func flash(text: String, seconds: float) -> void:
	_message.text = text
	_message_time = seconds


func _column(parent: Control, anchor_x: float, offset_x: float) -> Control:
	var c := Control.new()
	c.anchor_left = anchor_x
	c.anchor_right = anchor_x
	c.anchor_bottom = 1.0
	c.offset_left = offset_x
	c.offset_right = offset_x + 320.0
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


func trophy(trophy_name: String) -> void:
	_trophy.text = "TROPHY: " + trophy_name
	_trophy_time = 4.0


func tip(text: String) -> void:
	_tip.text = "TIP: " + text
	_tip_time = 7.0


func round_banner(r: int, subtitle: String) -> void:
	_banner.text = "ROUND %d\n%s" % [r, subtitle]
	_banner_time = 4.0


func callout(text: String) -> void:
	_callout.text = text
	_callout_time = 1.5


func points_popup(amount: int) -> void:
	_popup_total += amount
	_popup.text = "+%d" % _popup_total
	_popup_time = 1.0


func show_cutscene(on: bool) -> void:
	_subtitle.visible = on
	_message.text = ""
	if on:
		_graph.values = main.gary.sugar.history.duplicate()
		_graph.queue_redraw()
	else:
		_graph.visible = false


## Swaps keyboard prompts for Xbox button names.
static func pad_text(text: String) -> String:
	return text.replace("Hold E", "Hold X").replace("E:", "X:").replace("Let go to build", "Let go of LB to build").replace("(H)", "(Back)")


func cutscene_line(text: String, show_graph: bool) -> void:
	var pad: bool = main.gary.using_pad
	_subtitle.text = text + ("\n[A: next   Back: skip]" if pad else "\n[Space: next   Enter: skip]")
	_graph.visible = show_graph


func _label(parent: Node, pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _bar(pos: Vector2, fill: StyleBoxFlat, max_value: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.position = pos
	bar.size = Vector2(100, 8)
	bar.max_value = max_value
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.15, 0.15, 0.15)
	bg.border_color = Color.BLACK
	bg.set_border_width_all(1)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	_game.add_child(bar)
	return bar
