class_name Gary
extends CharacterBody3D
## Gary the beaver, third person over the shoulder. Shoots, tail slaps, chews logs
## back into the dam barricades, snacks on trees, and manages his blood sugar.

var main: Node3D
var run: Run
var sugar := BloodSugar.new()
var supplies := Supplies.new()
var weapons: Array[Weapon] = []
var hits := Tuning.BASE_HITS
var prompt := ""
var chew_progress := -1.0
var hitmarker := 0.0
var hurt_flash := 0.0
var reload_left := 0.0
var using_pad := false  # last input came from a controller (switches prompts)
var big_tooth := false
var logs := 0
var rage := 0.0          # 0..100; full = Beaver Rage ready
var rage_left := 0.0     # seconds of Beaver Rage left
var rage_kills := 0
var chomp: Weapon  # Chomp Machine power-up, overrides the current weapon while it lasts

var _cur := 0
var _yaw := 0.0
var _pitch := -0.2
var _model: Node3D
var _head: Node3D
var _tail: Node3D
var _gun: MeshInstance3D
var _pupils: Array[Node3D] = []
var _pupil_rest: Array[Vector3] = []
var _cam_pivot: Node3D
var _arm: SpringArm3D
var _camera: Camera3D
var _fire_cd := 0.0
var _melee_cd := 0.0
var _since_hit := 99.0
var _down_left := 0.0
var _out := false
var _dash_time := 0.0
var _dash_dir := Vector3.ZERO
var _rebuild_t := 0.0
var _chew_sound := 0.0
var _pupil_off := Vector2.ZERO
var _pupil_vel := Vector2.ZERO
var _head_off := Vector2.ZERO
var _head_vel := Vector2.ZERO
var _last_vel := Vector3.ZERO
var _t := 0.0
var _shake := 0.0
var _flash: OmniLight3D
var _flash_mesh: MeshInstance3D
var _flash_left := 0.0
var _step := 0.0
var _slamming := false
var _ghost: PlayerDam
var _log_stack: Node3D
var _gun_model: Node3D
var _anim_once := 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 8
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.4
	shape.shape = cap
	shape.position.y = 0.7
	add_child(shape)

	_model = Visuals.make("gary", func() -> Node3D: return build_placeholder())
	add_child(_model)
	_head = Visuals.marker(_model, "Head")
	_tail = Visuals.marker(_model, "Tail")
	var gun_marker := Visuals.marker(_model, "Gun")
	_gun = Visuals.part(Visuals.box(Vector3(0.12, 0.16, 0.6)), Color(0.2, 0.2, 0.2), Vector3.ZERO)
	gun_marker.add_child(_gun)
	for marker_name in ["Pupil_L", "Pupil_R"]:
		var p := Visuals.marker(_model, marker_name)
		_pupils.append(p)
		_pupil_rest.append(p.position)
	weapons.append(Weapon.new("lancet"))
	_flash = OmniLight3D.new()
	_flash.light_color = Color(1.0, 0.8, 0.4)
	_flash.omni_range = 5.0
	_flash.light_energy = 0.0
	gun_marker.add_child(_flash)
	_flash_mesh = Visuals.part(Visuals.sphere(0.12), Color(1, 0.9, 0.5), Vector3(0, 0, -0.45))
	_flash_mesh.material_override = Visuals.mat(Color(1.0, 0.9, 0.5), true)
	_flash_mesh.visible = false
	gun_marker.add_child(_flash_mesh)
	_make_camera()
	_style_gun(current())
	_log_stack = Node3D.new()
	_log_stack.position = Vector3(0, 0.9, 0.45)
	_model.add_child(_log_stack)
	for i in Tuning.MAX_LOGS:
		var l := Visuals.part(Visuals.cylinder(0.08, 0.08, 0.7), Color(0.5, 0.33, 0.2), Vector3((i % 2) * 0.17 - 0.085, (i / 2) * 0.16, 0))
		l.material_override = Visuals.material("bark", Color(0.5, 0.33, 0.2), 1.0)
		l.rotation_degrees.z = 90.0
		l.visible = false
		_log_stack.add_child(l)


func make_camera_current() -> void:
	_camera.make_current()


func current() -> Weapon:
	return chomp if chomp else weapons[_cur]


func start_chomp() -> void:
	chomp = Weapon.new("chomp_machine")
	_style_gun(chomp)


func end_chomp() -> void:
	chomp = null
	_style_gun(current())


func max_hits() -> int:
	if run and run.mode == "one_hit":
		return 1
	return Tuning.JUGG_HITS if run and run.has("juggerlog") else Tuning.BASE_HITS


## Sets Gary up for the run's challenge mode.
func apply_mode() -> void:
	hits = max_hits()
	match run.mode:
		"no_insulin":
			supplies.counts["fast_pen"] = 0
			supplies.counts["long_pen"] = 0
		"sugar_rush":
			sugar.steady_mult = 2.0
		"tail_only":
			_gun.visible = false
	_style_gun(current())


func _power_cost(amount: float) -> float:
	return amount * (0.5 if run.mode == "sugar_rush" else 1.0)


func is_down() -> bool:
	return _down_left > 0.0 or _out


func is_out() -> bool:
	return _out


