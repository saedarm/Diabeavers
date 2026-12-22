class_name Map
extends Node3D
## The level, built in code: the Pond (start), the Lodge, the Pharmacy and
## Dr. Heron's Office, with doors to buy open and dam barricades in the outer walls.
## Static geometry lives under the NavigationRegion3D so the navmesh bakes from it.
##
##                     [Lodge]      [Office]
##                 x -10..10, z -32..-15   x 15..32, z -32..-10
##   [Boathouse]        [Pond]       [Pharmacy]
##   x -30..-15, z 0..15  x -15..15, z -15..15   x 15..32, z -10..10
##                                   [Sugar Mill]
##                                   x 15..35, z 10..30

const WALL_H := 3.0
const WALL_T := 0.5
const GROUND_HALF := 55.0
const AREA_NAMES := {"pond": "Pond", "lodge": "Lodge", "pharmacy": "Pharmacy", "office": "Dr. Heron's Office",
	"boathouse": "Boathouse", "mill": "Sugar Mill"}

var region: NavigationRegion3D
var barricades: Array[Barricade] = []
var box_spots := {"pond": Vector3(10, 0, -12), "lodge": Vector3(0, 0, -27), "pharmacy": Vector3(22, 0, 0),
	"boathouse": Vector3(-26, 0, 4), "mill": Vector3(31, 0, 14)}
## Where zombies climb out of the ground, per room.
var riser_spots := {
	"pond": [Vector3(-8, 0, -4), Vector3(8, 0, -4), Vector3(0, 0, 10)],
	"lodge": [Vector3(-5, 0, -22), Vector3(5, 0, -26)],
	"pharmacy": [Vector3(25, 0, -4)],
	"office": [Vector3(22, 0, -25)],
	"boathouse": [Vector3(-22, 0, 6)],
	"mill": [Vector3(20, 0, 20), Vector3(30, 0, 25)],
}
var trap: Trap
var opened := {"pond": true}
var tree_spots: Array[Vector3] = [
	Vector3(-10, 0, 8), Vector3(-6, 0, -9), Vector3(6, 0, 10), Vector3(11, 0, 4), Vector3(-11, 0, -3), Vector3(3, 0, -8),
	Vector3(-6, 0, -19), Vector3(6, 0, -20), Vector3(-26, 0, 2), Vector3(-19, 0, 4), Vector3(20, 0, 27), Vector3(32, 0, 27),
]
## Decoration-only models (no placeholder): they appear once you drop the .glb in assets/models/.
const DECOR := [
	["prop_log_pile", Vector3(-12, 0, 12), 0.3], ["prop_log_pile", Vector3(8, 0, -27), 1.2],
	["prop_stump", Vector3(-3, 0, 12), 0.0], ["prop_stump", Vector3(12, 0, -2), 2.0],
	["prop_rock", Vector3(-13, 0, 3), 0.0], ["prop_rock", Vector3(4, 0, 13), 1.0],
	["prop_barrel", Vector3(-28, 0, 13), 0.0], ["prop_barrel", Vector3(33, 0, 12), 0.5],
	["prop_crate", Vector3(28, 0, -6), 0.0], ["prop_crate", Vector3(19, 0, 12), 0.8],
	["prop_canoe", Vector3(-22, 0.1, 13), 1.57], ["prop_sugar_sacks", Vector3(18, 0, 18), 0.0],
	["prop_exam_table", Vector3(27, 0, -24), 0.0], ["prop_shelf", Vector3(20, 0, -9), 0.0],
]

var _doors := {}


