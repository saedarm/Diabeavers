class_name ChewTree
extends StaticBody3D
## A tree Gary chews down. Birch is fast to chew and sugary; willow is slow and mild.

signal felled(pos: Vector3)

const RADIUS := 0.35

var is_birch := false
var progress := 0.0  # 0..1

var _trunk: MeshInstance3D


func _ready() -> void:
	add_to_group("trees")
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = RADIUS
	cyl.height = 4.0
	shape.shape = cyl
	shape.position.y = 2.0
	add_child(shape)
	_make_model()


func chew_time() -> float:
	return Tuning.CHEW_TIME_BIRCH if is_birch else Tuning.CHEW_TIME_WILLOW


func kind_name() -> String:
	return "BIRCH (sugary)" if is_birch else "WILLOW (mild)"


## Returns true when this chew fells the tree.
func chew(delta: float) -> bool:
	progress += delta / chew_time()
	_trunk.scale.x = 1.0 - progress * 0.6
	_trunk.scale.z = 1.0 - progress * 0.6
	if progress >= 1.0:
		remove_from_group("trees")
		felled.emit(global_position)
		queue_free()
		return true
	return false


func _make_model() -> void:
	_trunk = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = RADIUS
	cyl.bottom_radius = RADIUS
	cyl.height = 4.0
	_trunk.mesh = cyl
	_trunk.position.y = 2.0
	_trunk.material_override = Visuals.material("bark_birch" if is_birch else "bark", Color(0.95, 0.95, 0.9) if is_birch else Color(0.45, 0.3, 0.18), 1.0)
	add_child(_trunk)

	var top := MeshInstance3D.new()
	if is_birch:
		var sphere := SphereMesh.new()
		sphere.radius = 1.4
		sphere.height = 2.8
		top.mesh = sphere
		top.position.y = 4.6
	else:
		var droop := CylinderMesh.new()
		droop.top_radius = 0.6
		droop.bottom_radius = 1.8
		droop.height = 3.0
		top.mesh = droop
		top.position.y = 3.6
	top.material_override = Visuals.material("leaves", Color(0.3, 0.7, 0.2) if is_birch else Color(0.4, 0.6, 0.25), 1.0)
	add_child(top)


static func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m
