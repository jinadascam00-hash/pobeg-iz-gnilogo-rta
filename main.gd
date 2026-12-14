extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const BossScript = preload("res://scripts/boss.gd")

var player: CharacterBody3D
var boss: CharacterBody3D
var message_label: Label
var key_found := false
var game_over := false
var exit_door: StaticBody3D
var key_item: MeshInstance3D
var message_timer := 0.0

func _ready():
    _build_world()
    _build_player()
    _build_boss()
    _build_ui()
    _show_message("НАЙДИ ЗОЛОТОЙ КЛЮЧ И ДОБЕРИСЬ ДО КРАСНОЙ ДВЕРИ.")

func _build_world():
    var world_env = WorldEnvironment.new()
    var env = Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.008, 0.006, 0.012)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.22, 0.19, 0.25)
    env.ambient_light_energy = 0.35
    env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = env
    add_child(world_env)

    var floor_mat = _mat(Color(0.12, 0.105, 0.11))
    var wall_mat = _mat(Color(0.075, 0.065, 0.075))
    var rust_mat = _mat(Color(0.16, 0.045, 0.05))

    _box("Floor", Vector3(0, -0.25, 0), Vector3(24, 0.5, 34), floor_mat)
    _box("Ceiling", Vector3(0, 4.2, 0), Vector3(24, 0.35, 34), wall_mat)
    # North wall has a real doorway in the middle.
    _box("NorthWallLeft", Vector3(-6.5, 2, -17), Vector3(11, 4, 0.5), wall_mat)
    _box("NorthWallRight", Vector3(6.5, 2, -17), Vector3(11, 4, 0.5), wall_mat)
    _box("SouthWall", Vector3(0, 2, 17), Vector3(24, 4, 0.5), wall_mat)
    _box("WestWall", Vector3(-12, 2, 0), Vector3(0.5, 4, 34), wall_mat)
    _box("EastWall", Vector3(12, 2, 0), Vector3(0.5, 4, 34), wall_mat)

    # Offset partitions leave broad passages so the player and Bauer can navigate.
    _box("PartitionA1", Vector3(-5.5, 2, -8), Vector3(0.5, 4, 12), wall_mat)
    _box("PartitionA2", Vector3(-5.5, 2, 8), Vector3(0.5, 4, 5), wall_mat)
    _box("PartitionB1", Vector3(5.0, 2, -1), Vector3(0.5, 4, 12), wall_mat)
    _box("PartitionB2", Vector3(5.0, 2, 12), Vector3(0.5, 4, 5), wall_mat)
    _box("PartitionC", Vector3(0, 2, 4), Vector3(8, 4, 0.5), wall_mat)
    _box("PartitionD", Vector3(8.5, 2, -10), Vector3(7, 4, 0.5), wall_mat)
    _box("PartitionE", Vector3(-8.5, 2, 0), Vector3(7, 4, 0.5), wall_mat)

    for p in [Vector3(-7,3.8,-12), Vector3(7,3.8,-4), Vector3(-7,3.8,5), Vector3(7,3.8,13)]:
        var light = OmniLight3D.new()
        light.position = p
        light.light_color = Color(0.45, 0.12, 0.16)
        light.light_energy = 1.1
        light.omni_range = 8
        add_child(light)

    exit_door = _box("ExitDoor", Vector3(0, 1.5, -16.55), Vector3(2.5, 3, 0.3), rust_mat)
    var door_light = OmniLight3D.new()
    door_light.position = Vector3(0, 2.3, -15.2)
    door_light.light_color = Color(0.8, 0.03, 0.04)
    door_light.light_energy = 1.5
    door_light.omni_range = 5
    add_child(door_light)

    key_item = MeshInstance3D.new()
    var key_mesh = TorusMesh.new()
    key_mesh.inner_radius = 0.12
    key_mesh.outer_radius = 0.22
    key_item.mesh = key_mesh
    key_item.position = Vector3(8.5, 0.75, 11.5)
    key_item.material_override = _mat(Color(1.0, 0.72, 0.08), true)
    add_child(key_item)
    var key_light = OmniLight3D.new()
    key_light.position = key_item.position
    key_light.light_color = Color(1.0, 0.65, 0.1)
    key_light.light_energy = 1.7
    key_light.omni_range = 3
    add_child(key_light)

