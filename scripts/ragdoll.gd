class_name Ragdoll
## Turns a model made of separate mesh parts into a floppy pile of physics bodies
## pinned to the first part. Used when Gary faints. A real skeleton ragdoll can
## replace this once Gary has a Blender rig.


static func collapse(model: Node3D, world: Node3D, push: Vector3, lifetime := 0.0) -> void:
	# A rigged Blender model is one skinned mesh, so splitting it into parts won't work.
	# Play its "die" action (or just tip it over) where it stands, then remove it.
	if Visuals.has_skeleton(model):
		var xf := model.global_transform
		model.get_parent().remove_child(model)
		world.add_child(model)
		model.global_transform = xf
		if not Visuals.anim(model, ["die"]):
			var tw := model.create_tween()
			tw.tween_property(model, "rotation:x", -PI / 2.0, 0.4).set_trans(Tween.TRANS_BOUNCE)
		world.get_tree().create_timer(lifetime if lifetime > 0.0 else 30.0).timeout.connect(model.queue_free)
		return
	var anchor: RigidBody3D = null
	var made: Array[Node] = []
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var xf := mi.global_transform
		var scale := xf.basis.get_scale()
		var body := RigidBody3D.new()
		body.collision_layer = 2  # parts don't collide with each other,
		body.collision_mask = 1   # only with the ground
		world.add_child(body)
		made.append(body)
		body.global_transform = Transform3D(xf.basis.orthonormalized(), xf.origin)
		mi.get_parent().remove_child(mi)
		body.add_child(mi)
		mi.transform = Transform3D(Basis.from_scale(scale), Vector3.ZERO)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		var size := mi.get_aabb().size * scale
		box.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
		shape.shape = box
		body.add_child(shape)
		body.linear_velocity = push + Vector3(randf_range(-2, 2), randf_range(0, 3), randf_range(-2, 2))
		body.angular_velocity = Vector3(randf_range(-6, 6), randf_range(-6, 6), randf_range(-6, 6))
		if anchor == null:
			anchor = body
			continue
		var pin := PinJoint3D.new()
		world.add_child(pin)
		made.append(pin)
		pin.global_position = body.global_position
		pin.node_a = pin.get_path_to(anchor)
		pin.node_b = pin.get_path_to(body)
	model.queue_free()
	if lifetime > 0.0:
		var timer := world.get_tree().create_timer(lifetime)
		for n in made:
			timer.timeout.connect(n.queue_free)
