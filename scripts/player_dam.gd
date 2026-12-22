class_name PlayerDam
extends StaticBody3D
## A log wall Gary builds anywhere (G). Blocks Gary and zombies; zombies that bump
## into it stop and chew it down. Not baked into the navmesh, so zombies still path
## through the spot and get stuck chewing, which is the point.

const SIZE := Vector3(3.0, 1.5, 0.6)

var hp := Tuning.DAM_WALL_HP
var ghost := false  # build preview: no collision, see-through

var _logs: Array[MeshInstance3D] = []


func _ready() -> void:
	add_to_group("player_dams" if not ghost else "dam_ghosts")
	collision_layer = 0 if ghost else 1
	collision_mask = 0
	if not ghost:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = SIZE
		shape.shape = box
		shape.position.y = SIZE.y / 2.0
		add_child(shape)
	var model := Visuals.make("player_dam", _placeholder)
	add_child(model)
	if ghost:
		for node in model.find_children("*", "MeshInstance3D", true, false):
			(node as MeshInstance3D).material_override = Visuals.mat(Color(0.6, 1.0, 0.6, 0.35), true)
	else:
		for node in model.find_children("*", "MeshInstance3D", true, false):
			_logs.append(node as MeshInstance3D)


func set_valid(ok: bool) -> void:
	var col := Color(0.6, 1.0, 0.6, 0.35) if ok else Color(1.0, 0.4, 0.4, 0.35)
	for node in find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = Visuals.mat(col, true)


## Returns true when the wall breaks.
func chew(amount: float) -> bool:
	hp -= amount
	var left := clampi(int(ceil(hp / Tuning.DAM_WALL_HP * _logs.size())), 0, _logs.size())
	for i in _logs.size():
		_logs[i].visible = i < left
	if hp <= 0.0:
		Sfx.play_at("timber", global_position)
		queue_free()
		return true
	return false


func _placeholder() -> Node3D:
	var root := Node3D.new()
	var bark := Visuals.material("bark", Color(0.5, 0.33, 0.2), 1.0)
	for i in 4:
		var log_mesh := Visuals.part(Visuals.cylinder(0.18, 0.18, SIZE.x), Color(0.5, 0.33, 0.2), Vector3(0, 0.2 + i * 0.36, randf_range(-0.05, 0.05)))
		log_mesh.material_override = bark
		log_mesh.rotation_degrees.z = 90.0
		root.add_child(log_mesh)
	return root
