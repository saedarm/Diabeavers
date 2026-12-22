extends Node3D
## Round manager. Title -> endless rounds (Dr. Heron every 5) -> game over.
## Also owns buying (describe/try_buy) and power-up effects.

enum Phase { TITLE, PLAYING, DOCTOR, OVER }

var phase: Phase = Phase.TITLE
var run: Run
var map: Map
var gary: Gary
var hud: Hud
var death_reason := ""
var quest: Quest

var _doctor: Doctor
var _menu: Menu
var _round_active := false
var _break_left := 0.0
var _to_spawn := 0
var _alive := 0
var _spawn_timer := 0.0
var _boss_pending := false
var _drops_this_round := 0
var _rng := RandomNumberGenerator.new()
var _safe_left := 0.0
var _safe_ready_round := 0
var _safe_seal: StaticBody3D
var _tips_shown := {}
var _tip_timer := 0.0
var _last_band := BloodSugar.Band.IN_RANGE


func _ready() -> void:
	_rng.randomize()
	Engine.time_scale = 1.0
	Settings.apply(get_tree())
	_make_environment()
	map = Map.new()
	add_child(map)
	map.trap.main = self
	quest = Quest.new()
	quest.main = self
	add_child(quest)
	gary = Gary.new()
	gary.main = self
	gary.position = Vector3(0, 1, 6)
	add_child(gary)
	hud = Hud.new()
	hud.main = self
	add_child(hud)
	_doctor = Doctor.new()
	_doctor.position = Vector3(500, 0, 0)
	_doctor.main = self
	_doctor.finished.connect(_on_doctor_done)
	add_child(_doctor)
	_menu = Menu.new()
	_menu.main = self
	add_child(_menu)
	gary.make_camera_current()
	Sfx.set_music("title")
	if get_tree().has_meta("autostart"):
		get_tree().remove_meta("autostart")
		start_game()
	else:
		_menu.show_title()


func start_game() -> void:
	run = Run.new()
	run.mode = Settings.value("mode")
	gary.run = run
	gary.apply_mode()
	phase = Phase.PLAYING
	_round_active = false
	_break_left = 4.0
	Sfx.set_music("game")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.flash("Gary has diabetes now.\n" + Puns.LORE, 4.0)


func is_playing() -> bool:
	return phase == Phase.PLAYING


func _process(delta: float) -> void:
	if phase != Phase.PLAYING:
		return
	run.time += delta
	if gary.is_out():
		_game_over()
		return
	_update_boxes(delta)
	_update_tips(delta)
	_update_safe_room(delta)
	if gary.chomp and not run.active("chomp_machine"):
		gary.end_chomp()
	if _round_active:
		_spawn(delta)
		if _to_spawn <= 0 and _alive <= 0:
			_end_round()
	else:
		_break_left -= delta
		if _break_left <= 0.0:
			_start_round()


# ---------------------------------------------------------------- rounds

func _start_round() -> void:
	run.round_num += 1
	var r := run.round_num
	_to_spawn = Run.enemy_count(r)
	_boss_pending = Run.has_boss(r)
	_alive = 0
	_drops_this_round = 0
	_spawn_timer = 1.0
	_round_active = true
	map.regrow_trees()
	Sfx.play("round_start", 0.0)
	Gary.rumble(0.3, 0.3, 0.6)
	match r:
		10:
			trophy("round_10")
		20:
			trophy("round_20")
		30:
			trophy("round_30")
	if r == 10 and run.mode in ["no_insulin", "tail_only"]:
		trophy(run.mode + "_10")
	if r == 5 and run.mode == "one_hit":
		trophy("one_hit_5")
	var subtitle := "MOOSE ROUND" if Run.is_moose_round(r) else Puns.round_title(r)
	hud.round_banner(r, subtitle)
	match r:
		1:
			tip("dam")
			_tip_timer = 25.0
		2:
			tip("doors")
		3:
			tip("power")
		4:
			tip("powers")
		5:
			tip("upgrade")


