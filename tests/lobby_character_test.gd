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

	_check(skeleton != null and skeleton.get_bone_count() >= 70 and skeleton.find_bone("LeftUpLeg_063") >= 0, "avatar masculino usa o rig humanoide completo do arquivo enviado")
	_check(avatar.find_children("*", "MeshInstance3D", true, false).size() >= 8, "avatar masculino preserva as malhas e roupas originais do GLB")
	_check(avatar.scale.is_equal_approx(Vector3.ONE * (1.72 / 1.815)), "avatar masculino calibrado para cerca de 1,72 m, sem ficar gigante")
	_check(animation_player == null and bool(avatar.get_meta("procedural_walk", false)) and String(player.get("_avatar_walk_animation_name")).is_empty(), "modelo masculino em T-pose recebe caminhada procedural em vez de ficar estático")
	_check(avatar.get_meta("profile_gender", "") == "Masculino" and avatar.get_meta("model_resource", "") == "res://assets/modelos/avatar_masculino_usuario.glb" and (player.get_node("CharacterName") as Label3D).text == "Teste_Santa", "seleção masculina carrega o GLB enviado sem peças falsas sobrepostas")
	_check(_male_arms_are_relaxed_down(skeleton), "os dois braços do jogador masculino ficam baixos e relaxados em repouso")

	_check(camera.current and camera_arm.spring_length >= 2.6 and camera_arm.spring_length <= 3.0, "câmera acompanha o avatar em terceira pessoa a uma distância próxima estilo Rio Rise")
	_check(camera.global_position.distance_to(player.global_position) > 2.5 and camera.global_position.distance_to(player.global_position) < 3.7, "câmera fica próxima e atrás do jogador")
	var model_forward := (avatar.global_transform.basis * Vector3.BACK).normalized()
	var movement_forward := -player.global_transform.basis.z.normalized()
	_check(model_forward.dot(movement_forward) > 0.95, "rosto masculino aponta para a mesma direção em que o jogador avança")
	var horizontal_camera_offset := camera.global_position - player.global_position
	horizontal_camera_offset.y = 0.0
	_check(horizontal_camera_offset.dot(movement_forward) < -0.5, "câmera fica atrás do avatar no sentido de avanço")
	_check(player.get_node_or_null("BodyCollision") is CollisionShape3D, "avatar mantém colisão para caminhar no cenário")

	var left_thigh := skeleton.find_bone("LeftUpLeg_063")
	var male_idle_thigh: Quaternion = skeleton.get_bone_pose_rotation(left_thigh)
	joystick.set("value", Vector2(0.0, -1.0))
	for _frame in range(30):
		await physics_frame
	var male_walking_thigh: Quaternion = skeleton.get_bone_pose_rotation(left_thigh)
	_check(float(player.get("_movement_animation_phase")) > 0.0 and not male_walking_thigh.is_equal_approx(male_idle_thigh), "joystick movimenta as pernas do avatar masculino em marcha alternada")
	var male_walk_forward := (avatar.global_transform.basis * Vector3.BACK).normalized()
	var male_velocity_forward := Vector3(player.velocity.x, 0.0, player.velocity.z).normalized()
	_check(male_walk_forward.dot(male_velocity_forward) > 0.94, "avatar masculino vira gradualmente para a direção real da caminhada")
	_check(avatar.position.length() > 0.0005, "caminhada masculina inclui balanço corporal suave além da rotação das pernas")
	joystick.set("value", Vector2.ZERO)
	for _frame in range(20):
		await physics_frame
	_check(skeleton.get_bone_pose_rotation(left_thigh).is_equal_approx(male_idle_thigh), "parar o joystick devolve o avatar masculino à pose de repouso")
	_check(_male_arms_are_relaxed_down(skeleton), "depois da caminhada, os dois braços masculinos voltam a ficar baixos")

	player.call("set_character_profile", "Teste_Santa", "Feminino")
	await physics_frame
	avatar = player.get_node("AvatarVisuals") as Node3D
	skeleton = avatar.find_child("Skeleton3D", true, false) as Skeleton3D
	animation_player = avatar.find_child("AnimationPlayer", true, false) as AnimationPlayer
	var female_meshes := avatar.find_children("*", "MeshInstance3D", true, false)
	var female_walk_name := String(player.get("_avatar_walk_animation_name"))
	_check(avatar.get_meta("profile_gender", "") == "Feminino" and avatar.get_meta("model_resource", "") == "res://assets/modelos/avatar_feminino_usuario.glb", "gênero feminino carrega o GLB enviado pela pessoa")
	_check(skeleton != null and skeleton.get_bone_count() == 25 and skeleton.find_bone("LeftUpLeg_01") >= 0 and skeleton.find_bone("RightArm_017") >= 0 and skeleton.find_bone("Spine01_010") >= 0, "modelo feminino mantém rig próprio compatível com as poses humanas")
	_check(avatar.scale.is_equal_approx(Vector3.ONE * (1.72 / 1.59)) and female_meshes.size() == 1, "modelo feminino calibrado para cerca de 1,72 m, com corpo e roupa do GLB sem sobreposição")
	_check(animation_player != null and female_walk_name.to_lower().contains("walk") and animation_player.get_animation(female_walk_name).loop_mode == Animation.LOOP_LINEAR and (not animation_player.is_playing() or animation_player.current_animation != female_walk_name), "modelo feminino preserva a caminhada importada e permanece em repouso quando parado")
	var female_forward := (avatar.global_transform.basis * Vector3.BACK).normalized()
	_check(female_forward.dot(-player.global_transform.basis.z.normalized()) > 0.95, "rosto feminino fica voltado para o mesmo sentido do avanço")
	var avatar_count := 0
	for child in player.get_children():
		if child.name == "AvatarVisuals":
			avatar_count += 1
	_check(avatar_count == 1, "troca de gênero mantém um único modelo de avatar no jogador")

	var female_idle_leg := skeleton.get_bone_pose_rotation(skeleton.find_bone("LeftUpLeg_01"))
	joystick.set("value", Vector2(0.0, -1.0))
	for _frame in range(30):
		await physics_frame
	_check(animation_player.is_playing() and animation_player.current_animation == female_walk_name, "joystick toca a animação de caminhada incluída no GLB feminino")
	_check(animation_player.speed_scale >= 0.48 and animation_player.speed_scale <= 1.4, "cadência feminina acompanha a velocidade de deslocamento sem aceleração fixa")
	var female_walk_forward := (avatar.global_transform.basis * Vector3.BACK).normalized()
	var female_velocity_forward := Vector3(player.velocity.x, 0.0, player.velocity.z).normalized()
	_check(female_walk_forward.dot(female_velocity_forward) > 0.94 and avatar.position.length() > 0.0005, "skin feminina também acompanha a direção e o balanço suave do movimento")
	joystick.set("value", Vector2.ZERO)
	for _frame in range(20):
		await physics_frame
	_check((not animation_player.is_playing() or animation_player.current_animation != female_walk_name) and skeleton.get_bone_pose_rotation(skeleton.find_bone("LeftUpLeg_01")).is_equal_approx(female_idle_leg), "soltar o joystick retorna à pose feminina natural de repouso")

	player.call("set_character_profile", "Teste_Santa", "Masculino")
	await physics_frame
	var restored_avatar := player.get_node("AvatarVisuals") as Node3D
	avatar_count = 0
	for child in player.get_children():
		if child.name == "AvatarVisuals":
			avatar_count += 1
	_check(avatar_count == 1 and restored_avatar.get_meta("model_resource", "") == "res://assets/modelos/avatar_masculino_usuario.glb", "retorno ao masculino substitui o modelo feminino sem duplicação")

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

func _male_arms_are_relaxed_down(skeleton: Skeleton3D) -> bool:
	if skeleton == null:
		return false
	for bones in [["LeftArm_013", "LeftForeArm_014"], ["RightArm_039", "RightForeArm_040"]]:
		var shoulder := skeleton.find_bone(bones[0])
		var elbow := skeleton.find_bone(bones[1])
		if shoulder < 0 or elbow < 0:
			return false
		var arm_direction := (skeleton.get_bone_global_pose(elbow).origin - skeleton.get_bone_global_pose(shoulder).origin).normalized()
		if arm_direction.y >= -0.15:
			return false
	return true
