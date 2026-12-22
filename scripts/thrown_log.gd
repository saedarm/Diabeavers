class_name ThrownLog
extends Node3D
## Log Toss: a spinning log that rolls along the ground and bowls through every zombie
## in its path until it hits a wall or runs out of range.

var dir := Vector3.FORWARD
var damage := 250.0
var main: Node3D

var _travelled := 0.0
var _hit: Array[Enemy] = []
var _model: Node3D


func _ready() -> void:
	_model = Visuals.make("thrown_log", func() -> Node3D:
		var root := Node3D.new()
		var m := Visuals.part(Visuals.cylinder(0.25, 0.25, 1.6), Color(0.5, 0.33, 0.2), Vector3.ZERO)
		m.material_override = Visuals.material("bark", Color(0.5, 0.33, 0.2), 1.0)
		m.rotation_degrees.z = 90.0
		root.add_child(m)
		return root)
	add_child(_model)
	look_at(global_position + dir, Vector3.UP)


func _physics_process(delta: float) -> void:
	var step := Tuning.TOSS_SPEED * delta
	var q := PhysicsRayQueryParameters3D.create(global_position, global_position + dir * (step + 0.3), 1)
	if get_world_3d().direct_space_state.intersect_ray(q):
		_finish()
		return
	global_position += dir * step
	_travelled += step
	_model.rotation.x -= delta * 18.0
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if _hit.has(e):
			continue
		if e.global_position.distance_to(global_position - Vector3(0, 0.4, 0)) < 1.3:
			_hit.append(e)
			e.take_damage(damage, dir)
			Sfx.play_at("thunk", global_position)
			main.gary.hitmarker = 0.15
	if _travelled > Tuning.TOSS_RANGE:
		_finish()


func _finish() -> void:
	Sfx.play_at("timber", global_position, 1.5, -6.0)
	queue_free()
