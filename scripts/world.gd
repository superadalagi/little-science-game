extends RefCounted
## Procedural cute 3D diorama builders. No external models.

static func mat(color: Color, rough: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m

static func sphere(parent: Node3D, pos: Vector3, scl: Vector3, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 24
	mesh.rings = 16
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func cyl(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

static func cone(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.02
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 24
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi

static func torus(parent: Node3D, pos: Vector3, inner: float, outer: float, color: Color, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 32
	mesh.ring_segments = 12
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

## Face on front (+Z) of a character. Returns dict for set_mood.
static func face(parent: Node3D, center: Vector3, s: float, mood: String = "happy") -> Dictionary:
	var eye_c := Color(0.13, 0.16, 0.25)
	var e1 := sphere(parent, center + Vector3(-0.28, 0.12, 0.46) * s, Vector3.ONE * 0.21 * s, eye_c)
	var e2 := sphere(parent, center + Vector3(0.28, 0.12, 0.46) * s, Vector3.ONE * 0.21 * s, eye_c)
	sphere(parent, center + Vector3(-0.24, 0.18, 0.53) * s, Vector3.ONE * 0.05 * s, Color.WHITE)
	sphere(parent, center + Vector3(0.32, 0.18, 0.53) * s, Vector3.ONE * 0.05 * s, Color.WHITE)
	var cheek := Color(1.0, 0.62, 0.62, 0.9)
	sphere(parent, center + Vector3(-0.5, -0.08, 0.4) * s, Vector3(0.3, 0.18, 0.08) * s, cheek)
	sphere(parent, center + Vector3(0.5, -0.08, 0.4) * s, Vector3(0.3, 0.18, 0.08) * s, cheek)
	var mouth := Node3D.new()
	mouth.position = center + Vector3(0, -0.12, 0.5) * s
	parent.add_child(mouth)
	var lip := sphere(mouth, Vector3.ZERO, Vector3(0.44, 0.2, 0.12) * s, eye_c)
	lip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var brow1 := box(parent, center + Vector3(-0.28, 0.38, 0.47) * s, Vector3(0.3, 0.06, 0.05) * s, eye_c)
	var brow2 := box(parent, center + Vector3(0.28, 0.38, 0.47) * s, Vector3(0.3, 0.06, 0.05) * s, eye_c)
	for part in [e1, e2, brow1, brow2]:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var d := {"eyes": [e1, e2], "mouth": mouth, "brows": [brow1, brow2], "center": center, "s": s}
	set_mood(d, mood)
	return d

static func set_mood(d: Dictionary, mood: String) -> void:
	if d.is_empty():
		return
	var mouth: Node3D = d["mouth"]
	var brows: Array = d["brows"]
	var eyes: Array = d["eyes"]
	var s: float = d["s"]
	var center: Vector3 = d["center"]
	brows[0].visible = false
	brows[1].visible = false
	eyes[0].scale = Vector3.ONE * 0.21 * s
	eyes[1].scale = Vector3.ONE * 0.21 * s
	mouth.scale = Vector3.ONE
	match mood:
		"happy", "giggly":
			mouth.position = center + Vector3(0, -0.1, 0.5) * s
			mouth.rotation = Vector3.ZERO
			if mood == "giggly":
				mouth.scale = Vector3(1.15, 1.7, 1)
				eyes[0].scale = Vector3(0.22, 0.08, 0.12) * s
				eyes[1].scale = Vector3(0.22, 0.08, 0.12) * s
		"sleepy", "tired":
			mouth.position = center + Vector3(0.12, -0.18, 0.5) * s
			mouth.rotation = Vector3(0, 0, 0.2)
			mouth.scale = Vector3(0.6, 0.6, 1)
			eyes[0].scale = Vector3(0.18, 0.05, 0.1) * s
			eyes[1].scale = Vector3(0.18, 0.05, 0.1) * s
		"grumpy":
			mouth.position = center + Vector3(0, -0.26, 0.5) * s
			mouth.rotation = Vector3(0, 0, PI)
			brows[0].visible = true
			brows[1].visible = true
			brows[0].rotation.z = -0.55
			brows[1].rotation.z = 0.55
		"wow":
			mouth.position = center + Vector3(0, -0.2, 0.5) * s
			mouth.rotation = Vector3.ZERO
			mouth.scale = Vector3(0.55, 0.8, 1)
			eyes[0].scale = Vector3.ONE * 0.2 * s
			eyes[1].scale = Vector3.ONE * 0.2 * s
		"sad":
			mouth.position = center + Vector3(0, -0.28, 0.5) * s
			mouth.rotation = Vector3(0, 0, PI)
			brows[0].visible = true
			brows[1].visible = true
			brows[0].rotation.z = 0.4
			brows[1].rotation.z = -0.4

static func make_sun(parent: Node3D) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	var rays := Node3D.new()
	root.add_child(rays)
	for i in 12:
		var a := TAU * float(i) / 12.0
		var r := cone(rays, Vector3(cos(a), sin(a), -0.1) * 1.25, 0.22, 0.85, Color(1.0, 0.72, 0.25))
		r.rotation.z = a - PI / 2.0
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sphere(root, Vector3.ZERO, Vector3.ONE * 2.0, Color(1.0, 0.82, 0.3))
	var f := face(root, Vector3(0, 0, 0.55), 1.15, "happy")
	return {"root": root, "rays": rays, "face": f}

static func make_cloud(parent: Node3D) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	var puffs: Array = []
	var layout := [
		[Vector3(-0.85, -0.1, 0), 1.15], [Vector3(-0.35, 0.3, 0.1), 1.5],
		[Vector3(0.35, 0.35, 0), 1.6], [Vector3(0.9, -0.05, 0.05), 1.2],
		[Vector3(0, -0.3, 0.25), 1.7],
	]
	for item in layout:
		puffs.append(sphere(root, item[0], Vector3.ONE * item[1], Color.WHITE))
	var f := face(root, Vector3(0, 0.05, 0.75), 0.95, "giggly")
	return {"root": root, "puffs": puffs, "face": f}

static func set_cloud_grey(cloud: Dictionary, t: float) -> void:
	var c := Color.WHITE.lerp(Color(0.16, 0.2, 0.3), clampf(t, 0.0, 1.0))
	for p in cloud["puffs"]:
		p.material_override = mat(c)

static func set_cloud_color(cloud: Dictionary, c: Color) -> void:
	for p in cloud["puffs"]:
		p.material_override = mat(c)

static func make_droplet(parent: Node3D, color: Color = Color(0.3, 0.65, 1.0)) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	sphere(root, Vector3(0, -0.15, 0), Vector3(0.85, 0.95, 0.85), color)
	cone(root, Vector3(0, 0.45, 0), 0.34, 0.75, color)
	# Full body: little arms and feet so Tetes stands and walks in the world
	cyl(root, Vector3(-0.5, -0.25, 0.08), 0.09, 0.5, color, Vector3(0, 0, deg_to_rad(48)))
	cyl(root, Vector3(0.5, -0.25, 0.08), 0.09, 0.5, color, Vector3(0, 0, deg_to_rad(-48)))
	sphere(root, Vector3(-0.68, -0.46, 0.1), Vector3.ONE * 0.2, color)
	sphere(root, Vector3(0.68, -0.46, 0.1), Vector3.ONE * 0.2, color)
	sphere(root, Vector3(-0.22, -0.68, 0.14), Vector3(0.3, 0.16, 0.44), Color(0.95, 0.55, 0.3))
	sphere(root, Vector3(0.22, -0.68, 0.14), Vector3(0.3, 0.16, 0.44), Color(0.95, 0.55, 0.3))
	var f := face(root, Vector3(0, -0.12, 0.3), 0.62, "happy")
	return {"root": root, "face": f}

static func make_avatar(parent: Node3D, kind: int) -> Dictionary:
	var root := Node3D.new()
	parent.add_child(root)
	var arm_l: MeshInstance3D
	var arm_r: MeshInstance3D
	var f: Dictionary
	if kind == 0: # Astronaut: white suit, glass helmet, backpack, chest lights
		var suit := Color(0.96, 0.97, 1.0)
		var orange := Color(0.95, 0.5, 0.25)
		cyl(root, Vector3(0, 0.45, 0), 0.36, 0.85, suit)
		box(root, Vector3(0, 0.55, -0.4), Vector3(0.58, 0.75, 0.28), orange)
		box(root, Vector3(0, 0.68, 0.34), Vector3(0.44, 0.3, 0.08), Color(0.85, 0.9, 0.96))
		sphere(root, Vector3(-0.12, 0.72, 0.4), Vector3.ONE * 0.11, Color(0.95, 0.35, 0.35))
		sphere(root, Vector3(0.02, 0.72, 0.4), Vector3.ONE * 0.11, Color(0.35, 0.8, 0.45))
		sphere(root, Vector3(0.16, 0.72, 0.4), Vector3.ONE * 0.11, Color(0.3, 0.55, 0.95))
		box(root, Vector3(0, 0.28, 0.33), Vector3(0.5, 0.12, 0.08), orange)
		sphere(root, Vector3(-0.18, 0.02, 0.08), Vector3(0.3, 0.16, 0.42), orange)
		sphere(root, Vector3(0.18, 0.02, 0.08), Vector3(0.3, 0.16, 0.42), orange)
		sphere(root, Vector3(0, 1.22, 0), Vector3.ONE * 0.72, Color(1.0, 0.82, 0.66))
		f = face(root, Vector3(0, 1.2, 0.3), 0.52, "happy")
		var helmet := sphere(root, Vector3(0, 1.26, 0.02), Vector3.ONE * 1.02, Color(0.65, 0.85, 1.0, 0.28))
		var hm := StandardMaterial3D.new()
		hm.albedo_color = Color(0.65, 0.85, 1.0, 0.28)
		hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hm.roughness = 0.15
		helmet.material_override = hm
		helmet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		torus(root, Vector3(0, 0.92, 0), 0.3, 0.44, orange, Vector3(deg_to_rad(90), 0, 0))
		arm_l = cyl(root, Vector3(-0.5, 0.62, 0), 0.12, 0.62, suit, Vector3(0, 0, deg_to_rad(35)))
		arm_r = cyl(root, Vector3(0.5, 0.62, 0), 0.12, 0.62, suit, Vector3(0, 0, deg_to_rad(-35)))
		sphere(root, Vector3(-0.68, 0.38, 0), Vector3.ONE * 0.24, orange)
		sphere(root, Vector3(0.68, 0.38, 0), Vector3.ONE * 0.24, orange)
	elif kind == 1: # Robot: boxy metal body and head, antenna, ear discs, chest lights
		var metal := Color(0.62, 0.76, 0.88)
		var dark := Color(0.3, 0.42, 0.55)
		box(root, Vector3(0, 0.48, 0), Vector3(0.78, 0.85, 0.55), metal)
		box(root, Vector3(0, 0.58, 0.3), Vector3(0.5, 0.42, 0.06), Color(0.16, 0.28, 0.4))
		sphere(root, Vector3(-0.14, 0.66, 0.35), Vector3.ONE * 0.13, Color(0.4, 0.95, 0.55))
		sphere(root, Vector3(0.02, 0.66, 0.35), Vector3.ONE * 0.13, Color(1.0, 0.8, 0.3))
		sphere(root, Vector3(0.18, 0.66, 0.35), Vector3.ONE * 0.13, Color(0.95, 0.4, 0.4))
		box(root, Vector3(0, 0.38, 0.34), Vector3(0.34, 0.09, 0.05), Color(0.4, 0.95, 0.55))
		box(root, Vector3(-0.2, 0.02, 0.05), Vector3(0.3, 0.14, 0.44), dark)
		box(root, Vector3(0.2, 0.02, 0.05), Vector3(0.3, 0.14, 0.44), dark)
		box(root, Vector3(0, 1.28, 0), Vector3(0.82, 0.72, 0.62), metal)
		box(root, Vector3(0, 1.3, 0.33), Vector3(0.66, 0.52, 0.05), Color(0.13, 0.22, 0.34))
		cyl(root, Vector3(-0.48, 1.3, 0), 0.16, 0.12, Color(1.0, 0.55, 0.3), Vector3(0, 0, deg_to_rad(90)))
		cyl(root, Vector3(0.48, 1.3, 0), 0.16, 0.12, Color(1.0, 0.55, 0.3), Vector3(0, 0, deg_to_rad(90)))
		cyl(root, Vector3(0, 1.82, 0), 0.04, 0.38, dark)
		sphere(root, Vector3(0, 2.08, 0), Vector3.ONE * 0.2, Color(0.95, 0.35, 0.35))
		f = face(root, Vector3(0, 1.28, 0.34), 0.5, "happy")
		arm_l = cyl(root, Vector3(-0.55, 0.62, 0), 0.11, 0.62, dark, Vector3(0, 0, deg_to_rad(35)))
		arm_r = cyl(root, Vector3(0.55, 0.62, 0), 0.11, 0.62, dark, Vector3(0, 0, deg_to_rad(-35)))
		sphere(root, Vector3(-0.73, 0.38, 0), Vector3.ONE * 0.24, metal)
		sphere(root, Vector3(0.73, 0.38, 0), Vector3.ONE * 0.24, metal)
	elif kind == 2: # Planet: round planet body with continents and ring
		sphere(root, Vector3(0, 0.95, 0), Vector3.ONE * 1.35, Color(0.3, 0.65, 0.95))
		sphere(root, Vector3(-0.34, 1.28, 0.5), Vector3(0.5, 0.34, 0.24), Color(0.35, 0.78, 0.45))
		sphere(root, Vector3(0.4, 0.72, 0.52), Vector3(0.42, 0.3, 0.22), Color(0.35, 0.78, 0.45))
		sphere(root, Vector3(0.1, 1.5, 0.42), Vector3(0.34, 0.22, 0.2), Color(0.98, 0.88, 0.6))
		torus(root, Vector3(0, 0.95, 0), 0.78, 1.02, Color(1.0, 0.78, 0.35), Vector3(deg_to_rad(74), 0, deg_to_rad(16)))
		sphere(root, Vector3(-0.24, 0.16, 0.1), Vector3(0.3, 0.18, 0.42), Color(0.95, 0.55, 0.3))
		sphere(root, Vector3(0.24, 0.16, 0.1), Vector3(0.3, 0.18, 0.42), Color(0.95, 0.55, 0.3))
		f = face(root, Vector3(0, 0.98, 0.55), 0.62, "happy")
		arm_l = cyl(root, Vector3(-0.72, 0.85, 0.1), 0.1, 0.55, Color(0.3, 0.65, 0.95), Vector3(0, 0, deg_to_rad(40)))
		arm_r = cyl(root, Vector3(0.72, 0.85, 0.1), 0.1, 0.55, Color(0.3, 0.65, 0.95), Vector3(0, 0, deg_to_rad(-40)))
	else: # Rocket: nose cone, window face, fins, flame
		var white := Color(0.97, 0.97, 1.0)
		var red := Color(0.92, 0.32, 0.28)
		cyl(root, Vector3(0, 0.85, 0), 0.42, 1.25, white)
		cone(root, Vector3(0, 1.78, 0), 0.42, 0.68, red)
		cyl(root, Vector3(0, 0.32, 0), 0.44, 0.22, red)
		torus(root, Vector3(0, 1.12, 0.36), 0.24, 0.36, Color(0.3, 0.55, 0.9))
		sphere(root, Vector3(0, 1.12, 0.3), Vector3(0.52, 0.52, 0.2), Color(1.0, 0.82, 0.66))
		f = face(root, Vector3(0, 1.1, 0.38), 0.42, "happy")
		box(root, Vector3(-0.52, 0.38, 0), Vector3(0.14, 0.62, 0.42), red, Vector3(0, 0, deg_to_rad(18)))
		box(root, Vector3(0.52, 0.38, 0), Vector3(0.14, 0.62, 0.42), red, Vector3(0, 0, deg_to_rad(-18)))
		var flame := cone(root, Vector3(0, -0.08, 0), 0.26, 0.55, Color(1.0, 0.62, 0.2))
		flame.rotation.z = PI
		var flame2 := cone(root, Vector3(0, -0.02, 0.05), 0.15, 0.4, Color(1.0, 0.85, 0.35))
		flame2.rotation.z = PI
		arm_l = cyl(root, Vector3(-0.55, 0.95, 0), 0.1, 0.55, white, Vector3(0, 0, deg_to_rad(40)))
		arm_r = cyl(root, Vector3(0.55, 0.95, 0), 0.1, 0.55, white, Vector3(0, 0, deg_to_rad(-40)))
	return {"root": root, "face": f, "arm_r": arm_r, "arm_l": arm_l}

static func make_tree(parent: Node3D, pos: Vector3, s: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	cyl(root, Vector3(0, 0.4, 0), 0.13, 0.8, Color(0.55, 0.38, 0.25))
	sphere(root, Vector3(0, 1.15, 0), Vector3.ONE * 1.05, Color(0.16, 0.55, 0.28))
	sphere(root, Vector3(0.4, 0.9, 0.15), Vector3.ONE * 0.7, Color(0.22, 0.62, 0.32))
	sphere(root, Vector3(-0.38, 0.92, -0.1), Vector3.ONE * 0.65, Color(0.13, 0.5, 0.26))
	root.scale = Vector3.ONE * s
	return root

static func particles(parent: Node3D, pos: Vector3, amount: int, color: Color, dir: Vector3, speed: float, spread: float, life: float, size: float, gravity: Vector3, one_shot: bool = false) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.position = pos
	p.amount = amount
	p.lifetime = life
	p.direction = dir
	p.spread = spread
	p.initial_velocity_min = speed * 0.7
	p.initial_velocity_max = speed
	p.gravity = gravity
	p.scale_amount_min = size * 0.7
	p.scale_amount_max = size
	p.color = color
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 10
	mesh.rings = 6
	mesh.material = mat(color)
	p.mesh = mesh
	p.one_shot = one_shot
	p.explosiveness = 0.85
	p.emitting = false
	parent.add_child(p)
	return p
