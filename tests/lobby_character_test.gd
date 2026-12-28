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

	_check(skeleton != null and skeleton.get_bone_count() >= 30, "avatar masculino GLB preserva o rig humanoide completo")
	_check(avatar.find_children("*", "MeshInstance3D", true, false).size() > 0, "avatar masculino tem malha 3D texturizada")
	_check(avatar.scale.is_equal_approx(Vector3.ONE * 1.72), "escala do avatar acompanha a cápsula de colisão")
	_check(animation_player != null and animation_player.has_animation("walk"), "avatar contém animação de caminhada")
	_check(avatar.get_meta("profile_gender", "") == "Masculino" and avatar.get_meta("model_resource", "") == "res://assets/modelos/avatar_santa_rp_animated.glb" and avatar.get_node_or_null("ProfileSkin") == null and (player.get_node("CharacterName") as Label3D).text == "Teste_Santa", "seleção masculina usa o modelo original sem peças sobrepostas")
	if animation_player != null and animation_player.has_animation("walk"):
		var walk: Animation = animation_player.get_animation("walk")
		_check(walk.loop_mode == Animation.LOOP_LINEAR, "caminhada configurada para repetição contínua")
		_check(not animation_player.is_playing(), "avatar permanece em pose relaxada quando parado")

	_check(camera.current and camera_arm.spring_length >= 4.0, "câmera acompanha o avatar em terceira pessoa")
	_check(camera.global_position.distance_to(player.global_position) > 3.5, "câmera fica atrás do jogador")
	var model_forward := (avatar.global_transform.basis * Vector3.RIGHT).normalized()
	var movement_forward := -player.global_transform.basis.z.normalized()
	_check(model_forward.dot(movement_forward) > 0.95, "rosto masculino aponta para a direção de avanço, não para a câmera")
	var horizontal_camera_offset := camera.global_position - player.global_position
	horizontal_camera_offset.y = 0.0
	_check(horizontal_camera_offset.dot(movement_forward) < -0.5, "câmera fica atrás do avatar no sentido de avanço")
	_check(player.get_node_or_null("BodyCollision") is CollisionShape3D, "avatar mantém colisão para caminhar no cenário")

	player.call("set_character_profile", "Teste_Santa", "Feminino")
	await physics_frame
	avatar = player.get_node("AvatarVisuals") as Node3D
	skeleton = avatar.find_child("Skeleton3D", true, false) as Skeleton3D
	animation_player = avatar.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var female_meshes := avatar.find_children("*", "MeshInstance3D", true, false)
	_check(avatar.get_meta("profile_gender", "") == "Feminino" and avatar.get_meta("model_resource", "") == "res://assets/modelos/avatar_feminino_santa_rp.glb", "gênero feminino troca para o GLB feminino separado")
	_check(skeleton != null and skeleton.find_bone("LeftUpperLeg") >= 0 and skeleton.find_bone("RightUpperArm") >= 0 and skeleton.find_bone("Spine") >= 0, "modelo feminino tem rig próprio compatível com as poses humanas")
	_check(avatar.scale.is_equal_approx(Vector3.ONE * (1.72 / 1.68)) and female_meshes.size() == 1 and avatar.get_node_or_null("ProfileSkin") == null, "modelo feminino mantém altura compatível e não sobrepõe roupa/acessórios ao avatar masculino")
	_check(animation_player != null and animation_player.has_animation("idle-subtle") and animation_player.current_animation == "idle-subtle" and animation_player.is_playing(), "personagem feminina usa animação contínua de repouso")
	var female_forward := (avatar.global_transform.basis * Vector3.BACK).normalized()
	_check(female_forward.dot(-player.global_transform.basis.z.normalized()) > 0.95, "rosto feminino fica voltado para o mesmo sentido do avanço")
	var avatar_count := 0
	for child in player.get_children():
		if child.name == "AvatarVisuals":
			avatar_count += 1
	_check(avatar_count == 1, "troca de gênero mantém um único modelo de avatar no jogador")

	if animation_player != null and animation_player.has_animation("walk"):
		joystick.set("value", Vector2(0.0, -1.0))
		for _frame in range(12):
			await physics_frame
		_check(animation_player.is_playing() and animation_player.current_animation == "walk", "joystick inicia a animação de caminhada")
		joystick.set("value", Vector2.ZERO)
		for _frame in range(3):
			await physics_frame
		_check(animation_player.is_playing() and animation_player.current_animation == "idle-subtle", "soltar o joystick retorna à animação natural de repouso")

	player.call("set_character_profile", "Teste_Santa", "Masculino")
	await physics_frame
	var restored_avatar := player.get_node("AvatarVisuals") as Node3D
	avatar_count = 0
	for child in player.get_children():
		if child.name == "AvatarVisuals":
			avatar_count += 1
	_check(avatar_count == 1 and restored_avatar.get_meta("profile_gender", "") == "Masculino", "retorno ao masculino substitui o modelo feminino sem duplicação")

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