func _ready() -> void:
	region = NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.agent_radius = 0.4
	nm.agent_height = 1.5
	nm.agent_max_climb = 0.3
	nm.cell_size = 0.25
	nm.cell_height = 0.25
	region.navigation_mesh = nm
	add_child(region)

	_ground()
	_floor_patch(Vector3(0, 0.01, 0), Vector2(30, 30), "grass_pond", Color(0.45, 0.8, 0.3))
	_floor_patch(Vector3(0, 0.02, 0), Vector2(8, 8), "water", Color(0.2, 0.45, 0.9))  # the pond
	_floor_patch(Vector3(0, 0.01, -23.5), Vector2(20, 17), "floor_lodge", Color(0.55, 0.38, 0.22))
	_floor_patch(Vector3(23.5, 0.01, 0), Vector2(17, 20), "floor_pharmacy", Color(0.85, 0.85, 0.88))
	_floor_patch(Vector3(23.5, 0.01, -21), Vector2(17, 22), "floor_office", Color(0.7, 0.75, 0.68))
	_floor_patch(Vector3(-22.5, 0.01, 7.5), Vector2(15, 15), "floor_boathouse", Color(0.5, 0.42, 0.3))
	_floor_patch(Vector3(-22.5, 0.02, 13), Vector2(15, 4), "water", Color(0.2, 0.4, 0.8))  # boat slip
	_floor_patch(Vector3(25, 0.01, 20), Vector2(20, 20), "floor_mill", Color(0.8, 0.78, 0.7))

	# Pond
	_wall_x(-15, -15, 15, [0.0])       # north: door to lodge
	_wall_x(15, -15, 15, [-8.0, 8.0])  # south: two barricades
	_wall_z(-15, -15, 15, [-8.0, 7.0])  # west: barricade, door to boathouse
	_wall_z(15, -15, 15, [0.0])        # east: door to pharmacy
	# Lodge
	_wall_z(-10, -32, -15, [-24.0])
	_wall_z(10, -32, -15, [])
	_wall_x(-32, -10, 10, [0.0])
	# Pharmacy
	_wall_x(-10, 15, 32, [24.0])       # north: door to office
	_wall_x(10, 15, 32, [24.0])        # south: door to the mill
	_wall_z(32, -10, 10, [0.0])
	# Boathouse
	_wall_x(0, -30, -15, [])
	_wall_z(-30, 0, 15, [8.0])
	_wall_x(15, -30, -15, [-22.0])
	# Sugar Mill
	_wall_x(10, 32, 35, [])
	_wall_z(35, 10, 30, [20.0])
	_wall_x(30, 15, 35, [25.0])
	_wall_z(15, 15, 30, [])
	# Office
	_wall_z(15, -32, -10, [])
	_wall_x(-32, 15, 32, [24.0])
	_wall_z(32, -32, -10, [])

	_barricade("pond", Vector3(-8, 0, 15), Vector3.BACK)
	_barricade("pond", Vector3(8, 0, 15), Vector3.BACK)
	_barricade("pond", Vector3(-15, 0, -8), Vector3.LEFT)
	_barricade("lodge", Vector3(-10, 0, -24), Vector3.LEFT)
	_barricade("lodge", Vector3(0, 0, -32), Vector3.FORWARD)
	_barricade("boathouse", Vector3(-30, 0, 8), Vector3.LEFT)
	_barricade("boathouse", Vector3(-22, 0, 15), Vector3.BACK)
	_barricade("mill", Vector3(35, 0, 20), Vector3.RIGHT)
	_barricade("mill", Vector3(25, 0, 30), Vector3.BACK)
	_barricade("pharmacy", Vector3(32, 0, 0), Vector3.RIGHT)
	_barricade("office", Vector3(24, 0, -32), Vector3.FORWARD)

	_door("lodge", Vector3(0, 0, -15), 0.0)
	_door("pharmacy", Vector3(15, 0, 0), PI / 2.0)
	_door("office", Vector3(24, 0, -10), 0.0)
	_door("boathouse", Vector3(-15, 0, 7), PI / 2.0)
	_door("mill", Vector3(24, 0, 10), 0.0)

	# Pond
	_buyable("perk", "quick_glucagon", Vector3(-12, 0, -12))
	_buyable("wallbuy", "sugar_glider", Vector3(-14.5, 0, -8))
	_buyable("box", "", box_spots["pond"])
	# Lodge
	_buyable("perk", "juggerlog", Vector3(-7, 0, -29))
	_buyable("perk", "speed_insulin", Vector3(7, 0, -29))
	_buyable("wallbuy", "insulinator", Vector3(9.5, 0, -22))
	_buyable("safe_room", "lodge", Vector3(-8, 0, -17))
	# Pharmacy
	_buyable("perk", "double_prick", Vector3(18, 0, -7))
	_buyable("perk", "stamin_dam", Vector3(18, 0, 7))
	_buyable("wallbuy", "a1c_47", Vector3(29, 0, -9.5))
	var counter_z := -6.0
	for item in Tuning.PHARMACY:
		_buyable("pharmacy", item, Vector3(30, 0, counter_z))
		counter_z += 2.0 if counter_z != -4.0 else 6.0  # skip the barricade at z=0
	# Office
	_buyable("power", "", Vector3(30, 0, -29))
	_buyable("pap", "", Vector3(24, 0, -20))
	_buyable("perk", "metformin_mojito", Vector3(18, 0, -29))
	_buyable("perk", "chompy_cola", Vector3(18, 0, -14))
	_buyable("perk", "beaver_kick", Vector3(30, 0, -14))
	# Boathouse
	_buyable("wallbuy", "type2_tommy", Vector3(-22, 0, 0.5))
	_buyable("perk", "electric_eel", Vector3(-18, 0, 11))
	# Sugar Mill
	_buyable("melee", "big_tooth", Vector3(15.5, 0, 22))
	_buyable("trap", "grinder", Vector3(17, 0, 28))
	_buyable("quest", "valve", Vector3(32, 0, 28))
	_buyable("quest", "microscope", Vector3(29, 0, -24))
	trap = Trap.new()
	trap.position = Vector3(26, 0, 21)
	add_child(trap)

	for d in DECOR:
		var model := Visuals.prop(d[0])
		if model:
			model.position = d[1]
			model.rotation.y = d[2]
			add_child(model)
	regrow_trees()
	_set_area_active("pond")
	rebake(false)


