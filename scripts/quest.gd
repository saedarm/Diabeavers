class_name Quest
extends Node3D
## Easter egg: Cure the River.
## 1. Find 3 sticky test strips (Lodge, Boathouse, Office).
## 2. Read them under Dr. Heron's microscope (needs power).
## 3. Hold E at the syrup valve in the Sugar Mill to shut it.
## 4. Kill the Glucose Golem that climbs out of the pond.
## Reward: every perk, your gun Pump-a-Punched, 5000 points, and Gary's pancreas back.

var main: Node3D
var valve_progress := 0.0

var _strips: Array[Node3D] = []
var _t := 0.0


func _ready() -> void:
	for pos in Tuning.QUEST_STRIPS:
		var strip := Visuals.make("quest_strip", func() -> Node3D:
			var root := Node3D.new()
			var m := Visuals.part(Visuals.box(Vector3(0.08, 0.02, 0.3)), Color(1.0, 0.4, 0.7), Vector3.ZERO)
			m.material_override = Visuals.mat(Color(1.0, 0.4, 0.7), true)
			root.add_child(m)
			return root)
		strip.position = pos
		add_child(strip)
		_strips.append(strip)


func _process(delta: float) -> void:
	_t += delta
	if not main.is_playing():
		return
	var run: Run = main.run
	for s in _strips:
		if not is_instance_valid(s):
			continue
		s.rotation.y += delta * 2.0
		s.position.y = 0.6 + sin(_t * 3.0) * 0.08
		if run.quest_step == 0 and s.global_position.distance_to(main.gary.global_position + Vector3(0, 0.6, 0)) < 1.3:
			_collect(s)


func _collect(s: Node3D) -> void:
	var run: Run = main.run
	_strips.erase(s)
	s.queue_free()
	run.quest_strips += 1
	Sfx.play("powerup_spawn", 0.0)
	main.hud.flash(Puns.QUEST["strip"] % run.quest_strips, 2.0)
	if run.quest_strips >= 3:
		run.quest_step = 1
		main.hud.flash(Puns.QUEST["strips_done"], 3.0)


func describe(id: String) -> String:
	var run: Run = main.run
	match id:
		"microscope":
			if run.quest_step < 1:
				return "Dr. Heron's microscope. Nothing to look at."
			if run.quest_step > 1:
				return "The slide still says SYRUP in Dr. Heron's handwriting."
			if not run.power_on:
				return Puns.QUEST["microscope_no_power"]
			return "E: read the test strips"
		"valve":
			if run.quest_step < 2:
				return "A big rusty valve. It drips."
			if run.quest_step > 2:
				return "Shut tight."
			return "Hold E: shut the syrup valve (%d%%)" % int(valve_progress / Tuning.QUEST_VALVE_TIME * 100.0)
	return ""


func use_microscope() -> void:
	var run: Run = main.run
	if run.quest_step != 1 or not run.power_on:
		return
	run.quest_step = 2
	Sfx.play("perk", 0.0)
	main.hud.flash(Puns.QUEST["microscope"], 5.0)
	Sfx.say(Puns.QUEST["microscope"].trim_prefix("Dr. Heron: "), "heron", "heron_quest", true)


## Called every frame Gary holds E at the valve. Returns progress 0..1.
func valve_hold(delta: float) -> float:
	var run: Run = main.run
	if run.quest_step != 2:
		return -1.0
	valve_progress += delta
	if int(valve_progress * 4.0) != int((valve_progress - delta) * 4.0):
		Sfx.play("thunk", 0.3, -8.0)
	if valve_progress >= Tuning.QUEST_VALVE_TIME:
		run.quest_step = 3
		main.hud.flash(Puns.QUEST["valve_done"], 3.0)
		main.spawn_golem()
	return valve_progress / Tuning.QUEST_VALVE_TIME


func golem_killed() -> void:
	var run: Run = main.run
	run.quest_step = 4
	main.hud.flash(Puns.QUEST["cured"], 6.0)
	Sfx.play("round_end", 0.0)
	Sfx.say("The river is cured. My pancreas is back.", "gary", "gary_cured", true)
	for perk in Tuning.PERKS:
		if not run.has(perk) and not (perk == "quick_glucagon" and run.mode == "one_hit"):
			run.add_perk(perk)
			main.gary.on_perk(perk)
	if not main.gary.current().upgraded:
		main.gary.current().upgrade()
	main.hud.points_popup(run.earn(Tuning.QUEST_REWARD_POINTS))
	main.trophy("cure")


func note() -> String:
	var run: Run = main.run
	if run == null:
		return ""
	var n: String = Puns.QUEST_NOTES[clampi(run.quest_step, 0, Puns.QUEST_NOTES.size() - 1)]
	return n % run.quest_strips if run.quest_step == 0 else n