func _spawn(delta: float) -> void:
	if _to_spawn <= 0 or _alive >= Tuning.MAX_ALIVE:
		return
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return
	var diff: Dictionary = Tuning.DIFFICULTY[Settings.value("difficulty")]
	_spawn_timer = maxf(Tuning.SPAWN_INTERVAL_MIN,
		Tuning.SPAWN_INTERVAL_START - run.round_num * Tuning.SPAWN_INTERVAL_PER_ROUND) * diff["spawn"]
	var bars := map.active_barricades()
	if bars.is_empty():
		return
	var e := Enemy.new()
	e.main = self
	e.barricade = bars[_rng.randi() % bars.size()]
	if _boss_pending:
		_boss_pending = false
		e.kind = "crew"
		hud.flash("The UNDEAD WILDLIFE REMOVAL CREW is here.", 2.5)
	else:
		e.kind = Run.pick_kind(run.round_num, _rng.randf())
	var rise_spot := Vector3.INF
	if e.kind != "moose" and e.kind != "crew" and _rng.randf() < Tuning.RISER_CHANCE:
		rise_spot = map.riser_spot(gary.global_position, 7.0)
	if rise_spot != Vector3.INF:
		e.riser = true
		e.position = rise_spot + Vector3(_rng.randf_range(-1, 1), 0.05, _rng.randf_range(-1, 1))
	else:
		e.position = e.barricade.spawn_point() + Vector3(0, 0.5, 0)
	add_child(e)
	_alive += 1
	_to_spawn -= 1


func _end_round() -> void:
	_round_active = false
	_break_left = Tuning.ROUND_BREAK
	Sfx.play("round_end", 0.0)
	var r := run.round_num
	if Run.is_moose_round(r):
		_drop("max_insulin", gary.global_position + Vector3(0, 0, -2))
		if _rng.randf() < 0.35:
			_drop("free_sample", gary.global_position + Vector3(2, 0, -2))
	if Run.doctor_after(r):
		_start_doctor()


func on_enemy_hit() -> void:
	hud.points_popup(run.earn(Tuning.POINTS_HIT))


func on_enemy_killed(e: Enemy, melee: bool, award: bool, headshot := false) -> void:
	_alive -= 1
	run.kills += 1
	if not award:
		return
	var pts: int = Tuning.ENEMIES[e.kind]["points"]
	if melee:
		pts = Tuning.POINTS_MELEE_KILL
	elif headshot:
		pts = maxi(pts, Tuning.POINTS_HEADSHOT_KILL)
		run.headshots += 1
	if e.kind == "golem":
		quest.golem_killed()
	if gary.rage_left > 0.0:
		gary.rage_kills += 1
		if gary.rage_kills >= 15:
			trophy("rage_15")
	hud.points_popup(run.earn(pts))
	gary.add_rage(Tuning.RAGE_PER_STYLE_KILL if (headshot or melee) else Tuning.RAGE_PER_KILL)
	if headshot and _rng.randf() < 0.3:
		hud.callout(Puns.pick(Puns.HEADSHOT))
	elif _rng.randf() < 0.08:
		hud.callout(Puns.pick(Puns.KILL_CALLOUTS))
	if _drops_this_round < Tuning.MAX_POWERUPS_PER_ROUND and _rng.randf() < Tuning.POWERUP_CHANCE:
		_drops_this_round += 1
		_drop(Tuning.POWERUPS[_rng.randi() % Tuning.POWERUPS.size()], e.global_position)


func _drop(power: String, at: Vector3) -> void:
	var p := Powerup.new()
	p.power = power
	p.main = self
	p.position = Vector3(at.x, 0, at.z)
	add_child(p)
	Sfx.play_at("powerup_spawn", p.position)