func give_weapon(id: String) -> void:
	for i in weapons.size():
		if weapons[i].id == id:
			weapons[i].refill()
			_switch(i)
			return
	var max_slots := 3 if run.has("beaver_kick") else 2
	if weapons.size() < max_slots:
		weapons.append(Weapon.new(id))
		_switch(weapons.size() - 1)
	else:
		weapons[_cur] = Weapon.new(id)
		_switch(_cur)


func owns(id: String) -> bool:
	for w in weapons:
		if w.id == id:
			return true
	return false


func refill_all() -> void:
	for w in weapons:
		w.refill()


func on_perk(perk: String) -> void:
	if perk == "juggerlog":
		hits = max_hits()
	if perk == "metformin_mojito":
		sugar.steady_mult = Tuning.METFORMIN_DAMPING * (2.0 if run.mode == "sugar_rush" else 1.0)


func add_logs(n: int) -> void:
	logs = clampi(logs + n, 0, Tuning.MAX_LOGS)
	for i in _log_stack.get_child_count():
		(_log_stack.get_child(i) as Node3D).visible = i < logs


func add_rage(amount: float) -> void:
	if rage_left > 0.0:
		return
	var was_full := rage >= 100.0
	rage = minf(rage + amount * (2.0 if run.mode == "sugar_rush" else 1.0), 100.0)
	if rage >= 100.0 and not was_full:
		Sfx.play("powerup", 0.0)
		main.tip("rage")


## Powers need sugar to burn. Returns false (and says so) if Gary's too low.
func _can_burn(amount: float) -> bool:
	if sugar.value - amount < Tuning.SUGAR_LOW:
		main.hud.flash(Puns.TOO_LOW, 1.2)
		Sfx.play("empty", 0.0)
		return false
	return true


func shake(amount: float) -> void:
	if Settings.value("screen_shake"):
		_shake = maxf(_shake, amount)


func take_hit(amount: int, from_pos: Vector3) -> void:
	if is_down() or rage_left > 0.0:
		return
	hits -= amount
	_since_hit = 0.0
	hurt_flash = 1.0
	shake(0.25)
	sugar.raise(Tuning.STRESS_HIT)
	Sfx.play("hurt")
	rumble(0.6, 0.6, 0.25)
	if randf() < 0.2:
		main.hud.flash(Puns.pick(Puns.HURT_LINES), 1.0)
	var push := (global_position - from_pos)
	push.y = 0.0
	velocity += push.normalized() * 3.0
	if hits <= 0:
		_go_down("The otters got Gary.")


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.4):
		using_pad = true
	elif event is InputEventKey or event is InputEventMouseButton:
		using_pad = false
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).relative.length() > 3.0:
		using_pad = false


## Controller rumble. Does nothing with no controller.
static func rumble(weak: float, strong: float, seconds: float) -> void:
	for pad in Input.get_connected_joypads():
		Input.start_joy_vibration(pad, weak, strong, seconds)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		var sens := Tuning.MOUSE_SENSITIVITY * float(Settings.value("mouse_sens")) * (0.6 if _aiming() else 1.0)
		var inv := -1.0 if Settings.value("invert_y") else 1.0
		_yaw -= motion.relative.x * sens
		_pitch = clampf(_pitch - motion.relative.y * sens * inv, -1.2, 0.8)
	elif event is InputEventMouseButton and event.is_pressed():
		var mb := event as InputEventMouseButton
		if not main.is_playing():
			return
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			get_viewport().set_input_as_handled()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_switch((_cur + 1) % weapons.size())
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_switch((_cur - 1 + weapons.size()) % weapons.size())


func _physics_process(delta: float) -> void:
	_t += delta
	_stick_look(delta)
	_cam_pivot.rotation = Vector3(_pitch, _yaw, 0)
	hitmarker = maxf(hitmarker - delta, 0.0)
	hurt_flash = maxf(hurt_flash - delta * 1.5, 0.0)
	var aim := _aiming()
	_arm.spring_length = lerpf(_arm.spring_length, 1.8 if aim else 3.2, 10.0 * delta)
	var base_fov: float = Settings.value("fov")
	_camera.fov = lerpf(_camera.fov, base_fov * 0.78 if aim else base_fov, 10.0 * delta)
	_flash_left -= delta
	if _flash_left <= 0.0:
		_flash.light_energy = 0.0
		_flash_mesh.visible = false
	if _out or not main.is_playing():
		velocity = Vector3.ZERO
		return

	prompt = ""
	chew_progress = -1.0
	sugar.tick(delta)
	_since_hit += delta
	if _since_hit > Tuning.HIT_REGEN_DELAY:
		hits = max_hits()
	if sugar.band() == BloodSugar.Band.FAINTED and _down_left <= 0.0:
		_go_down("Gary fainted.")

	if _down_left > 0.0:
		_down_left -= delta
		_model.rotation.x = lerpf(_model.rotation.x, -1.4, 5.0 * delta)
		prompt = "Quick Glucagon kicking in..."
		if _down_left <= 0.0:
			_model.rotation.x = 0.0
			hits = max_hits()
			sugar.value = maxf(sugar.value, 110.0)
			Sfx.play("perk", 0.0)
			main.hud.flash("Back up. Thanks, Quick Glucagon.", 1.5)
		return

	_move(delta, aim)
	_animate(delta)
	_update_rage(delta)
	_update_build()
	_fire_cd -= delta
	_melee_cd -= delta
	_update_weapon(delta)
	_use_supplies()
	_interact(delta)
	_update_floppy(delta)
	_shake = maxf(_shake - delta * 2.0, 0.0)
	var s := sugar.low_amount() * 0.12 + _shake
	_camera.h_offset = randf_range(-s, s)
	_camera.v_offset = randf_range(-s, s)


