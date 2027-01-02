extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var packed: PackedScene = load("res://scenes/main.tscn")
	var lobby: Node = packed.instantiate()
	lobby.set("_profile_save_path", "user://santa_rp_smoke_test.cfg")
	root.add_child(lobby)
	for _frame in range(4):
		await physics_frame

	var player := lobby.get_node_or_null("Player") as CharacterBody3D
	var selection := lobby.get_node_or_null("HUD/Overlay/CharacterSelection") as Control
	var economy_panel := lobby.get_node_or_null("HUD/Overlay/EconomyPanel") as PanelContainer
	var shopping_button := lobby.get_node_or_null("HUD/Overlay/ShoppingButton") as Button
	var shopping_panel := lobby.get_node_or_null("HUD/Overlay/ShoppingPanel") as PanelContainer
	var name_input := selection.find_child("CharacterNameInput", true, false) as LineEdit
	var female_option := selection.find_child("GenderOptionFeminino", true, false) as Button
	var joystick := lobby.get_node_or_null("HUD/Overlay/Joystick") as Control
	var camera := lobby.get_node_or_null("Player/CameraPivot/CameraArm/PlayerCamera") as Camera3D
	var camera_arm := lobby.get_node_or_null("Player/CameraPivot/CameraArm") as SpringArm3D
	var restaurant := lobby.get_node_or_null("BurgerPizRestaurant") as Node3D
	var store := lobby.get_node_or_null("ModasSantaAurora") as Node3D
	var armory := lobby.get_node_or_null("ArmariaSantaAurora") as Node3D
	var market := lobby.get_node_or_null("MercadoSantaAurora") as Node3D
	var pharmacy := lobby.get_node_or_null("FarmaciaSantaAurora") as Node3D
	var workshop := lobby.get_node_or_null("OficinaSantaAurora") as Node3D
	var fountain := lobby.get_node_or_null("PracaCentralFountain") as Node3D
	var playground := lobby.get_node_or_null("SantaAuroraPlayground") as Node3D
	var money_board := lobby.get_node_or_null("RankingMoneyBoard") as Node3D
	var level_board := lobby.get_node_or_null("RankingLevelBoard") as Node3D
	var hotel := lobby.get_node_or_null("HotelSantaAurora") as Node3D
	var receptionist := lobby.get_node_or_null("HotelSantaAurora/HotelReceptionist") as Area3D
	_check(selection != null and selection.visible and not joystick.visible and bool(player.get("_interaction_locked")), "tela inicial aparece e mantém o jogador bloqueado até escolher")
	if name_input != null and female_option != null:
		name_input.text = "Mateus"
		female_option.button_pressed = true
		lobby.call("_start_game_from_selection")
		_check(selection.visible and not bool(lobby.get("_game_started")) and not String((lobby.get("_selection_feedback") as Label).text).is_empty(), "nome com apenas um segmento é recusado antes de JOGAR")
		name_input.text = "Mateus_Tavares"
		lobby.call("_start_game_from_selection")
		await physics_frame
		var female_visuals := player.get_node_or_null("AvatarVisuals") as Node3D if player != null else null
		var female_skeleton := female_visuals.find_child("Skeleton3D", true, false) as Skeleton3D if female_visuals != null else null
		var female_animation := female_visuals.find_child("AnimationPlayer", true, false) as AnimationPlayer if female_visuals != null else null
		var female_walk_name := String(player.get("_avatar_walk_animation_name")) if player != null else ""
		var female_meshes := female_visuals.find_children("*", "MeshInstance3D", true, false) if female_visuals != null else []
		_check(selection != null and not selection.visible and joystick != null and joystick.visible and (lobby.get_node("HUD/Overlay/SprintButton") as Button).visible, "JOGAR libera o HUD e os controles de movimento")
		var money_hud := economy_panel.find_child("MoneyValue", true, false) as Label if economy_panel != null else null
		var level_hud := economy_panel.find_child("LevelValue", true, false) as Label if economy_panel != null else null
		var experience_hud := economy_panel.find_child("ExperienceValue", true, false) as Label if economy_panel != null else null
		var experience_bar := economy_panel.find_child("ExperienceBar", true, false) as ProgressBar if economy_panel != null else null
		_check(economy_panel != null and economy_panel.visible and money_hud != null and money_hud.text == "R$ 1.000" and level_hud != null and level_hud.text == "LEVEL 1" and experience_hud != null and experience_hud.text.contains("0 / 100 XP") and experience_bar != null, "HUD no alto à esquerda mostra dinheiro, level e progresso de XP")
		_check(female_visuals != null and female_visuals.get_meta("profile_gender", "") == "Feminino" and female_visuals.get_meta("model_resource", "") == "res://assets/modelos/avatar_feminino_usuario.glb", "seleção feminina carrega o arquivo enviado, sem acessórios sobre o avatar masculino")
		_check(female_skeleton != null and female_skeleton.get_bone_count() == 25 and female_skeleton.find_bone("LeftUpLeg_01") >= 0 and female_skeleton.find_bone("RightArm_017") >= 0 and female_meshes.size() == 1, "modelo feminino tem corpo/rig independentes e malha sem sobreposição")
		_check(female_animation != null and female_walk_name.to_lower().contains("walk") and female_animation.has_animation(female_walk_name) and not female_animation.is_playing(), "modelo feminino mantém a caminhada embutida e repousa naturalmente sem andar parado")
		_check(player != null and String(player.get("_profile_name")) == "Mateus_Tavares" and String(player.get("_profile_gender")) == "Feminino" and (player.get_node("CharacterName") as Label3D).text == "Mateus_Tavares", "nome e gênero selecionados são aplicados ao personagem")
		_check(player != null and camera != null and camera.current, "jogador e câmera carregados")
		_check(female_skeleton != null, "avatar feminino importado com esqueleto humano independente")
		_check(camera_arm != null and camera_arm.spring_length >= 2.6 and camera_arm.spring_length <= 3.0, "câmera central próxima em terceira pessoa com proteção contra paredes")
	_check(joystick != null and lobby.get_node_or_null("HUD/Overlay/SprintButton") != null, "joystick e botão CORRER disponíveis")
	var context_button := lobby.get_node_or_null("HUD/Overlay/ContextInteractionButton") as Button
	_check(context_button != null and lobby.get_node_or_null("HUD/Overlay/HotelDialoguePanel") is PanelContainer, "HUD contextual e painel de diálogo criados")
	_check(restaurant != null and store != null, "lanchonete e boutique carregadas")
	_check(restaurant != null and restaurant.scale.is_equal_approx(Vector3.ONE), "BurgerPiz preservada na escala original")
	_check(armory != null and market != null and pharmacy != null and workshop != null, "loja de armas, mercado, farmácia e oficina aparecem na cidade")
	var water_streams := fountain.find_children("FountainWaterfall_*", "Node3D", true, false) if fountain != null else []
	var water_drops := fountain.find_children("FountainCascadeDrop_*", "MeshInstance3D", true, false) if fountain != null else []
	var basin_wall := fountain.get_node_or_null("BasinWall") as MeshInstance3D if fountain != null else null
	var basin_material := basin_wall.material_override as StandardMaterial3D if basin_wall != null else null
	_check(fountain != null and fountain.get_node_or_null("BasinWater") is MeshInstance3D and fountain.find_children("OuterJet_*", "MeshInstance3D", true, false).size() == 8 and water_streams.size() == 8 and water_drops.size() == 48 and basin_material != null and basin_material.albedo_color.b > basin_material.albedo_color.r, "fonte fica azul e tem oito quedas de gotas animáveis sem tubos rígidos")
	_check(lobby.get_node_or_null("AsphaltRoad") is MeshInstance3D and lobby.get_node_or_null("ExpandedPlazaPaving") is MeshInstance3D, "rua ampliada e praça expandida carregadas")
	var expansion_road := lobby.get_node_or_null("CityExpansionRoad") as MeshInstance3D
	var expansion_sidewalk_west := lobby.get_node_or_null("CityExpansionSidewalkWest") as MeshInstance3D
	var expansion_sidewalk_east := lobby.get_node_or_null("CityExpansionSidewalkEast") as MeshInstance3D
	var expansion_crosswalks := lobby.find_children("CityExpansionCrosswalk_*", "MeshInstance3D", true, false)
	var expansion_sidewalk_segments := lobby.find_children("CityExpansionSidewalk*", "MeshInstance3D", true, false)
	var ground_body := lobby.get_node_or_null("GroundCollisionBody") as StaticBody3D
	var ground_shapes := ground_body.find_children("*", "CollisionShape3D", false, false) if ground_body != null else []
	var ground_collision := ground_shapes[0] as CollisionShape3D if not ground_shapes.is_empty() else null
	var ground_shape := ground_collision.shape as BoxShape3D if ground_collision != null else null
	_check(expansion_road != null and expansion_sidewalk_west != null and expansion_sidewalk_east != null and expansion_sidewalk_segments.size() == 4 and expansion_crosswalks.size() == 11 and ground_shape != null and ground_shape.size.x >= 339.0, "bairro novo amplia o terreno e segmenta calçadas antes do cruzamento")
	var all_sidewalks := lobby.find_children("*Sidewalk*", "MeshInstance3D", true, false)
	var sidewalks_clear_of_asphalt := not all_sidewalks.is_empty()
	for sidewalk_item in all_sidewalks:
		var sidewalk_mesh := sidewalk_item as MeshInstance3D
		var sidewalk_bounds := _mesh_world_bounds(sidewalk_mesh)
		var overlaps_main_road := _overlaps_xz(sidewalk_bounds, -170.0, 170.0, -9.5, -0.5)
		var overlaps_cross_road := _overlaps_xz(sidewalk_bounds, 97.5, 106.5, -74.0, 64.0)
		if overlaps_main_road or overlaps_cross_road:
			sidewalks_clear_of_asphalt = false
	_check(sidewalks_clear_of_asphalt, "nenhuma superfície de calçada invade a pista principal ou o cruzamento")
	var road_curbs := lobby.find_children("*Curb*", "MeshInstance3D", true, false)
	var road_curbs_clear := true
	var checked_road_curbs := 0
	for curb_item in road_curbs:
		var curb_mesh := curb_item as MeshInstance3D
		var curb_name := curb_mesh.name
		if not curb_name.begins_with("NorthCurb") and not curb_name.begins_with("SouthCurb") and not curb_name.begins_with("CityExpansionCurb"):
			continue
		checked_road_curbs += 1
		var curb_bounds := _mesh_world_bounds(curb_mesh)
		if _overlaps_xz(curb_bounds, -170.0, 170.0, -9.5, -0.5) or _overlaps_xz(curb_bounds, 97.5, 106.5, -74.0, 64.0):
			road_curbs_clear = false
	_check(checked_road_curbs >= 8 and road_curbs_clear, "meios-fios das duas ruas ficam na borda, sem cobrir as pistas")
	var expansion_building_names := ["ResidencialVista", "CentroEmpresarial", "ClinicaSantaAurora", "GaleriaAvenida"]
	var expansion_buildings_valid := true
	for building_name in expansion_building_names:
		var city_building := lobby.get_node_or_null("NewCityDistrict/" + building_name) as Node3D
		var structure_collision := city_building.get_node_or_null("StructureCollision") as StaticBody3D if city_building != null else null
		var front_windows := city_building.find_children("FrontWindowGlass_*", "MeshInstance3D", true, false) if city_building != null else []
		if city_building == null or structure_collision == null or structure_collision.find_children("*", "CollisionShape3D", false, false).size() < 6 or city_building.get_node_or_null("AutomaticDoor_-1") is not AnimatableBody3D or city_building.get_node_or_null("AutomaticDoor_1") is not AnimatableBody3D or city_building.get_node_or_null("BuildingSign") is not Label3D or front_windows.size() < 10:
			expansion_buildings_valid = false
	_check(expansion_buildings_valid, "quatro prédios novos têm fachadas/janelas, letreiros, portas automáticas e colisões estruturais")
	var interaction_zones: Array = lobby.get("_playground_interaction_areas")
	_check(playground == null and interaction_zones.is_empty(), "parque e zonas de brincar removidos da praça, sem falsa interação ativa")
	var money_status := money_board.get_node_or_null("ServerStatus") as Label3D if money_board != null else null
	var level_status := level_board.get_node_or_null("ServerStatus") as Label3D if level_board != null else null
	var money_heading := money_board.get_node_or_null("RankingHeading") as Label3D if money_board != null else null
	var level_heading := level_board.get_node_or_null("RankingHeading") as Label3D if level_board != null else null
	var money_notice := money_board.get_node_or_null("NoFakeDataNotice") as Label3D if money_board != null else null
	var level_notice := level_board.get_node_or_null("NoFakeDataNotice") as Label3D if level_board != null else null
	var boards_have_no_fake_data := money_board != null and level_board != null and not bool(money_board.get_meta("live_data", true)) and not bool(level_board.get_meta("live_data", true)) and money_notice != null and level_notice != null and money_notice.text == "SEM DADOS ONLINE" and level_notice.text == "SEM DADOS ONLINE"
	_check(money_board != null and level_board != null and money_board.get_node_or_null("DisplayScreen") is MeshInstance3D and level_board.get_node_or_null("DisplayScreen") is MeshInstance3D and money_board.get_node_or_null("DisplayCollision") is StaticBody3D and level_board.get_node_or_null("DisplayCollision") is StaticBody3D, "praça tem dois quadros de ranking físicos com telas e colisão")
	_check(money_heading != null and money_heading.text == "RANKING • DINHEIRO" and level_heading != null and level_heading.text == "RANKING • NÍVEL", "quadros mostram rankings separados de dinheiro e nível")
	_check(money_status != null and money_status.text == "SERVIDOR INDISPONÍVEL" and level_status != null and level_status.text == "SERVIDOR INDISPONÍVEL" and boards_have_no_fake_data, "quadros indicam servidor indisponível e não inventam dados online")
	_check(hotel != null and hotel.get_node_or_null("HotelReceptionStructureCollision") is StaticBody3D and receptionist != null and receptionist.get_node_or_null("ReceptionistAvatar") != null, "hotel tem recepção construída e NPC humano")
	var hotel_voice := receptionist.get_node_or_null("HotelReceptionistVoice") as AudioStreamPlayer3D if receptionist != null else null
	_check(hotel_voice != null and hotel_voice.stream != null and hotel_voice.max_distance >= 18.0 and receptionist.get_node_or_null("ReceptionistGreetingSubtitle") is Label3D, "NPC tem voz 3D audível e legenda sincronizada")
	var ana_avatar := receptionist.get_node_or_null("ReceptionistAvatar") as Node3D if receptionist != null else null
	_check(ana_avatar != null and ana_avatar.get_meta("model_resource", "") == "res://assets/modelos/avatar_feminino_usuario.glb" and ana_avatar.get_node_or_null("JobUniformTop") is MeshInstance3D and ana_avatar.get_node_or_null("ReceptionScarf") is MeshInstance3D and ana_avatar.find_child("NameBadgeText", true, false) == null and ana_avatar.find_child("NameBadgePlate", true, false) == null, "Ana usa roupa de recepcionista sem crachá e mantém o modelo feminino enviado")
	var viewport: Viewport = lobby.get_viewport()
	var original_viewport_size: Vector2i = viewport.size
	viewport.size = Vector2i(320, 720)
	await process_frame
	var selection_card := selection.get_node_or_null("SelectionCard") as PanelContainer if selection != null else null
	var selection_card_rect := selection_card.get_global_rect() if selection_card != null else Rect2()
	_check(selection_card != null and selection_card_rect.position.x >= -0.5 and selection_card_rect.end.x <= 320.5 and selection_card_rect.size.x <= 296.5, "menu de seleção cabe em celular estreito de 320 px")
	viewport.size = original_viewport_size
	await process_frame
	_check(lobby.get_node_or_null("BackPlazaBuildingCollision_Building_01") is StaticBody3D and lobby.get_node_or_null("BackPlazaBuildingCollision_Building_02") is StaticBody3D, "os dois edifícios ao fundo agora bloqueiam a passagem")
	var manager_paths := ["ModasSantaAurora/BoutiqueManager", "ArmariaSantaAurora/ArmoryManager", "MercadoSantaAurora/MarketManager", "FarmaciaSantaAurora/PharmacyManager", "OficinaSantaAurora/WorkshopManager"]
	var managers_have_job_uniforms_without_badges := true
	var manager_uniform_styles := {}
	for manager_path in manager_paths:
		var manager := lobby.get_node_or_null(manager_path) as Node3D
		var manager_avatar := manager.get_node_or_null("EmployeeAvatar") as Node3D if manager != null else null
		var source_model := String(manager_avatar.get_meta("model_resource", "")) if manager_avatar != null else ""
		var style := String(manager.get_meta("uniform_style", "")) if manager != null else ""
		if manager_avatar == null or source_model not in ["res://assets/modelos/avatar_masculino_usuario.glb", "res://assets/modelos/avatar_feminino_usuario.glb"] or manager_avatar.get_node_or_null("JobUniformTop") == null or manager.find_child("NameBadgeText", true, false) != null or manager.find_child("NameBadgePlate", true, false) != null or style not in ["boutique", "security", "cashier", "pharmacist", "mechanic"]:
			managers_have_job_uniforms_without_badges = false
		manager_uniform_styles[style] = true
		if source_model.ends_with("avatar_masculino_usuario.glb") and not _male_npc_arms_are_down(manager_avatar):
			managers_have_job_uniforms_without_badges = false
	_check(managers_have_job_uniforms_without_badges and manager_uniform_styles.size() == 5, "cinco trabalhadores têm uniformes de funções diferentes, avatares proporcionais e nenhum crachá")
	var attendants := restaurant.find_children("Attendant_*", "Node3D", true, false) if restaurant != null else []
	var chefs := restaurant.find_children("Chef_*", "Node3D", true, false) if restaurant != null else []
	_check(attendants.size() == 2 and chefs.size() == 6, "BurgerPiz recebe exatamente dois atendentes e seis cozinheiros")
	var staff_have_no_badges := true
	var staff_are_nonblocking := true
	var staff_models_valid := true
	var staff_model_genders := {}
	for staff in attendants + chefs:
		var staff_node := staff as Node3D
		if staff_node.find_child("NameBadgeText", true, false) != null or staff_node.find_child("NameBadgePlate", true, false) != null:
			staff_have_no_badges = false
		if not staff_node.find_children("*", "CollisionShape3D", true, false).is_empty():
			staff_are_nonblocking = false
		var staff_avatar := staff_node.get_node_or_null("EmployeeAvatar") as Node3D
		var staff_model := String(staff_avatar.get_meta("model_resource", "")) if staff_avatar != null else ""
		var uniform_style := String(staff_node.get_meta("uniform_style", ""))
		if staff_model not in ["res://assets/modelos/avatar_masculino_usuario.glb", "res://assets/modelos/avatar_feminino_usuario.glb"] or staff_avatar.get_node_or_null("JobUniformTop") == null or uniform_style not in ["attendant", "chef"]:
			staff_models_valid = false
		elif absf(staff_avatar.scale.y - (1.72 / 1.815 if staff_model.ends_with("avatar_masculino_usuario.glb") else 1.72 / 1.59)) > 0.01:
			staff_models_valid = false
		if staff_model.ends_with("avatar_masculino_usuario.glb") and not _male_npc_arms_are_down(staff_avatar):
			staff_models_valid = false
		staff_model_genders[staff_model] = true
		if uniform_style == "chef" and (staff_avatar.get_node_or_null("ChefToqueBand") == null or staff_avatar.get_node_or_null("ChefToqueCrown") == null or staff_avatar.get_node_or_null("ChefToquePleat_0") == null):
			staff_models_valid = false
		if uniform_style == "attendant" and staff_avatar.get_node_or_null("ServiceCapBand") == null:
			staff_models_valid = false
	_check(staff_have_no_badges and staff_are_nonblocking and staff_models_valid and staff_model_genders.size() == 2, "atendentes e cozinheiros vestem uniforme próprio, sem crachás/sobreposições e sem bloquear circulação")
	var chef_headwear_complete := true
	for chef in chefs:
		var chef_avatar := (chef as Node3D).get_node_or_null("EmployeeAvatar") as Node3D
		if chef_avatar == null or chef_avatar.get_node_or_null("ChefToqueBand") == null or chef_avatar.get_node_or_null("ChefToqueCrown") == null or chef_avatar.find_child("ChefToquePleat_0", true, false) == null:
			chef_headwear_complete = false
	_check(chef_headwear_complete and chefs.size() == 6, "os seis cozinheiros têm touca com faixa, copa e pregas posicionadas sobre a cabeça")
	var shop_catalogs_valid := true
	for shop_kind in ["burgerpiz", "boutique", "mercado", "farmacia", "armaria", "oficina"]:
		var product_catalog: Array = lobby.call("_get_store_catalog", shop_kind)
		if product_catalog.is_empty():
			shop_catalogs_valid = false
		for product in product_catalog:
			if int(product.get("price", 0)) <= 0 or String(product.get("name", "")).is_empty():
				shop_catalogs_valid = false
	_check(shop_catalogs_valid, "cada estabelecimento tem catálogo de produtos próprios com preços válidos")
	_check(shopping_button != null and shopping_panel != null and shopping_panel.find_child("ShoppingProductsList", true, false) != null and shopping_panel.find_child("ShoppingCartList", true, false) != null and shopping_panel.find_child("PayAtCheckoutButton", true, false) is Button and lobby.get_node_or_null("Player/ShoppingBasketVisual") is Node3D, "interface de compra reúne produtos, cesta, inventário, pagamento no caixa e cesta visual")

	var accessible_shops_are_complete := true
	for building in [armory, market, pharmacy, workshop]:
		if building == null or building.get_node_or_null("AccessibleShopWallCollision") is not StaticBody3D or building.get_node_or_null("StoreName") is not Label3D or building.get_node_or_null("AutomaticDoor_-1") is not AnimatableBody3D or building.get_node_or_null("AutomaticDoor_1") is not AnimatableBody3D:
			accessible_shops_are_complete = false
	_check(accessible_shops_are_complete, "quatro lojas têm interiores completos e portas automáticas com colisão separada")
	if armory != null and market != null and pharmacy != null and workshop != null:
		_check(armory.find_children("EquipmentDisplay_*", "MeshInstance3D", true, false).size() >= 4 and market.find_children("GroceryProduct_*", "MeshInstance3D", true, false).size() >= 20 and pharmacy.find_children("MedicineBox_*", "MeshInstance3D", true, false).size() >= 20 and workshop.find_children("GarageLiftPost_*", "MeshInstance3D", true, false).size() == 2, "interiores possuem equipamentos, estoque, medicamentos e elevadores temáticos")
	_check(lobby.get_node_or_null("RestaurantCollision") != null and lobby.get_node_or_null("ModasSantaAurora/BoutiqueCollision") is StaticBody3D, "lanchonete mantém colisão e boutique tem colisão estrutural")
	_check(lobby.get_node_or_null("RestaurantInteriorLight") != null and lobby.get_node_or_null("StoreInteriorLight") != null, "iluminação interna presente")
	var store_floor := lobby.get_node_or_null("ModasSantaAurora/StoreFloor") as MeshInstance3D
	var store_floor_mesh := store_floor.mesh as BoxMesh if store_floor != null else null
	_check(store != null and store.name == "ModasSantaAurora", "loja antiga substituída por uma boutique diferente")
	_check(store_floor_mesh != null and store_floor_mesh.size.x >= 22.0 and store_floor_mesh.size.z >= 14.0 and store.scale.x >= 1.17, "boutique ampla cresce sem perder o interior acessível")
	_check(lobby.get_node_or_null("ModasSantaAurora/StoreName") is Label3D and lobby.get_node_or_null("ModasSantaAurora/Garment_1_6") is MeshInstance3D, "fachada identificada e interior com roupas 3D")
	var street_lamps := lobby.find_children("PolyHavenStreetlight_*", "Node3D", false, false)
	var bins := lobby.find_children("PolyHavenMetalTrashCan_*", "Node3D", false, false)
	_check(street_lamps.size() >= 16 and bins.size() >= 8, "rua longa usa postes e lixeiras PBR 3D (%d postes, %d lixeiras)" % [street_lamps.size(), bins.size()])
	var drain_grates := lobby.find_children("DrainGrate_*", "MeshInstance3D", true, false)
	var street_manhole_covers := lobby.find_children("Manhole_*", "MeshInstance3D", true, false)
	var metal_clear_of_asphalt := drain_grates.is_empty() and street_manhole_covers.size() == 3
	for cover_node in street_manhole_covers:
		var cover := cover_node as MeshInstance3D
		var cover_bounds: AABB = cover.mesh.get_aabb() if cover.mesh != null else AABB()
		var cover_depth := cover_bounds.size.z * cover.scale.z
		var lane_min_z := -9.5
		var lane_max_z := -0.5
		if cover.global_position.z + cover_depth * 0.5 > lane_min_z and cover.global_position.z - cover_depth * 0.5 < lane_max_z:
			metal_clear_of_asphalt = false
	_check(metal_clear_of_asphalt, "nenhuma grelha ou tampa metálica cobre o asfalto da rua")
	if player == null:
		lobby.queue_free()
		await process_frame
		quit(1)
		return

	var source_meshes := restaurant.find_children("*", "MeshInstance3D", true, false) if restaurant != null else []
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

	# A BurgerPiz permanece acessível e bloqueia a parede fora da entrada.
	var wall_z := await _walk_north(player, Vector3(-24.5, 0.08, -9.5), 40)
	_check(wall_z > -13.2, "fachada da lanchonete bloqueia fora da porta (z=%.2f)" % wall_z)
	var door_z := await _walk_north(player, Vector3(-19.5, 0.08, -9.5), 100)
	_check(door_z < -15.5, "jogador entra na lanchonete pela porta (z=%.2f)" % door_z)
	player.global_position = Vector3(-19.5, 0.08, -30.0)
	player.velocity = Vector3.ZERO
	for _frame in range(4):
		await physics_frame
	var inside_y := player.global_position.y
	player.rotation.y = -PI * 0.5
	player.set("_camera_yaw_target", player.rotation.y)
	Input.action_press("move_forward")
	for _frame in range(400):
		await physics_frame
	Input.action_release("move_forward")
	_check(player.global_position.z > -42.9, "mobiliário/parede interna bloqueia o avanço (z=%.2f)" % player.global_position.z)
	_check(absf(inside_y - player.global_position.y) < 0.2, "piso interno da lanchonete estável (y=%.2f)" % player.global_position.y)

	# Boutique ampla e preservada.
	var store_wall := await _walk_north(player, Vector3(14.5, 0.08, -9.3), 50)
	_check(store_wall > -12.7, "vitrine da boutique bloqueia fora da entrada (z=%.2f)" % store_wall)
	var store_door := await _walk_north(player, Vector3(21.0, 0.08, -9.3), 90)
	_check(store_door < -15.8, "jogador atravessa a entrada da boutique e entra (z=%.2f)" % store_door)

	# Banco e cadeiras preexistentes permanecem montados e apoiados.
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

	var upright := true
	for lamp in street_lamps:
		var basis := (lamp as Node3D).global_transform.basis.orthonormalized()
		if absf(basis.y.dot(Vector3.UP) - 1.0) > 0.001:
			upright = false
	_check(upright, "postes retos (sem inclinação)")

	# Aproximação ao mercado abre a folha automática e permite atravessar o vão.
	if market != null:
			var market_entry := await _walk_north(player, Vector3(-43.0, 0.08, -9.5), 95)
			_check(market_entry < -15.0, "jogador atravessa a porta automática do mercado (z=%.2f)" % market_entry)
			var left_door := market.get_node("AutomaticDoor_-1") as Node3D
			var right_door := market.get_node("AutomaticDoor_1") as Node3D
			_check(absf(left_door.rotation.y) > 0.4 or absf(right_door.rotation.y) > 0.4, "porta do mercado abre ao aproximar")

	# A bounding collision now prevents walking into either rear building.
	var first_building_stop := await _walk_east(player, Vector3(15.0, 0.08, 55.5), 60)
	_check(first_building_stop < 17.3, "prédio Building_01 bloqueia o jogador (x=%.2f)" % first_building_stop)
	var second_building_stop := await _walk_east(player, Vector3(-58.0, 0.08, 55.5), 60)
	_check(second_building_stop < -55.7, "prédio Building_02 bloqueia o jogador (x=%.2f)" % second_building_stop)
	var city_entry_z := await _walk_north(player, Vector3(126.0, 0.08, -13.2), 165)
	var residential_door_left := lobby.get_node("NewCityDistrict/ResidencialVista/AutomaticDoor_-1") as Node3D
	var residential_door_right := lobby.get_node("NewCityDistrict/ResidencialVista/AutomaticDoor_1") as Node3D
	_check(city_entry_z < -21.2, "jogador atravessa a avenida e entra no residencial pelo caminho acessível (z=%.2f)" % city_entry_z)
	_check(absf(residential_door_left.rotation.y) > 0.4 or absf(residential_door_right.rotation.y) > 0.4, "portas automáticas do novo distrito abrem ao aproximar")

	# Ao se aproximar da recepção recuada, a voz da Ana e as opções de diálogo aparecem.
	player.global_position = receptionist.global_position + Vector3(0.0, 0.08, 0.0)
	player.velocity = Vector3.ZERO
	for _frame in range(4):
		await physics_frame
	_check(hotel_voice != null and hotel_voice.playing, "recepcionista inicia a fala em áudio ao receber o jogador")
	_check(receptionist != null and (receptionist.get_node("ReceptionistGreetingSubtitle") as Label3D).visible, "legenda da saudação acompanha a fala")
	lobby.call("_on_hotel_reception_body_exited", player)
	lobby.call("_on_hotel_reception_body_entered", player)
	_check(hotel_voice != null and hotel_voice.playing, "voz da Ana reinicia quando o jogador volta a se aproximar")
	lobby.call("_update_contextual_interaction")
	_check(context_button != null and context_button.visible and context_button.text == "FALAR COM ANA", "aproximação mostra o botão FALAR COM ANA")
	if context_button != null:
		context_button.pressed.emit()
	var dialogue_panel := lobby.get_node_or_null("HUD/Overlay/HotelDialoguePanel") as PanelContainer
	var dialogue_options := lobby.get("_dialogue_options") as VBoxContainer
	_check(dialogue_panel != null and dialogue_panel.visible and dialogue_options != null and dialogue_options.get_child_count() >= 3, "conversa abre as opções na tela do jogador")
	if dialogue_options != null and dialogue_options.get_child_count() > 0:
		var rent_button := dialogue_options.get_child(0) as Button
		_check(rent_button.text.begins_with("Alugar um quarto") and rent_button.text.contains("R$ 250"), "opção de alugar um quarto exibe o valor de R$ 250 no diálogo")
		rent_button.pressed.emit()
	_check(bool(lobby.get("_hotel_room_rented")) and (lobby.get("_dialogue_message") as Label).text.contains("reservado"), "aluguel local mostra confirmação visual de reserva")
	lobby.call("_close_hotel_dialogue")

	# O botão contextual inicia aproximação, subida, virada, descida e retorno; depois vira SAIR.
	var slide_zone: Area3D
	for zone in interaction_zones:
		if zone.get_meta("activity_id") == "slide":
			slide_zone = zone as Area3D
	if slide_zone != null and context_button != null:
		player.global_position = slide_zone.global_position + Vector3(0.0, 0.08, 2.4)
		player.velocity = Vector3.ZERO
		for _frame in range(4):
			await physics_frame
		lobby.call("_update_contextual_interaction")
		_check(context_button.visible and context_button.text == "BRINCAR", "proximidade do escorregador mostra BRINCAR contextual")
		var activity_start := player.global_position
		context_button.pressed.emit()
		_check(String(lobby.get("_active_activity")) == "slide" and context_button.text == "SAIR", "BRINCAR inicia o ciclo e troca o botão para SAIR")
		_check((player.get_node("BodyCollision") as CollisionShape3D).disabled and bool(player.get("_interaction_locked")), "movimento e colisão do jogador são bloqueados durante a brincadeira")
		var activity_skeleton := player.get_node("AvatarVisuals").find_child("Skeleton3D", true, false) as Skeleton3D
		var activity_avatar := player.get_node("AvatarVisuals") as Node3D
		var activity_gender := String(player.get("_profile_gender"))
		var arm_bone_name := "LeftArm_013"
		var arm_index := activity_skeleton.find_bone(arm_bone_name) if activity_skeleton != null else -1
		var neutral_arm_rotation := activity_skeleton.get_bone_pose_rotation(arm_index) if arm_index >= 0 else Quaternion.IDENTITY
		var thigh_bone_name := "LeftUpLeg_01" if activity_gender == "Feminino" else "LeftUpLeg_063"
		var thigh_index := activity_skeleton.find_bone(thigh_bone_name) if activity_skeleton != null else -1
		var neutral_thigh_rotation := activity_skeleton.get_bone_pose_rotation(thigh_index) if thigh_index >= 0 else Quaternion.IDENTITY
		var active_park := lobby.get("_active_park") as Node3D
		var local_start := active_park.to_local(activity_start) if active_park != null else Vector3.ZERO
		var approach_target := active_park.to_global(Vector3(8.65, 0.08, 43.0)) if active_park != null else activity_start
		var expected_approach := Vector3(approach_target.x - activity_start.x, 0.0, approach_target.z - activity_start.z).normalized()
		var approach_facing := (activity_avatar.global_transform.basis * Vector3.BACK).normalized()
		_check(expected_approach.length_squared() > 0.0 and approach_facing.dot(expected_approach) > 0.94, "avatar encara a escada enquanto se aproxima do escorregador")
		for _frame in range(18):
			await physics_frame
		_check(player.global_position.distance_to(activity_start) > 0.12, "personagem sobe e desce no ciclo do escorregador")
		var animation_player := player.get_node("AvatarVisuals").find_child("AnimationPlayer", true, false) as AnimationPlayer
		var walk_animation_name := String(player.get("_avatar_walk_animation_name"))
		_check(String(player.get("_activity_pose_name")) == "slide_approach" and animation_player != null and animation_player.is_playing() and animation_player.current_animation == walk_animation_name, "aproximação do escorregador usa a caminhada importada do rig")
		var activity_arm_rotation := activity_skeleton.get_bone_pose_rotation(arm_index) if arm_index >= 0 else Quaternion.IDENTITY
		_check(arm_index >= 0 and absf(neutral_arm_rotation.dot(activity_arm_rotation)) < 0.999, "o rig corporal anima junto com o deslocamento no escorregador")
		lobby.set("_activity_elapsed", 3.0)
		lobby.call("_update_playground_activity", 0.0)
		var climb_forward := (activity_avatar.global_transform.basis * Vector3.BACK).normalized()
		_check(String(lobby.get("_activity_stage")) == "slide_climb" and climb_forward.dot(Vector3.FORWARD) > 0.94, "avatar sobe os degraus de frente, olhando para o topo")
		lobby.set("_activity_elapsed", 7.2)
		lobby.call("_update_playground_activity", 0.0)
		_check(String(lobby.get("_activity_stage")) == "slide_sit", "ciclo inclui dez degraus menores, virada e transição sentada")
		var seated_forward := (activity_avatar.global_transform.basis * Vector3.BACK).normalized()
		_check(seated_forward.dot(Vector3.BACK) > 0.94, "depois de virar, o avatar senta de frente para o sentido da descida")
		var seated_thigh_rotation := activity_skeleton.get_bone_pose_rotation(thigh_index) if thigh_index >= 0 else Quaternion.IDENTITY
		_check(thigh_index >= 0 and absf(neutral_thigh_rotation.dot(seated_thigh_rotation)) < 0.98, "pose sentada flexiona o rig feminino, em vez de mover só a cápsula")
		var seated_position := player.global_position
		lobby.set("_activity_elapsed", 8.3)
		lobby.call("_update_playground_activity", 0.0)
		var descent_forward := (activity_avatar.global_transform.basis * Vector3.BACK).normalized()
		_check(String(lobby.get("_activity_stage")) == "slide_descent" and player.global_position.z > seated_position.z + 0.2 and descent_forward.dot(Vector3.BACK) > 0.94, "depois de sentar, o personagem desliza de frente pela rampa")
		lobby.set("_activity_elapsed", 10.0)
		lobby.call("_update_playground_activity", 0.0)
		var return_forward := (activity_avatar.global_transform.basis * Vector3.BACK).normalized()
		var return_direction := Vector3(local_start.x - 6.0, 0.0, local_start.z - 44.5).normalized()
		_check(String(lobby.get("_activity_stage")) == "slide_return" and return_forward.dot(return_direction) > 0.94, "avatar vira para a saída ao retornar da área do escorregador")
		context_button.pressed.emit()
		await physics_frame
		_check(String(lobby.get("_active_activity")).is_empty() and not (player.get_node("BodyCollision") as CollisionShape3D).disabled and not bool(player.get("_interaction_locked")), "SAIR restaura colisão e movimento do jogador")

		# Validar também os movimentos contínuos do balanço, trepa-trepa e gangorra.
		for zone in interaction_zones:
			var activity_id := String(zone.get_meta("activity_id"))
			if activity_id == "slide":
				continue
			player.global_position = zone.global_position + Vector3(0.0, 0.08, 1.6)
			lobby.call("_start_playground_activity", zone)
			var position_before_cycle := player.global_position
			var ride_avatar := player.get_node("AvatarVisuals") as Node3D
			if activity_id == "swing":
				var swing_park := lobby.get("_active_park") as Node3D
				var swing_start_local := swing_park.to_local(position_before_cycle) if swing_park != null else Vector3.ZERO
				var swing_seat_x := float(lobby.get("_active_swing_x"))
				var swing_target_direction := Vector3(swing_seat_x - swing_start_local.x, 0.0, 39.0 - swing_start_local.z).normalized()
				var swing_facing := (ride_avatar.global_transform.basis * Vector3.BACK).normalized()
				_check(swing_facing.dot(swing_target_direction) > 0.90, "avatar olha para o assento escolhido ao montar o balanço")
				await physics_frame
				_check(player.global_position.distance_to(position_before_cycle) < 0.12, "montagem do balanço começa sem teletransportar o personagem")
				for _frame in range(180):
					await physics_frame
				var swing_angle_before := float(lobby.get("_swing_angle"))
				for _frame in range(45):
					await physics_frame
				var swing_angle_after := float(lobby.get("_swing_angle"))
				_check(String(lobby.get("_activity_stage")) == "swing_pump" and absf(swing_angle_after - swing_angle_before) > 0.02, "balanço oscila como pêndulo e sincroniza a pose corporal")
			elif activity_id == "seesaw":
				var seesaw_side := float(lobby.get("_active_seesaw_side"))
				var seesaw_facing := (ride_avatar.global_transform.basis * Vector3.BACK).normalized()
				_check(seesaw_facing.dot(Vector3(-seesaw_side, 0.0, 0.0)) > 0.94, "avatar senta na gangorra olhando para o centro do brinquedo")
				for _frame in range(12):
					await physics_frame
			else:
				var climber_facing := (ride_avatar.global_transform.basis * Vector3.BACK).normalized()
				_check(climber_facing.dot(Vector3.FORWARD) > 0.94, "avatar encara as barras do trepa-trepa enquanto sobe")
				for _frame in range(12):
					await physics_frame
			_check(String(lobby.get("_active_activity")) == activity_id and player.global_position.distance_to(position_before_cycle) > 0.025, activity_id + " tem ciclo de animação contínuo")
			if activity_id == "swing":
				lobby.call("_stop_playground_activity")
				var swing_park := zone.get_parent() as Node3D
				player.global_position = swing_park.to_global(Vector3(-6.0, 0.08, 40.6))
				lobby.call("_start_playground_activity", zone)
				var selected_swing_seat := lobby.get("_active_swing_seat") as MeshInstance3D
				_check(is_equal_approx(float(lobby.get("_active_swing_x")), -6.0) and selected_swing_seat != null and selected_swing_seat.name == "SwingSeat_-6", "chegar pelo outro lado seleciona o segundo assento do balanço")
			elif activity_id == "seesaw":
				lobby.call("_stop_playground_activity")
				var seesaw_park := zone.get_parent() as Node3D
				for approach_side in [-1.0, 1.0]:
					player.global_position = seesaw_park.to_global(Vector3(approach_side * 1.45, 0.08, 35.4))
					lobby.call("_start_playground_activity", zone)
					var selected_side := float(lobby.get("_active_seesaw_side"))
					var seesaw_avatar := player.get_node("AvatarVisuals") as Node3D
					var seesaw_avatar_forward := (seesaw_avatar.global_transform.basis * Vector3.BACK).normalized()
					_check(is_equal_approx(selected_side, approach_side) and seesaw_avatar_forward.dot(Vector3(-approach_side, 0.0, 0.0)) > 0.94, "gangorra orienta o avatar para o centro em ambos os lados")
					lobby.call("_stop_playground_activity")
			lobby.call("_stop_playground_activity")
		await physics_frame

	print("LOBBY_SMOKE_RESULT failures=%d visible_restaurant_meshes=%d/%d" % [failures, visible_meshes, source_meshes.size()])
	if hotel_voice != null:
		hotel_voice.stop()
		hotel_voice.stream = null
	var smoke_profile := ProjectSettings.globalize_path("user://santa_rp_smoke_test.cfg")
	if FileAccess.file_exists(smoke_profile):
		DirAccess.remove_absolute(smoke_profile)
	lobby.queue_free()
	for _frame in range(2):
		await process_frame
	quit(1 if failures > 0 else 0)

