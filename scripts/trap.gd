class_name Trap
extends Node3D
## The Sugar Grinder in the Sugar Mill: a 6 x 6 m pit of spinning sugar-cube blades.
## Paid for at its switch; runs TRAP_TIME seconds, then cools down.

const HALF := 3.0

var active_left := 0.0
var cooldown_left := 0.0
var main: Node3D

var _blades: Node3D
var _tick := 0.0
var _sound := 0.0
var _gary_hit := 0.0


func _ready() -> void:
	add_child(Visuals.part(Visuals.box(Vector3(HALF * 2, 0.05, HALF * 2)), Color(0.9, 0.9, 0.85), Vector3(0, 0.03, 0)))
	_blades = Visuals.make("trap_grinder", func() -> Node3D:
		var root := Node3D.new()
		for i in 4:
			var blade := Visuals.part(Visuals.box(Vector3(HALF * 1.8, 0.15, 0.3)), Color(0.75, 0.75, 0.8), Vector3(0, 0.6, 0))
			blade.rotation.y = i * PI / 4.0
			root.add_child(blade)
		for i in 6:
			var cube := Visuals.part(Visuals.box(Vector3(0.4, 0.4, 0.4)), Color.WHITE, Vector3(randf_range(-2.5, 2.5), 0.2, randf_range(-2.5, 2.5)))
			root.add_child(cube)
		return root)
	add_child(_blades)


func ready_to_buy() -> bool:
	return active_left <= 0.0 and cooldown_left <= 0.0


func start() -> void:
	active_left = Tuning.TRAP_TIME


func _process(delta: float) -> void:
	_blades.rotation.y += delta * (14.0 if active_left > 0.0 else 0.3)
	if cooldown_left > 0.0:
		cooldown_left -= delta
	if active_left <= 0.0:
		return
	active_left -= delta
	if active_left <= 0.0:
		cooldown_left = Tuning.TRAP_COOLDOWN
	_sound -= delta
	if _sound <= 0.0:
		_sound = 0.9
		Sfx.play_at("grinder", global_position)
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 0.2
	for node in get_tree().get_nodes_in_group("enemies"):
		var e := node as Enemy
		if _inside(e.global_position):
			e.take_damage(999999.0, Vector3.UP)
	_gary_hit -= 0.2
	var gary: Gary = main.gary
	if _inside(gary.global_position) and _gary_hit <= 0.0:
		_gary_hit = 1.0
		gary.take_hit(1, global_position)


func _inside(p: Vector3) -> bool:
	return absf(p.x - global_position.x) < HALF and absf(p.z - global_position.z) < HALF
