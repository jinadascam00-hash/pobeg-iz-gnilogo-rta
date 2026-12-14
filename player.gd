extends CharacterBody3D

var speed := 4.2
var look_sensitivity := 0.004
var pitch := 0.0
var camera: Camera3D
var flashlight: SpotLight3D
var touch_move := Vector2.ZERO
var touch_look := Vector2.ZERO

func _ready():
    var collision = CollisionShape3D.new()
    var capsule = CapsuleShape3D.new()
    capsule.radius = 0.35
    capsule.height = 1.65
    collision.shape = capsule
    collision.position.y = 0.85
    add_child(collision)

    camera = Camera3D.new()
    camera.position = Vector3(0, 1.55, 0)
    camera.current = true
    add_child(camera)

    flashlight = SpotLight3D.new()
    flashlight.position = Vector3(0, 0, -0.15)
    flashlight.light_energy = 4.0
    flashlight.spot_range = 18
    flashlight.spot_angle = 34
    flashlight.shadow_enabled = true
    camera.add_child(flashlight)

func _physics_process(delta):
    var input_vec = Vector2(
        Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
        Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
    )
    input_vec += touch_move
    input_vec = input_vec.limit_length(1.0)

    var local_dir = Vector3(input_vec.x, 0, input_vec.y)
    var dir = (global_transform.basis * local_dir).normalized()
    var current_speed = speed * (1.45 if Input.is_action_pressed("run") else 1.0)
    velocity.x = dir.x * current_speed
    velocity.z = dir.z * current_speed

    if not is_on_floor():
        velocity.y -= 18.0 * delta
    else:
        velocity.y = 0.0
    move_and_slide()

    if touch_look.length() > 0:
        rotate_y(-touch_look.x * look_sensitivity * 6.0)
        pitch = clampf(pitch - touch_look.y * look_sensitivity * 6.0, -1.1, 1.1)
        camera.rotation.x = pitch
        touch_look = Vector2.ZERO

func _unhandled_input(event):
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * look_sensitivity)
        pitch = clampf(pitch - event.relative.y * look_sensitivity, -1.1, 1.1)
        camera.rotation.x = pitch
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    if event is InputEventKey and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
