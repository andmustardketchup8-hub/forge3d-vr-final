extends Node3D
## Fictional energy blaster. Arcade ray-hit effects only.

var last_fire_time := 0.0
var fire_interval := 0.22
var ammo := 24
var muzzle: Node3D
var flash_light: OmniLight3D
var ammo_label: Label3D

func _ready() -> void:
	_build_model()

func try_fire(controller_transform: Transform3D) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_fire_time < fire_interval or ammo <= 0:
		return
	last_fire_time = now
	ammo -= 1
	var origin := controller_transform.origin
	var direction := -controller_transform.basis.z.normalized()
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 35.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var obj = hit.collider
		if obj and obj.has_method("hit"):
			obj.hit()
	_spawn_flash()
	if ammo_label:
		ammo_label.text = "ENERGY %02d" % ammo

func _build_model() -> void:
	var dark := _mat(Color(0.045, 0.06, 0.075), 0.28, 0.8)
	var metal := _mat(Color(0.23, 0.29, 0.34), 0.22, 0.75)
	var glow := _mat(Color(0.1, 0.75, 1.0), 0.18, 0.4, true)
	_part(Vector3(0, 0, -0.12), Vector3(0.11, 0.13, 0.34), dark)
	_part(Vector3(0, 0.015, -0.34), Vector3(0.075, 0.075, 0.22), metal)
	_part(Vector3(0, -0.105, 0.015), Vector3(0.085, 0.19, 0.11), dark)
	_part(Vector3(0, 0.09, -0.12), Vector3(0.075, 0.035, 0.25), metal)
	_part(Vector3(0, 0.01, -0.48), Vector3(0.045, 0.045, 0.018), glow)
	_part(Vector3(-0.07, 0.0, -0.13), Vector3(0.018, 0.09, 0.22), metal)
	_part(Vector3(0.07, 0.0, -0.13), Vector3(0.018, 0.09, 0.22), metal)
	var label := Label3D.new()
	label.text = "ENERGY 24"
	label.position = Vector3(0, 0.15, -0.16)
	label.font_size = 24
	label.pixel_size = 0.0015
	add_child(label)
	ammo_label = label
	muzzle = Node3D.new()
	muzzle.position = Vector3(0, 0, -0.5)
	add_child(muzzle)
	flash_light = OmniLight3D.new()
	flash_light.light_color = Color(0.1, 0.75, 1.0)
	flash_light.light_energy = 0
	flash_light.omni_range = 2.2
	muzzle.add_child(flash_light)

func _part(pos: Vector3, size: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	mesh.material_override = material
	add_child(mesh)

func _mat(color: Color, metallic: float, roughness: float, emission := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	if emission:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 2.0
	return m

func _spawn_flash() -> void:
	flash_light.light_energy = 2.5
	get_tree().create_timer(0.045).timeout.connect(func(): flash_light.light_energy = 0.0)
