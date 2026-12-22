class_name Powerup
extends Node3D
## A floating power-up dropped by an enemy. Walk into it to collect.

var power := "max_insulin"
var main: Node3D

var _life := Tuning.POWERUP_DESPAWN
var _visual: Node3D


func _ready() -> void:
	_visual = Visuals.make("powerup_" + power, func() -> Node3D:
		var root := Node3D.new()
		var bottle := Visuals.part(Visuals.cylinder(0.18, 0.18, 0.6), Color(0.3, 1.0, 0.4), Vector3.ZERO)
		bottle.material_override = Visuals.mat(Color(0.3, 1.0, 0.4), true)
		root.add_child(bottle)
		return root)
	_visual.position.y = 1.0
	add_child(_visual)
	var label := Label3D.new()
	label.text = Puns.POWERUP_NAMES[power]
	label.font_size = 36
	label.outline_size = 10
	label.modulate = Color(0.5, 1.0, 0.5)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position.y = 1.7
	add_child(label)


func _process(delta: float) -> void:
	_life -= delta
	_visual.rotation.y += delta * 3.0
	_visual.position.y = 1.0 + sin(_life * 4.0) * 0.15
	visible = _life > 5.0 or fmod(_life, 0.4) < 0.2  # blink before vanishing
	if _life <= 0.0:
		queue_free()
		return
	var gary: Gary = main.gary
	if gary.global_position.distance_to(global_position) < 1.4:
		main.collect_powerup(power)
		queue_free()
