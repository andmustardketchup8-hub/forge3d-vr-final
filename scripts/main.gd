extends Node3D

const TARGET_SCRIPT = preload("res://scripts/target.gd")
const HAND_SCRIPT = preload("res://scripts/hand_visual.gd")
const BLASTER_SCRIPT = preload("res://scripts/blaster.gd")

var xr_origin: XROrigin3D
var camera: XRCamera3D
var left_controller: XRController3D
var right_controller: XRController3D
var left_hand: Node3D
var right_hand: Node3D
var blaster: Node3D
var menu_layer: CanvasLayer
var score := 0
var playing := false
var status_label: Label
var score_label: Label

func _ready() -> void:
	_build_environment()
	_build_xr_rig()
	_build_menu()
	_set_status("OPENXR INITIALIZING")
	var interface := XRServer.find_interface("OpenXR")
	if interface and interface.is_initialized():
		get_viewport().use_xr = true
		_set_status("XR READY — PRESS PLAY")
	else:
		_set_status("OPENXR NOT ACTIVE — CHECK QUEST XR SETTINGS")

func _process(_delta: float) -> void:
	if not playing or right_controller == null:
		return
	var trigger := right_controller.get_float("trigger")
	if trigger > 0.78:
		if blaster and blaster.has_method("try_fire"):
			blaster.try_fire(right_controller.global_transform)
	if left_controller and left_controller.is_button_pressed("grip_click"):
		left_hand.global_position = blaster.global_position + Vector3(-0.13, -0.015, 0.16)
	if score_label:
		score_label.text = "TARGETS: %03d" % score

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.53, 0.62)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	_add_box("Floor", Vector3(0, -0.12, -3.0), Vector3(12, 0.24, 18), Color(0.19, 0.21, 0.23))
	_add_box("Back wall", Vector3(0, 2.5, -11.8), Vector3(12, 5, 0.25), Color(0.25, 0.27, 0.29))
	_add_box("Left wall", Vector3(-6, 2.5, -3), Vector3(0.25, 5, 18), Color(0.22, 0.24, 0.26))
	_add_box("Right wall", Vector3(6, 2.5, -3), Vector3(0.25, 5, 18), Color(0.22, 0.24, 0.26))
	_add_box("Ceiling", Vector3(0, 5.1, -3), Vector3(12, 0.2, 18), Color(0.16, 0.18, 0.20))
	for z in [-4.0, -7.0, -10.0]:
		for x in [-3.5, 0.0, 3.5]:
			var target := Node3D.new()
			target.set_script(TARGET_SCRIPT)
			target.position = Vector3(x, 1.45, z)
			add_child(target)
	for x in [-3.5, 0.0, 3.5]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 4.7, -5.5)
		lamp.light_color = Color(0.77, 0.86, 1.0)
		lamp.light_energy = 1.4
		lamp.omni_range = 8.0
		add_child(lamp)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	mesh.material_override = mat
	body.add_child(mesh)
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)
	add_child(body)

func _build_xr_rig() -> void:
	xr_origin = XROrigin3D.new()
	xr_origin.position = Vector3(0, 0, 1.5)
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
	blaster = Node3D.new()
	blaster.set_script(BLASTER_SCRIPT)
	xr_origin.add_child(blaster)
	blaster.position = Vector3(0.25, 1.35, -0.35)
	blaster.set_meta("right_controller_path", right_controller.get_path())

func _build_menu() -> void:
	menu_layer = CanvasLayer.new()
	add_child(menu_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(30, 30)
	panel.custom_minimum_size = Vector2(330, 210)
	menu_layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "TRIGGER VR  /  SANDBOX"
	title.add_theme_font_size_override("font_size", 23)
	column.add_child(title)
	status_label = Label.new()
	status_label.text = "Starting..."
	column.add_child(status_label)
	score_label = Label.new()
	score_label.text = "TARGETS: 000"
	column.add_child(score_label)
	var play := Button.new()
	play.text = "PLAY / RESET TARGETS"
	play.pressed.connect(_start_game)
	column.add_child(play)
	var settings := Label.new()
	settings.text = "Settings: comfort turn + snap turn planned"
	column.add_child(settings)

func _start_game() -> void:
	playing = true
	score = 0
	_set_status("SANDBOX ACTIVE")
	for child in get_children():
		if child.has_method("reset_target"):
			child.reset_target()

func _set_status(value: String) -> void:
	if status_label:
		status_label.text = value

func register_target_hit() -> void:
	score += 1
