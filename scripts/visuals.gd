class_name Visuals
## Loads res://assets/models/<name>.glb if it exists, otherwise builds the placeholder.
## Code finds attach points by node name (see the Assets table in plan.md).


## A model made facing -Y in Blender (the usual front view) imports facing +Z.
## The game treats -Z as forward, so the import is wrapped and turned 180 degrees.
## Code that rotates the returned node turns the wrapper, which keeps the fix.
static func make(asset_name: String, placeholder: Callable) -> Node3D:
	var path := "res://assets/models/%s.glb" % asset_name
	if ResourceLoader.exists(path):
		var wrapper := Node3D.new()
		wrapper.name = asset_name
		var model := (load(path) as PackedScene).instantiate() as Node3D
		model.rotation.y = PI
		wrapper.add_child(model)
		print("[Visuals] loaded %s" % path)
		return wrapper
	return placeholder.call() as Node3D


static func marker(root: Node, marker_name: String) -> Node3D:
	var n := root.find_child(marker_name, true, false) as Node3D
	assert(n != null, "missing marker %s" % marker_name)
	return n


static func mat(color: Color, unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


static func part(mesh: Mesh, color: Color, pos: Vector3, part_name := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	if part_name != "":
		mi.name = part_name
	return mi


static func sphere(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	return s


static func box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


static func cylinder(top: float, bottom: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	return c


static func capsule(r: float, height: float) -> CapsuleMesh:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = height
	return c


# ---------------------------------------------------------------- textures (Poly Haven)

static var _materials := {}


## A material for a texture slot. If assets/textures/<slot>/ holds image files, they're
## used: Poly Haven names work as downloaded (*_diff_*, *_nor_gl_*, *_rough_*), and so do
## albedo/normal/roughness. Otherwise a flat colour. Textures tile every `tile_m` metres
## in world space, so any mesh size works. Pixel look uses nearest filtering.
static func material(slot: String, fallback: Color, tile_m := 2.0) -> StandardMaterial3D:
	var key := "%s@%s@%s" % [slot, tile_m, fallback.to_html()]
	if _materials.has(key):
		return _materials[key]
	var m := mat(fallback)
	var maps := texture_maps(slot)
	if maps.has("albedo"):
		m.albedo_color = Color.WHITE
		m.albedo_texture = load(maps["albedo"])
		if maps.has("normal"):
			m.normal_enabled = true
			m.normal_texture = load(maps["normal"])
		if maps.has("rough"):
			m.roughness_texture = load(maps["rough"])
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
		m.uv1_scale = Vector3.ONE / tile_m
		if Settings.value("retro_pixels"):
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_materials[key] = m
	return m


## Finds texture files in res://assets/textures/<slot>/. Works in exported builds too.
static func texture_maps(slot: String) -> Dictionary:
	var out := {}
	var dir_path := "res://assets/textures/%s" % slot
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return out
	for raw in dir.get_files():
		var f := raw.trim_suffix(".import").trim_suffix(".remap")
		var lower := f.to_lower()
		if not (lower.ends_with(".jpg") or lower.ends_with(".jpeg") or lower.ends_with(".png") or lower.ends_with(".webp")):
			continue
		var path := "%s/%s" % [dir_path, f]
		if not ResourceLoader.exists(path):
			continue
		if "_diff" in lower or "albedo" in lower or "color" in lower or "basecolor" in lower:
			out["albedo"] = path
		elif "nor_gl" in lower or ("normal" in lower and not "nor_dx" in lower):
			out["normal"] = path
		elif "rough" in lower:
			out["rough"] = path
	if out.has("albedo"):
		print("[Visuals] texture %s: %s" % [slot, out.keys()])
	return out


## An HDRI from assets/sky/ (sky.hdr or sky.exr, e.g. from Poly Haven), or null.
static func sky() -> Sky:
	for path in ["res://assets/sky/sky.hdr", "res://assets/sky/sky.exr"]:
		if ResourceLoader.exists(path):
			var pano := PanoramaSkyMaterial.new()
			pano.panorama = load(path)
			var s := Sky.new()
			s.sky_material = pano
			print("[Visuals] sky %s" % path)
			return s
	return null


## A decoration model that only appears if its .glb exists (no placeholder).
static func prop(asset_name: String) -> Node3D:
	if ResourceLoader.exists("res://assets/models/%s.glb" % asset_name):
		return make(asset_name, func() -> Node3D: return Node3D.new())
	return null


# ---------------------------------------------------------------- animation

## Plays the first animation in `names` that the model has (Blender actions come in
## with their names, e.g. "walk_loop"). Does nothing for placeholders, so the code's
## procedural wobble carries on. Doesn't restart an animation that's already playing.
static func anim(model: Node, names: Array, blend := 0.15) -> bool:
	if model == null:
		return false
	var player: AnimationPlayer = model.get_meta("anim_player") if model.has_meta("anim_player") else null
	if player == null:
		if model.has_meta("no_anim"):
			return false
		var found := model.find_children("*", "AnimationPlayer", true, false)
		if found.is_empty():
			model.set_meta("no_anim", true)
			return false
		player = found[0]
		model.set_meta("anim_player", player)
	for n in names:
		if player.has_animation(n):
			if player.current_animation != n:
				player.play(n, blend)
			return true
	return false


static func has_skeleton(model: Node) -> bool:
	return model != null and not model.find_children("*", "Skeleton3D", true, false).is_empty()
