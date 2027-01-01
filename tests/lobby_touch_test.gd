extends SceneTree

var failures := 0
var viewport: Viewport

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var lobby: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(lobby)
	for _frame in range(4): await physics_frame
	var selection := lobby.get_node("HUD/Overlay/CharacterSelection") as Control
	var name_input := selection.find_child("CharacterNameInput", true, false) as LineEdit
	var start_button := selection.find_child("StartGameButton", true, false) as Button
	_check(selection.visible and not (lobby.get_node("HUD/Overlay/Joystick") as Control).visible, "menu de personagem bloqueia controles antes do início")
	name_input.text = "TouchTest"
	start_button.pressed.emit()
	await physics_frame
	_check(selection.visible and not bool(lobby.get("_game_started")), "nome sem underline mantém o menu e bloqueia controles")
	name_input.text = "Touch_Test"
	start_button.pressed.emit()
	await physics_frame
	viewport = root.get_viewport()
	var joystick: Control = lobby.get_node("HUD/Overlay/Joystick")
	var player: CharacterBody3D = lobby.get_node("Player")
	var sprint_button: Button = lobby.get_node("HUD/Overlay/SprintButton")
	_check(not selection.visible and joystick.visible and sprint_button.visible, "início libera joystick e botão CORRER")
	var center: Vector2 = joystick.size * 0.5
	var radius: float = minf(joystick.size.x, joystick.size.y) * 0.38
	var canvas_transform: Transform2D = joystick.get_global_transform_with_canvas()
	var viewport_size: Vector2 = viewport.get_visible_rect().size
	var outside_joystick_position: Vector2 = canvas_transform * Vector2(joystick.size.x + 90.0, center.y)

	# Toque real roteado pelo Viewport; o arraste sai muito além do controle.
	var owner_down := _screen_touch(6, true, canvas_transform * Vector2(center.x + radius * 0.55, center.y))
	await _push(owner_down)
	var press_value: Vector2 = joystick.get("value")
	_check(press_value.x > 0.45 and press_value.x < 0.65, "toque no joystick convertido para coordenada local: %s" % str(press_value))
	var owner_drag := _screen_drag(6, outside_joystick_position, Vector2(120.0, 0.0))
	await _push(owner_drag)
	var drag_value: Vector2 = joystick.get("value")
	_check(drag_value.x > 0.95 and drag_value.y > -0.08 and drag_value.y < 0.08, "arraste fora do círculo segue capturado e limitado: %s" % str(drag_value))
	var outside_release := _screen_touch(6, false, outside_joystick_position)
	await _push(outside_release)
	_check((joystick.get("value") as Vector2).length() < 0.01, "soltar fora do controle zera o joystick")

	# Dedo secundário começa no joystick, mas não rouba o eixo nem aciona a câmera ao atravessar a tela.
	var primary := _screen_touch(7, true, canvas_transform * center)
	await _push(primary)
	var secondary := _screen_touch(8, true, canvas_transform * center)
	await _push(secondary)
	var yaw_before_secondary := float(player.get("_camera_yaw_target"))
	await _push(_screen_drag(8, Vector2(viewport_size.x * 0.88, viewport_size.y * 0.48), Vector2(viewport_size.x * 0.5, 0.0)))
	_check(absf(float(player.get("_camera_yaw_target")) - yaw_before_secondary) < 0.0001, "toque secundário iniciado no joystick não vira gesto de câmera")
	await _push(_screen_touch(7, false, canvas_transform * center))
	var owner_release_value: Vector2 = joystick.get("value")
	_check(owner_release_value.length() < 0.01, "soltura do dedo dono limpa o eixo mesmo com toque secundário ativo")
	await _push(_screen_drag(8, Vector2(viewport_size.x * 0.92, viewport_size.y * 0.48), Vector2(40.0, 0.0)))
	_check(absf(float(player.get("_camera_yaw_target")) - yaw_before_secondary) < 0.0001, "toque secundário capturado permanece bloqueado até soltar")
	await _push(_screen_touch(8, false, Vector2(viewport_size.x * 0.92, viewport_size.y * 0.48)))

	var directions := [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2(0.7, -0.7).normalized()]
	var direction_names := ["avanço", "recuo", "esquerda", "direita", "diagonal"]
	for index in directions.size():
		var direction: Vector2 = directions[index]
		var touch_index := 20 + index
		await _push(_screen_touch(touch_index, true, canvas_transform * center))
		await _push(_screen_drag(touch_index, canvas_transform * (center + direction * radius * 0.8), direction * radius * 0.8))
		var direction_value: Vector2 = joystick.get("value")
		_check(direction_value.dot(direction) > 0.7, "joystick reconhece " + direction_names[index])
		if index < 4:
			player.global_position = Vector3(0.0, 0.08, 10.0)
			player.rotation.y = 0.0
			player.set("_camera_yaw_target", 0.0)
			player.velocity = Vector3.ZERO
			for _frame in range(24): await physics_frame
			var displacement := player.global_position - Vector3(0.0, 0.08, 10.0)
			match direction_names[index]:
				"avanço": _check(displacement.z < -0.35, "joystick move para frente")
				"recuo": _check(displacement.z > 0.35, "joystick move para trás")
				"esquerda": _check(displacement.x < -0.35, "joystick move para esquerda")
				"direita": _check(displacement.x > 0.35, "joystick move para direita")
		await _push(_screen_touch(touch_index, false, canvas_transform * center))

	# Um gesto iniciado à direita controla a câmera; iniciado à esquerda, fora do joystick, não migra ao olhar.
	var old_yaw := float(player.get("_camera_yaw_target"))
	await _push(_screen_touch(40, true, Vector2(viewport_size.x * 0.8, viewport_size.y * 0.5)))
	await _push(_screen_drag(40, Vector2(viewport_size.x * 0.83, viewport_size.y * 0.47), Vector2(30.0, -18.0)))
	_check(absf(float(player.get("_camera_yaw_target")) - old_yaw) > 0.001, "arraste iniciado no lado direito altera o olhar horizontal")
	await _push(_screen_touch(40, false, Vector2(viewport_size.x * 0.83, viewport_size.y * 0.47)))
	old_yaw = float(player.get("_camera_yaw_target"))
	await _push(_screen_touch(41, true, Vector2(viewport_size.x * 0.28, viewport_size.y * 0.5)))
	await _push(_screen_drag(41, Vector2(viewport_size.x * 0.82, viewport_size.y * 0.5), Vector2(viewport_size.x * 0.54, 0.0)))
	_check(absf(float(player.get("_camera_yaw_target")) - old_yaw) < 0.0001, "arraste que começou à esquerda não vira olhar ao cruzar a tela")
	await _push(_screen_touch(41, false, Vector2(viewport_size.x * 0.82, viewport_size.y * 0.5)))

	# Perda de foco não deixa o personagem andando preso.
	await _push(_screen_touch(42, true, canvas_transform * center))
	joystick.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check((joystick.get("value") as Vector2).length() < 0.01, "perda de foco limpa o joystick")
	await _push(_screen_touch(42, false, canvas_transform * center))

	sprint_button.button_down.emit()
	_check(Input.is_action_pressed("sprint"), "botão CORRER pressiona ação sprint")
	sprint_button.button_up.emit()
	_check(not Input.is_action_pressed("sprint"), "botão CORRER libera ação sprint")
	_check(sprint_button.icon != null and sprint_button.text == "CORRER", "botão CORRER mantém ícone de corrida e rótulo")

	print("LOBBY_TOUCH_RESULT failures=%d" % failures)
	lobby.queue_free()
	await process_frame
	quit(1 if failures > 0 else 0)

func _screen_touch(index: int, pressed: bool, at: Vector2) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = at
	return event

func _screen_drag(index: int, at: Vector2, movement: Vector2) -> InputEventScreenDrag:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = at
	event.relative = movement
	return event

func _push(event: InputEvent) -> void:
	viewport.push_input(event)
	await process_frame

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)