func collect_powerup(power: String) -> void:
	Sfx.play("powerup", 0.0)
	Gary.rumble(0.5, 0.0, 0.2)
	hud.flash("%s\n%s" % [Puns.POWERUP_NAMES[power], Puns.POWERUP_LINES[power]], 2.0)
	match power:
		"max_insulin":
			gary.refill_all()
		"sugar_rush":
			for node in get_tree().get_nodes_in_group("enemies"):
				(node as Enemy).explode()
			gary.sugar.raise(Tuning.SUGAR_RUSH_SPIKE)
			hud.points_popup(run.earn(Tuning.POINTS_SUGAR_RUSH))
		"carpenter":
			map.rebuild_all()
			hud.points_popup(run.earn(Tuning.POINTS_CARPENTER))
		"copay_refund":
			hud.points_popup(run.earn(_rng.randi_range(5, 50) * 10))
		"chomp_machine":
			run.start_powerup(power)
			gary.start_chomp()
		"free_sample":
			var options: Array[String] = []
			for perk in Tuning.PERKS:
				if not run.has(perk):
					options.append(perk)
			if not options.is_empty():
				var perk: String = options[_rng.randi() % options.size()]
				run.add_perk(perk)
				gary.on_perk(perk)
				Sfx.play("perk", 0.0)
				hud.flash(Puns.PERK_JINGLES[perk], 3.0)
		_:
			run.start_powerup(power)


# ---------------------------------------------------------------- Dr. Heron

func _start_doctor() -> void:
	var grade := gary.sugar.grade()
	if Run.skip_cutscenes():
		_on_doctor_done(grade)
		return
	phase = Phase.DOCTOR
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sfx.set_music("off")
	_doctor.play(gary.sugar, run.round_num)


func _on_doctor_done(grade: String) -> void:
	var bonus: int = Tuning.DOCTOR_BONUS[grade]
	if grade == "A":
		trophy("grade_a")
	run.points += bonus
	gary.sugar.reset_day_stats()
	phase = Phase.PLAYING
	gary.make_camera_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Sfx.set_music("game")
	hud.flash("Dr. Heron's grade: %s\nInsurance pays %d points." % [grade, bonus], 3.0)


# ---------------------------------------------------------------- buying

## Unlocks a trophy and shows it, if it's new.
func trophy(id: String) -> void:
	if Achievements.unlock(id):
		hud.trophy(Achievements.LIST[id][0])
		Sfx.play("perk", 0.0)


func spawn_golem() -> void:
	var e := Enemy.new()
	e.main = self
	e.kind = "golem"
	e.riser = true
	e.barricade = map.barricades[0]
	e.position = Vector3(0, 0.05, 0)
	add_child(e)
	_alive += 1
	hud.round_banner(run.round_num, Puns.QUEST["golem"])
	Sfx.play("round_start", 0.0)
	gary.shake(0.6)


