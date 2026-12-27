extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var lobby: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(lobby)
	for _frame in range(4):
		await physics_frame

	var selection := lobby.get_node("HUD/Overlay/CharacterSelection") as Control
	var name_input := selection.find_child("CharacterNameInput", true, false) as LineEdit
	var start_button := selection.find_child("StartGameButton", true, false) as Button
	_check(selection.visible, "tela inicial permite definir nome e personagem antes de jogar")
	name_input.text = "Teste"
	start_button.pressed.emit()
	await physics_frame
	_check(selection.visible and not bool(lobby.get("_game_started")), "nome de apenas uma palavra não inicia a partida")
	name_input.text = "Teste_Santa"
	start_button.pressed.emit()
	await physics_frame
	var player: CharacterBody3D = lobby.get_node("Player")
	var avatar: Node3D = player.get_node("AvatarVisuals")
	var skeleton := avatar.find_child("Skeleton3D", true, false) as Skeleton3D
	var animation_player := avatar.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var joystick: Control = lobby.get_node("HUD/Overlay/Joystick")
	var camera_arm: SpringArm3D = player.get_node("CameraPivot/CameraArm")
	var camera: Camera3D = camera_arm.get_node("PlayerCamera")

	_check(skeleton != null and skeleton.get_bone_count() >= 30, "avatar GLB importado com rig humanoide completo")
	_check(avatar.find_children("*", "MeshInstance3D", true, false).size() > 0, "avatar tem malha 3D texturizada")
	_check(avatar.scale.is_equal_approx(Vector3.ONE * 1.72), "escala do avatar acompanha a cápsula de colisão")
	_check(animation_player != null and animation_player.has_animation("walk"), "avatar contém animação de caminhada")
	var male_skin := avatar.get_node_or_null("ProfileSkin") as Node3D
	_check(male_skin != null and bool(male_skin.get_meta("uses_base_avatar_outfit", false)) and male_skin.get_child_count() == 0 and (player.get_node("CharacterName") as Label3D).text == "Teste_Santa", "seleção masculina preserva o avatar texturizado original sem peças sobrepostas")
	if animation_player != null and animation_player.has_animation("walk"):
		var walk: Animation = animation_player.get_animation("walk")
		_check(walk.loop_mode == Animation.LOOP_LINEAR, "caminhada configurada para repetição contínua")
		_check(not animation_player.is_playing(), "avatar permanece em pose relaxada quando parado")

	_check(camera.current and camera_arm.spring_length >= 4.0, "câmera acompanha o avatar em terceira pessoa")
	_check(camera.global_position.distance_to(player.global_position) > 3.5, "câmera fica atrás do jogador")
	_check(player.get_node_or_null("BodyCollision") is CollisionShape3D, "avatar mantém colisão para caminhar no cenário")

	if animation_player != null and animation_player.has_animation("walk"):
		joystick.set("value", Vector2(0.0, -1.0))
		for _frame in range(12):
			await physics_frame
		_check(animation_player.is_playing() and animation_player.current_animation == "walk", "joystick inicia a animação de caminhada")
		joystick.set("value", Vector2.ZERO)
		for _frame in range(3):
			await physics_frame
		_check(not animation_player.is_playing(), "soltar o joystick pausa a caminhada na pose de repouso")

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
