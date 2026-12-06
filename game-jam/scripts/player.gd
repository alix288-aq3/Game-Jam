extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

var camera_sensitivity := 0.0015
var camera_rotation := Vector2(0,0)

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_window().grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("esc"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	
	if event is InputEventMouseMotion:
		var mouse_event = event.relative * camera_sensitivity
		rotate_camera(mouse_event)

func rotate_camera(movement: Vector2) -> void:
	if !Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return
	
	camera_rotation += movement
	
	transform.basis = Basis()
	camera.transform.basis = Basis()
	
	rotate_object_local(Vector3(0,1,0), -camera_rotation.x)
	camera.rotate_object_local(Vector3(1,0,0), -camera_rotation.y)

func _physics_process(delta: float) -> void:
	# handle focus
	if !Window.get_focused_window():
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	
	if !is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_just_pressed("jump") && is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	move_and_slide()
