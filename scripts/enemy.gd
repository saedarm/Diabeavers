class_name Enemy
extends CharacterBody3D
## An undead river critter. Either walks to a barricade, chews the logs out and climbs
## in, or claws its way out of the ground inside an opened room. Then it chases Gary
## on the navmesh. Walkers early, sprinters later. Explosions can take its legs
## (crawler). Headshots do double damage. Moose and the crew boss smash barricades.

enum State { RISING, OUTSIDE, BREAKING, ENTER, CHASE }

const HEAD_Y := {"zombeaver": 1.05, "otter": 0.42, "raccoon": 0.42, "dale": 1.75, "moose": 2.0, "crew": 99.0, "golem": 2.6}
const EYE_GLOW := Color(1.0, 0.85, 0.15)

var kind := "zombeaver"
var main: Node3D
var barricade: Barricade
var riser := false
var hp := 100.0
var speed := 2.2
var crawler := false

var _state: State = State.OUTSIDE
var _model: Node3D
var _agent: NavigationAgent3D
var _chew_timer := 0.0
var _attack_timer := 0.0
var _groan_timer := 0.0
var _rise_left := 0.0
var _t := 0.0
var _dead := false
var _anim_once := 0.0
var _repath := 0.0
var _stuck_check := 0.0
var _stuck_for := 0.0
var _last_pos := Vector3.ZERO
var _busy := false   # chewing or attacking on purpose: not stuck


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 4
	collision_mask = 1
	var stats: Dictionary = Tuning.ENEMIES[kind]
	var big := kind == "moose" or kind == "crew" or kind == "golem"
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.9 if big else 0.4
	cap.height = 2.4 if big else (1.6 if kind == "zombeaver" or kind == "dale" else 1.0)
	shape.shape = cap
	shape.position.y = cap.height / 2.0
	add_child(shape)
	_model = Visuals.make(kind, _placeholder)
	add_child(_model)
	_agent = NavigationAgent3D.new()
	_agent.path_desired_distance = 0.5
	_agent.target_desired_distance = 0.8
	_agent.path_max_distance = 2.0
	_agent.radius = cap.radius
	add_child(_agent)
	var r: int = main.run.round_num
	hp = Run.enemy_hp(r) * stats["hp"]
	speed = Run.enemy_speed(r) * stats["speed"]
	if not big:
		speed *= Run.speed_tier(r, randf())
	if kind == "golem":
		hp = Run.enemy_hp(maxi(r, 10)) * stats["hp"]
	var diff: Dictionary = Tuning.DIFFICULTY[Settings.value("difficulty")]
	hp *= diff["hp"]
	speed *= diff["speed"]
	_groan_timer = randf_range(0.5, Tuning.GROAN_MAX)
	if riser:
		_state = State.RISING
		_rise_left = 1.6
		_model.position.y = -1.6
		Sfx.play_at("dirt", global_position)
		_dirt_puff(global_position)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_t += delta
	_attack_timer -= delta
	_anim_once -= delta
	_groan(delta)
	_animate()
	if not is_on_floor() and _state != State.RISING:
		velocity.y -= 9.8 * delta
	var gary: Gary = main.gary
	_busy = false
	match _state:
		State.RISING:
			_rise_left -= delta
			_model.position.y = -1.6 * maxf(_rise_left / 1.6, 0.0)
			_model.rotation.z = sin(_t * 20.0) * 0.15
			if _rise_left <= 0.0:
				_model.position.y = 0.0
				_model.rotation.z = 0.0
				_state = State.CHASE
		State.OUTSIDE:
			if _walk_toward(barricade.outside_point()):
				if kind == "moose" or kind == "crew":
					barricade.smash_all()
					Sfx.play_at("thunk", global_position)
				_state = State.BREAKING
		State.BREAKING:
			_stop()
			_busy = true
			if barricade.logs <= 0:
				_state = State.ENTER
			else:
				_chew_timer -= delta
				if _chew_timer <= 0.0:
					_chew_timer = Tuning.ENEMY_LOG_CHEW_TIME
					if barricade.chew_out():
						Sfx.play_at("chew", global_position, 0.8)
						if barricade.level >= 2:
							take_damage(Tuning.SPIKE_DAMAGE, barricade.outward)
			_try_attack(gary, 1.9)
		State.ENTER:
			if _walk_toward(barricade.inside_point()):
				_state = State.CHASE
		State.CHASE:
			var wall := _wall_in_the_way()
			if wall:
				_stop()
				_busy = true
				_model.rotation.y = atan2(-(wall.global_position.x - global_position.x), -(wall.global_position.z - global_position.z))
				if wall.chew(Tuning.DAM_WALL_CHEW_DPS * delta * (3.0 if kind == "moose" or kind == "crew" else 1.0)):
					Sfx.play_at("chew", global_position, 0.8)
				_try_attack(gary, 1.4)
				move_and_slide()
				return
			_chase(gary, delta)
			_try_attack(gary, 1.4)
	if _state != State.RISING and _state != State.BREAKING:
		var push := _separation()
		velocity.x += push.x * speed
		velocity.z += push.z * speed
	move_and_slide()
	_check_stuck(gary, delta)