func _stick_look(delta: float) -> void:
	var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if look == Vector2.ZERO:
		return
	var speed := Tuning.STICK_LOOK_SPEED * float(Settings.value("stick_sens")) * (0.5 if _aiming() else 1.0)
	var inv := -1.0 if Settings.value("invert_y") else 1.0
	# Ease in so small tilts give fine control.
	look = look * look.length()
	_yaw -= look.x * speed * delta
	_pitch = clampf(_pitch - look.y * speed * delta * inv, -1.2, 0.8)
	if _aiming() and main.is_playing() and Settings.value("aim_assist"):
		_aim_assist(delta)


## On a controller, aiming down sights drifts the view toward the nearest enemy near the crosshair.
func _aim_assist(delta: float) -> void:
	var cam := _camera.global_transform
	var forward := -cam.basis.z
	var best: Enemy = null
	var best_dot := 0.97
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		var to := (e.global_position + Vector3(0, 0.6, 0) - cam.origin)
		if to.length() > 40.0:
			continue
		var d := forward.dot(to.normalized())
		if d > best_dot:
			best_dot = d
			best = e
	if best == null:
		return
	var to_best := best.global_position + Vector3(0, 0.6, 0) - cam.origin
	var want_yaw := atan2(-to_best.x, -to_best.z)
	_yaw = lerp_angle(_yaw, want_yaw, Tuning.STICK_AIM_ASSIST * delta * 4.0)


func _aiming() -> bool:
	return Input.is_action_pressed("aim") and not _out


func _move(delta: float, aim: bool) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (Basis(Vector3.UP, _yaw) * Vector3(input.x, 0, input.y)).normalized()
	if sugar.band() == BloodSugar.Band.LOW and dir != Vector3.ZERO:
		dir = dir.rotated(Vector3.UP, sin(_t * 7.0) * 0.6 * sugar.low_amount()).normalized()
	var sprint := Input.is_action_pressed("sprint") and not aim and input.y < 0.0
	var speed := Tuning.WALK_SPEED * sugar.speed_mult()
	if run.has("stamin_dam"):
		speed *= Tuning.STAMIN_MULT
	if sprint:
		speed *= Tuning.SPRINT_MULT
	if aim:
		speed *= 0.5
	if rage_left > 0.0:
		speed *= Tuning.RAGE_SPEED
	if _dash_time > 0.0:
		_dash_time -= delta
		velocity.x = _dash_dir.x * Tuning.DASH_SPEED
		velocity.z = _dash_dir.z * Tuning.DASH_SPEED
	else:
		velocity.x = lerpf(velocity.x, dir.x * speed, 12.0 * delta)
		velocity.z = lerpf(velocity.z, dir.z * speed, 12.0 * delta)
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = Tuning.JUMP_VELOCITY
	move_and_slide()
	if _slamming and is_on_floor():
		_slamming = false
		_tail_slam_land()

	_model.rotation.y = lerp_angle(_model.rotation.y, _yaw, 15.0 * delta)
	var moving := Vector2(velocity.x, velocity.z).length() > 0.3
	if sprint and moving:
		sugar.burn(Tuning.BURN_SPRINT, delta)
	elif moving:
		sugar.burn(Tuning.BURN_MOVING, delta)
	else:
		sugar.burn(Tuning.BURN_IDLE, delta)
	_model.rotation.z = sin(_t * (18.0 if sprint else 12.0)) * 0.12 if moving else 0.0
	if moving and is_on_floor():
		_step -= delta
		if _step <= 0.0:
			_step = 0.25 if sprint else 0.38
			Sfx.play("step", 0.2, -8.0)


func _update_weapon(delta: float) -> void:
	if chomp:
		pass
	elif Input.is_action_just_pressed("weapon_1"):
		_switch(0)
	elif Input.is_action_just_pressed("weapon_2") and weapons.size() > 1:
		_switch(1)
	elif Input.is_action_just_pressed("weapon_3") and weapons.size() > 2:
		_switch(2)
	elif Input.is_action_just_pressed("weapon_next") and weapons.size() > 1:
		_switch((_cur + 1) % weapons.size())

	var w := current()
	if reload_left > 0.0:
		reload_left -= delta
		if reload_left <= 0.0:
			w.reload()
	elif Input.is_action_just_pressed("reload") and w.can_reload():
		_start_reload()

	var auto: bool = w.data()["rate"] < 0.15
	var trigger := Input.is_action_pressed("shoot") if auto else Input.is_action_just_pressed("shoot")
	if trigger and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or using_pad):
		_shoot()

	if Input.is_action_just_pressed("melee") and _melee_cd <= 0.0:
		if not is_on_floor() and not _slamming:
			if _can_burn(_power_cost(Tuning.SLAM_SUGAR)):
				sugar.burn_amount(_power_cost(Tuning.SLAM_SUGAR))
				_play_once(["slam", "slap"], 0.5)
				_slamming = true
				velocity.y = -22.0
				_melee_cd = Tuning.MELEE_COOLDOWN
		else:
			_melee()
	if Input.is_action_just_pressed("log_toss"):
		_log_toss()
	if Input.is_action_just_pressed("rage") and rage >= 100.0 and rage_left <= 0.0:
		_start_rage()


