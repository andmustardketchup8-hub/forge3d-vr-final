extends Node3D
## Lightweight articulated controller-following hand proxy.

var palm: MeshInstance3D
var fingers: Array[Node3D] = []
var controller: XRController3D

func _ready() -> void:
	controller = get_parent() as XRController3D
	_make_hand()

func _process(_delta: float) -> void:
	if controller == null:
		return
	var curl := maxf(controller.get_float("trigger"), controller.get_float("grip"))
	for finger in fingers:
		finger.rotation.x = lerpf(-0.08, -0.95, clampf(curl, 0.0, 1.0))

func _make_hand() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.68, 0.43, 0.31)
	skin.roughness = 0.72
	palm = _capsule(Vector3(0, 0, 0), Vector3(0.075, 0.035, 0.105), skin)
	for i in range(4):
		var finger := Node3D.new()
		finger.position = Vector3(-0.045 + i * 0.03, 0.0, -0.095)
		add_child(finger)
		var segment := _capsule(Vector3(0, 0, -0.035), Vector3(0.012, 0.012, 0.045), skin)
		finger.add_child(segment)
		fingers.append(finger)
	var thumb := _capsule(Vector3(0.075, -0.005, -0.015), Vector3(0.016, 0.016, 0.045), skin)
	thumb.rotation.y = -0.7

func _capsule(pos: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = size.x
	capsule.height = size.z * 2.0
	mesh.mesh = capsule
	mesh.position = pos
	mesh.material_override = material
	add_child(mesh)
	return mesh
