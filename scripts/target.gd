extends Node3D

var hits := 0
var body: StaticBody3D
var plate: MeshInstance3D
var material: StandardMaterial3D

func _ready() -> void:
	body = StaticBody3D.new()
	body.set_meta("target_owner", self)
	add_child(body)
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.27
	shape.shape = sphere
	body.add_child(shape)
	plate = MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.28
	cylinder.bottom_radius = 0.28
	cylinder.height = 0.055
	plate.mesh = cylinder
	plate.rotation.x = PI / 2.0
	material = StandardMaterial3D.new()
	material.albedo_color = Color(0.82, 0.84, 0.86)
	material.metallic = 0.45
	material.roughness = 0.35
	plate.material_override = material
	add_child(plate)
	for radius in [0.19, 0.105, 0.035]:
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = radius - 0.012
		torus.outer_radius = radius
		ring.mesh = torus
		ring.rotation.x = PI / 2.0
		ring.position.z = -0.035
		var ring_mat := StandardMaterial3D.new()
		ring_mat.albedo_color = Color(0.05, 0.65, 0.9)
		ring.material_override = ring_mat
		add_child(ring)

func hit() -> void:
	hits += 1
	material.albedo_color = Color(0.1, 0.9, 0.55)
	var root := get_tree().current_scene
	if root and root.has_method("register_target_hit"):
		root.register_target_hit()
	if hits >= 3:
		queue_free()

func reset_target() -> void:
	hits = 0
	material.albedo_color = Color(0.82, 0.84, 0.86)