## Follows the navmesh toward Gary. Waypoints are walked through, not stopped at
## (stopping short of a corner waypoint used to freeze zombies at every doorway).
func _chase(gary: Gary, delta: float) -> void:
	var to_gary := gary.global_position - global_position
	to_gary.y = 0.0
	var dist := to_gary.length()
	if dist < Tuning.ENEMY_DIRECT_RANGE:
		var lunge := Tuning.ENEMY_LUNGE_MULT if dist < 3.0 else 1.0
		_walk_toward(gary.global_position, 0.9, lunge)
		if dist <= 1.0:
			_busy = true
		return
	_repath -= delta
	if _repath <= 0.0:
		_repath = 0.25
		_agent.target_position = gary.global_position
	var next := _agent.get_next_path_position()
	var flat := next - global_position
	flat.y = 0.0
	if _agent.is_navigation_finished() or flat.length() < 0.05:
		next = gary.global_position  # no path yet: head straight at him
	_walk_toward(next, 0.0)


## Pushes zombies apart so they spread out and surround Gary instead of stacking.
func _separation() -> Vector3:
	var push := Vector3.ZERO
	for node in get_tree().get_nodes_in_group("enemies"):
		if node == self:
			continue
		var d: Vector3 = global_position - (node as Node3D).global_position
		d.y = 0.0
		var l := d.length()
		if l > 0.001 and l < Tuning.ENEMY_SPACING:
			push += d / l * (1.0 - l / Tuning.ENEMY_SPACING)
	return push * 0.6


## A zombie that hasn't moved for a while (wedged on a prop, lost behind a wall)
## climbs back out of the ground somewhere near Gary, like Zombies does.
func _check_stuck(gary: Gary, delta: float) -> void:
	_stuck_check -= delta
	if _stuck_check > 0.0:
		return
	_stuck_check = 1.0
	var moved := global_position.distance_to(_last_pos)
	_last_pos = global_position
	if _busy or _state == State.RISING or moved > 0.35 or gary.is_down():
		_stuck_for = 0.0
		return
	_stuck_for += 1.0
	if _stuck_for >= Tuning.ENEMY_STUCK_TIME or global_position.y < -5.0:
		_stuck_for = 0.0
		var spot: Vector3 = main.map.riser_spot(gary.global_position, 6.0)
		if spot == Vector3.INF:
			spot = barricade.spawn_point()
			_state = State.OUTSIDE
		else:
			_state = State.RISING
			_rise_left = 1.6
			_model.position.y = -1.6
		global_position = spot + Vector3(randf_range(-1, 1), 0.05, randf_range(-1, 1))
		velocity = Vector3.ZERO
		_last_pos = global_position


