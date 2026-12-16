extends Node3D

const TARGET_SCRIPT = preload("res://scripts/target.gd")
const HAND_SCRIPT = preload("res://scripts/hand_visual.gd")

var xr_origin: XROrigin3D
var camera: XRCamera3D
var left_controller: XRController3D
var right_controller: XRController3D
var left_hand: Node3D
var right_hand: Node3D
var score := 0
var left_previous := Vector3.ZERO
var right_previous := Vector3.ZERO
var left_was_grounded := false
var right_was_grounded := false
var target_cooldowns: Dictionary = {}
var score_label: Label3D

func _ready() -> void:
	_build_grass_world()
	_build_xr_rig()
	_build_targets()
	var interface := XRServer.find_interface("OpenXR")
	if interface and interface.is_initialized():
		get_viewport().use_xr = true
		print("Trigger VR: OpenXR ready")
	else:
		print("Trigger VR: OpenXR not active; check Quest OpenXR runtime")

func _process(delta: float) -> void:
	if left_controller == null or right_controller == null:
		return
	_hand_locomotion(left_controller, true, delta)
	_hand_locomotion(right_controller, false, delta)
	_check_hand_target_touches(delta)
	if score_label:
		score_label.text = "TARGETS TOUCHED  %03d" % score

func _hand_locomotion(controller: XRController3D, is_left: bool, delta: float) -> void:
	var current := controller.global_position
	var previous := left_previous if is_left else right_previous
	var grounded := current.y < 0.42
	var was_grounded := left_was_grounded if is_left else right_was_grounded
	if grounded and was_grounded:
		var push := Vector3(previous.x - current.x, 0.0, previous.z - current.z)
		var max_step := 3.0 * delta
		if push.length() > max_step:
			push = push.normalized() * max_step
		xr_origin.global_position += push
	if is_left:
		left_previous = current
		left_was_grounded = grounded
	else:
		right_previous = current
		right_was_grounded = grounded

func _check_hand_target_touches(_delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	for target in get_tree().get_nodes_in_group("touch_targets"):
		if not is_instance_valid(target):
			continue
		var last_touch: float = target_cooldowns.get(target.get_instance_id(), 0.0)
		if now - last_touch < 0.8:
			continue
		if left_controller.global_position.distance_to(target.global_position) < 0.42 or right_controller.global_position.distance_to(target.global_position) < 0.42:
			target_cooldowns[target.get_instance_id()] = now
			if target.has_method("hit"):
				target.hit()

func _build_grass_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.38, 0.72)
	sky_mat.sky_horizon_color = Color(0.66, 0.82, 0.96)
	sky_mat.ground_bottom_color = Color(0.16, 0.28, 0.12)
	sky_mat.ground_horizon_color = Color(0.48, 0.62, 0.36)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.82, 0.66)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "Grass Ground"
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(220, 220)
	ground_mesh.mesh = plane
	var grass_mat := StandardMaterial3D.new()
	grass_mat.albedo_color = Color(0.18, 0.43, 0.12)
	grass_mat.roughness = 1.0
	ground_mesh.material_override = grass_mat
	ground.add_child(ground_mesh)
	var collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(220, 0.25, 220)
	collision.shape = floor_shape
	collision.position.y = -0.13
	ground.add_child(collision)
	add_child(ground)
	_add_grass_blades()

func _add_grass_blades() -> void:
	var blade_mesh := PrismMesh.new()
	blade_mesh.size = Vector3(0.055, 0.22, 0.035)
	var blade_mat := StandardMaterial3D.new()
	blade_mat.albedo_color = Color(0.27, 0.57, 0.16)
	blade_mat.roughness = 1.0
	blade_mesh.material = blade_mat
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = blade_mesh
	multi.instance_count = 2400
	var rng := RandomNumberGenerator.new()
	rng.seed = 42731
	for i in range(multi.instance_count):
		var x := rng.randf_range(-38.0, 38.0)
		var z := rng.randf_range(-38.0, 38.0)
		var scale := rng.randf_range(0.55, 1.35)
		var transform := Transform3D(Basis().scaled(Vector3(scale, scale, scale)), Vector3(x, 0.11, z))
		multi.set_instance_transform(i, transform)
	var grass := MultiMeshInstance3D.new()
	grass.multimesh = multi
	add_child(grass)

func _build_xr_rig() -> void:
	xr_origin = XROrigin3D.new()
	xr_origin.position = Vector3(0, 0, 2.0)
	add_child(xr_origin)
	camera = XRCamera3D.new()
	camera.position = Vector3(0, 1.65, 0)
	xr_origin.add_child(camera)

	left_controller = XRController3D.new()
	left_controller.tracker = "left_hand"
	left_controller.pose = "default"
	xr_origin.add_child(left_controller)
	right_controller = XRController3D.new()
	right_controller.tracker = "right_hand"
	right_controller.pose = "default"
	xr_origin.add_child(right_controller)

	left_hand = Node3D.new()
	left_hand.set_script(HAND_SCRIPT)
	left_controller.add_child(left_hand)
	right_hand = Node3D.new()
	right_hand.set_script(HAND_SCRIPT)
	right_controller.add_child(right_hand)

func _build_targets() -> void:
	for z in [-7.0, -11.0, -16.0]:
		for x in [-3.0, 0.0, 3.0]:
			var target := Node3D.new()
			target.set_script(TARGET_SCRIPT)
			target.position = Vector3(x, 1.7, z)
			target.add_to_group("touch_targets")
			add_child(target)
	score_label = Label3D.new()
	score_label.text = "TARGETS TOUCHED  000"
	score_label.position = Vector3(0, 2.9, -3.0)
	score_label.font_size = 48
	score_label.pixel_size = 0.004
	add_child(score_label)

func register_target_hit() -> void:
	score += 1
