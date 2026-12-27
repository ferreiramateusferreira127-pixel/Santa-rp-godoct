extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var lobby: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(lobby)
	for _frame in range(4):
		await physics_frame

	var player: CharacterBody3D = lobby.get_node("Player")
	var avatar: Node3D = player.get_node("AvatarVisuals")
	_check(avatar.get_node_or_null("Torso/Shirt") is MeshInstance3D, "avatar tem corpo e roupa visíveis")
	_check(avatar.get_node_or_null("Head") is MeshInstance3D, "avatar tem cabeça visível")
	_check(avatar.get_node_or_null("LeftArm/SleeveAndArm") is MeshInstance3D, "avatar tem braço articulado")
	_check(avatar.get_node_or_null("LeftLeg/Jeans") is MeshInstance3D, "avatar tem perna articulada")
	var camera_arm: SpringArm3D = player.get_node("CameraPivot/CameraArm")
	var camera: Camera3D = camera_arm.get_node("PlayerCamera")
	_check(camera.current and camera_arm.spring_length >= 4.0, "câmera acompanha o avatar em terceira pessoa")
	_check(camera.global_position.distance_to(player.global_position) > 3.5, "câmera fica atrás do jogador, mostrando o corpo inteiro")
	_check(player.get_node_or_null("BodyCollision") is CollisionShape3D, "avatar mantém colisão para caminhar no cenário")

	print("LOBBY_CHARACTER_RESULT failures=%d" % failures)
	lobby.queue_free()
	await process_frame
	quit(1 if failures > 0 else 0)

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)