## hit_pos lets the game check for headshots; Vector3.INF means "not a bullet".
func take_damage(amount: float, from_dir: Vector3, melee := false, hit_pos := Vector3.INF, explosive := false) -> void:
	if _dead or _state == State.RISING and _rise_left > 1.0:
		return
	var headshot := hit_pos != Vector3.INF and hit_pos.y - global_position.y > _head_y()
	if headshot:
		amount *= Tuning.HEADSHOT_MULT
	if main.run.active("insta_chill"):
		amount = hp
	hp -= amount
	main.on_enemy_hit()
	_hit_feedback(hit_pos if hit_pos != Vector3.INF else global_position + Vector3(0, 0.8, 0))
	if hp <= 0.0:
		_die(from_dir, melee, true, headshot)
	elif explosive and not crawler and randf() < Tuning.CRAWLER_CHANCE \
			and (kind == "zombeaver" or kind == "otter" or kind == "dale"):
		_become_crawler()


## Sugar Rush: dies with no points.
func explode() -> void:
	if not _dead:
		_die(Vector3.UP, false, false, false)


func _head_y() -> float:
	return HEAD_Y.get(kind, 99.0) * (0.35 if crawler else 1.0)


func _become_crawler() -> void:
	crawler = true
	speed *= 0.4
	_model.rotation.x = -1.2
	_model.position.y = 0.15


func _die(from_dir: Vector3, melee: bool, award: bool, headshot: bool) -> void:
	_dead = true
	remove_from_group("enemies")
	var push := Vector3(from_dir.x, 0, from_dir.z).normalized() * 6.0 + Vector3(0, 4, 0)
	Sfx.play_at("headshot" if headshot else ("moose" if kind == "moose" else "goo"), global_position)
	_goo(global_position + Vector3(0, 0.8, 0), 14)
	Ragdoll.collapse(_model, main, push, 2.5)
	main.on_enemy_killed(self, melee, award, headshot)
	queue_free()


## A Gary-built dam wall right in front of this zombie, if any.
func _wall_in_the_way() -> PlayerDam:
	for node in get_tree().get_nodes_in_group("player_dams"):
		var w := node as PlayerDam
		var local := w.to_local(global_position)
		if absf(local.x) < PlayerDam.SIZE.x / 2.0 + 0.5 and absf(local.z) < PlayerDam.SIZE.z / 2.0 + 0.7:
			return w
	return null


func _try_attack(gary: Gary, reach: float) -> void:
	if _attack_timer > 0.0 or gary.is_down():
		return
	if global_position.distance_to(gary.global_position) > reach:
		return
	_attack_timer = Tuning.ENEMY_HIT_COOLDOWN
	if Visuals.anim(_model, ["attack"]):
		_anim_once = 0.6
	if kind == "raccoon":
		var item := gary.supplies.steal_one()
		if item != "":
			Sfx.play("steal")
			main.hud.flash("A raccoon stole your %s." % Supplies.NAMES[item].to_lower(), 1.5)
			return
	gary.take_hit(maxi(Tuning.ENEMIES[kind]["dmg"], 1), global_position)


## Plays Blender actions if the model has them; placeholders just keep the code wobble.
func _animate() -> void:
	if _anim_once > 0.0:
		return
	var moving := Vector2(velocity.x, velocity.z).length() > 0.2
	if _state == State.RISING:
		Visuals.anim(_model, ["rise", "idle_loop"])
	elif _state == State.BREAKING or (moving == false and _state == State.CHASE):
		Visuals.anim(_model, ["chew_loop", "idle_loop"])
	elif crawler:
		Visuals.anim(_model, ["crawl_loop", "walk_loop"])
	elif speed > 3.6:
		Visuals.anim(_model, ["run_loop", "walk_loop"])
	else:
		Visuals.anim(_model, ["walk_loop"])


func _groan(delta: float) -> void:
	_groan_timer -= delta
	if _groan_timer > 0.0:
		return
	_groan_timer = randf_range(Tuning.GROAN_MIN, Tuning.GROAN_MAX)
	match kind:
		"moose":
			Sfx.play_at("moose", global_position, 0.8, -4.0)
		"raccoon", "otter":
			Sfx.play_at("groan_high", global_position, 1.2, -6.0)
		"crew", "golem":
			Sfx.play_at("groan", global_position, 0.4, 2.0)
		_:
			Sfx.play_at("groan", global_position, 1.0 if kind == "zombeaver" else 0.75, -4.0)


