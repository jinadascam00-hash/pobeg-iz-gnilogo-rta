extends CharacterBody3D

var target: Node3D
var speed := 2.8
var active := true

func _ready():
    var skin = _mat(Color(0.72,0.55,0.43))
    var shirt = _mat(Color(0.35,0.62,0.88))
    var tie = _mat(Color(0.025,0.035,0.07))
    var pants = _mat(Color(0.07,0.075,0.09))

    _capsule("Body", Vector3(0,1.15,0), 0.48, 1.15, shirt)
    _sphere("HeadBase", Vector3(0,2.05,0), Vector3(0.42,0.48,0.38), skin)
    _box("Tie", Vector3(0,1.45,-0.43), Vector3(0.13,0.65,0.08), tie)
    _capsule("LegL", Vector3(-0.19,0.38,0), 0.16, 0.75, pants)
    _capsule("LegR", Vector3(0.19,0.38,0), 0.16, 0.75, pants)
    _capsule("ArmL", Vector3(-0.57,1.25,0), 0.14, 0.9, shirt)
    _capsule("ArmR", Vector3(0.57,1.25,0), 0.14, 0.9, shirt)

    # Real photo crop is placed as the boss's front-facing face texture.
    var face_mesh = PlaneMesh.new()
    face_mesh.size = Vector2(0.67, 0.84)
    var face_node = MeshInstance3D.new()
    face_node.name = "BauerPhotoFace"
    face_node.mesh = face_mesh
    face_node.position = Vector3(0, 2.05, -0.395)
    face_node.rotation_degrees = Vector3(90.0, 180.0, 0.0)
    var face_material = StandardMaterial3D.new()
    face_material.albedo_texture = load("res://bauer_face_texture.jpg")
    face_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    face_material.cull_mode = BaseMaterial3D.CULL_DISABLED
    face_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
    face_node.material_override = face_material
    add_child(face_node)

    var col = CollisionShape3D.new()
    var shape = CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 2.4
    col.shape = shape
    col.position.y = 1.2
    add_child(col)

func _physics_process(delta):
    if not active or target == null:
        return
    var distance = global_position.distance_to(target.global_position)
    if distance < 13.0:
        var flat_target = Vector3(target.global_position.x, global_position.y, target.global_position.z)
        look_at(flat_target, Vector3.UP)
        var direction = (flat_target - global_position).normalized()
        var chase_speed = speed + (0.7 if distance < 5.0 else 0.0)
        velocity.x = direction.x * chase_speed
        velocity.z = direction.z * chase_speed
        if not is_on_floor():
            velocity.y -= 18.0 * delta
        else:
            velocity.y = 0.0
        move_and_slide()
    else:
        velocity = Vector3.ZERO

func _mat(c: Color) -> StandardMaterial3D:
    var m = StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 0.9
    return m

func _sphere(n: String, p: Vector3, s: Vector3, m: Material):
    var mesh = SphereMesh.new()
    mesh.radius = 0.5
    mesh.height = 1.0
    var node = MeshInstance3D.new()
    node.name = n
    node.mesh = mesh
    node.scale = s
    node.position = p
    node.material_override = m
    add_child(node)

func _box(n: String, p: Vector3, s: Vector3, m: Material):
    var node = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = s
    node.mesh = mesh
    node.position = p
    node.material_override = m
    add_child(node)

func _capsule(n: String, p: Vector3, r: float, h: float, m: Material):
    var node = MeshInstance3D.new()
    var mesh = CapsuleMesh.new()
    mesh.radius = r
    mesh.height = h
    node.mesh = mesh
    node.position = p
    node.material_override = m
    add_child(node)