func _start_reload() -> void:
	var w := current()
	reload_left = w.data()["reload"] * (0.5 if run.has("speed_insulin") else 1.0)
	Sfx.play("reload", 0.05)
	if run.has("electric_eel"):
		_eel_blast()


## Electric Eel-ixir: reloading shocks everything close by.
func _eel_blast() -> void:
	Sfx.play("eel", 0.1)
	_flash.light_color = Color(0.3, 0.8, 1.0)
	_flash.light_energy = 6.0
	_flash_left = 0.2
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if e.global_position.distance_to(global_position) < Tuning.EEL_RADIUS:
			e.take_damage(Tuning.EEL_DAMAGE, (e.global_position - global_position).normalized())
			hitmarker = 0.15


func _switch(i: int) -> void:
	_cur = clampi(i, 0, weapons.size() - 1)
	reload_left = 0.0
	_fire_cd = 0.25
	_style_gun(current())
	Sfx.play("reload", 0.2, -6.0)


## Gun model: assets/models/w_<id>.glb (or w_<id>_pap.glb once upgraded) at the Gun
## marker, with an empty named Muzzle for the flash. Otherwise a coloured box.
func _style_gun(w: Weapon) -> void:
	if _gun_model:
		_gun_model.queue_free()
		_gun_model = null
	var hide_all := run != null and run.mode == "tail_only" and chomp == null
	var model: Node3D = null
	if w.upgraded:
		model = Visuals.prop("w_%s_pap" % w.id)
	if model == null:
		model = Visuals.prop("w_%s" % w.id)
	if model and not hide_all:
		_gun.get_parent().add_child(model)
		_gun_model = model
		_gun.visible = false
		var muzzle := model.find_child("Muzzle", true, false) as Node3D
		_flash_mesh.position = _gun.get_parent().to_local(muzzle.global_position) if muzzle else Vector3(0, 0, -0.5)
		return
	_gun.visible = not hide_all
	_style_box_gun(w)


func _style_box_gun(w: Weapon) -> void:
	var feel: Array = Weapon.FEEL.get(w.id, [0.02, 0.5])
	var gun_len: float = feel[1]
	_gun.mesh = Visuals.box(Vector3(0.12, 0.16, gun_len))
	_gun.position = Vector3(0, 0, -gun_len / 2.0)
	var hue := float(absi(w.id.hash()) % 360) / 360.0
	var col := Color.from_hsv(hue, 1.0 if w.upgraded else 0.5, 1.0 if w.upgraded else 0.6)
	_gun.material_override = Visuals.mat(col, w.upgraded)


func _shoot() -> void:
	if run.mode == "tail_only" and chomp == null:
		return
	var w := current()
	if _fire_cd > 0.0 or reload_left > 0.0:
		return
	if not w.fire():
		if w.can_reload():
			_start_reload()
		else:
			Sfx.play("click", 0.0)
			_fire_cd = 0.3
		return
	var d := w.data()
	var dbl := run.has("double_prick")
	_fire_cd = d["rate"] * (0.75 if dbl else 1.0)
	var dmg := w.damage() * (1.5 if dbl else 1.0)
	var cam := _camera.global_transform
	var forward := -cam.basis.z
	var sway := Tuning.HIGH_SUGAR_AIM_SWAY * sugar.high_amount()
	forward = (forward + Vector3(randf_range(-sway, sway), randf_range(-sway, sway), 0)).normalized()
	var muzzle := _gun.global_position
	var kind: String = d["kind"]
	if kind == "hitscan":
		rumble(0.15, 0.0, 0.05)
	else:
		rumble(0.4, 0.8, 0.3)
	Sfx.play("gun_" + w.id, 0.06)
	var feel: Array = Weapon.FEEL.get(w.id, [0.02, 0.5])
	var kick: float = feel[0] * Tuning.RECOIL_SCALE * (0.6 if _aiming() else 1.0)
	_pitch = clampf(_pitch + kick, -1.2, 0.8)
	_yaw += randf_range(-kick, kick) * 0.4
	shake(kick * 2.0)
	_flash.light_color = Color(0.5, 1.0, 0.4) if kind == "ray" else Color(1.0, 0.8, 0.4)
	_flash.light_energy = 4.0
	_flash_mesh.visible = true
	_flash_mesh.scale = Vector3.ONE * randf_range(0.7, 1.3)
	_flash_left = 0.05
	if kind == "thunder":
		_thunder(forward, dmg, d["radius"])
		return
	for p in d["pellets"]:
		var spread: float = d["spread"] * (0.5 if _aiming() else 1.0)
		var dir := (forward + Vector3(randf_range(-spread, spread), randf_range(-spread, spread), randf_range(-spread, spread))).normalized()
		var hit := _ray(cam.origin, cam.origin + dir * 90.0)
		var end: Vector3 = hit["position"] if hit else cam.origin + dir * 90.0
		_tracer(muzzle, end, Color(0.5, 1.0, 0.4) if kind == "ray" else Color(1.0, 0.9, 0.4))
		if hit and hit["collider"] is Enemy:
			(hit["collider"] as Enemy).take_damage(dmg, dir, false, end)
			hitmarker = 0.15
		elif hit:
			_impact(end, hit["normal"])
		if hit and (kind == "explosive" or kind == "ray"):
			_splash(end, d["radius"], dmg * (0.6 if kind == "ray" else 1.0), dir)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1 | 4)
	return get_world_3d().direct_space_state.intersect_ray(q)