## Moves toward target; returns true when within `stop`.
func _walk_toward(target: Vector3, stop := 0.3, mult := 1.0) -> bool:
	var to := target - global_position
	to.y = 0.0
	if to.length() <= stop or to.length() < 0.001:
		_stop()
		return true
	var dir := to.normalized()
	velocity.x = dir.x * speed * mult
	velocity.z = dir.z * speed * mult
	_model.rotation.y = atan2(-dir.x, -dir.z)
	if crawler:
		_model.position.y = 0.15 + absf(sin(_t * 5.0)) * 0.05
	else:
		_model.position.y = absf(sin(_t * speed * 3.0)) * 0.12
		_model.rotation.z = sin(_t * speed * 1.5) * 0.12  # zombie shamble
	return false


func _stop() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


func _hit_feedback(at: Vector3) -> void:
	_goo(at, 5)
	var tw := create_tween()
	tw.tween_property(_model, "scale", Vector3(1.15, 0.9, 1.15), 0.04)
	tw.tween_property(_model, "scale", Vector3.ONE, 0.08)


func _goo(at: Vector3, amount: int) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = amount
	p.lifetime = 0.5
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -12, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var m := Visuals.sphere(0.06)
	m.material = Visuals.mat(Color(0.35, 0.8, 0.15), true)
	p.mesh = m
	main.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(1.0).timeout.connect(p.queue_free)