func describe(b: Buyable) -> String:
	if run.mode == "tail_only" and b.kind in ["wallbuy", "box", "pap"]:
		return "Tail Only. Guns are for beavers who've given up."
	if run.mode == "no_insulin" and b.kind == "pharmacy" and b.id in ["fast_pen", "long_pen"]:
		return "Denied Coverage. The pharmacist just shakes his head."
	match b.kind:
		"quest":
			return quest.describe(b.id)
		"door":
			return "E: open %s (%d)" % [Map.AREA_NAMES[b.id], b.cost]
		"wallbuy":
			var wname: String = Weapon.DATA[b.id]["name"]
			if gary.owns(b.id):
				return "E: %s ammo (%d)" % [wname, _ammo_cost(b)]
			return "E: buy %s (%d)" % [wname, b.cost]
		"perk":
			var p: Dictionary = Tuning.PERKS[b.id]
			var blocker := run.perk_blocker(b.id)
			if blocker != "":
				return blocker
			return "E: %s (%d)\n%s" % [p["name"], b.cost, p["desc"]]
		"box":
			if b.spin_left > 0.0:
				return "..."
			if b.offer != "":
				return "E: take %s" % Weapon.DATA[b.offer]["name"]
			return "E: Mystery Lunchbox (%d)" % _box_cost()
		"pap":
			if not run.power_on:
				return "Pump-a-Punch needs the clinic power on."
			if gary.current().upgraded:
				return "Already pumped."
			return "E: Pump-a-Punch %s (%d)" % [gary.current().display_name(), b.cost]
		"power":
			return "The power is on." if run.power_on else "E: turn on the clinic power"
		"pharmacy":
			return "E: %s (%d)  you have %d" % [Supplies.NAMES[b.id], b.cost, gary.supplies.count(b.id)]
		"melee":
			return "You already have the Big Tooth." if gary.big_tooth else "E: Big Tooth (%d)\nTail slap does 3x damage" % b.cost
		"safe_room":
			if _safe_left > 0.0:
				return "The Lodge is sealed (%d s left)." % int(_safe_left)
			if run.round_num < _safe_ready_round:
				return "The Lodge can be sealed again on round %d." % _safe_ready_round
			return "E: seal the Lodge for %ds (%d + %d logs)" % [int(Tuning.SAFE_ROOM_TIME), b.cost, Tuning.SAFE_ROOM_LOGS]
		"trap":
			if not map.trap.ready_to_buy():
				return "Sugar Grinder is %s." % ("running" if map.trap.active_left > 0.0 else "cooling down")
			return "E: run the Sugar Grinder (%d)" % b.cost
	return ""


func try_buy(b: Buyable) -> void:
	if run.mode == "tail_only" and b.kind in ["wallbuy", "box", "pap"]:
		return
	if run.mode == "no_insulin" and b.kind == "pharmacy" and b.id in ["fast_pen", "long_pen"]:
		return
	match b.kind:
		"quest":
			if b.id == "microscope":
				quest.use_microscope()
		"door":
			if _pay(b.cost):
				map.open_area(b.id)
				Sfx.play("door", 0.0)
				Sfx.say(Puns.pick(Puns.GARY_BARKS["door"]), "gary", "gary_door")
				hud.flash("%s OPENED" % Map.AREA_NAMES[b.id].to_upper(), 2.0)
		"wallbuy":
			if gary.owns(b.id):
				if _pay(_ammo_cost(b)):
					gary.give_weapon(b.id)
			elif _pay(b.cost):
				gary.give_weapon(b.id)
		"perk":
			var blocker := run.perk_blocker(b.id)
			if blocker != "":
				hud.flash(blocker, 2.0)
			elif _pay(b.cost):
				run.add_perk(b.id)
				gary.on_perk(b.id)
				Sfx.play("perk", 0.0)
				hud.flash(Puns.PERK_JINGLES[b.id], 3.0)
				if run.perks.size() >= 4:
					trophy("four_perks")
		"box":
			_use_box(b)
		"pap":
			if run.power_on and not gary.current().upgraded and _pay(b.cost):
				gary.current().upgrade()
				Sfx.play("perk", 0.0)
				hud.flash("Pumped: %s" % gary.current().display_name(), 2.5)
		"power":
			if not run.power_on:
				run.power_on = true
				Sfx.play("door", 0.0)
				hud.flash(Puns.POWER_ON, 3.0)
		"pharmacy":
			if _pay(b.cost):
				gary.supplies.add(b.id)
				Sfx.play("buy", 0.0)
		"melee":
			if not gary.big_tooth and _pay(b.cost):
				gary.big_tooth = true
				Sfx.play("perk", 0.0)
				hud.flash("BIG TOOTH. Your tail slap is now a felony.", 2.5)
		"safe_room":
			if not map.opened.has("lodge") or _safe_left > 0.0 or run.round_num < _safe_ready_round:
				return
			if gary.logs < Tuning.SAFE_ROOM_LOGS:
				hud.flash("Need %d logs to seal the Lodge." % Tuning.SAFE_ROOM_LOGS, 1.5)
				return
			if _pay(b.cost):
				gary.add_logs(-Tuning.SAFE_ROOM_LOGS)
				_seal_lodge(true)
		"trap":
			if map.trap.ready_to_buy() and _pay(b.cost):
				map.trap.start()
				hud.flash(Puns.TRAP_ON, 2.5)


