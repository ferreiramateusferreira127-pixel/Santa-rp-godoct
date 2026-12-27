extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var lobby: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(lobby)
	for _frame in range(4): await physics_frame
	var joystick: Control = lobby.get_node("HUD/Overlay/Joystick")
	var player: CharacterBody3D = lobby.get_node("Player")
	var camera_pivot: Node3D = player.get_node("CameraPivot")
	var sprint_button: Button = lobby.get_node("HUD/Overlay/SprintButton")
	var center: Vector2 = joystick.size * 0.5
	var radius: float = minf(joystick.size.x, joystick.size.y) * 0.38
	var canvas_transform: Transform2D = joystick.get_global_transform_with_canvas()

	var touch := InputEventScreenTouch.new()
	touch.index = 6
	touch.pressed = true
	touch.position = canvas_transform * Vector2(center.x + radius * 0.55, center.y)
	joystick.call("_gui_input", touch)
	var press_value: Vector2 = joystick.get("value")
	_check(press_value.x > 0.45 and press_value.x < 0.65, "toque no joystick convertido para coordenada local: %s" % str(press_value))

	var drag := InputEventScreenDrag.new()
	drag.index = 6
	drag.position = canvas_transform * Vector2(center.x + radius * 1.5, center.y)
	joystick.call("_gui_input", drag)
	var drag_value: Vector2 = joystick.get("value")
	_check(drag_value.x > 0.95, "arraste do joystick limitado ao raio: %s" % str(drag_value))

	var release := InputEventScreenTouch.new()
	release.index = 6
	release.pressed = false
	joystick.call("_gui_input", release)
	_check((joystick.get("value") as Vector2).length() < 0.01, "soltar toque zera o joystick")

	var directions := [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	var direction_names := ["avanço", "recuo", "esquerda", "direita"]
	for index in directions.size():
		var direction: Vector2 = directions[index]
		var direction_touch := InputEventScreenTouch.new()
		direction_touch.index = 10 + index
		direction_touch.pressed = true
		direction_touch.position = canvas_transform * center
		joystick.call("_gui_input", direction_touch)
		var direction_drag := InputEventScreenDrag.new()
		direction_drag.index = direction_touch.index
		direction_drag.position = canvas_transform * (center + direction * radius * 0.8)
		joystick.call("_gui_input", direction_drag)
		var direction_value: Vector2 = joystick.get("value")
		_check(direction_value.dot(direction) > 0.7, "joystick reconhece " + direction_names[index])
		player.global_position = Vector3(0.0, 0.08, 10.0)
		player.rotation.y = 0.0
		player.velocity = Vector3.ZERO
		for _frame in range(12): await physics_frame
		var displacement := player.global_position - Vector3(0.0, 0.08, 10.0)
		match direction_names[index]:
			"avanço":
				_check(displacement.z < -0.35, "joystick move para frente")
			"recuo":
				_check(displacement.z > 0.35, "joystick move para trás")
			"esquerda":
				_check(displacement.x < -0.35, "joystick move para esquerda")
			"direita":
				_check(displacement.x > 0.35, "joystick move para direita")
		var direction_release := InputEventScreenTouch.new()
		direction_release.index = direction_touch.index
		direction_release.pressed = false
		joystick.call("_gui_input", direction_release)

	var old_yaw := player.rotation.y
	var look := InputEventScreenDrag.new()
	look.position = Vector2(0.8 * root.get_viewport().get_visible_rect().size.x, 240.0)
	look.relative = Vector2(20.0, -10.0)
	player.call("_unhandled_input", look)
	_check(absf(player.rotation.y - old_yaw) > 0.001, "arraste no lado direito altera o olhar horizontal")

	sprint_button.button_down.emit()
	_check(Input.is_action_pressed("sprint"), "botão CORRER pressiona ação sprint")
	sprint_button.button_up.emit()
	_check(not Input.is_action_pressed("sprint"), "botão CORRER libera ação sprint")
	_check(sprint_button.icon != null and sprint_button.text == "CORRER", "botão CORRER mostra ícone e rótulo")

	print("LOBBY_TOUCH_RESULT failures=%d" % failures)
	lobby.queue_free()
	await process_frame
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)
