class_name Buyable
extends Node3D
## Anything Gary can press E on: doors, wall weapons, Diet Perk-a-Colas, the
## Mystery Lunchbox, Pump-a-Punch, the power switch, pharmacy counters.
## main.gd decides prices and effects; this only holds state and looks.

var kind := ""     # door, wallbuy, perk, box, pap, power, pharmacy
var id := ""       # area / weapon / perk / item id
var cost := 0
var title := ""

# Mystery Lunchbox state.
var offer := ""
var spin_left := 0.0
var take_left := 0.0
var uses := 0

var label: Label3D
var blocker: StaticBody3D


func _ready() -> void:
	add_to_group("buyables")
	label = Label3D.new()
	label.text = title
	label.font_size = 40
	label.outline_size = 10
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 2.6
	add_child(label)
	add_child(Visuals.make(kind if kind != "perk" else "perk_" + id, _placeholder))


func _placeholder() -> Node3D:
	var root := Node3D.new()
	match kind:
		"door":
			root.add_child(Visuals.part(Visuals.box(Vector3(3.2, 3.0, 0.3)), Color(0.4, 0.25, 0.12), Vector3(0, 1.5, 0)))
		"wallbuy":
			# Chalk outline of the weapon on the wall.
			root.add_child(Visuals.part(Visuals.box(Vector3(1.4, 0.4, 0.05)), Color(0.95, 0.95, 0.95), Vector3(0, 1.5, 0)))
		"perk":
			var col: Color = Tuning.PERK_COLORS.get(id, Color.GRAY)
			root.add_child(Visuals.part(Visuals.box(Vector3(1.1, 2.2, 0.8)), col, Vector3(0, 1.1, 0)))
			var glow := Visuals.part(Visuals.box(Vector3(1.0, 0.25, 0.05)), col.lightened(0.5), Vector3(0, 2.05, -0.42))
			glow.material_override = Visuals.mat(col.lightened(0.5), true)
			root.add_child(glow)
			root.add_child(Visuals.part(Visuals.box(Vector3(0.8, 0.5, 0.05)), Color(1, 1, 1), Vector3(0, 1.6, -0.42)))
		"box":
			root.add_child(Visuals.part(Visuals.box(Vector3(1.6, 0.7, 0.8)), Color(0.85, 0.2, 0.2), Vector3(0, 0.35, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.4, 0.1, 0.1)), Color(0.2, 0.2, 0.2), Vector3(0, 0.78, 0)))
		"pap":
			root.add_child(Visuals.part(Visuals.box(Vector3(1.6, 1.8, 1.2)), Color(0.35, 0.3, 0.6), Vector3(0, 0.9, 0)))
			var tube := Visuals.part(Visuals.cylinder(0.1, 0.1, 1.2), Color(0.9, 0.9, 1.0), Vector3(0, 2.1, 0))
			tube.rotation_degrees.z = 90.0
			root.add_child(tube)
		"power":
			root.add_child(Visuals.part(Visuals.box(Vector3(0.8, 1.2, 0.3)), Color(0.5, 0.5, 0.5), Vector3(0, 1.2, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.1, 0.5, 0.1)), Color(0.9, 0.1, 0.1), Vector3(0, 1.3, -0.2), "Lever"))
		"melee":
			root.add_child(Visuals.part(Visuals.box(Vector3(0.5, 0.9, 0.05)), Color(0.95, 0.95, 0.95), Vector3(0, 1.5, 0)))
		"quest":
			if id == "valve":
				root.add_child(Visuals.part(Visuals.cylinder(0.15, 0.15, 1.2), Color(0.5, 0.4, 0.35), Vector3(0, 0.6, 0)))
				var wheel := Visuals.part(Visuals.cylinder(0.4, 0.4, 0.06), Color(0.8, 0.15, 0.1), Vector3(0, 1.25, 0))
				root.add_child(wheel)
				var drip := Visuals.part(Visuals.sphere(0.12), Color(0.9, 0.6, 0.2), Vector3(0.2, 0.05, 0))
				drip.material_override = Visuals.mat(Color(0.9, 0.6, 0.2), true)
				root.add_child(drip)
			else:
				root.add_child(Visuals.part(Visuals.box(Vector3(0.8, 0.9, 0.6)), Color(0.85, 0.85, 0.85), Vector3(0, 0.45, 0)))
				root.add_child(Visuals.part(Visuals.cylinder(0.06, 0.08, 0.5), Color(0.2, 0.2, 0.2), Vector3(0, 1.15, 0)))
		"safe_room":
			root.add_child(Visuals.part(Visuals.box(Vector3(0.9, 1.4, 0.3)), Color(0.45, 0.3, 0.15), Vector3(0, 1.2, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.5, 0.15, 0.1)), Color(0.9, 0.9, 0.2), Vector3(0, 1.5, -0.2), "Lever"))
		"trap":
			root.add_child(Visuals.part(Visuals.box(Vector3(0.6, 1.0, 0.3)), Color(0.9, 0.8, 0.1), Vector3(0, 1.2, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.12, 0.4, 0.12)), Color(0.9, 0.1, 0.1), Vector3(0, 1.4, -0.2), "Lever"))
		"pharmacy":
			root.add_child(Visuals.part(Visuals.box(Vector3(1.2, 1.0, 0.8)), Color(0.9, 0.9, 0.95), Vector3(0, 0.5, 0)))
			root.add_child(Visuals.part(Visuals.box(Vector3(0.3, 0.3, 0.3)), Color(0.3, 0.6, 1.0), Vector3(0, 1.15, 0)))
	return root