func _dirt_puff(at: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 16
	p.lifetime = 1.0
	p.explosiveness = 0.8
	p.direction = Vector3.UP
	p.spread = 40.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 3.5
	p.gravity = Vector3(0, -6, 0)
	var m := Visuals.box(Vector3(0.12, 0.12, 0.12))
	m.material = Visuals.mat(Color(0.35, 0.25, 0.15))
	p.mesh = m
	main.add_child(p)
	p.global_position = at
	p.emitting = true
	get_tree().create_timer(1.5).timeout.connect(p.queue_free)


# ---------------------------------------------------------------- placeholders
# Markers: none. Models face -Z here (Blender -Y). Zombie look: grey-green, glowing eyes.

func _placeholder() -> Node3D:
	var root := Node3D.new()
	match kind:
		"zombeaver":
			var rot := Color(0.38, 0.36, 0.2)
			root.add_child(Visuals.part(Visuals.capsule(0.33, 1.0), rot, Vector3(0, 0.6, 0)))
			root.add_child(Visuals.part(Visuals.cylinder(0.35, 0.36, 0.35), Color(0.7, 0.72, 0.6), Vector3(0, 0.75, 0)))  # torn shirt
			root.add_child(Visuals.part(Visuals.sphere(0.28), rot, Vector3(0, 1.3, -0.05)))
			for side in [-0.04, 0.04]:
				root.add_child(Visuals.part(Visuals.box(Vector3(0.06, 0.14, 0.03)), Color(0.85, 0.8, 0.5), Vector3(side, 1.14, -0.28)))
			for side in [-0.12, 0.12]:
				_eye(root, Vector3(side, 1.4, -0.22), 0.1)
				var arm := Visuals.part(Visuals.box(Vector3(0.12, 0.12, 0.6)), rot, Vector3(side * 2.5, 1.0, -0.35))
				root.add_child(arm)  # zombie arms out front
			root.add_child(Visuals.part(Visuals.box(Vector3(0.4, 0.06, 0.6)), Color(0.18, 0.15, 0.1), Vector3(0, 0.2, 0.5)))
		"otter":
			_critter(root, Color(0.3, 0.33, 0.2), 0.25, 1.1)
		"raccoon":
			_critter(root, Color(0.42, 0.44, 0.4), 0.22, 0.8)
			root.add_child(Visuals.part(Visuals.box(Vector3(0.32, 0.1, 0.05)), Color.BLACK, Vector3(0, 0.5, -0.38)))
		"dale":
			root.add_child(Visuals.part(Visuals.capsule(0.35, 1.8), Color(0.25, 0.38, 0.22), Vector3(0, 0.9, 0)))
			root.add_child(Visuals.part(Visuals.sphere(0.25), Color(0.6, 0.7, 0.5), Vector3(0, 1.95, 0)))
			for side in [-0.09, 0.09]:
				_eye(root, Vector3(side, 2.0, -0.2), 0.06)
			root.add_child(Visuals.part(Visuals.cylinder(0.35, 0.35, 0.08), Color(0.45, 0.42, 0.25), Vector3(0, 2.15, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.08, 1.4, 0.08)), Color(0.5, 0.35, 0.2), Vector3(0.45, 1.0, -0.2)))
			_tag(root, "ZOMBIE DALE", 2.6)
		"moose":
			var hide := Color(0.26, 0.22, 0.15)
			root.add_child(Visuals.part(Visuals.box(Vector3(1.0, 1.2, 2.4)), hide, Vector3(0, 1.6, 0)))
			for x in [-0.35, 0.35]:
				for z in [-0.9, 0.9]:
					root.add_child(Visuals.part(Visuals.box(Vector3(0.2, 1.1, 0.2)), hide.darkened(0.2), Vector3(x, 0.55, z)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.6, 0.6, 1.0)), hide, Vector3(0, 2.2, -1.5)))
			root.add_child(Visuals.part(Visuals.box(Vector3(1.8, 0.1, 0.5)), Color(0.8, 0.78, 0.65), Vector3(0, 2.7, -1.3)))
			for side in [-0.22, 0.22]:
				_eye(root, Vector3(side, 2.35, -1.95), 0.08)
		"crew":
			root.add_child(Visuals.part(Visuals.box(Vector3(2.2, 1.8, 3.5)), Color(0.85, 0.45, 0.1), Vector3(0, 1.3, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(2.0, 1.0, 1.2)), Color(0.5, 0.6, 0.55), Vector3(0, 2.0, -1.4)))
			for side in [-0.7, 0.7]:
				_eye(root, Vector3(side, 1.1, -1.8), 0.18)  # headlights
			_tag(root, "UNDEAD WILDLIFE REMOVAL", 3.0)
		"golem":
			# A lumpy pile of pink sugar crystals with a syrupy core.
			var pink := Color(1.0, 0.55, 0.75, 0.85)
			for i in 9:
				var chunk := Visuals.part(Visuals.box(Vector3(0.9, 0.9, 0.9)), pink, Vector3(randf_range(-0.6, 0.6), 0.6 + i * 0.35, randf_range(-0.4, 0.4)))
				chunk.rotation = Vector3(randf(), randf(), randf())
				root.add_child(chunk)
			var core := Visuals.part(Visuals.sphere(0.5), Color(0.9, 0.5, 0.1), Vector3(0, 2.0, 0))
			core.material_override = Visuals.mat(Color(0.9, 0.5, 0.1), true)
			root.add_child(core)
			for side in [-0.3, 0.3]:
				_eye(root, Vector3(side, 3.0, -0.5), 0.15)
			_tag(root, "THE GLUCOSE GOLEM", 4.2)
	return root


func _critter(root: Node3D, color: Color, radius: float, length: float) -> void:
	var body := Visuals.part(Visuals.capsule(radius, length), color, Vector3(0, 0.3, 0))
	body.rotation_degrees.x = 90.0
	root.add_child(body)
	for side in [-0.12, 0.12]:
		_eye(root, Vector3(side, 0.5, -length * 0.45), 0.08)


func _eye(root: Node3D, pos: Vector3, r: float) -> void:
	var eye := Visuals.part(Visuals.sphere(r), EYE_GLOW, pos)
	eye.material_override = Visuals.mat(EYE_GLOW, true)
	root.add_child(eye)


func _tag(root: Node3D, text: String, height: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 48
	label.outline_size = 12
	label.modulate = Color(0.7, 1.0, 0.5)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = height
	root.add_child(label)
