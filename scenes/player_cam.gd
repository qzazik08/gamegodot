extends Camera3D

@export var sensitivity = 0.002
var rot_x = 0
var rot_y = 0

func _input(event):
	# Вращаем только если мышь захвачена (планшет закрыт)
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rot_y -= event.relative.x * sensitivity
		rot_x -= event.relative.y * sensitivity
		rot_x = clamp(rot_x, -1.2, 1.2)
		
		transform.basis = Basis() 
		rotate_object_local(Vector3.UP, rot_y)
		rotate_object_local(Vector3.RIGHT, rot_x)
