extends Control

var player: Node
var move_touch := -1
var look_touch := -1
var move_origin := Vector2.ZERO
var move_vector := Vector2.ZERO
var last_look := Vector2.ZERO

func _ready():
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    await get_tree().process_frame
    player = get_tree().current_scene.get_node_or_null("Player")

func _input(event):
    if event is InputEventScreenTouch:
        if event.pressed:
            if event.position.x < get_viewport_rect().size.x * 0.48 and move_touch == -1:
                move_touch = event.index
                move_origin = event.position
            elif event.position.x >= get_viewport_rect().size.x * 0.48 and look_touch == -1:
                look_touch = event.index
                last_look = event.position
        else:
            if event.index == move_touch:
                move_touch = -1
                move_vector = Vector2.ZERO
                _send_move()
            if event.index == look_touch:
                look_touch = -1
    elif event is InputEventScreenDrag:
        if event.index == move_touch:
            move_vector = ((event.position - move_origin) / 65.0).limit_length(1.0)
            _send_move()
        elif event.index == look_touch:
            var delta = event.position - last_look
            last_look = event.position
            _send_look(delta)

func _send_move():
    if player == null:
        player = get_tree().current_scene.get_node_or_null("Player")
    if player:
        player.touch_move = move_vector

func _send_look(v: Vector2):
    if player == null:
        player = get_tree().current_scene.get_node_or_null("Player")
    if player:
        player.touch_look = v