func _walk_north(player: CharacterBody3D, at: Vector3, frames: int, yaw: float = 0.0) -> float:
	player.global_position = at
	player.rotation.y = yaw
	player.set("_camera_yaw_target", yaw)
	player.velocity = Vector3.ZERO
	for _frame in range(3):
		await physics_frame
	Input.action_press("move_forward")
	for _frame in range(frames):
		await physics_frame
	Input.action_release("move_forward")
	return player.global_position.z

func _walk_east(player: CharacterBody3D, at: Vector3, frames: int) -> float:
	player.global_position = at
	player.rotation.y = -PI * 0.5
	player.set("_camera_yaw_target", player.rotation.y)
	player.velocity = Vector3.ZERO
	for _frame in range(3):
		await physics_frame
	Input.action_press("move_forward")
	for _frame in range(frames):
		await physics_frame
	Input.action_release("move_forward")
	return player.global_position.x

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		print("FAIL: ", message)

func _mesh_world_bounds(mesh_instance: MeshInstance3D) -> AABB:
	if mesh_instance == null or mesh_instance.mesh == null:
		return AABB()
	return mesh_instance.global_transform * mesh_instance.mesh.get_aabb()

func _overlaps_xz(bounds: AABB, min_x: float, max_x: float, min_z: float, max_z: float) -> bool:
	return bounds.position.x < max_x and bounds.end.x > min_x and bounds.position.z < max_z and bounds.end.z > min_z

func _male_npc_arms_are_down(avatar: Node3D) -> bool:
	if avatar == null:
		return false
	var skeleton := avatar.find_child("Skeleton3D", true, false) as Skeleton3D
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
