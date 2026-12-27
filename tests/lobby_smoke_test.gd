extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var lobby: Node = packed.instantiate()
	root.add_child(lobby)
	for _frame in range(4):
		await physics_frame

	var player := lobby.get_node_or_null("Player") as CharacterBody3D
	var joystick := lobby.get_node_or_null("HUD/Overlay/Joystick") as Control
	var camera := lobby.get_node_or_null("Player/CameraPivot/CameraArm/PlayerCamera") as Camera3D
	var restaurant := lobby.get_node_or_null("BurgerPizRestaurant") as Node3D
	var store := lobby.get_node_or_null("ModasSantaAurora") as Node3D
	var armory := lobby.get_node_or_null("ArmariaSantaAurora") as Node3D
	var market := lobby.get_node_or_null("MercadoSantaAurora") as Node3D
	var pharmacy := lobby.get_node_or_null("FarmaciaSantaAurora") as Node3D
	var workshop := lobby.get_node_or_null("OficinaSantaAurora") as Node3D
	_check(player != null and camera != null and camera.current, "jogador e câmera carregados")
	_check(lobby.get_node_or_null("Player/AvatarVisuals/Armature/Skeleton3D") is Skeleton3D, "avatar realista GLB importado com esqueleto")
	_check(lobby.get_node_or_null("Player/CameraPivot/CameraArm") is SpringArm3D, "câmera de terceira pessoa com proteção contra paredes")
	_check(joystick != null and lobby.get_node_or_null("HUD/Overlay/SprintButton") != null, "joystick e botão CORRER disponíveis")
	_check(restaurant != null and store != null, "lanchonete e boutique carregadas")
	_check(armory != null and market != null and pharmacy != null and workshop != null, "loja de armas, mercado, farmácia e oficina aparecem na cidade")
	var decorative_buildings_are_static := true
	for building in [armory, market, pharmacy, workshop]:
		if building == null or building.get_node_or_null("DecorativeBuildingCollision") is not StaticBody3D or building.get_node_or_null("StoreName") is not Label3D:
			decorative_buildings_are_static = false
	_check(decorative_buildings_are_static, "novos estabelecimentos são fachadas estáticas, sem interação")
	_check(lobby.get_node_or_null("RestaurantCollision") != null and lobby.get_node_or_null("ModasSantaAurora/BoutiqueCollision") is StaticBody3D, "lanchonete mantém colisão e boutique tem colisão estrutural")
	_check(lobby.get_node_or_null("RestaurantInteriorLight") != null and lobby.get_node_or_null("StoreInteriorLight") != null, "iluminação interna presente")
	var store_floor := lobby.get_node_or_null("ModasSantaAurora/StoreFloor") as MeshInstance3D
	var store_floor_mesh := store_floor.mesh as BoxMesh if store_floor != null else null
	_check(store != null and store.name == "ModasSantaAurora", "loja antiga substituída por uma boutique diferente")
	_check(store_floor_mesh != null and store_floor_mesh.size.x >= 22.0 and store_floor_mesh.size.z >= 14.0, "boutique nova tem piso amplo de 22 × 14 m")
	_check(lobby.get_node_or_null("ModasSantaAurora/StoreName") is Label3D and lobby.get_node_or_null("ModasSantaAurora/Garment_1_6") is MeshInstance3D, "fachada identificada e interior com roupas 3D")
	if player == null:
		lobby.queue_free()
		await process_frame
		quit(1)
		return

	var source_meshes := restaurant.find_children("*", "MeshInstance3D", true, false)
	var visible_meshes := 0
	var visible_vegetation := 0
	for item in source_meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance.visible:
			visible_meshes += 1
			var lower_name := mesh_instance.name.to_lower()
			if lower_name.contains("tree") or lower_name.contains("foliage") or lower_name.begins_with("plants_"):
				visible_vegetation += 1
	_check(visible_meshes > 400 and visible_meshes < source_meshes.size(), "cenário próximo mais completo (%d/%d meshes visíveis)" % [visible_meshes, source_meshes.size()])
	_check(visible_vegetation > 40, "árvores e plantas do GLB voltaram ao lobby (%d meshes)" % visible_vegetation)

	# Movimento básico a partir do spawn.
	var start_z := player.global_position.z
	Input.action_press("move_forward")
	for _frame in range(18):
		await physics_frame
	Input.action_release("move_forward")
	var walk := start_z - player.global_position.z
	_check(walk > 0.45, "WASD move o jogador (%.2f m)" % walk)
	var start_x := player.global_position.x
	joystick.set("value", Vector2(1.0, 0.0))
	for _frame in range(18):
		await physics_frame
	joystick.set("value", Vector2.ZERO)
	_check(player.global_position.x - start_x > 0.45, "joystick move o jogador")
	Input.action_press("move_forward")
	Input.action_press("sprint")
	for _frame in range(18):
		await physics_frame
	Input.action_release("move_forward")
	Input.action_release("sprint")
	_check(start_z - player.global_position.z > walk * 1.12, "sprint mais rápido que caminhada")

	# Fachada da lanchonete bloqueia fora da porta.
	var wall_z := await _walk_north(player, Vector3(-24.5, 0.08, -9.5), 40)
	_check(wall_z > -13.2, "fachada da lanchonete bloqueia fora da porta (z=%.2f)" % wall_z)
	var door_z := await _walk_north(player, Vector3(-19.5, 0.08, -9.5), 100)
	_check(door_z < -15.5, "jogador entra na lanchonete pela porta (z=%.2f)" % door_z)
	# Dentro, a parede lateral continua sólida.
	player.global_position = Vector3(-19.5, 0.08, -30.0)
	player.velocity = Vector3.ZERO
	for _frame in range(4):
		await physics_frame
	var inside_y := player.global_position.y
	player.rotation.y = -PI * 0.5
	Input.action_press("move_forward")
	for _frame in range(400):
		await physics_frame
	Input.action_release("move_forward")
	_check(player.global_position.z > -42.9, "mobiliário/parede interna bloqueia o avanço (z=%.2f)" % player.global_position.z)
	_check(absf(inside_y - player.global_position.y) < 0.2, "piso interno da lanchonete estável (y=%.2f)" % player.global_position.y)

	# Loja de roupas.
	var store_wall := await _walk_north(player, Vector3(14.5, 0.08, -9.3), 50)
	_check(store_wall > -12.7, "vitrine da boutique bloqueia fora da entrada (z=%.2f)" % store_wall)
	var store_door := await _walk_north(player, Vector3(21.0, 0.08, -9.3), 90)
	_check(store_door < -16.0, "jogador atravessa a entrada aberta e entra na boutique (z=%.2f)" % store_door)

	# Banco: parado antes do assento, alinhado ao chão.
	var bench_z := await _walk_north(player, Vector3(-8.0, 0.08, 12.6), 60)
	_check(bench_z > 10.85 and bench_z < 11.6, "banco bloqueia e não é atravessado (z=%.2f)" % bench_z)
	var bench := lobby.get_node_or_null("PlazaBenchWest") as Node3D
	var bench_body := lobby.get_node_or_null("PlazaBenchWestCollision") as Node3D
	if bench != null and bench_body != null:
		_check(absf(bench.global_position.x + 8.0) < 0.2 and absf(bench.global_position.z - 10.5) < 0.2, "banco centralizado na posição prevista")
		var seat_slats := bench.find_children("SeatSlat_*", "MeshInstance3D", true, false)
		var back_slats := bench.find_children("BackSlat_*", "MeshInstance3D", true, false)
		var front_legs := bench.find_children("FrontLeg_*", "MeshInstance3D", true, false)
		_check(seat_slats.size() == 4 and back_slats.size() == 3 and front_legs.size() == 2, "banco tem assento, encosto e armação montados")
		var legs_reach_ground := front_legs.size() == 2
		for leg in front_legs:
			var leg_mesh := (leg as MeshInstance3D).mesh as BoxMesh
			if leg_mesh == null or absf((leg as MeshInstance3D).global_position.y - leg_mesh.size.y * 0.5) > 0.01:
				legs_reach_ground = false
		_check(legs_reach_ground, "pés do banco apoiados no chão")

	# Postes verticais e sem rotação inclinada.
	var upright := true
	for lamp in lobby.find_children("Streetlight_*", "Node3D", false, false):
		var basis := (lamp as Node3D).global_transform.basis
		if absf(basis.y.dot(Vector3.UP) - 1.0) > 0.001:
			upright = false
	_check(upright, "postes retos (sem inclinação)")

	print("LOBBY_SMOKE_RESULT failures=%d visible_restaurant_meshes=%d/%d" % [failures, visible_meshes, source_meshes.size()])
	lobby.queue_free()
	await process_frame
	quit(1 if failures > 0 else 0)

func _walk_north(player: CharacterBody3D, at: Vector3, frames: int, yaw: float = 0.0) -> float:
	player.global_position = at
	player.rotation.y = yaw
	player.velocity = Vector3.ZERO
	for _frame in range(3):
		await physics_frame
	Input.action_press("move_forward")
	for _frame in range(frames):
		await physics_frame
	Input.action_release("move_forward")
	return player.global_position.z

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		print("FAIL: ", message)
