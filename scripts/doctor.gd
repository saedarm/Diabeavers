class_name Doctor
extends Node3D
## Dr. Heron's office. After each night: slow zoom, long silence, a buzzing light,
## your blood sugar graph on a CRT, a grade, and a referral to your insurance.
## Space skips a line.

signal finished(grade: String)

var main: Node3D

var _camera: Camera3D
var _light: OmniLight3D
var _lines: Array = []  # [text, seconds, show_graph]
var _line_time := 0.0
var _grade := "F"
var _playing := false
var _heron: Node3D
var _line_index := 0


func _ready() -> void:
	_build_room()


func play(sugar: BloodSugar, round_num: int) -> void:
	_grade = sugar.grade()
	var pct := int(sugar.in_range_pct())
	_lines = [
		["", 2.5, false],
		["Gary.", 2.0, false],
		["...", 2.5, false],
		["Sit down, Gary.", 2.0, false],
		["Let's look at rounds %d to %d." % [round_num - Tuning.DOCTOR_EVERY + 1, round_num], 3.0, true],
		["You were in range %d%% of the time." % pct, 3.0, true],
		[_worst_line(sugar.worst_value), 3.5, true],
		["That's a%s %s." % ["n" if _grade in ["A", "F"] else "", _grade], 2.5, false],
		[_grade_line(_grade), 3.5, false],
	]
	_lines.append(["Your insurance will cover %d points. Don't spend it all on soda." % Tuning.DOCTOR_BONUS[_grade], 3.0, false])
	_lines.append(["They're diet sodas, Gary. I checked.", 2.5, false])
	_lines.append(["Go back out there. Round %d won't chew itself." % (round_num + 1), 2.5, false])
	_line_time = 0.0
	_line_index = 0
	_playing = true
	_camera.make_current()
	_camera.position = Vector3(0, 1.6, 6.0)
	var total := 0.0
	for line in _lines:
		total += line[1]
	var tw := create_tween()
	tw.tween_property(_camera, "position", Vector3(0.1, 2.2, 1.2), total).set_trans(Tween.TRANS_SINE)
	Sfx.play("buzz", 0.0)
	main.hud.show_cutscene(true)
	_next_line()


func _process(delta: float) -> void:
	if not _playing:
		return
	_camera.look_at(global_position + Vector3(0.3, 3.0, -1.6), Vector3.UP)
	# Fluorescent flicker.
	_light.light_energy = 1.6 if randf() > 0.04 else 0.2
	if Input.is_action_just_pressed("skip_cutscene"):
		_lines.clear()
		Sfx.stop_voice()
		_next_line()
		return
	_line_time -= delta
	if _line_time <= 0.0 or Input.is_action_just_pressed("jump"):
		_next_line()


func _next_line() -> void:
	if _lines.is_empty():
		_playing = false
		main.hud.show_cutscene(false)
		finished.emit(_grade)
		return
	var line: Array = _lines.pop_front()
	_line_index += 1
	_line_time = line[1]
	main.hud.cutscene_line(line[0], line[2])
	if line[0] != "" and line[0] != "...":
		Sfx.say(line[0], "heron", "heron_%02d" % _line_index, true)
		# Leave time for the voice to finish the line.
		_line_time = maxf(_line_time, 0.9 + line[0].length() * 0.075)
	Visuals.anim(_heron, ["point"] if line[2] else ["talk_loop", "idle_loop"])


static func _worst_line(worst: float) -> String:
	if worst > Tuning.SUGAR_HIGH:
		return "At one point you hit %d. What happened there, Gary? Was it birch?" % int(worst)
	if worst < Tuning.SUGAR_LOW:
		return "You dropped to %d. You nearly fainted next to a river, Gary. A river." % int(worst)
	return "Your worst number was %d. That's... fine. That's actually fine." % int(worst)


static func _grade_line(letter: String) -> String:
	match letter:
		"A":
			return "I'm almost proud of you. Almost."
		"B":
			return "Good. Not great. Good."
		"C":
			return "Average. Like a beaver who isn't trying."
		"D":
			return "I'm writing 'see me' in your chart. You're already seeing me."
	return "I'm going to have to call your mother."


