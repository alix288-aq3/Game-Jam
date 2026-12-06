extends CharacterBody3D

@onready var camera: Camera3D = $Camera3D
@onready var raycast: RayCast3D = $Camera3D/GrappleRaycast
@onready var grapple_line_raycast: RayCast3D = $Camera3D/GrappleLineRaycast

const SPEED = 8.0
const ACCELERATION = 100
const DECELERATION = 150
const JUMP_VELOCITY = 4.5
const AIR_ACCELERATION_MODIFIER = 0.3
const AIR_DECELERATION_MODIFIER = 0.0
const GRAPPLE_MAX_SPEED = 50.0
const GRAPPLE_ACCELERATION = 1.0
const GRAPPLE_REACH = 50

var camera_sensitivity := 0.0015
var camera_rotation := Vector2(0,0)
var grappled := false
var grappled_to: Vector3
var grapple_speed := 0.0

func _ready() -> void:
	raycast.add_exception(self)
	raycast.target_position = Vector3(0, 0, -GRAPPLE_REACH)
	grapple_line_raycast.add_exception(self)
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_window().grab_focus()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if event is InputEventMouseMotion:
		var mouse_event = event.relative * camera_sensitivity
		rotate_camera(mouse_event)
	if event.is_action_pressed("grapple"):
		grapple()
	


func grapple() -> void:
	if grappled:
		grappled = false
		grapple_speed = 0.0
		return
	
	grappled = raycast.is_colliding()
	if grappled:
		grappled_to = raycast.get_collision_point()
	else:
		grapple_speed = 0.0

func rotate_camera(movement: Vector2) -> void:
	if !Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		return
	
	camera_rotation += movement
	camera_rotation.y = clamp(camera_rotation.y, -1.5, 1.5)
	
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
	
	if Input.is_action_pressed("jump") && is_on_floor():
		velocity.y = JUMP_VELOCITY
	
	var input_dir := Input.get_vector("left", "right", "forward", "backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var real_acceleration = ACCELERATION
	var real_deceleration = ACCELERATION
	if !is_on_floor():
		real_acceleration *=  AIR_ACCELERATION_MODIFIER
		real_deceleration *=  AIR_DECELERATION_MODIFIER
	
	if grappled:
		if global_position.distance_to(grappled_to) < 1.5:
			velocity = velocity.move_toward(grappled_to - global_position, GRAPPLE_MAX_SPEED)
		else:
			grapple_speed += GRAPPLE_ACCELERATION * delta
			grapple_speed = clamp(grapple_speed, -GRAPPLE_MAX_SPEED, GRAPPLE_MAX_SPEED)
			velocity += (grappled_to  - global_position).normalized() * grapple_speed

	if direction:
		velocity.x = move_toward(velocity.x, direction.x * SPEED, real_acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * SPEED, real_acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, real_deceleration * delta)
		velocity.z = move_toward(velocity.z, 0, real_deceleration * delta)
	
	move_and_slide()