func _build_player():
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    player.position = Vector3(0, 0.2, 13)
    add_child(player)

func _build_boss():
    boss = CharacterBody3D.new()
    boss.name = "Bauer"
    boss.set_script(BossScript)
    boss.target = player
    boss.position = Vector3(-8, 0.1, -12)
    add_child(boss)

func _build_ui():
    var layer = CanvasLayer.new()
    add_child(layer)

    message_label = Label.new()
    message_label.position = Vector2(20, 18)
    message_label.size = Vector2(1100, 75)
    message_label.add_theme_font_size_override("font_size", 24)
    message_label.add_theme_color_override("font_color", Color(1, 0.83, 0.83))
    message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layer.add_child(message_label)

    var hint = Label.new()
    hint.text = "СЛЕВА — ДВИЖЕНИЕ   •   СПРАВА — ОБЗОР   •   WASD / SHIFT — ПК"
    hint.position = Vector2(20, 680)
    hint.size = Vector2(1100, 28)
    hint.add_theme_font_size_override("font_size", 16)
    hint.add_theme_color_override("font_color", Color(0.75, 0.68, 0.7))
    layer.add_child(hint)

    var touch = Control.new()
    touch.name = "TouchControls"
    touch.set_script(load("res://scripts/touch_controls.gd"))
    layer.add_child(touch)

func _process(delta):
    if game_over:
        return

    message_timer = maxf(0.0, message_timer - delta)

    if key_item and is_instance_valid(key_item):
        key_item.rotate_y(delta * 1.8)
        if player.global_position.distance_to(key_item.global_position) < 1.5:
            key_found = true
            key_item.queue_free()
            key_item = null
            _show_message("КЛЮЧ У ТЕБЯ. БЕГИ К КРАСНОЙ ДВЕРИ!")
            if exit_door and is_instance_valid(exit_door):
                exit_door.queue_free()
                exit_door = null

    if player.global_position.distance_to(Vector3(0, 0.2, -15.2)) < 1.8:
        if key_found:
            game_over = true
            _show_message("ТЫ СБЕЖАЛ ИЗ ГНИЛОГО РТА. ГЛАВА 1 ПРОЙДЕНА!")
            if boss:
                boss.active = false
        elif message_timer <= 0.0:
            _show_message("ДВЕРЬ ЗАПЕРТА. НАЙДИ ЗОЛОТОЙ КЛЮЧ.")
    if boss and player.global_position.distance_to(boss.global_position) < 1.25:
        game_over = true
        _show_message("БАУЭР ТЕБЯ НАШЁЛ. НАЖМИ RESTART, ЧТОБЫ ПОПРОБОВАТЬ СНОВА.")

func _show_message(t: String):
    if message_label:
        message_label.text = t
        message_timer = 3.0

func _box(n: String, pos: Vector3, size: Vector3, material: Material) -> StaticBody3D:
    var body = StaticBody3D.new()
    body.name = n
    body.position = pos
    var mesh = BoxMesh.new()
    mesh.size = size
    var visual = MeshInstance3D.new()
    visual.mesh = mesh
    visual.material_override = material
    body.add_child(visual)
    var shape = CollisionShape3D.new()
    var box_shape = BoxShape3D.new()
    box_shape.size = size
    shape.shape = box_shape
    body.add_child(shape)
    add_child(body)
    return body

func _mat(c: Color, glow := false) -> StandardMaterial3D:
    var m = StandardMaterial3D.new()
    m.albedo_color = c
    m.roughness = 0.9
    if glow:
        m.emission_enabled = true
        m.emission = c
        m.emission_energy_multiplier = 2.0
    return m