func _build_room() -> void:
	var wall := Color(0.75, 0.8, 0.7)
	add_child(Visuals.part(Visuals.box(Vector3(8, 0.1, 8)), Color(0.6, 0.6, 0.55), Vector3(0, 0, 0)))
	add_child(Visuals.part(Visuals.box(Vector3(8, 4, 0.1)), wall, Vector3(0, 2, -2.5)))
	add_child(Visuals.part(Visuals.box(Vector3(0.1, 4, 8)), wall, Vector3(-3, 2, 0)))
	add_child(Visuals.part(Visuals.box(Vector3(0.1, 4, 8)), wall, Vector3(3, 2, 0)))
	add_child(Visuals.part(Visuals.box(Vector3(8, 0.1, 8)), Color(0.9, 0.9, 0.9), Vector3(0, 4, 0)))
	# Fluorescent tube.
	add_child(Visuals.part(Visuals.box(Vector3(1.5, 0.08, 0.2)), Color(1, 1, 0.95), Vector3(0, 3.9, 0)))
	_light = OmniLight3D.new()
	_light.position = Vector3(0, 3.5, 0.5)
	_light.omni_range = 9.0
	_light.light_color = Color(0.85, 1.0, 0.85)
	add_child(_light)
	# Desk and CRT.
	add_child(Visuals.part(Visuals.box(Vector3(2.2, 0.9, 0.9)), Color(0.45, 0.32, 0.2), Vector3(0, 0.45, -0.6)))
	add_child(Visuals.part(Visuals.box(Vector3(0.7, 0.6, 0.6)), Color(0.85, 0.82, 0.7), Vector3(-0.7, 1.2, -0.6)))
	add_child(Visuals.part(Visuals.box(Vector3(0.55, 0.42, 0.02)), Color(0.1, 0.3, 0.1), Vector3(-0.7, 1.22, -0.29)))

	_heron = Visuals.make("dr_heron", _heron_placeholder)
	_heron.position = Vector3(0.3, 0, -1.6)
	_heron.rotation.y = PI  # face the camera
	add_child(_heron)

	var gary := Visuals.make("gary", func() -> Node3D: return Gary.build_placeholder())
	gary.position = Vector3(0.2, 0, 2.2)
	gary.rotation.y = 0.0
	add_child(gary)

	_camera = Camera3D.new()
	_camera.fov = 50.0
	add_child(_camera)
	_camera.position = Vector3(0, 1.6, 6.0)


## Markers: none. A tall grey heron in a white coat. The face is where the
## stretched photo texture goes in Blender.
func _heron_placeholder() -> Node3D:
	var root := Node3D.new()
	for x in [-0.15, 0.15]:
		root.add_child(Visuals.part(Visuals.cylinder(0.04, 0.04, 1.4), Color(0.85, 0.7, 0.3), Vector3(x, 0.7, 0)))
	var coat := Visuals.part(Visuals.cylinder(0.35, 0.5, 1.2), Color.WHITE, Vector3(0, 1.9, 0))
	root.add_child(coat)
	root.add_child(Visuals.part(Visuals.cylinder(0.08, 0.1, 0.9), Color(0.6, 0.65, 0.7), Vector3(0, 2.9, 0)))
	root.add_child(Visuals.part(Visuals.sphere(0.25), Color(0.6, 0.65, 0.7), Vector3(0, 3.4, 0)))
	var beak := Visuals.part(Visuals.cylinder(0.0, 0.08, 0.9), Color(0.95, 0.8, 0.2), Vector3(0, 3.38, -0.55))
	beak.rotation_degrees.x = -90.0
	root.add_child(beak)
	for x in [-0.11, 0.11]:
		root.add_child(Visuals.part(Visuals.sphere(0.05), Color.BLACK, Vector3(x, 3.47, -0.22)))
	var tag := Label3D.new()
	tag.text = "DR. HERON"
	tag.font_size = 24
	tag.modulate = Color.BLACK
	tag.position = Vector3(0.18, 2.2, -0.45)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(tag)
	return root
