class_name Barricade
extends Node3D
## A gap in the wall plugged with dam logs, like a Zombies window. Zombies chew the
## logs out from outside; Gary chews them back in from inside for points.
## Upgrades (press E at a full dam): mud-packed (double logs), spiked (hurts chewers),
## electric (zaps zombies waiting at it; needs power). The Lodge safe room seals it.

var area := "pond"
var outward := Vector3.FORWARD
var active := false
var level := 0          # 0 plain, 1 mud, 2 spiked, 3 electric
var sealed := false     # Lodge safe room: can't be chewed
var logs := Tuning.BARRICADE_LOGS

var _log_meshes: Array[MeshInstance3D] = []
var _extras: Node3D
var _zap_timer := 0.0


func _ready() -> void:
	add_to_group("barricades")
	rotation.y = atan2(outward.x, outward.z)
	# Blocks Gary (layer 8) but not enemies, and isn't baked into the navmesh.
	var blocker := StaticBody3D.new()
	blocker.collision_layer = 8
	blocker.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.2, 3.0, 0.4)
	shape.shape = box
	shape.position.y = 1.5
	blocker.add_child(shape)
	add_child(blocker)
	var bark := Visuals.material("bark", Color(0.5, 0.33, 0.2), 1.0)
	for i in Tuning.BARRICADE_LOGS * 2:
		var log_mesh := Visuals.part(Visuals.cylinder(0.17, 0.17, 3.2), Color(0.5, 0.33, 0.2), Vector3(0, 0.3 + (i % 5) * 0.36, 0.2 if i >= 5 else 0.0))
		log_mesh.material_override = bark
		log_mesh.rotation_degrees.z = 90.0
		log_mesh.rotation_degrees.x = randf_range(-6, 6)
		add_child(log_mesh)
		_log_meshes.append(log_mesh)
	_extras = Node3D.new()
	add_child(_extras)
	_refresh()


func max_logs() -> int:
	return Tuning.BARRICADE_LOGS * (2 if level >= 1 else 1)


func outside_point() -> Vector3:
	return global_position + outward * 1.3


func inside_point() -> Vector3:
	return global_position - outward * 1.8


func spawn_point() -> Vector3:
	var side := outward.cross(Vector3.UP)
	return global_position + outward * 9.0 + side * randf_range(-3, 3)


func missing() -> int:
	return max_logs() - logs


## The next upgrade's data, or {} if fully upgraded.
func next_upgrade() -> Dictionary:
	if level >= Tuning.BARRICADE_UPGRADES.size():
		return {}
	return Tuning.BARRICADE_UPGRADES[level]


func upgrade() -> void:
	level += 1
	logs = max_logs()
	_refresh()


## Enemy chews one log out. Returns true if a log came out.
func chew_out() -> bool:
	if logs <= 0 or sealed:
		return false
	logs -= 1
	_refresh()
	return true


func smash_all() -> void:
	if sealed:
		return
	logs = 0
	_refresh()


## Gary chews one log back in. Returns true if one went in.
func rebuild_one() -> bool:
	if logs >= max_logs():
		return false
	logs += 1
	_refresh()
	return true


func rebuild_all() -> void:
	logs = max_logs()
	_refresh()


func set_sealed(on: bool) -> void:
	sealed = on
	if on:
		logs = max_logs()
	_refresh()


func _process(delta: float) -> void:
	if level < 3 or logs <= 0:
		return
	_zap_timer -= delta
	if _zap_timer > 0.0:
		return
	_zap_timer = Tuning.ELECTRIC_TICK
	var zapped := false
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if e.global_position.distance_to(outside_point()) < 1.8:
			e.take_damage(Tuning.ELECTRIC_DAMAGE, outward)
			zapped = true
	if zapped:
		Sfx.play_at("eel", global_position)


func _refresh() -> void:
	for i in _log_meshes.size():
		_log_meshes[i].visible = i < logs
	for c in _extras.get_children():
		c.queue_free()
	if level >= 1:
		var mud := Visuals.part(Visuals.box(Vector3(3.2, 1.8, 0.1)), Color(0.3, 0.22, 0.12), Vector3(0, 0.9, 0.1))
		mud.material_override = Visuals.material("mud", Color(0.3, 0.22, 0.12), 1.0)
		mud.visible = logs > 0
		_extras.add_child(mud)
	if level >= 2 and logs > 0:
		for x in [-1.2, -0.4, 0.4, 1.2]:
			var spike := Visuals.part(Visuals.cylinder(0.0, 0.08, 0.8), Color(0.75, 0.6, 0.4), Vector3(x, 1.0, 0.5))
			spike.rotation_degrees.x = 90.0  # points outward (+Z here)
			_extras.add_child(spike)
	if level >= 3 and logs > 0:
		var wire := Visuals.part(Visuals.box(Vector3(3.2, 0.04, 0.04)), Color(0.3, 0.8, 1.0), Vector3(0, 1.7, 0.35))
		wire.material_override = Visuals.mat(Color(0.3, 0.8, 1.0), true)
		_extras.add_child(wire)
	if sealed:
		var seal := Visuals.part(Visuals.box(Vector3(3.3, 3.0, 0.3)), Color(0.45, 0.3, 0.15), Vector3(0, 1.5, -0.3))
		seal.material_override = Visuals.material("bark", Color(0.45, 0.3, 0.15), 1.0)
		_extras.add_child(seal)
