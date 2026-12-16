extends Node3D
## Stylized fictional arcade energy pistol; no real-world firearm simulation.

var last_fire_time := 0.0
var fire_interval := 0.24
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
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 45.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var obj = hit.collider
		if obj and obj.has_meta("target_owner"):
			var target = obj.get_meta("target_owner")
			if is_instance_valid(target) and target.has_method("hit"):
				target.hit()
	_spawn_flash()
	if ammo_label:
		ammo_label.text = "PULSE %02d" % ammo
	if ammo <= 0:
		ammo = 24
		if ammo_label:
			ammo_label.text = "PULSE 24"

func _build_model() -> void:
	var dark := _mat(Color(0.035, 0.055, 0.075), 0.12, 0.55)
	var blue := _mat(Color(0.08, 0.27, 0.42), 0.22, 0.42)
	var glow := _mat(Color(0.08, 0.78, 1.0), 0.05, 0.25, true)
	_part(Vector3(0, 0.015, -0.105), Vector3(0.105, 0.12, 0.26), dark)
	_part(Vector3(0, 0.02, -0.285), Vector3(0.072, 0.075, 0.16), blue)
	_part(Vector3(0, -0.105, -0.015), Vector3(0.075, 0.17, 0.09), dark)
	_part(Vector3(0, 0.09, -0.12), Vector3(0.065, 0.025, 0.19), blue)
	_part(Vector3(0, 0.02, -0.37), Vector3(0.048, 0.048, 0.025), glow)
	var label := Label3D.new()
	label.text = "PULSE 24"
	label.position = Vector3(0, 0.14, -0.12)
	label.font_size = 22
	label.pixel_size = 0.0014
	add_child(label)
	ammo_label = label
	muzzle = Node3D.new()
	muzzle.position = Vector3(0, 0.02, -0.39)
	add_child(muzzle)
	flash_light = OmniLight3D.new()
	flash_light.light_color = Color(0.08, 0.78, 1.0)
	flash_light.light_energy = 0.0
	flash_light.omni_range = 2.5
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
		m.emission_energy_multiplier = 2.4
	return m

func _spawn_flash() -> void:
	flash_light.light_energy = 2.8
	get_tree().create_timer(0.055).timeout.connect(func(): flash_light.light_energy = 0.0)
