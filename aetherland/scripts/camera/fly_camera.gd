class_name FlyCamera
extends Camera3D
var speed := 40.0
var yaw := 0.0
var pitch := -0.25

func _ready() -> void:
	far = 3000.0
	current = true
	rotation = Vector3(pitch, yaw, 0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = 0.003 * GameSettings.data.sensitivity
		yaw -= e.relative.x * sens
		pitch = clampf(pitch - e.relative.y * sens, -1.5, 1.5)
		rotation = Vector3(pitch, yaw, 0)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			fov = maxf(fov - 4.0, 20.0)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			fov = minf(fov + 4.0, 90.0)
		elif e.button_index == MOUSE_BUTTON_LEFT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(dt: float) -> void:
	var move := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := basis * Vector3(move.x, 0, move.y)
	dir.y += Input.get_axis("crouch", "jump")
	var boost := 4.0 if Input.is_action_pressed("run") else 1.0
	position += dir.limit_length() * speed * boost * dt