func describe_upgrade(bar: Barricade) -> String:
	var up := bar.next_upgrade()
	if up["name"] == "Electrify" and not run.power_on:
		return "Electrify needs the clinic power on."
	return "E: %s this dam (%d logs, %d)" % [up["name"], up["logs"], up["points"]]


func try_upgrade(bar: Barricade) -> void:
	var up := bar.next_upgrade()
	if up.is_empty():
		return
	if up["name"] == "Electrify" and not run.power_on:
		hud.flash(Puns.NO_POWER, 1.5)
		return
	if gary.logs < up["logs"]:
		hud.flash("Need %d logs (you have %d). Chew a tree." % [up["logs"], gary.logs], 1.5)
		Sfx.play("empty", 0.0)
		return
	if _pay(up["points"]):
		gary.add_logs(-int(up["logs"]))
		bar.upgrade()
		Sfx.play("thunk", 0.0)
		if bar.level >= 3:
			trophy("electric")
		hud.flash(Puns.UPGRADE_LINES[up["name"]], 2.0)


## Lodge safe room: seals the Lodge's dams and doorway for SAFE_ROOM_TIME, then they rip open.
func _seal_lodge(on: bool) -> void:
	for b in map.barricades:
		if b.area == "lodge":
			b.set_sealed(on)
			if not on:
				b.smash_all()
	if on:
		_safe_left = Tuning.SAFE_ROOM_TIME
		_safe_ready_round = run.round_num + Tuning.SAFE_ROOM_COOLDOWN_ROUNDS
		_safe_seal = StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(3.4, 3.0, 0.6)
		shape.shape = box
		shape.position.y = 1.5
		_safe_seal.add_child(shape)
		var wall := Visuals.part(Visuals.box(box.size), Color(0.45, 0.3, 0.15), Vector3(0, 1.5, 0))
		wall.material_override = Visuals.material("bark", Color(0.45, 0.3, 0.15), 1.0)
		_safe_seal.add_child(wall)
		_safe_seal.position = Vector3(0, 0, -15)
		add_child(_safe_seal)
		Sfx.play("door", 0.0)
		hud.flash(Puns.SAFE_ROOM_ON, 2.5)
	else:
		if _safe_seal:
			_safe_seal.queue_free()
			_safe_seal = null
		Sfx.play("gun_dam_buster", 0.0)
		gary.shake(0.4)
		hud.flash(Puns.SAFE_ROOM_OFF, 2.5)


func _update_safe_room(delta: float) -> void:
	if _safe_left <= 0.0:
		return
	_safe_left -= delta
	if _safe_left <= 0.0:
		_seal_lodge(false)


func _pay(cost: int) -> bool:
	if run.spend(cost):
		Sfx.play("buy", 0.0)
		return true
	Sfx.play("click", 0.0)
	hud.flash("Not enough points.", 1.0)
	return false


func _ammo_cost(b: Buyable) -> int:
	for w in gary.weapons:
		if w.id == b.id and w.upgraded:
			return 4500
	return b.cost / 2


func _box_cost() -> int:
	return Tuning.FIRE_SALE_COST if run.active("generic_sale") else Tuning.BOX_COST