func rebake(threaded := true) -> void:
	region.bake_navigation_mesh(threaded)


func open_area(area: String) -> void:
	opened[area] = true
	var door: Buyable = _doors[area]
	# Take the door out of the tree now: the rebake reads the scene right away, and a
	# door that is only queued for deletion would still block the new path.
	door.get_parent().remove_child(door)
	door.queue_free()
	_set_area_active(area)
	rebake()


func active_barricades() -> Array[Barricade]:
	var out: Array[Barricade] = []
	for b in barricades:
		if b.active:
			out.append(b)
	return out


func rebuild_all() -> void:
	for b in barricades:
		b.rebuild_all()


## A riser spot in an opened room at least `min_dist` from `avoid`, or Vector3.INF.
func riser_spot(avoid: Vector3, min_dist: float) -> Vector3:
	var choices: Array[Vector3] = []
	for area in riser_spots:
		if not opened.has(area):
			continue
		for spot in riser_spots[area]:
			if spot.distance_to(avoid) >= min_dist:
				choices.append(spot)
	if choices.is_empty():
		return Vector3.INF
	return choices[randi() % choices.size()]


## A box spot in an opened area other than `not_here`, or `not_here` if none.
func next_box_spot(not_here: Vector3) -> Vector3:
	var choices: Array[Vector3] = []
	for area in box_spots:
		if opened.has(area) and box_spots[area] != not_here:
			choices.append(box_spots[area])
	if choices.is_empty():
		return not_here
	return choices[randi() % choices.size()]


## Snack trees inside the Pond grow back at the start of each round.
func regrow_trees() -> void:
	var standing: Array[Vector3] = []
	for t in get_tree().get_nodes_in_group("trees"):
		standing.append((t as Node3D).position)
	for spot in tree_spots:
		if standing.has(spot):
			continue
		var tree := ChewTree.new()
		tree.is_birch = randf() < 0.5
		tree.position = spot
		region.add_child(tree)


func _set_area_active(area: String) -> void:
	for b in barricades:
		if b.area == area:
			b.active = true


func _ground() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(GROUND_HALF * 2, 1, GROUND_HALF * 2)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(GROUND_HALF * 2, GROUND_HALF * 2)
	mesh.mesh = plane
	mesh.material_override = Visuals.material("ground", Color(0.35, 0.6, 0.25), 4.0)
	body.add_child(mesh)
	region.add_child(body)