func _splash(at: Vector3, radius: float, dmg: float, dir: Vector3) -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if e.global_position.distance_to(at) < radius:
			e.take_damage(dmg, dir, false, Vector3.INF, true)
			hitmarker = 0.15
	shake(0.3)
	var ball := Visuals.part(Visuals.sphere(radius * 0.5), Color(1.0, 0.6, 0.1, 0.7), at)
	ball.material_override = Visuals.mat(Color(1.0, 0.6, 0.1, 0.7), true)
	main.add_child(ball)
	var tw := ball.create_tween()
	tw.tween_property(ball, "scale", Vector3.ONE * 2.0, 0.25)
	tw.tween_callback(ball.queue_free)


func _thunder(forward: Vector3, dmg: float, radius: float) -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		var to := e.global_position - global_position
		if to.length() < radius and forward.dot(to.normalized()) > 0.6:
			e.take_damage(dmg, forward, false, Vector3.INF, true)
			hitmarker = 0.15
	shake(0.5)


func _melee() -> void:
	_melee_cd = Tuning.MELEE_COOLDOWN
	_play_once(["slap"], 0.4)
	sugar.burn_amount(Tuning.BURN_MELEE)
	Sfx.play("slap")
	var tw := create_tween()
	tw.tween_property(_tail, "rotation_degrees:y", 120.0, 0.08)
	tw.tween_property(_tail, "rotation_degrees:y", 0.0, 0.15)
	var forward := -_model.global_basis.z
	var dmg := Tuning.MELEE_DAMAGE * (2.0 if run.has("chompy_cola") else 1.0) * (Tuning.BIG_TOOTH_MULT if big_tooth else 1.0)
	if run.mode == "tail_only":
		dmg *= Tuning.TAIL_ONLY_MELEE_MULT
	if rage_left > 0.0:
		dmg = 999999.0
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		var to := e.global_position - global_position
		to.y = 0.0
		if to.length() < Tuning.MELEE_RANGE + (1.0 if e.kind == "crew" or e.kind == "moose" else 0.0) + (1.0 if rage_left > 0.0 else 0.0) \
				and forward.dot(to.normalized()) > 0.3:
			e.take_damage(dmg, forward, true)
			hitmarker = 0.15


func _play_once(names: Array, seconds: float) -> void:
	if Visuals.anim(_model, names, 0.05):
		_anim_once = seconds


## Plays Blender actions if Gary's model has them; the placeholder keeps the code wobble.
func _animate(delta: float) -> void:
	_anim_once -= delta
	if _anim_once > 0.0:
		return
	var speed := Vector2(velocity.x, velocity.z).length()
	if _down_left > 0.0:
		Visuals.anim(_model, ["down", "idle_loop"])
	elif chew_progress >= 0.0:
		Visuals.anim(_model, ["chew_loop", "idle_loop"])
	elif speed > Tuning.WALK_SPEED * 1.2:
		Visuals.anim(_model, ["sprint_loop", "walk_loop"])
	elif speed > 0.3:
		Visuals.anim(_model, ["walk_loop"])
	else:
		Visuals.anim(_model, ["idle_loop"])


## Tail Slam: lands from a jump-slap and knocks back everything nearby.
func _tail_slam_land() -> void:
	Sfx.play("gun_dam_buster", 0.1, -4.0)
	Sfx.play("thunk", 0.0)
	shake(0.6)
	rumble(0.8, 1.0, 0.4)
	var dmg := Tuning.SLAM_DAMAGE + Tuning.SLAM_DAMAGE_PER_ROUND * run.round_num
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		var to := e.global_position - global_position
		to.y = 0.0
		if to.length() < Tuning.SLAM_RADIUS:
			e.take_damage(dmg, to.normalized(), true)
			if is_instance_valid(e) and not e.is_queued_for_deletion():
				e.global_position += to.normalized() * 2.5
			hitmarker = 0.15
	var ring := CPUParticles3D.new()
	ring.one_shot = true
	ring.amount = 24
	ring.lifetime = 0.6
	ring.explosiveness = 1.0
	ring.direction = Vector3.UP
	ring.spread = 85.0
	ring.initial_velocity_min = 4.0
	ring.initial_velocity_max = 7.0
	ring.gravity = Vector3(0, -12, 0)
	var m := Visuals.box(Vector3(0.15, 0.15, 0.15))
	m.material = Visuals.mat(Color(0.4, 0.3, 0.2))
	ring.mesh = m
	main.add_child(ring)
	ring.global_position = global_position
	ring.emitting = true
	get_tree().create_timer(1.0).timeout.connect(ring.queue_free)