func _use_box(b: Buyable) -> void:
	if b.spin_left > 0.0:
		return
	if b.offer != "":
		gary.give_weapon(b.offer)
		b.offer = ""
		b.take_left = 0.0
		b.label.text = "Mystery Lunchbox - %d" % Tuning.BOX_COST
		return
	if not _pay(_box_cost()):
		return
	b.uses += 1
	b.spin_left = 3.0
	Sfx.play("box", 0.0)
	var owned: Array = []
	for w in gary.weapons:
		owned.append(w.id)
	if b.uses >= 4 and _rng.randf() < 0.15 and not run.active("generic_sale"):
		b.offer = "BEAR"
	else:
		var pool := Weapon.box_pool(owned)
		b.offer = pool[_rng.randi() % pool.size()]
	tip("box")


func _update_boxes(delta: float) -> void:
	for node in get_tree().get_nodes_in_group("buyables"):
		var b := node as Buyable
		if b.kind != "box":
			continue
		if b.spin_left > 0.0:
			b.spin_left -= delta
			var keys := Weapon.DATA.keys()
			b.label.text = Weapon.DATA[keys[int(b.spin_left * 12.0) % keys.size()]]["name"]
			if b.spin_left <= 0.0:
				if b.offer == "BEAR":
					b.offer = ""
					run.points += Tuning.BOX_COST
					hud.flash(Puns.BOX_BEAR, 3.0)
					trophy("bear")
					b.position = map.next_box_spot(b.position)
					b.uses = 0
					b.label.text = "Mystery Lunchbox - %d" % Tuning.BOX_COST
				else:
					b.take_left = 9.0
					b.label.text = Weapon.DATA[b.offer]["name"] + "!"
		elif b.take_left > 0.0:
			b.take_left -= delta
			if b.take_left <= 0.0:
				b.offer = ""
				b.label.text = "Mystery Lunchbox - %d" % Tuning.BOX_COST


# ---------------------------------------------------------------- end

## Shows an onboarding tip once per run, if tips are on.
func tip(key: String) -> void:
	if _tips_shown.has(key) or not Settings.value("tips"):
		return
	_tips_shown[key] = true
	hud.tip(Puns.TIPS[key])


func _update_tips(delta: float) -> void:
	if _tip_timer > 0.0:
		_tip_timer -= delta
		if _tip_timer <= 0.0:
			tip("sugar")
	var band := gary.sugar.band()
	if band != _last_band:
		if band == BloodSugar.Band.LOW:
			tip("low")
			Sfx.say(Puns.pick(Puns.GARY_BARKS["low"]), "gary", "gary_low")
		elif band == BloodSugar.Band.HIGH:
			tip("high")
			Sfx.say(Puns.pick(Puns.GARY_BARKS["high"]), "gary", "gary_high")
	_last_band = band


func _game_over() -> void:
	phase = Phase.OVER
	Sfx.set_music("title")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var new_best := run.save_result()
	if Run.lifetime_kills() >= 1000:
		trophy("kills_1000")
	_menu.show_game_over(run, death_reason, Puns.pick(Puns.GAME_OVER), new_best)


func _make_environment() -> void:
	var env := Environment.new()
	var sky := Visuals.sky()
	if sky:
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = 0.6
	else:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.12, 0.1, 0.22)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.45, 0.45, 0.55)
	env.fog_enabled = true
	env.fog_light_color = Color(0.2, 0.18, 0.3)
	env.fog_density = 0.02
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -30, 0)
	light.light_energy = 0.8
	light.light_color = Color(1.0, 0.85, 0.75)
	light.shadow_enabled = true
	add_child(light)
	var sun := Visuals.make("sad_sun", func() -> Node3D:
		var root := Node3D.new()
		var ball := MeshInstance3D.new()
		ball.mesh = Visuals.sphere(5.0)
		ball.material_override = Visuals.mat(Color(1.0, 0.75, 0.2), true)
		root.add_child(ball)
		var face := Label3D.new()
		face.text = ":("
		face.font_size = 512
		face.modulate = Color.BLACK
		face.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		face.no_depth_test = true
		root.add_child(face)
		return root)
	sun.position = Vector3(-40, 30, -70)
	add_child(sun)