func _floor_patch(pos: Vector3, size: Vector2, slot: String, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	mesh.mesh = plane
	mesh.position = pos
	mesh.material_override = Visuals.material(slot, color, 2.0)
	add_child(mesh)


## Wall along X at z, from x0 to x1, with 3.2 m gaps centered on the given x values.
func _wall_x(z: float, x0: float, x1: float, gaps: Array) -> void:
	for seg in _segments(x0, x1, gaps):
		_wall_box(Vector3((seg.x + seg.y) / 2.0, 0, z), Vector3(seg.y - seg.x, WALL_H, WALL_T))


## Wall along Z at x, from z0 to z1, with gaps centered on the given z values.
func _wall_z(x: float, z0: float, z1: float, gaps: Array) -> void:
	for seg in _segments(z0, z1, gaps):
		_wall_box(Vector3(x, 0, (seg.x + seg.y) / 2.0), Vector3(WALL_T, WALL_H, seg.y - seg.x))


func _segments(a: float, b: float, gaps: Array) -> Array[Vector2]:
	var sorted := gaps.duplicate()
	sorted.sort()
	var out: Array[Vector2] = []
	var start := a
	for g in sorted:
		out.append(Vector2(start, g - 1.6))
		start = g + 1.6
	out.append(Vector2(start, b))
	var kept: Array[Vector2] = []
	for v in out:
		if v.y - v.x > 0.05:
			kept.append(v)
	return kept


func _wall_box(center: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = center + Vector3(0, WALL_H / 2.0, 0)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var wall := Visuals.part(Visuals.box(size), Color(0.62, 0.55, 0.45), Vector3.ZERO)
	wall.material_override = Visuals.material("wall", Color(0.62, 0.55, 0.45), 2.0)
	body.add_child(wall)
	region.add_child(body)


func _barricade(area: String, pos: Vector3, outward: Vector3) -> void:
	var b := Barricade.new()
	b.area = area
	b.outward = outward
	b.position = pos
	add_child(b)
	barricades.append(b)


func _door(area: String, pos: Vector3, yaw: float) -> void:
	var d := Buyable.new()
	d.kind = "door"
	d.id = area
	d.cost = Tuning.DOOR_COSTS[area]
	d.title = "%s - %d" % [AREA_NAMES[area], d.cost]
	d.position = pos
	d.rotation.y = yaw
	# Doors block the navmesh (layer 1) until bought.
	var blocker := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(3.3, WALL_H, WALL_T)
	shape.shape = box
	shape.position.y = WALL_H / 2.0
	blocker.add_child(shape)
	d.add_child(blocker)
	region.add_child(d)
	_doors[area] = d


func _buyable(kind: String, id: String, pos: Vector3) -> void:
	var b := Buyable.new()
	b.kind = kind
	b.id = id
	b.position = pos
	match kind:
		"wallbuy":
			b.cost = Weapon.DATA[id]["cost"]
			b.title = "%s - %d" % [Weapon.DATA[id]["name"], b.cost]
		"perk":
			b.cost = Tuning.PERKS[id]["cost"]
			b.title = "%s - %d" % [Tuning.PERKS[id]["name"], b.cost]
		"box":
			b.cost = Tuning.BOX_COST
			b.title = "Mystery Lunchbox - %d" % b.cost
		"pap":
			b.cost = Tuning.PAP_COST
			b.title = "Pump-a-Punch - %d" % b.cost
		"power":
			b.title = "Clinic Power"
		"pharmacy":
			b.cost = Tuning.PHARMACY[id]
			b.title = "%s - %d" % [Supplies.NAMES[id], b.cost]
		"melee":
			b.cost = Tuning.BIG_TOOTH_COST
			b.title = "Big Tooth - %d" % b.cost
		"quest":
			b.title = "Syrup Valve" if id == "valve" else "Microscope"
		"safe_room":
			b.cost = Tuning.SAFE_ROOM_COST
			b.title = "Seal the Lodge - %d" % b.cost
		"trap":
			b.cost = Tuning.TRAP_COST
			b.title = "Sugar Grinder - %d" % b.cost
	add_child(b)