func _log_toss() -> void:
	if logs <= 0:
		main.hud.flash("No logs. Chew a tree down first.", 1.2)
		Sfx.play("empty", 0.0)
		return
	if not _can_burn(_power_cost(Tuning.TOSS_SUGAR)):
		return
	sugar.burn_amount(_power_cost(Tuning.TOSS_SUGAR))
	_play_once(["throw", "slap"], 0.5)
	add_logs(-1)
	var t := ThrownLog.new()
	var forward := -_model.global_basis.z
	forward.y = 0.0
	t.dir = forward.normalized()
	t.damage = Tuning.TOSS_DAMAGE + Tuning.TOSS_DAMAGE_PER_ROUND * run.round_num
	t.main = main
	main.add_child(t)
	t.global_position = global_position + t.dir * 1.2 + Vector3(0, 0.4, 0)
	Sfx.play("slap", 0.1)


func _start_rage() -> void:
	rage = 0.0
	rage_kills = 0
	rage_left = Tuning.RAGE_TIME
	Sfx.say(Puns.pick(Puns.GARY_BARKS["rage"]), "gary", "gary_rage", true)
	Sfx.play("moose", 0.0)
	Sfx.play("round_start", 0.0, -6.0)
	shake(0.5)
	rumble(1.0, 1.0, 0.8)
	main.hud.flash(Puns.RAGE_ON, 2.0)
	var tw := create_tween()
	tw.tween_property(_model, "scale", Vector3.ONE * Tuning.RAGE_SCALE, 0.4).set_trans(Tween.TRANS_BACK)


func _update_rage(delta: float) -> void:
	if rage_left <= 0.0:
		return
	rage_left -= delta
	sugar.burn(Tuning.RAGE_SUGAR_PER_SEC, delta)
	if rage_left <= 0.0 or sugar.value < Tuning.SUGAR_LOW:
		rage_left = 0.0
		var tw := create_tween()
		tw.tween_property(_model, "scale", Vector3.ONE, 0.4)
		main.hud.flash("The rage wears off. You feel... damp.", 1.5)


## Hold G (LB) to preview a log wall; let go to build it.
func _update_build() -> void:
	if Input.is_action_pressed("build"):
		if _ghost == null:
			_ghost = PlayerDam.new()
			_ghost.ghost = true
			main.add_child(_ghost)
		var forward := -_model.global_basis.z
		forward.y = 0.0
		var spot := global_position + forward.normalized() * 2.8
		_ghost.global_position = Vector3(spot.x, 0.0, spot.z)
		_ghost.rotation.y = snappedf(_yaw, PI / 4.0)
		var reason := _build_blocker(_ghost.global_position)
		_ghost.set_valid(reason == "")
		prompt = reason if reason != "" else "Let go to build a dam wall (%d logs)" % Tuning.DAM_WALL_LOGS
	elif _ghost != null:
		var pos := _ghost.global_position
		var rot := _ghost.rotation.y
		var reason := _build_blocker(pos)
		_ghost.queue_free()
		_ghost = null
		if reason != "":
			main.hud.flash(reason, 1.2)
			return
		add_logs(-Tuning.DAM_WALL_LOGS)
		var wall := PlayerDam.new()
		main.add_child(wall)
		wall.global_position = pos
		wall.rotation.y = rot
		Sfx.play("thunk", 0.0)
		if get_tree().get_nodes_in_group("player_dams").size() >= 6:
			main.trophy("walls_6")
		Sfx.play("timber", 0.2, -6.0)


func _build_blocker(pos: Vector3) -> String:
	if logs < Tuning.DAM_WALL_LOGS:
		return "Need %d logs to build (you have %d)." % [Tuning.DAM_WALL_LOGS, logs]
	if get_tree().get_nodes_in_group("player_dams").size() >= Tuning.MAX_DAM_WALLS:
		return "Max %d dam walls. Zombies have to break one first." % Tuning.MAX_DAM_WALLS
	for group in ["player_dams", "buyables", "barricades"]:
		for node in get_tree().get_nodes_in_group(group):
			if (node as Node3D).global_position.distance_to(pos) < 2.6:
				return "Too close to something to build here."
	return ""


## Dust puff where a bullet hits a wall or the ground.
func _impact(at: Vector3, normal: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 6
	p.lifetime = 0.35
	p.explosiveness = 1.0
	p.direction = normal
	p.spread = 35.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 3.0
	p.gravity = Vector3(0, -6, 0)
	var m := Visuals.box(Vector3(0.05, 0.05, 0.05))
	m.material = Visuals.mat(Color(0.75, 0.7, 0.6), true)
	p.mesh = m
	main.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(0.8).timeout.connect(p.queue_free)
	if randf() < 0.3:
		Sfx.play_at("ricochet", at)


func _tracer(from: Vector3, to: Vector3, color: Color) -> void:
	var length := from.distance_to(to)
	if length < 0.1:
		return
	var t := Visuals.part(Visuals.box(Vector3(0.03, 0.03, length)), color, (from + to) / 2.0)
	t.material_override = Visuals.mat(color, true)
	main.add_child(t)
	t.look_at(to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	get_tree().create_timer(0.05).timeout.connect(t.queue_free)


func _use_supplies() -> void:
	if run.mode == "no_insulin" and (Input.is_action_just_pressed("insulin") or Input.is_action_just_pressed("long_pen")):
		main.hud.flash("Denied Coverage: your insurance won't cover insulin.", 1.5)
		Sfx.play("empty", 0.0)
	elif Input.is_action_just_pressed("insulin"):
		if supplies.take("fast_pen"):
			sugar.drop(Tuning.FAST_PEN_DROP)
			_dash_time = Tuning.DASH_TIME
			_dash_dir = -_model.global_basis.z
			Sfx.play("click", 0.0)
			main.hud.flash("*click* fast-acting insulin", 1.0)
		else:
			main.hud.flash("Out of fast-acting pens. Pharmacy has more.", 1.0)
	if Input.is_action_just_pressed("long_pen"):
		if supplies.take("long_pen"):
			sugar.hold(Tuning.LONG_PEN_TIME)
			Sfx.play("click", 0.0)
			main.hud.flash("Long-acting insulin. Steady for %ds." % int(Tuning.LONG_PEN_TIME), 1.5)
		else:
			main.hud.flash("Out of long-acting pens.", 1.0)
	if Input.is_action_just_pressed("glucose_tab"):
		if supplies.take("glucose_tab"):
			sugar.raise(Tuning.GLUCOSE_TAB_RAISE)
			Sfx.play("crunch")
			_play_once(["drink"], 0.8)
		else:
			main.hud.flash("Out of glucose tabs.", 1.0)
	if Input.is_action_just_pressed("juice_box"):
		if supplies.take("juice_box"):
			sugar.raise(Tuning.JUICE_RAISE)
			Sfx.play("slurp")
			_play_once(["drink"], 0.8)
		else:
			main.hud.flash("No juice. Blame the raccoons.", 1.0)


func _interact(delta: float) -> void:
	var b := _nearest_buyable()
	if b:
		prompt = main.describe(b)
		if b.kind == "quest" and b.id == "valve":
			if Input.is_action_pressed("interact"):
				chew_progress = main.quest.valve_hold(delta)
		elif Input.is_action_just_pressed("interact"):
			main.try_buy(b)
		return
	var chompy := 2.0 if run.has("chompy_cola") else 1.0
	var bar := _nearest_barricade()
	if bar and bar.missing() <= 0:
		var up := bar.next_upgrade()
		if not up.is_empty() and prompt == "":
			prompt = main.describe_upgrade(bar)
			if Input.is_action_just_pressed("interact"):
				main.try_upgrade(bar)
			return
		bar = null
	if bar:
		if Input.is_action_pressed("interact"):
			sugar.burn(-Tuning.CHEW_REBUILD, delta)
			_rebuild_t += delta * chompy
			chew_progress = _rebuild_t / Tuning.REBUILD_TIME
			prompt = "Chewing a log into the dam..."
			_chew_noise(delta)
			if _rebuild_t >= Tuning.REBUILD_TIME:
				_rebuild_t = 0.0
				if bar.rebuild_one():
					Sfx.play("thunk")
					main.hud.points_popup(run.earn(Tuning.POINTS_REBUILD))
		else:
			_rebuild_t = 0.0
			prompt = "Hold E: rebuild the dam (+%d)" % Tuning.POINTS_REBUILD
		return
	var tree := _nearest_tree()
	if tree:
		if Input.is_action_pressed("interact"):
			sugar.chew(tree.is_birch, delta)
			chew_progress = tree.progress
			prompt = "Snacking on %s..." % tree.kind_name()
			_chew_noise(delta)
			if tree.chew(delta * chompy):
				Sfx.play("timber")
				add_logs(Tuning.LOGS_PER_TREE)
				main.hud.flash("+%d logs (%d/%d)" % [Tuning.LOGS_PER_TREE, logs, Tuning.MAX_LOGS], 1.0)
				main.tip("logs")
		else:
			prompt = "Hold E: snack on %s (sugar up)" % tree.kind_name()


func _chew_noise(delta: float) -> void:
	_chew_sound -= delta
	if _chew_sound <= 0.0:
		_chew_sound = 0.18
		Sfx.play("chew", 0.2)


func _nearest_buyable() -> Buyable:
	var best: Buyable = null
	var best_d := Tuning.REACH
	for node in get_tree().get_nodes_in_group("buyables"):
		var b := node as Buyable
		if b.is_queued_for_deletion():
			continue
		var d := _flat_dist(b.global_position)
		if d < best_d:
			best_d = d
			best = b
	return best


func _nearest_barricade() -> Barricade:
	for node in get_tree().get_nodes_in_group("barricades"):
		var b := node as Barricade
		if b.active and not b.sealed and _flat_dist(b.global_position) < Tuning.REACH + 0.5:
			return b
	return null


func _nearest_tree() -> ChewTree:
	for node in get_tree().get_nodes_in_group("trees"):
		var t := node as ChewTree
		if _flat_dist(t.global_position) < Tuning.REACH:
			return t
	return null


func _flat_dist(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()


func _go_down(reason: String) -> void:
	if run.revives > 0:
		run.revives -= 1
		if run.revives == 0:
			run.lose_perk("quick_glucagon")
		_down_left = Tuning.REVIVE_TIME
		Sfx.play("faint", 0.0)
		Sfx.say(Puns.pick(Puns.GARY_BARKS["down"]), "gary", "gary_down", true)
		main.hud.flash("DOWN! %s" % reason, 1.5)
		_slow_mo(1.0)
		return
	_out = true
	_slow_mo(2.0)
	main.death_reason = reason
	Sfx.play("faint", 0.0)
	Ragdoll.collapse(_model, main, velocity + Vector3(0, 3, 0))


func _slow_mo(seconds: float) -> void:
	Engine.time_scale = 0.3
	get_tree().create_timer(seconds, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


## Head and googly eyes lag behind on springs.
func _update_floppy(delta: float) -> void:
	var accel := (velocity - _last_vel) / maxf(delta, 0.001)
	_last_vel = velocity
	var local := _model.global_basis.inverse() * accel
	var eye_force := Vector2(-local.x, local.y) * 0.02
	eye_force += Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 6.0 * sugar.low_amount()
	_pupil_vel += (eye_force - _pupil_off * 120.0 - _pupil_vel * 6.0) * delta
	_pupil_off = (_pupil_off + _pupil_vel * delta).limit_length(0.06)
	for i in _pupils.size():
		_pupils[i].position = _pupil_rest[i] + Vector3(_pupil_off.x, _pupil_off.y, 0)
	var head_force := Vector2(local.z, -local.x) * 0.01
	_head_vel += (head_force - _head_off * 60.0 - _head_vel * 5.0) * delta
	_head_off = (_head_off + _head_vel * delta).limit_length(0.5)
	_head.rotation = Vector3(_head_off.x, 0, _head_off.y)


func _make_camera() -> void:
	_cam_pivot = Node3D.new()
	_cam_pivot.position = Vector3(0, 1.55, 0)
	add_child(_cam_pivot)
	_arm = SpringArm3D.new()
	_arm.spring_length = 3.2
	_arm.position.x = 0.7  # over the right shoulder
	_arm.collision_mask = 1
	_arm.add_excluded_object(get_rid())
	_cam_pivot.add_child(_arm)
	_camera = Camera3D.new()
	_camera.fov = 70.0
	_arm.add_child(_camera)


# ---------------------------------------------------------------- placeholder
# Markers the code needs (Blender empties with these exact names):
#   Head, Mouth, Tail, Gun, Pupil_L, Pupil_R. Pupils must be children of Head.

static func build_placeholder() -> Node3D:
	var root := Node3D.new()
	root.name = "Gary"
	var fur := Color(0.45, 0.28, 0.14)
	root.add_child(Visuals.part(Visuals.capsule(0.42, 1.3), fur, Vector3(0, 0.7, 0), "Torso"))
	root.add_child(Visuals.part(Visuals.cylinder(0.44, 0.46, 0.5), Color(0.95, 0.95, 0.95), Vector3(0, 0.85, 0)))
	root.add_child(Visuals.part(Visuals.box(Vector3(0.1, 0.4, 0.05)), Color(0.85, 0.1, 0.1), Vector3(0, 0.85, -0.46)))

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.45, -0.05)
	root.add_child(head)
	head.add_child(Visuals.part(Visuals.sphere(0.36), fur, Vector3.ZERO))
	head.add_child(Visuals.part(Visuals.sphere(0.08), Color.BLACK, Vector3(0, 0, -0.37)))
	for side in [-0.05, 0.05]:
		head.add_child(Visuals.part(Visuals.box(Vector3(0.08, 0.16, 0.04)), Color(1.0, 0.95, 0.8), Vector3(side, -0.17, -0.33)))
	for side in [-0.16, 0.16]:
		head.add_child(Visuals.part(Visuals.sphere(0.15), Color.WHITE, Vector3(side, 0.17, -0.25)))
		var pupil := Visuals.part(Visuals.sphere(0.06), Color.BLACK, Vector3(side, 0.17, -0.38))
		pupil.name = "Pupil_L" if side < 0 else "Pupil_R"
		head.add_child(pupil)
	var tear := Visuals.part(Visuals.sphere(0.06), Color(0.3, 0.6, 1.0), Vector3(0.2, -0.01, -0.31))
	tear.scale = Vector3(1, 1.6, 1)
	head.add_child(tear)

	var tail := Node3D.new()
	tail.name = "Tail"
	tail.position = Vector3(0, 0.25, 0.35)
	root.add_child(tail)
	tail.add_child(Visuals.part(Visuals.box(Vector3(0.5, 0.08, 0.8)), Color(0.2, 0.15, 0.12), Vector3(0, 0, 0.4)))

	var mouth := Node3D.new()
	mouth.name = "Mouth"
	mouth.position = Vector3(0, 1.25, -0.55)
	root.add_child(mouth)

	var gun := Node3D.new()
	gun.name = "Gun"
	gun.position = Vector3(0.35, 1.0, -0.55)
	root.add_child(gun)
	return root
