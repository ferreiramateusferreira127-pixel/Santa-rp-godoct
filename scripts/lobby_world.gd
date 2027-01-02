extends Node3D

const PLAYER_SCRIPT: Script = preload("res://scripts/lobby_player.gd")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/virtual_joystick.gd")
const SWAY_SCRIPT: Script = preload("res://scripts/tree_sway.gd")
const FOLIAGE_SHADER: Shader = preload("res://assets/shaders/foliage_cutout.gdshader")
const FOUNTAIN_WATER_SHADER: Shader = preload("res://assets/shaders/fountain_water.gdshader")

const RESTAURANT_SCENE: PackedScene = preload("res://assets/modelos/lanchonete_burgerpiz.glb")
const STREET_LAMP_SCENE: PackedScene = preload("res://assets/modelos/polyhaven/street_lamp_01/street_lamp_01_1k.gltf")
const TRASH_CAN_SCENE: PackedScene = preload("res://assets/modelos/polyhaven/metal_trash_can/metal_trash_can_1k.gltf")
const RUN_ICON: Texture2D = preload("res://assets/ui/run.svg")
const HOTEL_GREETING_AUDIO: AudioStreamWAV = preload("res://assets/audio/recepcionista_hotel.wav")
const MALE_NPC_AVATAR_SCENE: PackedScene = preload("res://assets/modelos/avatar_masculino_usuario.glb")
const FEMALE_NPC_AVATAR_SCENE: PackedScene = preload("res://assets/modelos/avatar_feminino_usuario.glb")
const NPC_AVATAR_HEIGHT := 1.72
const MALE_NPC_MODEL_HEIGHT := 1.815
const FEMALE_NPC_MODEL_HEIGHT := 1.59
const ECONOMY_DEFAULT_MONEY := 1000
const ROOM_RENTAL_COST := 250
const EMPLOYEE_SHIFT_COOLDOWN_SECONDS := 900
const ECONOMY_PROFILE_PATH := "user://santa_rp_profile.cfg"
const STORE_CATALOGS := {
	"mercado": [
		{"id": "arroz", "name": "Arroz 5 kg", "price": 28}, {"id": "feijao", "name": "Feijão 1 kg", "price": 9},
		{"id": "leite", "name": "Leite integral", "price": 6}, {"id": "pao", "name": "Pão francês (un.)", "price": 2},
		{"id": "cafe", "name": "Café 500 g", "price": 18}, {"id": "banana", "name": "Banana (dúzia)", "price": 10},
		{"id": "suco", "name": "Suco de laranja", "price": 8}, {"id": "biscoito", "name": "Biscoito", "price": 5}
	],
	"boutique": [
		{"id": "camiseta", "name": "Camiseta casual", "price": 45}, {"id": "calca", "name": "Calça jeans", "price": 95},
		{"id": "vestido", "name": "Vestido urbano", "price": 120}, {"id": "jaqueta", "name": "Jaqueta", "price": 160},
		{"id": "tenis", "name": "Tênis casual", "price": 135}, {"id": "bone", "name": "Boné", "price": 32}
	],
	"farmacia": [
		{"id": "curativos", "name": "Curativos", "price": 12}, {"id": "vitaminas", "name": "Vitaminas", "price": 34},
		{"id": "higiene", "name": "Kit de higiene", "price": 22}, {"id": "protetor", "name": "Protetor solar", "price": 39},
		{"id": "termometro", "name": "Termômetro", "price": 28}
	],
	"armaria": [
		{"id": "radio", "name": "Rádio comunicador RP", "price": 85}, {"id": "lanterna", "name": "Lanterna", "price": 42},
		{"id": "colete", "name": "Colete de proteção RP", "price": 140}, {"id": "algemas", "name": "Algemas cenográficas RP", "price": 55}
	],
	"oficina": [
		{"id": "oleo", "name": "Óleo de motor", "price": 48}, {"id": "pneu", "name": "Pneu", "price": 210},
		{"id": "revisao", "name": "Revisão básica", "price": 180}, {"id": "lavagem", "name": "Lavagem automotiva", "price": 35}
	],
	"burgerpiz": [
		{"id": "pizza", "name": "Pizza individual", "price": 38}, {"id": "hamburguer", "name": "Hambúrguer da casa", "price": 29},
		{"id": "batata", "name": "Batata frita", "price": 15}, {"id": "refrigerante", "name": "Refrigerante", "price": 8}
	],
	"concessionaria": [
		{"id": "kit_lavagem", "name": "Kit de lavagem automotiva", "price": 95, "description": "Shampoo, pano de microfibra e cera para cuidar do veículo."},
		{"id": "capa_banco", "name": "Capa para bancos", "price": 280, "description": "Conjunto de capas resistentes para o interior do carro."},
		{"id": "kit_emergencia", "name": "Kit de emergência", "price": 160, "description": "Triângulo, lanterna e itens de segurança veicular."}
	],
	"eletronicos": [
		{"id": "fone", "name": "Fone sem fio", "price": 240, "description": "Fone Bluetooth para uso diário."},
		{"id": "carregador", "name": "Carregador rápido", "price": 110, "description": "Carregador USB-C com proteção contra sobrecarga."},
		{"id": "radio_portatil", "name": "Rádio portátil", "price": 185, "description": "Rádio compacto com bateria recarregável."},
		{"id": "televisao", "name": "Smart TV 43\"", "price": 1850, "description": "Televisão 4K para a sala da sua casa."}
	],
	"moveis": [
		{"id": "cadeira", "name": "Cadeira de madeira", "price": 190, "description": "Cadeira firme para sala de jantar ou escritório."},
		{"id": "mesa", "name": "Mesa de jantar", "price": 760, "description": "Mesa para quatro pessoas, acabamento natural."},
		{"id": "sofa", "name": "Sofá de dois lugares", "price": 1450, "description": "Sofá estofado para sala de estar."},
		{"id": "cama", "name": "Cama de casal", "price": 1180, "description": "Estrutura de cama para colchão de casal."}
	],
	"materiais": [
		{"id": "cimento", "name": "Saco de cimento", "price": 42, "description": "Cimento de 50 kg para pequenas obras."},
		{"id": "tinta", "name": "Tinta de parede 18 L", "price": 285, "description": "Tinta acrílica para renovar os ambientes."},
		{"id": "madeira", "name": "Tábuas de madeira", "price": 125, "description": "Pacote de tábuas tratadas para construção."},
		{"id": "ferramentas", "name": "Jogo de ferramentas", "price": 340, "description": "Kit doméstico com ferramentas manuais essenciais."}
	]
}
const STORE_CATALOG_ORDER := ["burgerpiz", "boutique", "mercado", "farmacia", "armaria", "oficina", "concessionaria", "eletronicos", "moveis", "materiais"]
const STORE_CATALOG_TITLES := {
	"burgerpiz": "BurgerPiz", "boutique": "Modas Santa Aurora", "mercado": "Mercado Bom Preço",
	"farmacia": "Farmácia Santa Aurora", "armaria": "Armaria Santa Aurora", "oficina": "Oficina Auto Center",
	"concessionaria": "Concessionária Santa Aurora", "eletronicos": "Eletrônicos Santa Aurora",
	"moveis": "Móveis Santa Aurora", "materiais": "Materiais de Construção"
}
const JOB_DEFINITIONS := {
	"bus_driver": {"title": "Motorista de ônibus", "salary": 520, "service_pay": 85, "service_xp": 35, "icon": "ÔNIBUS"},
	"police": {"title": "Policial", "salary": 620, "service_pay": 105, "service_xp": 40, "icon": "POLÍCIA"},
	"doctor": {"title": "Médico", "salary": 650, "service_pay": 115, "service_xp": 42, "icon": "SAÚDE"},
	"mechanic": {"title": "Mecânico", "salary": 560, "service_pay": 100, "service_xp": 38, "icon": "OFICINA"},
	"delivery": {"title": "Entregador", "salary": 430, "service_pay": 75, "service_xp": 32, "icon": "ENTREGA"},
	"driver": {"title": "Motorista", "salary": 470, "service_pay": 80, "service_xp": 34, "icon": "VIAGEM"},
	"sanitation": {"title": "Lixeiro", "salary": 410, "service_pay": 72, "service_xp": 30, "icon": "LIMPEZA"},
	"store_worker": {"title": "Trabalhador de loja", "salary": 440, "service_pay": 78, "service_xp": 32, "icon": "LOJA"},
	"army": {"title": "Exército", "salary": 610, "service_pay": 102, "service_xp": 40, "icon": "DEFESA"}
}
const SALARY_INTERVAL_SECONDS := 900.0
const JOB_SERVICE_COOLDOWN_SECONDS := 120
const MAX_TRANSACTION_HISTORY := 250
const ASPHALT_DIFF: Texture2D = preload("res://assets/texturas/asphalt_02_diff_1k.jpg")
const ASPHALT_NORMAL: Texture2D = preload("res://assets/texturas/asphalt_02_nor_gl_1k.jpg")
const CONCRETE_DIFF: Texture2D = preload("res://assets/texturas/concrete_pavement_diff_1k.jpg")
const CONCRETE_NORMAL: Texture2D = preload("res://assets/texturas/concrete_pavement_nor_gl_1k.jpg")
const BARK_DIFF: Texture2D = preload("res://assets/texturas/jacaranda_tree_trunk_diff_1k.jpg")
const BARK_NORMAL: Texture2D = preload("res://assets/texturas/jacaranda_tree_trunk_nor_gl_1k.jpg")
const FOLIAGE_DIFF: Texture2D = preload("res://assets/texturas/jacaranda_tree_leaves_diff_1k.jpg")
const FOLIAGE_ALPHA: Texture2D = preload("res://assets/texturas/jacaranda_tree_leaves_alpha_1k.jpg")
const PAINTED_PLASTER_DIFF: Texture2D = preload("res://assets/texturas/painted_plaster_wall_diff_1k.jpg")
const PAINTED_PLASTER_NORMAL: Texture2D = preload("res://assets/texturas/painted_plaster_wall_nor_gl_1k.jpg")
const PAINTED_PLASTER_ROUGH: Texture2D = preload("res://assets/texturas/painted_plaster_wall_rough_1k.jpg")
const BRICK_WALL_DIFF: Texture2D = preload("res://assets/texturas/brick_wall_07_diff_1k.jpg")
const BRICK_WALL_NORMAL: Texture2D = preload("res://assets/texturas/brick_wall_07_nor_gl_1k.jpg")
const BRICK_WALL_ROUGH: Texture2D = preload("res://assets/texturas/brick_wall_07_rough_1k.jpg")
const CONCRETE_TILES_DIFF: Texture2D = preload("res://assets/texturas/concrete_tiles_diff_1k.jpg")
const CONCRETE_TILES_NORMAL: Texture2D = preload("res://assets/texturas/concrete_tiles_nor_gl_1k.jpg")
const CONCRETE_TILES_ROUGH: Texture2D = preload("res://assets/texturas/concrete_tiles_rough_1k.jpg")
const WORLD_WIDTH := 340.0
const WORLD_DEPTH := 150.0
const CITY_CROSS_STREET_X := 102.0
const BOUTIQUE_SCALE := 1.18
const STOREFRONT_SCALE := 1.15
const BACK_BUILDING_SCALE := 1.14
const PLAYER_FACING_YAW := PI
const FEMALE_PLAYER_FACING_YAW := PI
const PLAYER_SEATED_PELVIS_HEIGHT := 0.485 * 1.72
const SLIDE_CYCLE_SECONDS := 11.1
const SLIDE_APPROACH_END := 1.2
const SLIDE_CLIMB_END := 6.3
const SLIDE_TURN_END := 6.9
const SLIDE_SIT_END := 7.5
const SLIDE_DESCENT_END := 9.2
const SLIDE_DISMOUNT_END := 9.8
const SWING_MOUNT_SECONDS := 1.1
const SWING_CHAIN_LENGTH := 3.2

const STREET_CENTER_Z := -5.0
const STREET_WIDTH := 9.0
const NORTH_SIDEWALK_Z := -11.0
const NORTH_SIDEWALK_DEPTH := 3.0
const SOUTH_SIDEWALK_DEPTH := 2.5
const ROAD_CURB_DEPTH := 0.28
const CROSS_STREET_SIDEWALK_OFFSET := 6.25
const CROSS_STREET_SIDEWALK_WIDTH := 2.8

# Fachadas ficam rente à calçada norte; interiores ficam ao norte da fachada.
const RESTAURANT_ORIGIN := Vector3(-21.0, 0.0, -38.44)
const STORE_ORIGIN := Vector3(21.0, 0.0, -20.0)
const STORE_WORLD_BOUNDS := AABB(Vector3(7.0, -1.0, -29.0), Vector3(28.0, 18.0, 20.0))
const STORE_ENTRY_CLEARANCE := AABB(Vector3(17.8, -2.0, -22.0), Vector3(6.4, 20.0, 14.0))
const RESTAURANT_DOORWAY := AABB(Vector3(-20.4, 0.04, -15.4), Vector3(1.8, 2.45, 2.9))
const PLAZA_RANKINGS_CLEARANCE := AABB(Vector3(-31.5, -2.0, 28.0), Vector3(31.0, 20.0, 23.0))
const HOTEL_CLEARANCE := AABB(Vector3(-21.0, -2.0, 54.0), Vector3(19.0, 22.0, 19.0))
const EXTRA_STOREFRONT_CLEARANCES: Array[AABB] = [
	AABB(Vector3(-57.0, -2.0, -25.0), Vector3(18.0, 22.0, 15.0)),
	AABB(Vector3(35.0, -2.0, -25.0), Vector3(19.0, 22.0, 15.0)),
	AABB(Vector3(-57.0, -2.0, 4.0), Vector3(18.0, 22.0, 16.0)),
	AABB(Vector3(35.0, -2.0, 4.0), Vector3(19.0, 22.0, 16.0)),
]

var _asphalt_material: StandardMaterial3D
var _concrete_material: StandardMaterial3D
var _curb_material: StandardMaterial3D
var _white_marking_material: StandardMaterial3D
var _yellow_marking_material: StandardMaterial3D
var _planter_material: StandardMaterial3D
var _soil_material: StandardMaterial3D
var _metal_material: StandardMaterial3D
var _lamp_material: StandardMaterial3D
var _bark_material: StandardMaterial3D
var _fountain_water_drops: Array[MeshInstance3D] = []
var _fountain_water_clock := 0.0
var _player: CharacterBody3D
var _swing_door_pivots: Array[Node3D] = []
var _playground_interaction_areas: Array[Area3D] = []
var _context_button: Button
var _dialogue_panel: PanelContainer
var _dialogue_message: Label
var _dialogue_options: VBoxContainer
var _character_selection: Control
var _character_name_input: LineEdit
var _gender_male_button: Button
var _gender_female_button: Button
var _selection_feedback: Label
var _selected_gender := "Masculino"
var _hud_joystick: Control
var _hud_sprint_button: Button
var _hud_help_label: Label
var _economy_panel: PanelContainer
var _economy_money_label: Label
var _economy_bank_label: Label
var _economy_level_label: Label
var _economy_xp_label: Label
var _economy_xp_bar: ProgressBar
var _economy_feedback_label: Label
var _bank_balance_label: Label
var _bank_button: Button
var _bank_panel: PanelContainer
var _bank_statement: VBoxContainer
var _bank_feedback: Label
var _bank_deposit_input: LineEdit
var _bank_withdraw_input: LineEdit
var _bank_transfer_name_input: LineEdit
var _bank_transfer_amount_input: LineEdit
var _bank_transfer_confirm_button: Button
var _pending_transfer: Dictionary = {}
var _jobs_button: Button
var _jobs_panel: PanelContainer
var _jobs_status_label: Label
var _jobs_service_button: Button
var _jobs_list: VBoxContainer
var _salary_timer: Timer
var _shopping_category_selector: OptionButton
var _shopping_payment_source: OptionButton
var _shopping_button: Button
var _shopping_panel: PanelContainer
var _shopping_products_list: VBoxContainer
var _shopping_cart_list: VBoxContainer
var _shopping_store_label: Label
var _shopping_inventory_label: Label
var _shopping_total_label: Label
var _shopping_feedback_label: Label
var _shopping_pay_button: Button
var _shopping_cart: Dictionary = {}
var _player_inventory: Dictionary = {}
var _selected_store: Node3D
var _selected_catalog_kind := ""
var _basket_visual: Node3D
var _profile_save_path := ECONOMY_PROFILE_PATH
var _player_money := ECONOMY_DEFAULT_MONEY
var _player_bank_balance := 0
var _player_level := 1
var _player_experience := 0
var _work_cooldowns: Dictionary = {}
var _transaction_history: Array[Dictionary] = []
var _processed_transaction_ids: Dictionary = {}
var _transaction_sequence := 0
var _current_account_id := "visitante"
var _active_job_id := ""
var _job_experience := 0
var _job_rank := 1
var _job_service_count := 0
var _job_service_cooldowns: Dictionary = {}
var _salary_payments_received := 0
var _game_started := false
var _receptionist_area: Area3D
var _hotel_greeting_player: AudioStreamPlayer3D
var _hotel_subtitle: Label3D
var _hotel_room_rented := false
var _active_activity := ""
var _activity_stage := ""
var _active_park: Node3D
var _activity_elapsed := 0.0
var _saved_player_position := Vector3.ZERO
var _saved_player_rotation := Vector3.ZERO
var _saved_avatar_rotation := Vector3.ZERO
var _player_body_collision: CollisionShape3D
var _saved_collision_disabled := false
var _active_swing_seat: MeshInstance3D
var _active_swing_chain_a: MeshInstance3D
var _active_swing_chain_b: MeshInstance3D
var _active_swing_x := -8.0
var _active_seesaw_board: MeshInstance3D
var _active_seesaw_seats: Array[MeshInstance3D] = []
var _active_seesaw_handles: Array[MeshInstance3D] = []
var _active_seesaw_side := 1.0
var _saved_seesaw_board_rotation := Vector3.ZERO
var _swing_angle := 0.0
var _swing_angular_velocity := 0.0
var _swing_drive_clock := 0.0

func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		return
	for pivot in _swing_door_pivots:
		if not is_instance_valid(pivot):
			continue
		var open_angle: float = float(pivot.get_meta("open_angle", 0.0))
		var is_near := _player.global_position.distance_to(pivot.global_position) < 4.2
		var target := open_angle if is_near else 0.0
		pivot.rotation.y = lerp_angle(pivot.rotation.y, target, clampf(delta * 3.2, 0.0, 1.0))
	_update_fountain_water(delta)
	_update_contextual_interaction()

func _physics_process(delta: float) -> void:
	if not _active_activity.is_empty():
		_update_playground_activity(delta)

func _ready() -> void:
	_load_economy_profile()
	_build_materials()
	_build_environment()
	_build_ground_and_street()
	_build_plaza_details()
	_place_shops()
	_build_hotel_reception()
	_build_urban_furniture()
	_build_jacarandas()
	_build_city_expansion()
	_build_hud()
	_build_player()

func _build_materials() -> void:
	_asphalt_material = _textured_material(ASPHALT_DIFF, ASPHALT_NORMAL, 8.0, 0.96)
	_asphalt_material.albedo_color = Color(0.50, 0.52, 0.50)
	_concrete_material = _textured_material(CONCRETE_DIFF, CONCRETE_NORMAL, 5.0, 0.9)
	_concrete_material.albedo_color = Color(0.71, 0.73, 0.70)
	_curb_material = _textured_material(CONCRETE_DIFF, CONCRETE_NORMAL, 1.0, 0.92)
	_curb_material.albedo_color = Color(0.67, 0.69, 0.66)
	_white_marking_material = _solid_material(Color(0.88, 0.88, 0.81), 0.82)
	_yellow_marking_material = _solid_material(Color(0.88, 0.61, 0.19), 0.86)
	_planter_material = _solid_material(Color(0.35, 0.39, 0.37), 0.91)
	_soil_material = _solid_material(Color(0.12, 0.105, 0.075), 1.0)
	_metal_material = _solid_material(Color(0.16, 0.21, 0.22), 0.55)
	_lamp_material = _solid_material(Color(0.98, 0.79, 0.46), 0.34)
	_bark_material = _textured_material(BARK_DIFF, BARK_NORMAL, 1.0, 0.94)

func _textured_material(color_map: Texture2D, normal_map: Texture2D, tiling: float, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = color_map
	material.normal_enabled = true
	material.normal_texture = normal_map
	material.roughness = roughness
	material.uv1_scale = Vector3(tiling, tiling, tiling)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return material

func _solid_material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _build_environment() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.name = "DaylightEnvironment"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.19, 0.36, 0.54)
	sky_material.sky_horizon_color = Color(0.58, 0.66, 0.70)
	sky_material.ground_bottom_color = Color(0.23, 0.26, 0.24)
	sky_material.ground_horizon_color = Color(0.53, 0.59, 0.59)
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.42, 0.47, 0.50)
	environment.ambient_light_energy = 0.36
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.57, 0.64, 0.67)
	environment.fog_density = 0.00065
	environment.fog_depth_begin = 80.0
	environment.fog_depth_end = 240.0
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "AfternoonSun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.88, 0.72)
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 32.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_blend_splits = true
	add_child(sun)

func _build_ground_and_street() -> void:
	_add_box("GroundCollision", Vector3(0.0, -0.27, 0.0), Vector3(WORLD_WIDTH, 0.54, WORLD_DEPTH), null, true, true)
	_add_plane("CityGround", Vector3(0.0, -0.015, 0.0), Vector2(WORLD_WIDTH, WORLD_DEPTH), _concrete_material)

	_add_plane("AsphaltRoad", Vector3(0.0, 0.012, STREET_CENTER_Z), Vector2(WORLD_WIDTH, STREET_WIDTH), _asphalt_material)
	var road_min_x := -WORLD_WIDTH * 0.5
	var road_max_x := WORLD_WIDTH * 0.5
	var north_road_edge_z := STREET_CENTER_Z - STREET_WIDTH * 0.5
	var south_road_edge_z := STREET_CENTER_Z + STREET_WIDTH * 0.5
	var curb_half_depth := ROAD_CURB_DEPTH * 0.5
	var north_sidewalk_center_z := north_road_edge_z - ROAD_CURB_DEPTH - NORTH_SIDEWALK_DEPTH * 0.5
	var south_sidewalk_center_z := south_road_edge_z + ROAD_CURB_DEPTH + SOUTH_SIDEWALK_DEPTH * 0.5
	var junction_gap_half_x := CROSS_STREET_SIDEWALK_OFFSET + CROSS_STREET_SIDEWALK_WIDTH * 0.5
	var junction_west_x := CITY_CROSS_STREET_X - junction_gap_half_x
	var junction_east_x := CITY_CROSS_STREET_X + junction_gap_half_x
	var sidewalk_segments := [Vector2(road_min_x, junction_west_x), Vector2(junction_east_x, road_max_x)]
	for index in range(sidewalk_segments.size()):
		var segment: Vector2 = sidewalk_segments[index]
		var segment_center_x := (segment.x + segment.y) * 0.5
		var segment_width := segment.y - segment.x
		var segment_name := "West" if index == 0 else "East"
		_add_plane("NorthSidewalk" + segment_name, Vector3(segment_center_x, 0.025, north_sidewalk_center_z), Vector2(segment_width, NORTH_SIDEWALK_DEPTH), _concrete_material)
		_add_plane("SouthSidewalk" + segment_name, Vector3(segment_center_x, 0.025, south_sidewalk_center_z), Vector2(segment_width, SOUTH_SIDEWALK_DEPTH), _concrete_material)
		_add_box("NorthCurb" + segment_name, Vector3(segment_center_x, 0.12, north_road_edge_z - curb_half_depth), Vector3(segment_width, 0.24, ROAD_CURB_DEPTH), _curb_material, false)
		_add_box("SouthCurb" + segment_name, Vector3(segment_center_x, 0.12, south_road_edge_z + curb_half_depth), Vector3(segment_width, 0.24, ROAD_CURB_DEPTH), _curb_material, false)
	for side_index in range(2):
		var side_x: float = -1.0 if side_index == 0 else 1.0
		var corner_x: float = CITY_CROSS_STREET_X + side_x * CROSS_STREET_SIDEWALK_OFFSET
		var horizontal_name := "West" if side_x < 0.0 else "East"
		_add_plane("JunctionSidewalkNorth" + horizontal_name, Vector3(corner_x, 0.025, north_sidewalk_center_z), Vector2(CROSS_STREET_SIDEWALK_WIDTH, NORTH_SIDEWALK_DEPTH), _concrete_material)
		_add_plane("JunctionSidewalkSouth" + horizontal_name, Vector3(corner_x, 0.025, south_sidewalk_center_z), Vector2(CROSS_STREET_SIDEWALK_WIDTH, SOUTH_SIDEWALK_DEPTH), _concrete_material)
	_add_plane("RestaurantParking", Vector3(-18.0, 0.012, -49.0), Vector2(26.0, 11.0), _asphalt_material)
	for index in range(0, 7):
		_add_box("ParkingStripe_%02d" % index, Vector3(-29.0 + float(index) * 3.2, 0.03, -46.5), Vector3(0.1, 0.02, 4.6), _white_marking_material, false)
	for x in [-WORLD_WIDTH * 0.5 + 1.5, WORLD_WIDTH * 0.5 - 1.5]:
		_add_box("WorldBoundary_%d" % int(x), Vector3(x, 2.0, 0.0), Vector3(0.5, 4.0, WORLD_DEPTH), null, true, false)
	for z in [-WORLD_DEPTH * 0.5 + 1.5, WORLD_DEPTH * 0.5 - 1.5]:
		_add_box("WorldBoundaryZ_%d" % int(z), Vector3(0.0, 2.0, z), Vector3(WORLD_WIDTH, 4.0, 0.5), null, true, false)
	for index in range(-5, 6):
		_add_box("CrosswalkStripe_%02d" % index, Vector3(float(index) * 0.69, 0.035, STREET_CENTER_Z), Vector3(0.36, 0.025, STREET_WIDTH - 0.7), _white_marking_material, false)
	for side in [-1.0, 1.0]:
		for index in range(0, int(WORLD_WIDTH / 12.0)):
			var segment_x := -WORLD_WIDTH * 0.5 + 6.0 + float(index) * 12.0
			if absf(segment_x) < 5.0 or absf(segment_x - CITY_CROSS_STREET_X) < 6.0:
				continue
			_add_box("CenterLine_%d_%02d" % [int(side), index], Vector3(segment_x, 0.033, STREET_CENTER_Z + side * 0.16), Vector3(6.0, 0.02, 0.09), _yellow_marking_material, false)

func _build_plaza_details() -> void:
	var plaza_tiles := _textured_material(CONCRETE_TILES_DIFF, CONCRETE_TILES_NORMAL, 3.5, 0.92)
	plaza_tiles.roughness_texture = CONCRETE_TILES_ROUGH
	plaza_tiles.albedo_color = Color(0.74, 0.76, 0.73)
	_add_plane("ExpandedPlazaPaving", Vector3(0.0, 0.006, 25.0), Vector2(60.0, 50.0), plaza_tiles)
	_build_fountain(Vector3(0.0, 0.0, 24.0))
	_build_plaza_ranking_boards()
	# A tactile strip guides pedestrians from the plaza toward the crossing.
	var tactile_material := _solid_material(Color(0.67, 0.49, 0.25), 0.92)
	for index in range(0, 6):
		_add_box("TactilePaving_%02d" % index, Vector3(0.0, 0.026, 2.2 - float(index) * 0.74), Vector3(0.82, 0.012, 0.64), tactile_material, false)
		for rib in range(0, 4):
			_add_box("TactileRib_%02d_%d" % [index, rib], Vector3(-0.28 + float(rib) * 0.19, 0.035, 2.2 - float(index) * 0.74), Vector3(0.035, 0.012, 0.48), _yellow_marking_material, false)

	# Subtle plaza bands break up the large paved area without obstructing movement.
	var dark_paver := _solid_material(Color(0.43, 0.47, 0.45), 0.96)
	for side in [-1.0, 1.0]:
		_add_box("PlazaInset_%d" % int(side), Vector3(side * 16.0, 0.008, 25.0), Vector3(0.12, 0.018, 44.0), dark_paver, false)
	for x in [-28.0, 28.0]:
		_add_box("PlazaEdgeInset_%d" % int(x), Vector3(x, 0.008, 25.0), Vector3(0.12, 0.018, 44.0), dark_paver, false)

	for x in [-4.5, 4.5]:
		_add_box("CrosswalkBollard_%d" % int(x), Vector3(x, 0.52, 1.6), Vector3(0.22, 1.04, 0.22), _metal_material, true, true)
		_add_box("BollardReflector_%d" % int(x), Vector3(x, 0.75, 1.6), Vector3(0.225, 0.16, 0.225), _yellow_marking_material, false)

func _build_plaza_ranking_boards() -> void:
	var frame := _solid_material(Color(0.12, 0.17, 0.18), 0.48)
	var trim := _solid_material(Color(0.60, 0.43, 0.20), 0.62)
	var screen := _solid_material(Color(0.025, 0.055, 0.065), 0.34)
	_build_plaza_ranking_board("RankingMoneyBoard", "RANKING • DINHEIRO", -8.0, Color(1.0, 0.77, 0.35), frame, trim, screen)
	_build_plaza_ranking_board("RankingLevelBoard", "RANKING • NÍVEL", 8.0, Color(0.48, 0.83, 0.92), frame, trim, screen)

func _build_plaza_ranking_board(node_name: String, heading: String, center_x: float, accent: Color, frame: Material, trim: Material, screen: Material) -> void:
	var board := Node3D.new()
	board.name = node_name
	board.position = Vector3(center_x, 0.0, 41.5)
	board.rotation.y = PI
	board.set_meta("ranking_kind", "dinheiro" if node_name == "RankingMoneyBoard" else "nivel")
	board.set_meta("live_data", false)
	add_child(board)

	_add_box_to(board, "SupportPostLeft", Vector3(-3.18, 1.92, -0.04), Vector3(0.28, 3.84, 0.38), frame, true)
	_add_box_to(board, "SupportPostRight", Vector3(3.18, 1.92, -0.04), Vector3(0.28, 3.84, 0.38), frame, true)
	_add_box_to(board, "BoardFrame", Vector3(0.0, 2.60, 0.0), Vector3(7.65, 3.75, 0.34), trim, true)
	_add_box_to(board, "DisplayScreen", Vector3(0.0, 2.60, 0.19), Vector3(7.27, 3.39, 0.08), screen, false)
	_add_box_to(board, "TopCap", Vector3(0.0, 4.57, -0.02), Vector3(7.90, 0.20, 0.54), frame, true)
	_add_box_to(board, "BaseFoot", Vector3(0.0, 0.12, -0.02), Vector3(7.90, 0.24, 0.68), frame, true)
	_add_ranking_collider(board, "DisplayCollision", Vector3(0.0, 2.60, 0.0), Vector3(7.65, 3.75, 0.38))
	_add_ranking_collider(board, "LeftPostCollision", Vector3(-3.18, 1.92, -0.04), Vector3(0.30, 3.84, 0.42))
	_add_ranking_collider(board, "RightPostCollision", Vector3(3.18, 1.92, -0.04), Vector3(0.30, 3.84, 0.42))

	_add_plaza_ranking_label(board, "RankingHeading", heading, Vector3(0.0, 3.70, 0.255), 34, accent, 0.010)
	_add_plaza_ranking_label(board, "ServerStatus", "SERVIDOR INDISPONÍVEL", Vector3(0.0, 2.50, 0.255), 25, Color(1.0, 0.39, 0.30), 0.010)
	_add_plaza_ranking_label(board, "RankingHint", "Conecte-se a uma sala para carregar o ranking", Vector3(0.0, 1.55, 0.255), 15, Color(0.79, 0.85, 0.84), 0.009)
	_add_plaza_ranking_label(board, "NoFakeDataNotice", "SEM DADOS ONLINE", Vector3(0.0, 1.05, 0.255), 13, Color(0.51, 0.62, 0.63), 0.009)

func _add_plaza_ranking_label(parent: Node3D, node_name: String, label_text: String, at: Vector3, font_size: int, color: Color, pixel_size: float) -> void:
	var label := Label3D.new()
	label.name = node_name
	label.text = label_text
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.position = at
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = color
	label.outline_size = 5
	label.outline_modulate = Color(0.015, 0.035, 0.04)
	parent.add_child(label)

func _add_ranking_collider(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = at
	var shape_node := CollisionShape3D.new()
	shape_node.name = "CollisionShape"
	var shape := BoxShape3D.new()
	shape.size = dimensions
	shape_node.shape = shape
	body.add_child(shape_node)
	parent.add_child(body)

func _build_fountain(at: Vector3) -> void:
	var fountain := Node3D.new()
	fountain.name = "PracaCentralFountain"
	fountain.position = at
	add_child(fountain)
	var stone := _textured_material(CONCRETE_TILES_DIFF, CONCRETE_TILES_NORMAL, 2.2, 0.58)
	stone.roughness_texture = CONCRETE_TILES_ROUGH
	stone.albedo_color = Color(0.38, 0.62, 0.82)
	var dark_stone := _solid_material(Color(0.08, 0.24, 0.39), 0.28)
	var brass := _solid_material(Color(0.57, 0.39, 0.16), 0.32)
	var water := ShaderMaterial.new()
	water.shader = FOUNTAIN_WATER_SHADER
	var water_glint := StandardMaterial3D.new()
	water_glint.albedo_color = Color(0.18, 0.55, 0.84, 0.88)
	water_glint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water_glint.roughness = 0.18
	water_glint.metallic = 0.0
	water_glint.emission_enabled = true
	water_glint.emission = Color(0.025, 0.11, 0.20)
	water_glint.emission_energy_multiplier = 0.10

	# Bacia ampla de pedra polida, com geometria circular de alta resolução.
	_add_cylinder(fountain, "FountainApron", Vector3(0.0, 0.12, 0.0), 4.75, 4.75, 0.24, 72, stone)
	_add_cylinder(fountain, "LowerPlinth", Vector3(0.0, 0.34, 0.0), 4.48, 4.48, 0.20, 72, dark_stone)
	_add_torus(fountain, "ApronBrassInlay", Vector3(0.0, 0.255, 0.0), 4.58, 0.035, brass)
	_add_cylinder(fountain, "BasinWall", Vector3(0.0, 0.79, 0.0), 4.38, 4.58, 0.80, 72, stone)
	_add_torus(fountain, "BasinRim", Vector3(0.0, 1.20, 0.0), 4.36, 0.16, stone)
	_add_torus(fountain, "BasinTrim", Vector3(0.0, 1.08, 0.0), 4.29, 0.045, brass)
	_add_cylinder(fountain, "BasinWater", Vector3(0.0, 1.25, 0.0), 4.12, 4.12, 0.035, 72, water)
	var basin_body := StaticBody3D.new()
	basin_body.name = "FountainBasinCollision"
	var basin_shape_node := CollisionShape3D.new()
	var basin_shape := CylinderShape3D.new()
	basin_shape.radius = 4.47
	basin_shape.height = 1.48
	basin_shape_node.shape = basin_shape
	basin_shape_node.position.y = 0.74
	basin_body.add_child(basin_shape_node)
	fountain.add_child(basin_body)

	# Base moldurada e coluna central de três níveis; raios altos evitam silhueta facetada.
	_add_cylinder(fountain, "InnerStep", Vector3(0.0, 1.38, 0.0), 1.92, 2.08, 0.42, 64, dark_stone)
	_add_torus(fountain, "InnerStepTrim", Vector3(0.0, 1.59, 0.0), 1.88, 0.095, brass)
	_add_cylinder(fountain, "LowerColumnBase", Vector3(0.0, 1.88, 0.0), 1.38, 1.55, 0.52, 64, stone)
	_add_torus(fountain, "LowerColumnRing", Vector3(0.0, 2.14, 0.0), 1.37, 0.085, brass)
	_add_cylinder(fountain, "ColumnShaft", Vector3(0.0, 2.74, 0.0), 0.56, 0.82, 0.90, 56, stone)
	_add_cylinder(fountain, "UpperBowlUnderside", Vector3(0.0, 3.30, 0.0), 1.30, 0.53, 0.38, 64, stone)
	_add_torus(fountain, "UpperBowlRim", Vector3(0.0, 3.50, 0.0), 1.28, 0.11, brass)
	_add_cylinder(fountain, "UpperBowlWater", Vector3(0.0, 3.52, 0.0), 1.13, 1.13, 0.028, 56, water)
	_add_cylinder(fountain, "CrownPedestal", Vector3(0.0, 3.82, 0.0), 0.43, 0.60, 0.48, 48, stone)
	_add_torus(fountain, "CrownCollar", Vector3(0.0, 4.02, 0.0), 0.47, 0.065, brass)
	_add_sphere(fountain, "Finial", Vector3(0.0, 4.24, 0.0), 0.23, brass)
	for angle_index in range(8):
		var angle := TAU * float(angle_index) / 8.0
		var jet_at := Vector3(cos(angle) * 1.22, 3.62, sin(angle) * 1.22)
		_add_cylinder(fountain, "OuterJet_%02d" % angle_index, jet_at + Vector3(0.0, 0.24, 0.0), 0.026, 0.04, 0.48, 16, water_glint)
		_add_sphere(fountain, "JetCap_%02d" % angle_index, jet_at + Vector3(0.0, 0.49, 0.0), 0.055, water_glint)
	_add_cylinder(fountain, "CrownJet", Vector3(0.0, 4.30, 0.0), 0.035, 0.05, 0.50, 20, water_glint)
	_fountain_water_drops.clear()
	for angle_index in range(8):
		var angle := TAU * float(angle_index) / 8.0
		var start := Vector3(cos(angle) * 1.22, 3.50, sin(angle) * 1.22)
		var finish := Vector3(cos(angle) * 3.65, 1.34, sin(angle) * 3.65)
		var waterfall := Node3D.new()
		waterfall.name = "FountainWaterfall_%02d" % angle_index
		fountain.add_child(waterfall)
		var fall_direction := (finish - start).normalized()
		for drop_index in range(6):
			var drop := _add_sphere(waterfall, "FountainCascadeDrop_%02d_%d" % [angle_index, drop_index], start, 0.058 if drop_index % 2 == 0 else 0.046, water_glint)
			drop.quaternion = Quaternion(Vector3.UP, fall_direction)
			drop.scale = Vector3(0.72, 1.55, 0.72)
			_fountain_water_drops.append(drop)
	for lamp_index in range(4):
		var angle := TAU * float(lamp_index) / 4.0 + PI * 0.25
		var lamp_at := Vector3(cos(angle) * 4.75, 0.25, sin(angle) * 4.75)
		_add_cylinder(fountain, "ApronBollard_%d" % lamp_index, lamp_at + Vector3(0.0, 0.18, 0.0), 0.085, 0.11, 0.36, 24, dark_stone)
		_add_sphere(fountain, "ApronLantern_%d" % lamp_index, lamp_at + Vector3(0.0, 0.43, 0.0), 0.11, brass)
	print("Fountain built: 72-segment basin, animated PBR water and eight jets")

func _update_fountain_water(delta: float) -> void:
	if _fountain_water_drops.is_empty():
		return
	_fountain_water_clock += delta
	for index in range(_fountain_water_drops.size()):
		var drop := _fountain_water_drops[index]
		if not is_instance_valid(drop):
			continue
		var angle := TAU * float(index / 6) / 8.0 + sin(_fountain_water_clock * 1.4 + float(index)) * 0.025
		var phase := fposmod(_fountain_water_clock * 0.82 + float(index % 6) / 6.0, 1.0)
		var radius := lerpf(1.22, 3.65, phase)
		var height := lerpf(3.50, 1.34, phase) - sin(phase * PI) * 0.08
		drop.position = Vector3(cos(angle) * radius, height, sin(angle) * radius)
		drop.scale = Vector3(0.72, 1.55, 0.72) * lerpf(0.78, 1.16, phase)

func _build_playground() -> void:
	var park := Node3D.new()
	park.name = "SantaAuroraPlayground"
	park.position = Vector3(-15.0, 0.0, 0.0)
	add_child(park)
	var rubber := _solid_material(Color(0.16, 0.25, 0.25), 0.96)
	var blue_rubber := _solid_material(Color(0.22, 0.37, 0.42), 0.96)
	var clay_rubber := _solid_material(Color(0.47, 0.30, 0.23), 0.96)
	var steel := _solid_material(Color(0.12, 0.18, 0.19), 0.46)
	steel.metallic = 0.62
	var timber := _solid_material(Color(0.40, 0.25, 0.15), 0.78)
	var safety_body := StaticBody3D.new()
	safety_body.name = "PlaygroundEquipmentCollision"
	park.add_child(safety_body)
	_add_box_to(park, "PlaygroundSafetySurface", Vector3(0.0, 0.055, 39.0), Vector3(28.0, 0.08, 18.0), rubber, false)
	_add_box_to(park, "PlaygroundBlueZone", Vector3(-7.0, 0.105, 39.0), Vector3(13.8, 0.025, 17.65), blue_rubber, false)
	_add_box_to(park, "PlaygroundClayZone", Vector3(7.0, 0.105, 39.0), Vector3(13.8, 0.025, 17.65), clay_rubber, false)

	# Cercamento baixo e vazado deixa a entrada sul livre e mantém o parque separado da fonte.
	for x in range(-14, 15, 2):
			for z in [30.0, 48.0]:
				if z == 30.0 and absf(float(x)) < 3.0:
					continue
				_add_park_box(park, safety_body, "FencePost_%d_%d" % [x, int(z)], Vector3(float(x), 0.55, z), Vector3(0.12, 1.1, 0.12), steel)
				if x < 14:
					_add_park_box(park, safety_body, "FenceRailLower_%d_%d" % [x, int(z)], Vector3(float(x) + 1.0, 0.4, z), Vector3(1.9, 0.09, 0.09), steel)
					_add_park_box(park, safety_body, "FenceRailUpper_%d_%d" % [x, int(z)], Vector3(float(x) + 1.0, 0.98, z), Vector3(1.9, 0.09, 0.09), steel)
	for side in [-1.0, 1.0]:
		for z in range(32, 49, 2):
			_add_park_box(park, safety_body, "FenceSidePost_%d_%d" % [int(side), z], Vector3(side * 14.0, 0.55, float(z)), Vector3(0.12, 1.1, 0.12), steel)
			_add_park_box(park, safety_body, "FenceSideRail_%d_%d" % [int(side), z], Vector3(side * 14.0, 0.68, float(z) + 1.0), Vector3(0.09, 0.09, 1.9), steel)

	# Balanços duplos, com quadro metálico, correntes e assentos com colisão.
	for frame_x in [-10.0, -4.0]:
		_add_park_beam(park, safety_body, "SwingBraceA_%d" % int(frame_x), Vector3(frame_x, 0.12, 37.7), Vector3(frame_x, 4.8, 39.0), 0.09, steel)
		_add_park_beam(park, safety_body, "SwingBraceB_%d" % int(frame_x), Vector3(frame_x, 0.12, 40.3), Vector3(frame_x, 4.8, 39.0), 0.09, steel)
	_add_park_beam(park, safety_body, "SwingTopBar", Vector3(-10.0, 4.8, 39.0), Vector3(-4.0, 4.8, 39.0), 0.11, steel)
	for seat_x in [-8.0, -6.0]:
		for chain_z in [38.78, 39.22]:
			_add_park_beam(park, safety_body, "SwingChain_%d_%d" % [int(seat_x), int(chain_z * 10.0)], Vector3(seat_x, 4.48, chain_z), Vector3(seat_x, 1.28, chain_z), 0.025, steel)
		_add_park_box(park, safety_body, "SwingSeat_%d" % int(seat_x), Vector3(seat_x, 1.17, 39.0), Vector3(0.95, 0.16, 0.48), timber)

	# Torre de escorregador com plataforma, escada, corrimãos e rampa inclinada.
		for x in [4.2, 7.8]:
			for z in [37.8, 40.2]:
				_add_park_box(park, safety_body, "SlideTowerPost_%d_%d" % [int(x * 10.0), int(z * 10.0)], Vector3(x, 1.0, z), Vector3(0.16, 2.0, 0.16), steel)
		_add_park_box(park, safety_body, "SlidePlatform", Vector3(6.0, 2.02, 39.0), Vector3(3.8, 0.18, 3.0), timber)
		_add_park_box(park, safety_body, "SlideRamp", Vector3(6.0, 1.02, 41.8), Vector3(1.55, 0.16, 4.6), blue_rubber, Vector3(deg_to_rad(25.0), 0.0, 0.0))
		for x in [5.05, 6.95]:
			_add_park_beam(park, safety_body, "SlideHandrail_%d" % int(x * 10.0), Vector3(x, 2.22, 40.0), Vector3(x, 0.16, 43.7), 0.07, steel)
		for step in range(10):
			var stair_y := 0.15 + float(step) * 0.18
			var stair_z := 42.2 - float(step) * 0.30
			_add_park_box(park, safety_body, "SlideStair_%d" % step, Vector3(8.65, stair_y, stair_z), Vector3(0.95, 0.30, 0.66), timber)
		for rail_x in [8.2, 9.1]:
			_add_park_beam(park, safety_body, "SlideStairRail_%d" % int(rail_x * 10.0), Vector3(rail_x, 0.30, 43.0), Vector3(rail_x, 2.12, 39.2), 0.055, steel)

	# Trepa-trepa baixo com degraus e barras de apoio arredondadas.
	for x in [-2.1, 2.1]:
		for z in [44.1, 46.9]:
			_add_park_box(park, safety_body, "ClimberPost_%d_%d" % [int(x * 10.0), int(z * 10.0)], Vector3(x, 1.3, z), Vector3(0.14, 2.6, 0.14), steel)
	for z in [44.1, 46.9]:
		_add_park_beam(park, safety_body, "ClimberTopRail_%d" % int(z * 10.0), Vector3(-2.1, 2.55, z), Vector3(2.1, 2.55, z), 0.07, steel)
	for rung in range(1, 6):
		_add_park_beam(park, safety_body, "ClimberRung_%d" % rung, Vector3(-2.0, float(rung) * 0.38, 44.2), Vector3(2.0, float(rung) * 0.38, 44.2), 0.035, steel)

	# Gangorra de madeira com fulcro robusto, posicionada longe da entrada e da fonte.
	_add_park_beam(park, safety_body, "SeesawFulcrum", Vector3(0.0, 0.18, 33.8), Vector3(0.0, 0.92, 33.8), 0.16, steel)
	_add_park_box(park, safety_body, "SeesawBoard", Vector3(0.0, 0.94, 33.8), Vector3(4.7, 0.16, 0.42), timber, Vector3(0.0, 0.0, deg_to_rad(-4.0)))
	for side in [-1.0, 1.0]:
		_add_park_box(park, safety_body, "SeesawSeat_%d" % int(side), Vector3(side * 2.0, 1.08, 33.8), Vector3(0.6, 0.12, 0.62), steel)
		_add_park_beam(park, safety_body, "SeesawHandle_%d" % int(side), Vector3(side * 2.0, 1.12, 33.8), Vector3(side * 2.0, 1.55, 33.8), 0.035, steel)
	_add_playground_interaction_zone(park, "SwingRideZone", "swing", "balanço", Vector3(-8.0, 0.1, 39.0), 4.2)
	_add_playground_interaction_zone(park, "SlideRideZone", "slide", "escorregador", Vector3(6.0, 0.1, 41.0), 4.4)
	_add_playground_interaction_zone(park, "ClimberRideZone", "climber", "trepa-trepa", Vector3(0.0, 0.1, 45.0), 3.8)
	_add_playground_interaction_zone(park, "SeesawRideZone", "seesaw", "gangorra", Vector3(0.0, 0.1, 33.8), 3.8)
	print("Playground built: fenced 28 x 18 m play area with swings, slide, climber and seesaw")

func _add_playground_interaction_zone(park: Node3D, node_name: String, activity_id: String, display_name: String, at: Vector3, radius: float) -> void:
	var zone := Area3D.new()
	zone.name = node_name
	zone.position = at
	zone.collision_layer = 0
	zone.collision_mask = 0
	zone.monitoring = false
	zone.monitorable = false
	zone.set_meta("activity_id", activity_id)
	zone.set_meta("display_name", display_name)
	zone.set_meta("interaction_radius", radius)
	park.add_child(zone)
	_playground_interaction_areas.append(zone)

func _add_park_box(parent: Node3D, collision_body: StaticBody3D, node_name: String, at: Vector3, size: Vector3, material: Material, angles: Vector3 = Vector3.ZERO) -> void:
	var mesh_instance := _add_box_to(parent, node_name, at, size, material, true)
	mesh_instance.rotation = angles
	var collision := CollisionShape3D.new()
	collision.name = node_name + "Collision"
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = at
	collision.rotation = angles
	collision_body.add_child(collision)

func _add_park_beam(parent: Node3D, collision_body: StaticBody3D, node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material) -> void:
	var direction := finish - start
	if direction.length() < 0.001:
		return
	var center := (start + finish) * 0.5
	var orientation := Quaternion(Vector3.UP, direction.normalized())
	var beam := _add_cylinder(parent, node_name, center, radius, radius, direction.length(), 24, material)
	beam.quaternion = orientation
	var collision := CollisionShape3D.new()
	collision.name = node_name + "Collision"
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = direction.length()
	collision.shape = shape
	collision.position = center
	collision.quaternion = orientation
	collision_body.add_child(collision)

func _place_shops() -> void:
	var restaurant := RESTAURANT_SCENE.instantiate() as Node3D
	restaurant.name = "BurgerPizRestaurant"
	restaurant.position = RESTAURANT_ORIGIN
	restaurant.set_meta("store_kind", "burgerpiz")
	restaurant.set_meta("cashier_local_position", Vector3(-0.95, 0.0, 8.15))
	add_child(restaurant)
	var visible_meshes := _trim_burgerpiz_to_restaurant(restaurant)
	_add_back_building_collisions(restaurant)
	var restaurant_tris := _add_trimesh_collision(restaurant, RESTAURANT_DOORWAY, "RestaurantCollision")

	var store_parts := _build_boutique()
	_add_interior_light("RestaurantInteriorLight", Vector3(-18.0, 3.4, -27.0), 24.0)
	_add_interior_light("StoreInteriorLight", Vector3(21.0, 4.2, -20.5), 19.0)
	_build_storefront("ArmariaSantaAurora", "ARMARIA", "SANTA AURORA", Vector3(-65.0, 0.0, -18.1), Color(0.48, 0.40, 0.31), Color(0.21, 0.32, 0.31), "armaria")
	_build_storefront("MercadoSantaAurora", "MERCADO", "BOM PREÇO", Vector3(-43.0, 0.0, -18.1), Color(0.73, 0.67, 0.53), Color(0.18, 0.39, 0.29), "mercado")
	_build_storefront("FarmaciaSantaAurora", "FARMÁCIA", "SANTA AURORA", Vector3(43.0, 0.0, -18.1), Color(0.79, 0.78, 0.68), Color(0.18, 0.43, 0.39), "farmacia")
	_build_storefront("OficinaSantaAurora", "OFICINA", "AUTO CENTER", Vector3(65.0, 0.0, -18.1), Color(0.51, 0.56, 0.55), Color(0.24, 0.34, 0.40), "oficina")
	_add_store_managers()
	_add_burgerpiz_employees(restaurant)
	print("Town dressing: BurgerPiz %d nearby MeshInstances; restaurant collision tris=%d; boutique collision boxes=%d; four accessible furnished shops" % [visible_meshes, restaurant_tris, store_parts])

func _add_store_managers() -> void:
	var managers := [
		{"store": "ModasSantaAurora", "node": "BoutiqueManager", "name": "Daniela", "job": "GERENTE DE MODA", "color": Color(0.39, 0.10, 0.19), "style": "boutique", "gender": "Feminino", "position": Vector3(0.0, 0.05, -3.65)},
		{"store": "ArmariaSantaAurora", "node": "ArmoryManager", "name": "Ricardo", "job": "ATENDENTE DA ARMARIA", "color": Color(0.13, 0.21, 0.30), "style": "security", "gender": "Masculino", "position": Vector3(0.0, 0.05, -2.0)},
		{"store": "MercadoSantaAurora", "node": "MarketManager", "name": "Valdir", "job": "CAIXA DO MERCADO", "color": Color(0.13, 0.34, 0.22), "style": "cashier", "gender": "Masculino", "position": Vector3(0.0, 0.05, -2.0)},
		{"store": "FarmaciaSantaAurora", "node": "PharmacyManager", "name": "Bianca", "job": "FARMACÊUTICA", "color": Color(0.78, 0.84, 0.78), "style": "pharmacist", "gender": "Feminino", "position": Vector3(0.0, 0.05, -2.0)},
		{"store": "OficinaSantaAurora", "node": "WorkshopManager", "name": "César", "job": "MECÂNICO", "color": Color(0.22, 0.30, 0.34), "style": "mechanic", "gender": "Masculino", "position": Vector3(0.0, 0.05, -2.0)},
	]
	for data in managers:
		var store := get_node_or_null(String(data["store"])) as Node3D
		if store == null:
			push_warning("Loja ausente para NPC gerente: " + String(data["store"]))
			continue
		_spawn_workplace_npc(store, String(data["node"]), String(data["name"]), String(data["job"]), data["position"], data["color"], String(data["style"]), String(data["gender"]))

func _add_burgerpiz_employees(restaurant: Node3D) -> void:
	var attendants := [
		{"node": "Attendant_01", "name": "Lívia", "position": Vector3(-2.05, 0.04, 8.15), "color": Color(0.63, 0.16, 0.13), "gender": "Feminino"},
		{"node": "Attendant_02", "name": "Rafael", "position": Vector3(0.15, 0.04, 8.15), "color": Color(0.12, 0.32, 0.38), "gender": "Masculino"},
	]
	for data in attendants:
		_spawn_workplace_npc(restaurant, String(data["node"]), String(data["name"]), "ATENDENTE", data["position"], data["color"], "attendant", String(data["gender"]))
	var chefs := [
		{"node": "Chef_01", "name": "Bruno", "position": Vector3(-0.65, 0.04, 5.55), "gender": "Masculino"},
		{"node": "Chef_02", "name": "Caio", "position": Vector3(0.95, 0.04, 5.55), "gender": "Masculino"},
		{"node": "Chef_03", "name": "Diego", "position": Vector3(2.55, 0.04, 5.55), "gender": "Feminino"},
		{"node": "Chef_04", "name": "Elias", "position": Vector3(-0.65, 0.04, 3.15), "gender": "Feminino"},
		{"node": "Chef_05", "name": "Fábio", "position": Vector3(0.95, 0.04, 3.15), "gender": "Masculino"},
		{"node": "Chef_06", "name": "Guilherme", "position": Vector3(2.55, 0.04, 3.15), "gender": "Feminino"},
	]
	for data in chefs:
		_spawn_workplace_npc(restaurant, String(data["node"]), String(data["name"]), "COZINHEIRO", data["position"], Color(0.89, 0.86, 0.76), "chef", String(data["gender"]))

func _spawn_workplace_npc(parent: Node3D, node_name: String, employee_name: String, job_title: String, at: Vector3, uniform_color: Color, style: String, gender: String) -> Node3D:
	var employee := Node3D.new()
	employee.name = node_name
	employee.position = at
	employee.add_to_group("workplace_employees")
	employee.set_meta("employee_name", employee_name)
	employee.set_meta("job_title", job_title)
	employee.set_meta("uniform_style", style)
	employee.set_meta("employee_gender", gender)
	employee.set_meta("employee_color", uniform_color)
	employee.set_meta("work_key", parent.name + "/" + node_name)
	var rewards := _get_job_reward(style)
	employee.set_meta("shift_money_reward", rewards.x)
	employee.set_meta("shift_xp_reward", rewards.y)
	parent.add_child(employee)
	var is_feminine := gender == "Feminino"
	var avatar_scene := FEMALE_NPC_AVATAR_SCENE if is_feminine else MALE_NPC_AVATAR_SCENE
	var avatar := avatar_scene.instantiate() as Node3D
	avatar.name = "EmployeeAvatar"
	avatar.scale = Vector3.ONE * (NPC_AVATAR_HEIGHT / FEMALE_NPC_MODEL_HEIGHT if is_feminine else NPC_AVATAR_HEIGHT / MALE_NPC_MODEL_HEIGHT)
	avatar.rotation.y = 0.0
	avatar.set_meta("profile_gender", gender)
	avatar.set_meta("model_resource", "res://assets/modelos/avatar_feminino_usuario.glb" if is_feminine else "res://assets/modelos/avatar_masculino_usuario.glb")
	employee.add_child(avatar)
	if not is_feminine:
		_relax_male_npc_pose(avatar)
	_add_job_uniform(avatar, style, uniform_color)
	var name_tag := Label3D.new()
	name_tag.name = "EmployeeNameTag"
	name_tag.text = employee_name + "\n" + job_title
	name_tag.font_size = 17
	name_tag.pixel_size = 0.005
	name_tag.position = Vector3(0.0, 1.86, 0.0)
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.modulate = Color(0.98, 0.94, 0.81)
	name_tag.outline_size = 4
	name_tag.outline_modulate = Color(0.03, 0.05, 0.05)
	employee.add_child(name_tag)
	return employee

func _get_job_reward(style: String) -> Vector2i:
	var rewards := {
		"boutique": Vector2i(150, 35),
		"security": Vector2i(180, 40),
		"cashier": Vector2i(120, 25),
		"pharmacist": Vector2i(160, 35),
		"mechanic": Vector2i(200, 45),
		"attendant": Vector2i(100, 20),
		"chef": Vector2i(130, 25)
	}
	return rewards.get(style, Vector2i(100, 20))

func _relax_male_npc_pose(avatar: Node3D) -> void:
	var skeleton := avatar.find_child("Skeleton3D", true, false) as Skeleton3D
	if skeleton == null:
		return
	for bone_name in ["LeftArm_013", "RightArm_039"]:
		var bone_index := skeleton.find_bone(bone_name)
		if bone_index < 0:
			continue
		var direction := 1.0
		skeleton.set_bone_pose_rotation(bone_index, skeleton.get_bone_pose_rotation(bone_index) * Quaternion(Vector3.RIGHT, deg_to_rad(70.0 * direction)))
	skeleton.force_update_all_bone_transforms()

func _add_job_uniform(avatar: Node3D, style: String, uniform_color: Color) -> void:
	_recolor_imported_uniform(avatar, uniform_color)
	var shirt := CapsuleMesh.new()
	shirt.radius = 0.145
	shirt.height = 0.42
	shirt.radial_segments = 20
	_add_npc_uniform_mesh(avatar, "JobUniformTop", shirt, _solid_material(uniform_color, 0.78), Vector3(0.0, 0.61, 0.0), Vector3(0.82, 1.0, 0.90))
	match style:
		"chef":
			_add_work_apron(avatar, Color(0.14, 0.18, 0.18))
			_add_work_hat(avatar, "ChefToque", Color(0.95, 0.94, 0.89), Color(0.84, 0.83, 0.77))
		"attendant":
			_add_work_apron(avatar, Color(0.20, 0.24, 0.23))
			_add_work_hat(avatar, "ServiceCap", Color(0.13, 0.19, 0.20), uniform_color.darkened(0.18))
		"cashier":
			_add_work_apron(avatar, Color(0.15, 0.24, 0.18))
		"pharmacist":
			_add_work_apron(avatar, Color(0.92, 0.92, 0.86))
			_add_uniform_edge(avatar, "PharmacyCoatTrim", Color(0.15, 0.43, 0.35))
		"mechanic":
			_add_work_apron(avatar, Color(0.18, 0.21, 0.22))
			_add_uniform_edge(avatar, "MechanicReflectiveTrim", Color(0.93, 0.64, 0.18))
			_add_work_hat(avatar, "MechanicCap", Color(0.18, 0.22, 0.24), Color(0.27, 0.34, 0.36))
		"security":
			_add_uniform_edge(avatar, "SecurityBelt", Color(0.07, 0.10, 0.13))
		"boutique":
			_add_uniform_edge(avatar, "BoutiqueWaistDetail", Color(0.77, 0.60, 0.34))
		"reception":
			_add_uniform_edge(avatar, "ReceptionScarf", Color(0.69, 0.52, 0.30))

func _recolor_imported_uniform(avatar: Node3D, uniform_color: Color) -> void:
	for mesh_item in avatar.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := mesh_item as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var mesh_name := mesh_instance.mesh.resource_name.to_lower()
		var part_color := uniform_color
		if mesh_name.contains("outfit_bottom"):
			part_color = uniform_color.darkened(0.48)
		elif not mesh_name.contains("outfit_top"):
			continue
		for surface_index in range(mesh_instance.mesh.get_surface_count()):
			var source_material := mesh_instance.get_active_material(surface_index) as StandardMaterial3D
			var work_material := source_material.duplicate() as StandardMaterial3D if source_material != null else _solid_material(part_color, 0.78)
			work_material.albedo_color = part_color
			work_material.roughness = maxf(work_material.roughness, 0.72)
			mesh_instance.set_surface_override_material(surface_index, work_material)

func _add_work_apron(avatar: Node3D, color: Color) -> void:
	var apron := BoxMesh.new()
	apron.size = Vector3(0.245, 0.34, 0.025)
	_add_npc_uniform_mesh(avatar, "WorkApron", apron, _solid_material(color, 0.88), Vector3(0.0, 0.49, -0.145), Vector3(1.0, 1.0, 1.0))

func _add_work_hat(avatar: Node3D, node_prefix: String, band_color: Color, crown_color: Color) -> void:
	var head_position := _get_avatar_head_position(avatar)
	var band_y := head_position.y + 0.105
	var band := CylinderMesh.new()
	band.top_radius = 0.112 if node_prefix == "ChefToque" else 0.10
	band.bottom_radius = 0.128 if node_prefix == "ChefToque" else 0.12
	band.height = 0.055
	band.radial_segments = 20
	_add_npc_uniform_mesh(avatar, node_prefix + "Band", band, _solid_material(band_color, 0.78), Vector3(head_position.x, band_y, head_position.z))
	var crown := SphereMesh.new()
	crown.radius = 0.118 if node_prefix == "ChefToque" else 0.105
	crown.height = 0.22 if node_prefix == "ChefToque" else 0.14
	crown.radial_segments = 20
	_add_npc_uniform_mesh(avatar, node_prefix + "Crown", crown, _solid_material(crown_color, 0.80), Vector3(head_position.x, band_y + 0.105, head_position.z), Vector3(1.0, 0.78, 1.0))
	if node_prefix == "ChefToque":
		var pleat := SphereMesh.new()
		pleat.radius = 0.072
		pleat.height = 0.16
		pleat.radial_segments = 16
		for index in range(3):
			var x_offset := float(index - 1) * 0.075
			_add_npc_uniform_mesh(avatar, "ChefToquePleat_%d" % index, pleat, _solid_material(crown_color.lightened(0.035), 0.80), Vector3(head_position.x + x_offset, band_y + 0.12, head_position.z), Vector3(0.8, 1.0, 0.8))

func _get_avatar_head_position(avatar: Node3D) -> Vector3:
	var skeleton := avatar.find_child("Skeleton3D", true, false) as Skeleton3D
	if skeleton == null:
		return Vector3(0.0, 1.48, 0.0)
	for bone_index in range(skeleton.get_bone_count()):
		if skeleton.get_bone_name(bone_index).to_lower().begins_with("head_") or skeleton.get_bone_name(bone_index).to_lower() == "head":
			var head_global := skeleton.global_transform * skeleton.get_bone_global_pose(bone_index).origin
			return avatar.to_local(head_global)
	return Vector3(0.0, 1.48, 0.0)

func _add_uniform_edge(avatar: Node3D, node_name: String, color: Color) -> void:
	var edge := BoxMesh.new()
	edge.size = Vector3(0.25, 0.035, 0.025)
	var at := Vector3(0.0, 0.39, -0.15)
	if node_name == "SecurityBelt":
		edge.size = Vector3(0.30, 0.055, 0.20)
		at = Vector3(0.0, 0.42, 0.0)
	elif node_name == "MechanicReflectiveTrim":
		edge.size = Vector3(0.27, 0.055, 0.035)
		at = Vector3(0.0, 0.49, -0.13)
	elif node_name == "PharmacyCoatTrim":
		edge.size = Vector3(0.035, 0.25, 0.025)
		at = Vector3(0.075, 0.62, -0.155)
	elif node_name == "ReceptionScarf":
		edge.size = Vector3(0.045, 0.20, 0.035)
		at = Vector3(0.0, 0.65, -0.155)
	_add_npc_uniform_mesh(avatar, node_name, edge, _solid_material(color, 0.76), at)

func _add_npc_uniform_mesh(parent: Node3D, node_name: String, mesh: Mesh, material: Material, at: Vector3, mesh_scale: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = mesh_scale
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance

func _build_hotel_reception() -> void:
	var hotel := Node3D.new()
	hotel.name = "HotelSantaAurora"
	hotel.position = Vector3(-11.5, 0.0, 64.0)
	hotel.rotation.y = PI
	hotel.scale = Vector3.ONE * 1.08
	add_child(hotel)
	var wall := _textured_material(PAINTED_PLASTER_DIFF, PAINTED_PLASTER_NORMAL, 1.35, 0.91)
	wall.roughness_texture = PAINTED_PLASTER_ROUGH
	wall.albedo_color = Color(0.72, 0.69, 0.59)
	var stone := _textured_material(CONCRETE_TILES_DIFF, CONCRETE_TILES_NORMAL, 2.5, 0.9)
	stone.roughness_texture = CONCRETE_TILES_ROUGH
	var wood := _solid_material(Color(0.27, 0.16, 0.10), 0.7)
	var brass := _solid_material(Color(0.61, 0.43, 0.21), 0.34)
	var green := _solid_material(Color(0.08, 0.23, 0.20), 0.58)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.45, 0.70, 0.72, 0.28)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.16
	glass.metallic = 0.1
	var structure := StaticBody3D.new()
	structure.name = "HotelReceptionStructureCollision"
	hotel.add_child(structure)
	_add_box_to(hotel, "HotelLobbyFloor", Vector3(0.0, 0.045, 0.0), Vector3(16.0, 0.09, 10.0), stone, false)
	_add_box_to(hotel, "HotelRoof", Vector3(0.0, 6.2, 0.0), Vector3(16.6, 0.35, 10.6), green, true)
	_add_box_to(hotel, "HotelBackWall", Vector3(0.0, 3.1, -4.8), Vector3(16.0, 6.2, 0.4), wall, true)
	_add_box_to(hotel, "HotelLeftWall", Vector3(-7.8, 3.1, 0.0), Vector3(0.4, 6.2, 9.6), wall, true)
	_add_box_to(hotel, "HotelRightWall", Vector3(7.8, 3.1, 0.0), Vector3(0.4, 6.2, 9.6), wall, true)
	_store_collision_box(structure, "HotelBackWallShape", Vector3(0.0, 3.1, -4.8), Vector3(16.0, 6.2, 0.4))
	_store_collision_box(structure, "HotelLeftWallShape", Vector3(-7.8, 3.1, 0.0), Vector3(0.4, 6.2, 9.6))
	_store_collision_box(structure, "HotelRightWallShape", Vector3(7.8, 3.1, 0.0), Vector3(0.4, 6.2, 9.6))

	# Fachada de hotel com vitrine envidraçada, pórtico e vão central acessível.
	for side in [-1.0, 1.0]:
		var window_x: float = side * 4.35
		_add_box_to(hotel, "HotelFrontPier_%d" % int(side), Vector3(side * 6.95, 2.85, 4.8), Vector3(1.7, 5.7, 0.42), wall, true)
		_store_collision_box(structure, "HotelFrontPierShape_%d" % int(side), Vector3(side * 6.95, 2.85, 4.8), Vector3(1.7, 5.7, 0.42))
		_add_box_to(hotel, "HotelWindowGlass_%d" % int(side), Vector3(window_x, 2.75, 4.82), Vector3(3.25, 3.25, 0.06), glass, false)
		_store_collision_box(structure, "HotelWindowShape_%d" % int(side), Vector3(window_x, 2.75, 4.82), Vector3(3.25, 3.25, 0.12))
		_add_box_to(hotel, "HotelWindowSill_%d" % int(side), Vector3(window_x, 0.67, 4.8), Vector3(3.45, 1.25, 0.42), wall, true)
		_store_collision_box(structure, "HotelWindowSillShape_%d" % int(side), Vector3(window_x, 0.67, 4.8), Vector3(3.45, 1.25, 0.42))
		_add_box_to(hotel, "HotelWindowHeader_%d" % int(side), Vector3(window_x, 4.82, 4.8), Vector3(3.45, 1.2, 0.42), wall, true)
		_store_collision_box(structure, "HotelWindowHeaderShape_%d" % int(side), Vector3(window_x, 4.82, 4.8), Vector3(3.45, 1.2, 0.42))
		_add_box_to(hotel, "HotelWindowTrim_%d" % int(side), Vector3(window_x, 2.75, 5.05), Vector3(3.55, 0.09, 0.07), brass, false)
		_add_box_to(hotel, "HotelDoorJamb_%d" % int(side), Vector3(side * 1.88, 1.45, 4.82), Vector3(0.22, 2.9, 0.4), brass, true)
		_store_collision_box(structure, "HotelDoorJambShape_%d" % int(side), Vector3(side * 1.88, 1.45, 4.82), Vector3(0.22, 2.9, 0.4))
		var hinge := AnimatableBody3D.new()
		hinge.name = "HotelAutomaticDoor_%d" % int(side)
		hinge.sync_to_physics = true
		hinge.position = Vector3(side * 0.9, 0.0, 4.82)
		hinge.set_meta("open_angle", PI * 0.5 * -side)
		var leaf_center := Vector3(-side * 0.82, 1.34, 0.0)
		_add_box_to(hinge, "HotelTemperedGlassDoor", leaf_center, Vector3(1.58, 2.65, 0.1), glass, false)
		var door_collision := CollisionShape3D.new()
		var door_shape := BoxShape3D.new()
		door_shape.size = Vector3(1.58, 2.65, 0.1)
		door_collision.shape = door_shape
		door_collision.position = leaf_center
		hinge.add_child(door_collision)
		hotel.add_child(hinge)
		_swing_door_pivots.append(hinge)
	_add_box_to(hotel, "HotelDoorHeader", Vector3(0.0, 4.82, 4.8), Vector3(3.85, 1.2, 0.42), wall, true)
	_store_collision_box(structure, "HotelDoorHeaderShape", Vector3(0.0, 4.82, 4.8), Vector3(3.85, 1.2, 0.42))
	_add_box_to(hotel, "HotelSignBand", Vector3(0.0, 5.83, 5.0), Vector3(11.2, 1.15, 0.35), green, false)
	_add_boutique_label(hotel, "HotelName", "HOTEL SANTA AURORA", Vector3(0.0, 5.83, 5.21), 34, Color(0.96, 0.86, 0.62))
	_add_box_to(hotel, "HotelCanopy", Vector3(0.0, 4.22, 5.45), Vector3(7.0, 0.18, 1.15), brass, false)
	_add_box_to(hotel, "HotelReceptionCounter", Vector3(0.0, 0.58, -1.65), Vector3(5.8, 1.16, 1.15), wood, false)
	_add_box_to(hotel, "HotelReceptionCounterTop", Vector3(0.0, 1.2, -1.65), Vector3(6.0, 0.12, 1.3), brass, false)
	_add_box_to(hotel, "HotelReceptionDeskInset", Vector3(0.0, 0.83, -1.02), Vector3(4.8, 0.34, 0.08), green, false)
	_add_box_to(hotel, "HotelLobbyRug", Vector3(0.0, 0.03, -3.1), Vector3(7.8, 0.025, 2.3), green, false)
	_add_box_to(hotel, "HotelExteriorWalk", Vector3(0.0, 0.025, 6.0), Vector3(5.5, 0.05, 2.0), stone, false)
	_add_interior_light("HotelReceptionWarmLight", Vector3(-11.5, 4.6, 64.0), 15.0)

	var receptionist := Area3D.new()
	receptionist.name = "HotelReceptionist"
	receptionist.position = Vector3(0.0, 0.0, 0.5)
	receptionist.collision_layer = 0
	receptionist.collision_mask = 1
	receptionist.monitoring = true
	var proximity := CollisionShape3D.new()
	proximity.name = "GreetingRange"
	var proximity_shape := SphereShape3D.new()
	proximity_shape.radius = 9.0
	proximity.shape = proximity_shape
	proximity.position.y = 1.0
	receptionist.add_child(proximity)
	var avatar := FEMALE_NPC_AVATAR_SCENE.instantiate() as Node3D
	avatar.name = "ReceptionistAvatar"
	avatar.scale = Vector3.ONE * (NPC_AVATAR_HEIGHT / FEMALE_NPC_MODEL_HEIGHT)
	avatar.rotation.y = 0.0
	avatar.set_meta("profile_gender", "Feminino")
	avatar.set_meta("model_resource", "res://assets/modelos/avatar_feminino_usuario.glb")
	receptionist.add_child(avatar)
	_add_job_uniform(avatar, "reception", Color(0.12, 0.29, 0.33))
	_hotel_subtitle = Label3D.new()
	_hotel_subtitle.name = "ReceptionistGreetingSubtitle"
	_hotel_subtitle.text = "Olá, seja muito bem-vindo ao Hotel Santa Aurora!\nEu sou a Ana, recepcionista."
	_hotel_subtitle.font_size = 23
	_hotel_subtitle.pixel_size = 0.009
	_hotel_subtitle.position = Vector3(0.0, 2.45, 0.5)
	_hotel_subtitle.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hotel_subtitle.modulate = Color(1.0, 0.96, 0.83)
	_hotel_subtitle.outline_size = 6
	_hotel_subtitle.outline_modulate = Color(0.04, 0.08, 0.07)
	_hotel_subtitle.visible = false
	receptionist.add_child(_hotel_subtitle)
	_hotel_greeting_player = AudioStreamPlayer3D.new()
	_hotel_greeting_player.name = "HotelReceptionistVoice"
	_hotel_greeting_player.stream = HOTEL_GREETING_AUDIO
	_hotel_greeting_player.position = Vector3(0.0, 1.55, 0.5)
	_hotel_greeting_player.volume_db = -1.0
	_hotel_greeting_player.unit_size = 6.0
	_hotel_greeting_player.max_distance = 20.0
	_hotel_greeting_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_hotel_greeting_player.finished.connect(_on_hotel_greeting_finished)
	receptionist.add_child(_hotel_greeting_player)
	receptionist.body_entered.connect(_on_hotel_reception_body_entered)
	receptionist.body_exited.connect(_on_hotel_reception_body_exited)
	_receptionist_area = receptionist
	hotel.add_child(receptionist)
	print("Hotel reception built at rear plaza with human NPC, proximity greeting and Brazilian Portuguese audio")

func _on_hotel_reception_body_entered(body: Node3D) -> void:
	if body != _player or _hotel_greeting_player == null:
		return
	_hotel_subtitle.visible = true
	if _hotel_greeting_player.playing:
		_hotel_greeting_player.stop()
	_hotel_greeting_player.play()

func _on_hotel_reception_body_exited(body: Node3D) -> void:
	if body != _player:
		return
	if _hotel_greeting_player != null and _hotel_greeting_player.playing:
		_hotel_greeting_player.stop()
	if is_instance_valid(_hotel_subtitle):
		_hotel_subtitle.visible = false

func _on_hotel_greeting_finished() -> void:
	if is_instance_valid(_hotel_subtitle):
		_hotel_subtitle.visible = false

func _get_nearest_playground_zone() -> Area3D:
	var nearest: Area3D
	var nearest_distance := INF
	for zone in _playground_interaction_areas:
		if not is_instance_valid(zone):
			continue
		var distance := _player.global_position.distance_to(zone.global_position)
		if distance < nearest_distance:
			nearest = zone
			nearest_distance = distance
	return nearest

func _get_nearest_workplace_employee(max_distance: float = 4.5) -> Node3D:
	var nearest: Node3D
	var nearest_distance := max_distance
	for worker_node in get_tree().get_nodes_in_group("workplace_employees"):
		var worker := worker_node as Node3D
		if worker == null or not is_instance_valid(worker):
			continue
		var distance := Vector3(_player.global_position.x - worker.global_position.x, 0.0, _player.global_position.z - worker.global_position.z).length()
		if distance < nearest_distance:
			nearest = worker
			nearest_distance = distance
	return nearest

func _get_work_cooldown_remaining(employee: Node3D) -> int:
	if employee == null:
		return 0
	var key := String(employee.get_meta("work_key", employee.name))
	return maxi(0, int(_work_cooldowns.get(key, 0)) - int(Time.get_unix_time_from_system()))

func _update_contextual_interaction() -> void:
	if _context_button == null:
		return
	if not _active_activity.is_empty():
		_context_button.text = "SAIR"
		_context_button.visible = true
		return
	if _shopping_panel != null and _shopping_panel.visible:
		_context_button.visible = false
		return
	if _dialogue_panel != null and _dialogue_panel.visible:
		_context_button.visible = false
		return
	var nearest_zone := _get_nearest_playground_zone()
	var zone_distance := INF
	if nearest_zone != null:
		zone_distance = _player.global_position.distance_to(nearest_zone.global_position)
	var hotel_distance := INF
	if is_instance_valid(_receptionist_area):
		hotel_distance = _player.global_position.distance_to(_receptionist_area.global_position)
	if nearest_zone != null and zone_distance <= float(nearest_zone.get_meta("interaction_radius", 4.0)) and zone_distance <= hotel_distance:
		_context_button.text = "BRINCAR"
		_context_button.tooltip_text = "Brincar no " + String(nearest_zone.get_meta("display_name", "brinquedo"))
		_context_button.visible = true
		return
	var nearest_employee := _get_nearest_workplace_employee()
	if nearest_employee != null:
		var remaining := _get_work_cooldown_remaining(nearest_employee)
		var payout := int(nearest_employee.get_meta("shift_money_reward", 100))
		_context_button.text = "TURNO DISPONÍVEL +R$ %d" % payout if remaining <= 0 else "PRÓXIMO TURNO %s" % _format_shift_time(remaining)
		_context_button.tooltip_text = "Trabalhar como " + String(nearest_employee.get_meta("job_title", "funcionário")) + " e ganhar dinheiro e experiência"
		_context_button.visible = true
	elif hotel_distance <= 9.0:
		_context_button.text = "FALAR COM ANA"
		_context_button.tooltip_text = "Conversar com a recepcionista Ana"
		_context_button.visible = true
	else:
		_context_button.visible = false

func _format_shift_time(seconds: int) -> String:
	return "%02d:%02d" % [seconds / 60, seconds % 60]

func _on_context_button_pressed() -> void:
	if not _active_activity.is_empty():
		_stop_playground_activity()
		return
	if _dialogue_panel != null and _dialogue_panel.visible:
		return
	var nearest_zone := _get_nearest_playground_zone()
	if nearest_zone != null:
		var distance := _player.global_position.distance_to(nearest_zone.global_position)
		if distance <= float(nearest_zone.get_meta("interaction_radius", 4.0)):
				_start_playground_activity(nearest_zone)
				return
	var nearest_employee := _get_nearest_workplace_employee()
	if nearest_employee != null:
		_claim_work_shift(nearest_employee)
		return
	if is_instance_valid(_receptionist_area) and _player.global_position.distance_to(_receptionist_area.global_position) <= 9.0:
		_open_hotel_dialogue()

func _claim_work_shift(employee: Node3D) -> bool:
	if employee == null or not is_instance_valid(employee):
		return false
	if _get_work_cooldown_remaining(employee) > 0:
		return false
	var work_key := String(employee.get_meta("work_key", employee.name))
	var payout := maxi(0, int(employee.get_meta("shift_money_reward", 100)))
	var xp_reward := maxi(0, int(employee.get_meta("shift_xp_reward", 20)))
	_work_cooldowns[work_key] = int(Time.get_unix_time_from_system()) + EMPLOYEE_SHIFT_COOLDOWN_SECONDS
	_change_player_money(payout)
	_add_player_experience(xp_reward)
	_economy_feedback_label.text = "+%s  •  +%d XP" % [_format_currency(payout), xp_reward]
	_save_economy_profile()
	return true

func _start_playground_activity(zone: Area3D) -> void:
	_active_activity = String(zone.get_meta("activity_id", ""))
	_active_park = zone.get_parent() as Node3D
	if _active_activity.is_empty() or _active_park == null:
		_active_activity = ""
		return
	_saved_player_position = _player.global_position
	_saved_player_rotation = _player.rotation
	var approach_local := _active_park.to_local(_saved_player_position)
	_active_swing_x = -8.0 if absf(approach_local.x + 8.0) <= absf(approach_local.x + 6.0) else -6.0
	_active_seesaw_side = -1.0 if approach_local.x < 0.0 else 1.0
	var avatar := _player.get_node_or_null("AvatarVisuals") as Node3D
	if avatar != null:
		_saved_avatar_rotation = avatar.rotation
	_player_body_collision = _player.get_node_or_null("BodyCollision") as CollisionShape3D
	if _player_body_collision != null:
		_saved_collision_disabled = _player_body_collision.disabled
		_player_body_collision.disabled = true
	_player.velocity = Vector3.ZERO
	_player.call("set_interaction_locked", true)
	_player.call("set_activity_animation", true)
	_activity_elapsed = 0.0
	_activity_stage = ""
	_swing_angle = 0.0
	_swing_angular_velocity = 0.62 if _active_activity == "swing" else 0.0
	_swing_drive_clock = 0.0
	_active_swing_seat = null
	_active_swing_chain_a = null
	_active_swing_chain_b = null
	_active_seesaw_board = null
	_active_seesaw_seats.clear()
	_active_seesaw_handles.clear()
	if _active_activity == "swing":
		_active_swing_seat = _active_park.get_node_or_null("SwingSeat_%d" % int(_active_swing_x)) as MeshInstance3D
		_active_swing_chain_a = _active_park.get_node_or_null("SwingChain_%d_387" % int(_active_swing_x)) as MeshInstance3D
		_active_swing_chain_b = _active_park.get_node_or_null("SwingChain_%d_392" % int(_active_swing_x)) as MeshInstance3D
	elif _active_activity == "seesaw":
		_active_seesaw_board = _active_park.get_node_or_null("SeesawBoard") as MeshInstance3D
		if _active_seesaw_board != null:
			_saved_seesaw_board_rotation = _active_seesaw_board.rotation
		for side in [-1, 1]:
			var seat := _active_park.get_node_or_null("SeesawSeat_%d" % side) as MeshInstance3D
			var handle := _active_park.get_node_or_null("SeesawHandle_%d" % side) as MeshInstance3D
			if seat != null:
				_active_seesaw_seats.append(seat)
			if handle != null:
				_active_seesaw_handles.append(handle)
	if _context_button != null:
		_context_button.text = "SAIR"
		_context_button.visible = true
	_update_playground_activity(0.0)

func _stop_playground_activity() -> void:
	if _active_park != null:
		if _active_swing_seat != null:
			_active_swing_seat.position = Vector3(_active_swing_x, 1.17, 39.0)
			_active_swing_seat.rotation = Vector3.ZERO
		if _active_swing_chain_a != null:
			_set_beam_visual(_active_swing_chain_a, Vector3(_active_swing_x, 4.48, 38.78), Vector3(_active_swing_x, 1.28, 38.78))
		if _active_swing_chain_b != null:
			_set_beam_visual(_active_swing_chain_b, Vector3(_active_swing_x, 4.48, 39.22), Vector3(_active_swing_x, 1.28, 39.22))
		if _active_seesaw_board != null:
			_active_seesaw_board.rotation = _saved_seesaw_board_rotation
		for side in [-1, 1]:
			var seat := _active_park.get_node_or_null("SeesawSeat_%d" % side) as MeshInstance3D
			var handle := _active_park.get_node_or_null("SeesawHandle_%d" % side) as MeshInstance3D
			if seat != null:
				seat.position = Vector3(float(side) * 2.0, 1.08, 33.8)
				seat.rotation = Vector3.ZERO
			if handle != null:
				handle.position = Vector3(float(side) * 2.0, 1.12, 33.8)
				handle.rotation = Vector3.ZERO
	_player.global_position = _saved_player_position
	_player.rotation = _saved_player_rotation
	_player.velocity = Vector3.ZERO
	if _player_body_collision != null:
		_player_body_collision.disabled = _saved_collision_disabled
	var avatar := _player.get_node_or_null("AvatarVisuals") as Node3D
	if avatar != null:
		avatar.rotation = _saved_avatar_rotation
	_player.call("set_interaction_locked", false)
	_player.call("set_activity_animation", false)
	_swing_angle = 0.0
	_swing_angular_velocity = 0.0
	_swing_drive_clock = 0.0
	_active_activity = ""
	_activity_stage = ""
	_active_park = null
	_active_swing_seat = null
	_active_swing_chain_a = null
	_active_swing_chain_b = null
	_active_swing_x = -8.0
	_active_seesaw_board = null
	_active_seesaw_seats.clear()
	_active_seesaw_handles.clear()
	_active_seesaw_side = 1.0

func _get_player_avatar_facing_yaw() -> float:
	if _player != null and String(_player.get("_profile_gender")) == "Feminino":
		return FEMALE_PLAYER_FACING_YAW
	return PLAYER_FACING_YAW

func _activity_facing_offset(direction: Vector3) -> float:
	var horizontal := Vector2(direction.x, direction.z)
	if horizontal.length_squared() < 0.0001:
		return 0.0
	var desired_world_yaw := atan2(horizontal.x, horizontal.y)
	return wrapf(desired_world_yaw - _get_player_avatar_facing_yaw(), -PI, PI)

func _move_activity_character(local_position: Vector3, facing_offset: float = 0.0, lean: float = 0.0) -> void:
	if _active_park == null:
		return
	_player.global_position = _active_park.to_global(local_position)
	var avatar := _player.get_node_or_null("AvatarVisuals") as Node3D
	if avatar != null:
		var target_world_yaw := _get_player_avatar_facing_yaw() + facing_offset
		avatar.rotation = Vector3(lean, target_world_yaw - _player.global_rotation.y, 0.0)

func _update_playground_activity(delta: float) -> void:
	_activity_elapsed += delta
	var pose_phase := _activity_elapsed
	match _active_activity:
		"slide":
			var phase := fposmod(_activity_elapsed, SLIDE_CYCLE_SECONDS)
			var stair_points: Array[Vector3] = [Vector3(8.65, 0.08, 43.0)]
			for step in range(10):
				stair_points.append(Vector3(8.65, 0.34 + float(step) * 0.18, 42.2 - float(step) * 0.30))
			stair_points.append(Vector3(7.8, 2.02, 39.52))
			stair_points.append(Vector3(6.0, 2.02, 39.0))
			if phase < SLIDE_APPROACH_END:
				_activity_stage = "slide_approach"
				var saved_local := _active_park.to_local(_saved_player_position)
				var approach_progress := smoothstep(0.0, SLIDE_APPROACH_END, phase)
				var approach_direction := (stair_points[0] - saved_local).normalized()
				_move_activity_character(saved_local.lerp(stair_points[0], approach_progress), _activity_facing_offset(approach_direction))
			elif phase < SLIDE_CLIMB_END:
				_activity_stage = "slide_climb"
				var climb_progress := clampf((phase - SLIDE_APPROACH_END) / (SLIDE_CLIMB_END - SLIDE_APPROACH_END), 0.0, 1.0)
				var stair_progress := climb_progress * float(stair_points.size() - 1)
				var stair_index := mini(int(floor(stair_progress)), stair_points.size() - 2)
				var stair_fraction := clampf(stair_progress - float(stair_index), 0.0, 1.0)
				var stair_position := stair_points[stair_index].lerp(stair_points[stair_index + 1], smoothstep(0.0, 1.0, stair_fraction))
				stair_position.y += sin(stair_fraction * PI) * 0.025
				_move_activity_character(stair_position)
			elif phase < SLIDE_TURN_END:
				_activity_stage = "slide_turn"
				var turn_progress := smoothstep(SLIDE_CLIMB_END, SLIDE_TURN_END, phase)
				pose_phase = turn_progress
				_move_activity_character(Vector3(6.0, 2.02, 39.0), PI * turn_progress)
			elif phase < SLIDE_SIT_END:
				_activity_stage = "slide_sit"
				var sit_progress := smoothstep(SLIDE_TURN_END, SLIDE_SIT_END, phase)
				pose_phase = sit_progress
				_move_activity_character(Vector3(6.0, lerpf(2.02, 1.86, sit_progress), lerpf(39.0, 39.82, sit_progress)), PI)
			elif phase < SLIDE_DESCENT_END:
				_activity_stage = "slide_descent"
				var slide_progress := smoothstep(SLIDE_SIT_END, SLIDE_DESCENT_END, phase)
				pose_phase = slide_progress
				_move_activity_character(Vector3(6.0, 1.86, 39.82).lerp(Vector3(6.0, 0.12, 44.05), slide_progress), PI, -0.12)
			elif phase < SLIDE_DISMOUNT_END:
				_activity_stage = "slide_dismount"
				var dismount_progress := smoothstep(SLIDE_DESCENT_END, SLIDE_DISMOUNT_END, phase)
				pose_phase = dismount_progress
				_move_activity_character(Vector3(6.0, 0.12, 44.05).lerp(Vector3(6.0, 0.08, 44.5), dismount_progress), PI)
			else:
				_activity_stage = "slide_return"
				var return_progress := smoothstep(SLIDE_DISMOUNT_END, SLIDE_CYCLE_SECONDS, phase)
				var saved_local := _active_park.to_local(_saved_player_position)
				var exit_position := Vector3(6.0, 0.08, 44.5)
				var return_direction := (saved_local - exit_position).normalized()
				pose_phase = return_progress
				_move_activity_character(exit_position.lerp(saved_local, return_progress), _activity_facing_offset(return_direction))
		"swing":
			if _activity_elapsed < SWING_MOUNT_SECONDS:
				_activity_stage = "swing_mount"
				pose_phase = clampf(_activity_elapsed / SWING_MOUNT_SECONDS, 0.0, 1.0)
			else:
				_activity_stage = "swing_pump"
				_swing_drive_clock += delta
				var pendulum_acceleration := -(9.81 / SWING_CHAIN_LENGTH) * sin(_swing_angle) - 0.16 * _swing_angular_velocity + 0.22 * sin(_swing_drive_clock * 1.7 + _swing_angle * 1.4)
				_swing_angular_velocity += pendulum_acceleration * delta
				_swing_angle += _swing_angular_velocity * delta
				if absf(_swing_angle) > 0.60:
					_swing_angle = signf(_swing_angle) * 0.60
					_swing_angular_velocity *= -0.18
				pose_phase = _swing_angle * 3.0 + _swing_angular_velocity * 0.4
			var swing_angle := _swing_angle
			var seat_height := 4.48 - SWING_CHAIN_LENGTH * cos(swing_angle) - 0.11
			var seat_depth := 39.0 + sin(swing_angle) * SWING_CHAIN_LENGTH
			var seat_root := Vector3(_active_swing_x, seat_height + 0.08 - PLAYER_SEATED_PELVIS_HEIGHT, seat_depth)
			if _activity_elapsed < SWING_MOUNT_SECONDS:
				var swing_approach := _active_park.to_local(_saved_player_position)
				var mount_progress := smoothstep(0.0, 1.0, pose_phase)
				_move_activity_character(swing_approach.lerp(seat_root, mount_progress), _activity_facing_offset(seat_root - swing_approach))
			else:
				_move_activity_character(seat_root, 0.0, swing_angle * 0.32)
			if _active_swing_seat != null:
				_active_swing_seat.position = Vector3(_active_swing_x, seat_height, seat_depth)
				_active_swing_seat.rotation.x = swing_angle
			if _active_swing_chain_a != null:
				_set_beam_visual(_active_swing_chain_a, Vector3(_active_swing_x, 4.48, 38.78), Vector3(_active_swing_x, seat_height + 0.11, seat_depth - 0.22))
			if _active_swing_chain_b != null:
				_set_beam_visual(_active_swing_chain_b, Vector3(_active_swing_x, 4.48, 39.22), Vector3(_active_swing_x, seat_height + 0.11, seat_depth + 0.22))
		"climber":
			var climbing_phase := fposmod(_activity_elapsed, 5.4) / 5.4
			var height_ratio := 1.0 - absf(climbing_phase * 2.0 - 1.0)
			_activity_stage = "climber_climb"
			_move_activity_character(Vector3(0.0, 0.12 + height_ratio * 2.05, 44.2), 0.0, 0.08)
		"seesaw":
			var tilt := sin(_activity_elapsed * 1.9) * 0.27
			_activity_stage = "seesaw_sit"
			if _active_seesaw_board != null:
				_active_seesaw_board.rotation.z = tilt
			for side_index in range(2):
				var side := -1.0 if side_index == 0 else 1.0
				var end_x := side * 2.0 * cos(tilt)
				var end_y := 0.94 + side * 2.0 * sin(tilt) + 0.14
				if side_index < _active_seesaw_seats.size():
					_active_seesaw_seats[side_index].position = Vector3(end_x, end_y + 0.14, 33.8)
					_active_seesaw_seats[side_index].rotation.z = tilt
				if side_index < _active_seesaw_handles.size():
					_active_seesaw_handles[side_index].position = Vector3(end_x, end_y + 0.4, 33.8)
					_active_seesaw_handles[side_index].rotation.z = tilt
			var seated_surface_y := 0.94 + _active_seesaw_side * 2.0 * sin(tilt) + 0.20
			var seesaw_direction := Vector3(-_active_seesaw_side, 0.0, 0.0)
			_move_activity_character(Vector3(_active_seesaw_side * 1.45 * cos(tilt), seated_surface_y - PLAYER_SEATED_PELVIS_HEIGHT, 33.8), _activity_facing_offset(seesaw_direction), tilt)
	if _player != null:
		_player.call("set_activity_pose", _activity_stage, pose_phase)

func _set_beam_visual(mesh_instance: MeshInstance3D, start: Vector3, finish: Vector3) -> void:
	if mesh_instance == null:
		return
	var direction := finish - start
	if direction.length() < 0.001:
		return
	var cylinder := mesh_instance.mesh as CylinderMesh
	if cylinder != null:
		cylinder.height = direction.length()
	mesh_instance.position = (start + finish) * 0.5
	mesh_instance.quaternion = Quaternion(Vector3.UP, direction.normalized())

func _open_hotel_dialogue() -> void:
	if _dialogue_panel == null:
		return
	_dialogue_panel.visible = true
	_dialogue_message.text = "Olá! Sou a Ana, recepcionista. Como posso ajudar?"
	_clear_dialogue_choices()
	if _hotel_room_rented:
		_dialogue_message.text = "Seu quarto 01 já está reservado. Tenha uma ótima estadia!"
	else:
		_add_dialogue_choice("Alugar um quarto — R$ 250", _on_rent_room_pressed)
		_add_dialogue_choice("Quero informações da cidade", _on_hotel_information_pressed)
	_add_dialogue_choice("Fechar conversa", _close_hotel_dialogue)

func _clear_dialogue_choices() -> void:
	if _dialogue_options == null:
		return
	for child in _dialogue_options.get_children():
		_dialogue_options.remove_child(child)
		child.queue_free()

func _add_dialogue_choice(caption: String, callback: Callable) -> void:
	var choice := Button.new()
	choice.text = caption
	choice.custom_minimum_size = Vector2(0.0, 44.0)
	choice.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.22, 0.20, 0.96)))
	choice.add_theme_color_override("font_color", Color(0.96, 0.93, 0.84))
	choice.pressed.connect(callback)
	_dialogue_options.add_child(choice)

func _on_rent_room_pressed() -> void:
	if not _change_player_money(-ROOM_RENTAL_COST):
		_dialogue_message.text = "O quarto custa R$ 250. Trabalhe em um estabelecimento para ganhar dinheiro e tente novamente."
		_clear_dialogue_choices()
		_add_dialogue_choice("Voltar às opções", _open_hotel_dialogue)
		_add_dialogue_choice("Fechar", _close_hotel_dialogue)
		return
	_hotel_room_rented = true
	_save_economy_profile()
	_dialogue_message.text = "Pronto! O quarto 01 foi reservado para sua estadia. Boa visita à cidade!"
	_clear_dialogue_choices()
	_add_dialogue_choice("Fechar", _close_hotel_dialogue)

func _on_hotel_information_pressed() -> void:
	_dialogue_message.text = "A praça e o parque ficam logo ali. Se precisar, é só voltar à recepção."
	_clear_dialogue_choices()
	_add_dialogue_choice("Voltar às opções", _open_hotel_dialogue)
	_add_dialogue_choice("Fechar conversa", _close_hotel_dialogue)

func _close_hotel_dialogue() -> void:
	if _dialogue_panel != null:
		_dialogue_panel.visible = false

func _build_storefront(node_name: String, main_sign: String, sub_sign: String, at: Vector3, wall_color: Color, accent_color: Color, kind: String) -> void:
	var building := Node3D.new()
	building.name = node_name
	building.position = at
	building.scale = Vector3.ONE * STOREFRONT_SCALE
	building.set_meta("store_kind", kind)
	building.set_meta("entry_local_position", Vector3(0.0, 0.0, 5.0))
	building.set_meta("cashier_local_position", Vector3(0.0, 0.0, -3.2 if kind != "oficina" else -3.35))
	add_child(building)
	var wall := _textured_material(PAINTED_PLASTER_DIFF, PAINTED_PLASTER_NORMAL, 1.2, 0.9)
	wall.roughness_texture = PAINTED_PLASTER_ROUGH
	wall.albedo_color = wall_color
	var accent := _solid_material(accent_color, 0.62)
	var trim := _solid_material(Color(0.77, 0.68, 0.51), 0.62)
	var roof := _textured_material(BRICK_WALL_DIFF, BRICK_WALL_NORMAL, 1.6, 0.95)
	roof.roughness_texture = BRICK_WALL_ROUGH
	roof.albedo_color = Color(0.34, 0.37, 0.36)
	var floor_mat := _textured_material(CONCRETE_TILES_DIFF, CONCRETE_TILES_NORMAL, 3.0, 0.88)
	floor_mat.roughness_texture = CONCRETE_TILES_ROUGH
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.35, 0.60, 0.62, 0.34)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.18
	glass.metallic = 0.08
	var body := StaticBody3D.new()
	body.name = "AccessibleShopWallCollision"
	building.add_child(body)

	# Casca estrutural com uma entrada central larga e livre, voltada para a calçada.
	_add_box_to(building, "Foundation", Vector3(0.0, 0.02, 0.0), Vector3(12.4, 0.04, 9.3), trim, false)
	_add_box_to(building, "InteriorFloor", Vector3(0.0, 0.03, 0.0), Vector3(11.6, 0.06, 8.5), floor_mat, false)
	_add_box_to(building, "RearWall", Vector3(0.0, 2.68, -4.3), Vector3(12.0, 5.2, 0.4), wall, true)
	_add_box_to(building, "LeftWall", Vector3(-5.8, 2.68, 0.0), Vector3(0.4, 5.2, 8.6), wall, true)
	_add_box_to(building, "RightWall", Vector3(5.8, 2.68, 0.0), Vector3(0.4, 5.2, 8.6), wall, true)
	_store_collision_box(body, "RearWallCollider", Vector3(0.0, 2.68, -4.3), Vector3(12.0, 5.2, 0.4))
	_store_collision_box(body, "LeftWallCollider", Vector3(-5.8, 2.68, 0.0), Vector3(0.4, 5.2, 8.6))
	_store_collision_box(body, "RightWallCollider", Vector3(5.8, 2.68, 0.0), Vector3(0.4, 5.2, 8.6))
	_add_box_to(building, "Ceiling", Vector3(0.0, 5.48, 0.0), Vector3(12.5, 0.3, 9.4), roof, true)

	for side in [-1.0, 1.0]:
		var window_x: float = side * 4.0
		_add_box_to(building, "DisplayGlass_%d" % int(side), Vector3(window_x, 2.78, 4.52), Vector3(2.45, 2.25, 0.05), glass, false)
		_add_box_to(building, "DisplayWallSill_%d" % int(side), Vector3(window_x, 0.84, 4.3), Vector3(2.45, 1.68, 0.4), wall, true)
		_store_collision_box(body, "DisplayWallSillCollider_%d" % int(side), Vector3(window_x, 0.84, 4.3), Vector3(2.45, 1.68, 0.4))
		_add_box_to(building, "DisplayWallHeader_%d" % int(side), Vector3(window_x, 4.59, 4.3), Vector3(2.45, 1.38, 0.4), wall, true)
		_store_collision_box(body, "DisplayWallHeaderCollider_%d" % int(side), Vector3(window_x, 4.59, 4.3), Vector3(2.45, 1.38, 0.4))
		for flank in [-1.0, 1.0]:
			var flank_width: float = 0.98 if flank < 0.0 else 0.78
			var flank_x: float = window_x + flank * (1.225 + flank_width * 0.5)
			_add_box_to(building, "WindowFlank_%d_%d" % [int(side), int(flank)], Vector3(flank_x, 2.68, 4.3), Vector3(flank_width, 5.2, 0.4), wall, true)
			_store_collision_box(body, "WindowFlankCollider_%d_%d" % [int(side), int(flank)], Vector3(flank_x, 2.68, 4.3), Vector3(flank_width, 5.2, 0.4))
		_add_box_to(building, "DisplaySill_%d" % int(side), Vector3(window_x, 1.58, 4.56), Vector3(2.7, 0.12, 0.14), trim, false)
		_add_box_to(building, "DisplayHeader_%d" % int(side), Vector3(window_x, 3.97, 4.56), Vector3(2.7, 0.12, 0.14), trim, false)
		_add_box_to(building, "DoorJamb_%d" % int(side), Vector3(side * 1.72, 1.55, 4.4), Vector3(0.2, 3.1, 0.45), accent, true)
		_store_collision_box(body, "DoorJambCollider_%d" % int(side), Vector3(side * 1.72, 1.55, 4.4), Vector3(0.2, 3.1, 0.45))
		var hinge := AnimatableBody3D.new()
		hinge.name = "AutomaticDoor_%d" % int(side)
		hinge.sync_to_physics = true
		hinge.position = Vector3(side * 1.58, 0.0, 4.35)
		hinge.set_meta("open_angle", PI * 0.5 * -side)
		var leaf_center := Vector3(-side * 0.78, 1.36, 0.0)
		_add_box_to(hinge, "TemperedGlassLeaf", leaf_center, Vector3(1.54, 2.65, 0.11), glass, false)
		_add_box_to(hinge, "DoorStile", leaf_center + Vector3(0.0, 0.0, 0.065), Vector3(1.54, 0.06, 0.04), _metal_material, false)
		_add_box_to(hinge, "DoorHandle", leaf_center + Vector3(-side * 0.63, 0.0, 0.105), Vector3(0.06, 0.24, 0.07), trim, false)
		var door_collider := CollisionShape3D.new()
		var door_shape := BoxShape3D.new()
		door_shape.size = Vector3(1.54, 2.65, 0.11)
		door_collider.shape = door_shape
		door_collider.position = leaf_center
		hinge.add_child(door_collider)
		building.add_child(hinge)
		_swing_door_pivots.append(hinge)

	_add_box_to(building, "SignBand", Vector3(0.0, 4.78, 4.57), Vector3(10.6, 1.05, 0.34), accent, false)
	_add_box_to(building, "RainCanopy", Vector3(0.0, 4.08, 4.91), Vector3(11.8, 0.16, 0.95), trim, false)
	_add_boutique_label(building, "StoreName", main_sign + "\n" + sub_sign, Vector3(0.0, 4.78, 4.79), 30, Color(1.0, 0.91, 0.72))
	_add_boutique_label(building, "EntryHint", "PUXE PARA ENTRAR", Vector3(0.0, 2.8, 4.68), 14, Color(0.82, 0.96, 0.84))
	_populate_store_interior(building, kind)
	var light := OmniLight3D.new()
	light.name = "WarmInteriorLighting"
	light.position = Vector3(0.0, 4.45, -0.2)
	light.light_color = Color(1.0, 0.86, 0.69)
	light.light_energy = 0.75
	light.omni_range = 12.0
	building.add_child(light)

func _store_collision_box(parent: StaticBody3D, node_name: String, at: Vector3, dimensions: Vector3) -> void:
	var collision := CollisionShape3D.new()
	collision.name = node_name
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	collision.position = at
	parent.add_child(collision)

func _populate_store_interior(building: Node3D, kind: String) -> void:
	var shelf := _solid_material(Color(0.37, 0.28, 0.20), 0.78)
	var products := [Color(0.70, 0.26, 0.16), Color(0.19, 0.43, 0.34), Color(0.83, 0.66, 0.27), Color(0.25, 0.39, 0.57)]
	if kind == "armaria":
		var gunmetal := _solid_material(Color(0.18, 0.22, 0.23), 0.37)
		var brass := _solid_material(Color(0.74, 0.54, 0.18), 0.66)
		for side in [-1.0, 1.0]:
			_add_box_to(building, "ArmoryCabinet_%d" % int(side), Vector3(side * 4.3, 1.5, 0.0), Vector3(1.0, 2.9, 6.6), shelf, false)
			for item in range(4):
				_add_box_to(building, "EquipmentDisplay_%d_%d" % [int(side), item], Vector3(side * 3.72, 0.78 + float(item) * 0.48, -2.0 + float(item) * 1.3), Vector3(0.13, 0.16, 0.85), gunmetal, false)
		_add_box_to(building, "ArmoryCounter", Vector3(0.0, 0.58, -3.2), Vector3(4.6, 1.16, 1.15), shelf, false)
		_add_box_to(building, "ArmoryCounterTop", Vector3(0.0, 1.2, -3.2), Vector3(4.75, 0.12, 1.24), brass, false)
		_add_boutique_label(building, "ArmoryLabel", "EQUIPAMENTOS • ATENDIMENTO NO CAIXA", Vector3(0.0, 3.55, -4.05), 15, Color(0.91, 0.78, 0.48))
	elif kind == "mercado":
		for side in [-1.0, 1.0]:
			var shelf_x: float = side * 4.35
			_add_box_to(building, "MarketGondola_%d" % int(side), Vector3(shelf_x, 1.4, -0.2), Vector3(1.0, 2.7, 7.0), shelf, false)
			for level in range(4):
				_add_box_to(building, "GroceryShelf_%d_%d" % [int(side), level], Vector3(shelf_x, 0.68 + float(level) * 0.62, -0.2), Vector3(1.12, 0.08, 7.1), _solid_material(Color(0.72, 0.72, 0.64), 0.8), false)
				for product in range(5):
					var grocery := _add_box_to(building, "GroceryProduct_%d_%d_%d" % [int(side), level, product], Vector3(shelf_x - side * 0.2, 0.9 + float(level) * 0.62, -2.8 + float(product) * 1.25), Vector3(0.4, 0.34, 0.38), _solid_material(products[(product + level) % products.size()], 0.76), false)
					_tag_store_product_mesh(grocery, kind, level * 5 + product)
		_add_box_to(building, "CheckoutDesk", Vector3(0.0, 0.55, -3.25), Vector3(4.0, 1.1, 1.1), shelf, false)
		_add_box_to(building, "ColdDrinkFridge", Vector3(0.0, 1.55, -4.0), Vector3(3.5, 2.8, 0.35), _solid_material(Color(0.31, 0.58, 0.62), 0.24), false)
		_add_boutique_label(building, "MarketServiceLabel", "MERCEARIA • BEBIDAS • CAIXA", Vector3(0.0, 4.15, -3.95), 15, Color(0.92, 0.89, 0.77))
	elif kind == "farmacia":
		var white := _solid_material(Color(0.84, 0.87, 0.83), 0.84)
		var green := _solid_material(Color(0.16, 0.56, 0.43), 0.64)
		for side in [-1.0, 1.0]:
			var cabinet_x: float = side * 4.25
			_add_box_to(building, "PharmacyCabinet_%d" % int(side), Vector3(cabinet_x, 1.5, -0.1), Vector3(0.9, 2.9, 6.8), white, false)
			for level in range(4):
				_add_box_to(building, "MedicineShelf_%d_%d" % [int(side), level], Vector3(cabinet_x - side * 0.1, 0.75 + float(level) * 0.62, -0.1), Vector3(1.04, 0.08, 6.9), green, false)
				for item in range(5):
					var medicine := _add_box_to(building, "MedicineBox_%d_%d_%d" % [int(side), level, item], Vector3(cabinet_x - side * 0.2, 0.95 + float(level) * 0.62, -2.5 + float(item) * 1.15), Vector3(0.37, 0.32, 0.34), _solid_material(products[(item + level) % products.size()], 0.86), false)
					_tag_store_product_mesh(medicine, kind, level * 5 + item)
		_add_box_to(building, "PharmacyCounter", Vector3(0.0, 0.55, -3.2), Vector3(4.2, 1.1, 1.1), white, false)
		_add_box_to(building, "PharmacyCounterTop", Vector3(0.0, 1.15, -3.2), Vector3(4.35, 0.12, 1.18), green, false)
		_add_box_to(building, "MedicalCrossVertical", Vector3(0.0, 3.5, -4.02), Vector3(0.22, 0.9, 0.12), green, false)
		_add_box_to(building, "MedicalCrossHorizontal", Vector3(0.0, 3.5, -4.02), Vector3(0.9, 0.22, 0.12), green, false)
		_add_boutique_label(building, "PharmacyLabel", "BALCÃO DE ATENDIMENTO", Vector3(0.0, 2.25, -3.95), 14, Color(0.93, 0.97, 0.91))
	else:
		var concrete := _solid_material(Color(0.43, 0.48, 0.48), 0.88)
		var hazard := _solid_material(Color(0.83, 0.62, 0.15), 0.7)
		for side in [-1.0, 1.0]:
			_add_box_to(building, "GarageLiftPost_%d" % int(side), Vector3(side * 3.4, 1.7, -0.1), Vector3(0.32, 3.4, 5.5), concrete, false)
			_add_box_to(building, "LiftArm_%d" % int(side), Vector3(side * 2.3, 1.0, -0.1), Vector3(2.2, 0.18, 0.9), hazard, false)
			_add_cylinder(building, "Tire_%d" % int(side), Vector3(side * 4.55, 0.68, -3.3), 0.62, 0.62, 0.34, 32, _solid_material(Color(0.1, 0.11, 0.11), 0.97))
		_add_box_to(building, "MechanicBench", Vector3(0.0, 0.57, -3.35), Vector3(3.4, 1.14, 0.95), shelf, false)
		_add_box_to(building, "ToolBoard", Vector3(0.0, 3.0, -4.03), Vector3(5.2, 1.45, 0.12), concrete, false)
		for tool in range(5):
			_add_box_to(building, "WallTool_%d" % tool, Vector3(-1.8 + float(tool) * 0.9, 3.0, -3.94), Vector3(0.14, 0.65, 0.08), hazard, false)
		_add_boutique_label(building, "GarageLabel", "BOX 01 • ÁREA DE SERVIÇO", Vector3(0.0, 4.2, -3.96), 15, Color(0.97, 0.87, 0.57))

func _build_boutique() -> int:
	var shop := Node3D.new()
	shop.name = "ModasSantaAurora"
	shop.position = STORE_ORIGIN
	shop.scale = Vector3.ONE * BOUTIQUE_SCALE
	shop.set_meta("store_kind", "boutique")
	shop.set_meta("entry_local_position", Vector3(0.0, 0.0, 7.0))
	shop.set_meta("cashier_local_position", Vector3(0.0, 0.0, -5.0))
	add_child(shop)
	var wall := _solid_material(Color(0.79, 0.70, 0.57), 0.88)
	var teal := _solid_material(Color(0.055, 0.25, 0.24), 0.62)
	var trim := _solid_material(Color(0.88, 0.54, 0.27), 0.58)
	var roof := _solid_material(Color(0.20, 0.31, 0.29), 0.9)
	var wood := _solid_material(Color(0.34, 0.19, 0.12), 0.72)
	var floor_mat := _solid_material(Color(0.67, 0.64, 0.57), 0.91)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.48, 0.78, 0.80, 0.32)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.16
	glass.metallic = 0.08
	var garment_colors := [Color(0.70, 0.16, 0.17), Color(0.13, 0.31, 0.62), Color(0.89, 0.68, 0.25), Color(0.20, 0.46, 0.35), Color(0.76, 0.36, 0.56), Color(0.83, 0.82, 0.74)]
	var collision := StaticBody3D.new()
	collision.name = "BoutiqueCollision"
	shop.add_child(collision)

	# Boutique ampla: 22 m de fachada por 14 m de profundidade; frente voltada para a rua (+Z).
	_add_box_to(shop, "StoreFloor", Vector3(0.0, 0.045, 0.0), Vector3(22.0, 0.09, 14.0), floor_mat, false)
	_add_box_to(shop, "StoreCeiling", Vector3(0.0, 5.72, 0.0), Vector3(22.5, 0.36, 14.5), roof, true)
	_add_box_to(shop, "RearWall", Vector3(0.0, 2.8, -6.78), Vector3(22.0, 5.6, 0.44), wall, true)
	_add_box_to(shop, "LeftWall", Vector3(-10.78, 2.8, 0.0), Vector3(0.44, 5.6, 14.0), wall, true)
	_add_box_to(shop, "RightWall", Vector3(10.78, 2.8, 0.0), Vector3(0.44, 5.6, 14.0), wall, true)
	_boutique_collision_box(collision, "RearWallShape", Vector3(0.0, 2.8, -6.78), Vector3(22.0, 5.6, 0.44))
	_boutique_collision_box(collision, "LeftWallShape", Vector3(-10.78, 2.8, 0.0), Vector3(0.44, 5.6, 14.0))
	_boutique_collision_box(collision, "RightWallShape", Vector3(10.78, 2.8, 0.0), Vector3(0.44, 5.6, 14.0))

	# Fachada de vidro com entrada central de 5,5 m inteiramente aberta.
	for side in [-1.0, 1.0]:
		_add_box_to(shop, "FrontSill_%d" % int(side), Vector3(side * 6.2, 0.62, 6.78), Vector3(6.6, 1.24, 0.34), teal, true)
		_add_box_to(shop, "FrontHeader_%d" % int(side), Vector3(side * 6.2, 4.94, 6.78), Vector3(6.6, 1.32, 0.34), teal, true)
		_add_box_to(shop, "DisplayGlass_%d" % int(side), Vector3(side * 6.2, 2.96, 6.82), Vector3(6.15, 3.55, 0.055), glass, false)
		_boutique_collision_box(collision, "SillShape_%d" % int(side), Vector3(side * 6.2, 0.62, 6.78), Vector3(6.6, 1.24, 0.34))
		_boutique_collision_box(collision, "HeaderShape_%d" % int(side), Vector3(side * 6.2, 4.94, 6.78), Vector3(6.6, 1.32, 0.34))
		_boutique_collision_box(collision, "GlassShape_%d" % int(side), Vector3(side * 6.2, 2.96, 6.82), Vector3(6.15, 3.55, 0.12))
	for x in [-10.5, -2.85, 2.85, 10.5]:
		_add_box_to(shop, "FacadePier_%d" % int(x * 10.0), Vector3(x, 2.8, 6.78), Vector3(0.42, 5.6, 0.48), trim, true)
		_boutique_collision_box(collision, "PierShape_%d" % int(x * 10.0), Vector3(x, 2.8, 6.78), Vector3(0.42, 5.6, 0.48))
	_add_box_to(shop, "FrontSignBand", Vector3(0.0, 6.22, 8.0), Vector3(13.0, 1.3, 0.24), teal, true)
	_add_box_to(shop, "EntryCanopy", Vector3(0.0, 5.0, 7.72), Vector3(6.8, 0.24, 1.85), teal, true)
	for x in [-3.05, 3.05]:
		_add_box_to(shop, "CanopySupport_%d" % int(x), Vector3(x, 2.48, 8.45), Vector3(0.16, 4.96, 0.16), trim, false)
	_add_box_to(shop, "CanopyUnderside", Vector3(0.0, 4.85, 7.72), Vector3(6.25, 0.08, 1.55), trim, false)
	_add_boutique_label(shop, "StoreName", "MODAS SANTA AURORA", Vector3(0.0, 6.22, 8.28), 64, Color(1.0, 0.82, 0.52))
	_add_boutique_label(shop, "OpenSign", "ABERTO", Vector3(0.0, 2.05, 7.24), 18, Color(0.12, 0.34, 0.23))

	# Caixas, araras e roupas em cores variadas; corredor central fica desimpedido até o fundo.
	for side in [-1.0, 1.0]:
		var shelf_x: float = float(side) * 8.8
		_add_box_to(shop, "WallDisplay_%d" % int(side), Vector3(shelf_x, 1.15, -0.7), Vector3(2.8, 2.25, 6.8), wood, false)
		for level in [0.55, 1.15, 1.75]:
			_add_box_to(shop, "DisplayShelf_%d_%d" % [int(side), int(level * 10.0)], Vector3(shelf_x, level, -0.7), Vector3(3.0, 0.08, 6.9), trim, false)
	for rack_index in range(2):
		var rack_x := -4.7 + float(rack_index) * 9.4
		var rack_z := -1.5
		_add_box_to(shop, "ClothingRail_%d" % rack_index, Vector3(rack_x, 1.58, rack_z), Vector3(3.7, 0.08, 0.10), _metal_material, false)
		for side in [-1.0, 1.0]:
			_add_box_to(shop, "RailFoot_%d_%d" % [rack_index, int(side)], Vector3(rack_x + side * 1.55, 0.82, rack_z), Vector3(0.08, 1.55, 0.08), _metal_material, false)
			for garment in range(7):
				var shirt := _add_box_to(shop, "Garment_%d_%d" % [rack_index, garment], Vector3(rack_x - 1.42 + float(garment) * 0.47, 1.18, rack_z), Vector3(0.34, 0.68, 0.13), _solid_material(garment_colors[(garment + rack_index * 2) % garment_colors.size()], 0.82), false)
				shirt.rotation.z = deg_to_rad(float((garment % 3) - 1) * 3.0)
				_tag_store_product_mesh(shirt, "boutique", rack_index * 7 + garment)
	_add_box_to(shop, "CheckoutCounter", Vector3(0.0, 0.55, -5.0), Vector3(4.2, 1.1, 1.0), wood, false)
	_add_box_to(shop, "CheckoutTop", Vector3(0.0, 1.14, -5.0), Vector3(4.35, 0.12, 1.1), trim, false)
	for rack_x in [-4.7, 4.7]:
		_add_box_to(shop, "RearFittingRoom_%d" % int(rack_x), Vector3(rack_x, 1.4, -5.5), Vector3(3.8, 2.8, 2.0), teal, false)
	_add_boutique_label(shop, "FittingLabel", "PROVADORES", Vector3(0.0, 4.1, -6.42), 16, Color(0.94, 0.87, 0.72))
	return collision.get_child_count()

func _boutique_collision_box(parent: StaticBody3D, node_name: String, at: Vector3, dimensions: Vector3) -> void:
	var shape_node := CollisionShape3D.new()
	shape_node.name = node_name
	var shape := BoxShape3D.new()
	shape.size = dimensions
	shape_node.shape = shape
	shape_node.position = at
	parent.add_child(shape_node)

func _add_boutique_label(parent: Node3D, node_name: String, text_value: String, at: Vector3, font_size: int, color: Color) -> void:
	var label := Label3D.new()
	label.name = node_name
	label.text = text_value
	label.font_size = font_size
	label.pixel_size = 0.012
	label.position = at
	label.rotation.y = 0.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.modulate = color
	label.outline_size = 4
	label.outline_modulate = Color(0.04, 0.12, 0.11)
	parent.add_child(label)

func _trim_burgerpiz_to_restaurant(model_root: Node3D) -> int:
	var kept := 0
	var all_meshes := model_root.find_children("*", "MeshInstance3D", true, false)
	for item in all_meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var world_center: Vector3 = mesh_instance.global_transform * mesh_instance.mesh.get_aabb().get_center()
		var model_local_center: Vector3 = model_root.to_local(world_center)
		var lower_name := mesh_instance.name.to_lower()
		var in_building_block := model_local_center.x >= -17.0 and model_local_center.x <= 18.0 and model_local_center.z >= -10.6 and model_local_center.z <= 31.0 and model_local_center.y >= -3.0 and model_local_center.y <= 10.0
		var is_front_shrub := lower_name.begins_with("plants_004") or lower_name.begins_with("plants_005")
		var is_disallowed := lower_name == "l_orange_0" or (is_front_shrub and in_building_block)
		var is_decorative := lower_name.contains("tree") or lower_name.contains("foliage") or lower_name.contains("plant") or lower_name.contains("lamppost") or is_disallowed
		var within_city := absf(world_center.x) <= 58.0 and absf(world_center.z) <= 58.0 and world_center.y >= -2.5 and world_center.y <= 16.0
		var world_bounds: AABB = mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
		var outside_new_store := not world_bounds.intersects(STORE_WORLD_BOUNDS)
		var outside_store_approach := not world_bounds.intersects(STORE_ENTRY_CLEARANCE)
		var outside_rankings := not world_bounds.intersects(PLAZA_RANKINGS_CLEARANCE)
		var outside_hotel := not world_bounds.intersects(HOTEL_CLEARANCE)
		var outside_extra_storefronts := true
		for clearance in EXTRA_STOREFRONT_CLEARANCES:
			if world_bounds.intersects(clearance):
				outside_extra_storefronts = false
				break
		var scenery_allowed := within_city and outside_new_store and outside_extra_storefronts and outside_rankings and outside_hotel and not is_disallowed
		mesh_instance.visible = scenery_allowed and (not is_decorative or outside_store_approach)
		mesh_instance.visibility_range_end = 70.0
		mesh_instance.visibility_range_end_margin = 10.0
		mesh_instance.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		mesh_instance.set_meta("lobby_collision", in_building_block and not is_decorative)
		var casts_lobby_shadow := in_building_block and (lower_name.contains("wall") or lower_name.contains("roof") or lower_name.contains("plaster") or lower_name.contains("burgerpiz"))
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if mesh_instance.visible and casts_lobby_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mesh_instance.visible:
			kept += 1
	return kept

func _add_back_building_collisions(model_root: Node3D) -> void:
	for building_name in ["Building_01", "Building_02"]:
		var building := model_root.find_child(building_name, true, false) as Node3D
		if building == null:
			push_warning("Back-of-plaza model not found: " + building_name)
			continue
		building.scale = building.scale * BACK_BUILDING_SCALE
		var bounds := _world_visible_bounds(building)
		if bounds.size == Vector3.ZERO:
			push_warning("No visible geometry for back-of-plaza model: " + building_name)
			continue
		var body := StaticBody3D.new()
		body.name = "BackPlazaBuildingCollision_" + building_name
		body.position = to_local(bounds.get_center())
		var shape_node := CollisionShape3D.new()
		shape_node.name = "SolidBuildingFootprint"
		var shape := BoxShape3D.new()
		shape.size = Vector3(bounds.size.x + 0.35, maxf(bounds.size.y, 3.0), bounds.size.z + 0.35)
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)
		print("Back-plaza building collision added: %s, bounds=%s" % [building_name, str(shape.size)])

## Cria colisão estática a partir da geometria visível. Portas ficam passáveis e o
## vão de porta recorta qualquer parede, vidro ou folha da porta nesse ponto.
func _add_trimesh_collision(model_root: Node3D, doorway: AABB, node_name: String) -> int:
	var faces := PackedVector3Array()
	for item in model_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null or not mesh_instance.visible:
			continue
		if mesh_instance.has_meta("lobby_collision") and not mesh_instance.get_meta("lobby_collision"):
			continue
		if mesh_instance.name.to_lower().contains("door"):
			continue
		var world_transform := mesh_instance.global_transform
		for surface in mesh_instance.mesh.get_surface_count():
			var arrays := mesh_instance.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var vertex_count: int = indices.size() if indices.size() > 0 else vertices.size()
			for index in range(0, vertex_count - 2, 3):
				var a: Vector3 = world_transform * vertices[indices[index] if indices.size() > 0 else index]
				var b: Vector3 = world_transform * vertices[indices[index + 1] if indices.size() > 0 else index + 1]
				var c: Vector3 = world_transform * vertices[indices[index + 2] if indices.size() > 0 else index + 2]
				_carve_triangle(faces, a, b, c, doorway, 0)
	if faces.is_empty():
		push_warning("No collision geometry generated for " + node_name)
		return 0
	var body := StaticBody3D.new()
	body.name = node_name
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	var shape_node := CollisionShape3D.new()
	shape_node.shape = shape
	body.add_child(shape_node)
	add_child(body)
	return faces.size() / 3

func _carve_triangle(faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, doorway: AABB, depth: int) -> void:
	var box := AABB(a, Vector3.ZERO).expand(b).expand(c)
	if not box.intersects(doorway):
		faces.append(a)
		faces.append(b)
		faces.append(c)
		return
	var largest := maxf(maxf(a.distance_to(b), b.distance_to(c)), c.distance_to(a))
	if depth >= 5 or largest < 0.5:
		return  # triângulo dentro do vão: fica aberto
	var ab := (a + b) * 0.5
	var bc := (b + c) * 0.5
	var ca := (c + a) * 0.5
	_carve_triangle(faces, a, ab, ca, doorway, depth + 1)
	_carve_triangle(faces, ab, b, bc, doorway, depth + 1)
	_carve_triangle(faces, ca, bc, c, doorway, depth + 1)
	_carve_triangle(faces, ab, bc, ca, doorway, depth + 1)

func _add_interior_light(node_name: String, at: Vector3, reach: float) -> void:
	var light := OmniLight3D.new()
	light.name = node_name
	light.position = at
	light.light_color = Color(1.0, 0.88, 0.72)
	light.light_energy = 1.1
	light.omni_range = reach
	light.omni_attenuation = 1.2
	light.shadow_enabled = false
	add_child(light)

func _build_urban_furniture() -> void:
	_add_bench(Vector3(-8.0, 0.0, 10.5), 0.0, "PlazaBenchWest")
	_add_bench(Vector3(8.0, 0.0, 10.5), PI, "PlazaBenchEast")

	# Iluminação acompanha os dois lados da via ampliada, sem bloquear as portas das lojas.
	for index in range(-4, 5):
		if index == 0:
			continue
		var x := float(index) * 18.0
		_add_streetlight(Vector3(x, 0.0, -10.1), x + 100.0, PI * 0.5)
		_add_streetlight(Vector3(x, 0.0, 1.0), x + 200.0, -PI * 0.5)
	for x in [-80.0, -30.0, 0.0, 30.0, 80.0]:
		_add_trash_can(Vector3(x, 0.08, -9.9))
	for x in [-68.0, -24.0, 24.0, 68.0]:
		_add_trash_can(Vector3(x, 0.08, 1.0))

	_add_street_sign(Vector3(5.2, 0.0, 0.0))
	_add_manholes()

func _add_bench(at: Vector3, yaw: float, node_name: String) -> void:
	var bench := Node3D.new()
	bench.name = node_name
	bench.position = at
	bench.rotation.y = yaw
	add_child(bench)
	var timber := _solid_material(Color(0.43, 0.22, 0.105), 0.82)
	var steel := _solid_material(Color(0.105, 0.14, 0.145), 0.58)
	# Assento com quatro ripas longitudinais, apoiadas em duas armações metálicas.
	for index in range(4):
		var z := -0.18 + float(index) * 0.12
		_add_box_to(bench, "SeatSlat_%d" % index, Vector3(0.0, 0.48, z), Vector3(1.9, 0.055, 0.105), timber, true)
	for side in [-0.76, 0.76]:
		_add_box_to(bench, "FrontLeg_%s" % str(side), Vector3(side, 0.245, 0.22), Vector3(0.075, 0.49, 0.075), steel, true)
		_add_box_to(bench, "RearLeg_%s" % str(side), Vector3(side, 0.245, -0.22), Vector3(0.075, 0.49, 0.075), steel, true)
		_add_box_to(bench, "SideRail_%s" % str(side), Vector3(side, 0.18, 0.0), Vector3(0.07, 0.07, 0.48), steel, true)
		_add_box_to(bench, "BackPost_%s" % str(side), Vector3(side, 0.76, -0.25), Vector3(0.07, 0.65, 0.07), steel, true)
		_add_box_to(bench, "Armrest_%s" % str(side), Vector3(side, 0.72, 0.015), Vector3(0.09, 0.07, 0.52), timber, true)
	# Três ripas de encosto fixadas às colunas, em vez de peças soltas do kit modular.
	for index in range(3):
		var y := 0.64 + float(index) * 0.17
		_add_box_to(bench, "BackSlat_%d" % index, Vector3(0.0, y, -0.25), Vector3(1.43, 0.105, 0.055), timber, true)
	_add_box(node_name + "Collision", at + Vector3(0.0, 0.53, 0.0), Vector3(2.05, 1.06, 0.9), null, true, true)

func _visible_bounds(root_node: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for item in root_node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var aabb: AABB = mesh_instance.mesh.get_aabb()
		for corner in 8:
			var point: Vector3 = root_node.to_local(mesh_instance.global_transform * aabb.get_endpoint(corner))
			if first:
				result = AABB(point, Vector3.ZERO)
				first = false
			else:
					result = result.expand(point)
	return result

func _world_visible_bounds(root_node: Node3D) -> AABB:
	var result := AABB()
	var first := true
	for item in root_node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null or not mesh_instance.visible:
			continue
		var local_bounds := mesh_instance.mesh.get_aabb()
		for corner in 8:
			var point: Vector3 = mesh_instance.global_transform * local_bounds.get_endpoint(corner)
			if first:
				result = AABB(point, Vector3.ZERO)
				first = false
			else:
				result = result.expand(point)
	return result

func _add_streetlight(at: Vector3, variant: float, yaw: float) -> void:
	var lamp := STREET_LAMP_SCENE.instantiate() as Node3D
	lamp.name = "PolyHavenStreetlight_%02d" % int(absf(variant))
	lamp.position = at
	lamp.rotation.y = yaw
	lamp.scale = Vector3.ONE * 1.15
	add_child(lamp)
	var body := StaticBody3D.new()
	body.name = "StreetlightCollision_%02d" % int(absf(variant))
	body.position = at + Vector3(0.0, 2.22, 0.0)
	var shape_node := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.15
	shape.height = 4.44
	shape_node.shape = shape
	body.add_child(shape_node)
	add_child(body)
	var light := SpotLight3D.new()
	light.name = "StreetlightBeam"
	light.position = at + Vector3(0.0, 4.14, 0.0)
	light.rotation_degrees.x = -90.0
	light.light_color = Color(1.0, 0.82, 0.58)
	light.light_energy = 0.7
	light.spot_range = 15.0
	light.spot_angle = 58.0
	light.shadow_enabled = false
	add_child(light)

func _add_trash_can(at: Vector3) -> void:
	var bin := TRASH_CAN_SCENE.instantiate() as Node3D
	bin.name = "PolyHavenMetalTrashCan_%d_%d" % [int(at.x), int(at.z * 10.0)]
	bin.position = at
	bin.scale = Vector3.ONE * 1.18
	add_child(bin)
	var body := StaticBody3D.new()
	body.name = bin.name + "Collision"
	body.position = at + Vector3(0.0, 0.54, 0.0)
	var collision := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = 0.35
	shape.height = 1.09
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _add_street_sign(at: Vector3) -> void:
	var sign := Node3D.new()
	sign.name = "SantaAuroraStreetSign"
	sign.position = at
	add_child(sign)
	_add_cylinder(sign, "SignPole", Vector3(0.0, 1.42, 0.0), 0.045, 0.045, 2.84, 10, _metal_material)
	var sign_face := _solid_material(Color(0.12, 0.29, 0.28), 0.65)
	_add_box_to(sign, "SignPlate", Vector3(0.0, 2.48, 0.0), Vector3(1.18, 0.42, 0.075), sign_face, false)
	var sign_text := Label3D.new()
	sign_text.name = "SignText"
	sign_text.text = "CENTRO"
	sign_text.font_size = 32
	sign_text.pixel_size = 0.005
	sign_text.position = Vector3(0.0, 2.48, 0.045)
	sign_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sign_text.modulate = Color(0.94, 0.93, 0.83)
	sign_text.outline_size = 4
	sign_text.outline_modulate = Color(0.04, 0.12, 0.11)
	sign.add_child(sign_text)
	_add_box("SignCollision", at + Vector3(0.0, 1.35, 0.0), Vector3(0.14, 2.7, 0.14), null, true, true)

func _add_manholes() -> void:
	var manhole_material := _solid_material(Color(0.20, 0.23, 0.23), 0.77)
	for x in [-16.0, 18.0, 36.0]:
		var cover := MeshInstance3D.new()
		cover.name = "Manhole_%d" % int(x)
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.42
		cylinder.bottom_radius = 0.42
		cylinder.height = 0.035
		cylinder.radial_segments = 24
		cover.mesh = cylinder
		cover.material_override = manhole_material
		cover.position = Vector3(x, 0.038, STREET_CENTER_Z + STREET_WIDTH * 0.5 + 1.1)
		cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cover)

func _build_jacarandas() -> void:
	for entry in [Vector3(-17.0, 0.0, 11.0), Vector3(17.0, 0.0, 11.0), Vector3(-31.0, 0.0, 11.0), Vector3(31.0, 0.0, 11.0), Vector3(-24.0, 0.0, 24.0), Vector3(24.0, 0.0, 24.0)]:
		_add_planter_tree(entry)

func _add_planter_tree(at: Vector3) -> void:
	var planter := Node3D.new()
	planter.name = "JacarandaPlanter_%02d" % int(absf(at.x + at.z))
	planter.position = at
	planter.scale = Vector3.ONE * 1.14
	add_child(planter)
	_add_box_to(planter, "ConcretePlanter", Vector3(0.0, 0.32, 0.0), Vector3(3.25, 0.64, 2.0), _planter_material, true)
	_add_box_to(planter, "PlanterSoil", Vector3(0.0, 0.66, 0.0), Vector3(2.96, 0.055, 1.72), _soil_material, false)
	_add_box("PlanterCollision_%02d" % int(absf(at.x + at.z)), at + Vector3(0.0, 0.55, 0.0), Vector3(3.53, 1.08, 2.17), null, true, true)

	var tree := Node3D.new()
	tree.name = "JacarandaTree"
	tree.position = Vector3(0.0, 0.69, 0.0)
	tree.set_script(SWAY_SCRIPT)
	planter.add_child(tree)
	_add_cylinder(tree, "TexturedTrunk", Vector3(0.0, 1.72, 0.0), 0.13, 0.22, 3.44, 12, _bark_material)
	var foliage_material := ShaderMaterial.new()
	foliage_material.shader = FOLIAGE_SHADER
	foliage_material.set_shader_parameter("foliage_color", FOLIAGE_DIFF)
	foliage_material.set_shader_parameter("foliage_mask", FOLIAGE_ALPHA)
	foliage_material.set_shader_parameter("alpha_threshold", 0.36)
	for angle in [0.0, 0.785, 1.571]:
		var crown := MeshInstance3D.new()
		crown.name = "LeafCard_%d" % int(angle * 100.0)
		var quad := QuadMesh.new()
		quad.size = Vector2(3.9, 3.35)
		crown.mesh = quad
		crown.material_override = foliage_material
		crown.position = Vector3(0.0, 3.85, 0.0)
		crown.rotation.y = angle
		crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tree.add_child(crown)

func _build_city_expansion() -> void:
	var district := Node3D.new()
	district.name = "NewCityDistrict"
	add_child(district)
	_build_expansion_street()

	var specs: Array[Dictionary] = [
		{"name": "ResidencialVista", "title": "RESIDENCIAL VISTA", "subtitle": "MORADA SANTA AURORA", "position": Vector3(126.0, 0.0, -30.0), "yaw": 0.0, "size": Vector2(22.0, 18.0), "floors": 4, "wall": Color(0.76, 0.69, 0.56), "accent": Color(0.26, 0.39, 0.36)},
		{"name": "CentroEmpresarial", "title": "CENTRO EMPRESARIAL", "subtitle": "TORRE DO VALE", "position": Vector3(153.0, 0.0, -30.0), "yaw": 0.0, "size": Vector2(22.0, 18.0), "floors": 5, "wall": Color(0.63, 0.70, 0.72), "accent": Color(0.22, 0.36, 0.43)},
		{"name": "ClinicaSantaAurora", "title": "CLÍNICA SANTA AURORA", "subtitle": "SAÚDE E BEM-ESTAR", "position": Vector3(126.0, 0.0, 30.0), "yaw": PI, "size": Vector2(22.0, 18.0), "floors": 3, "wall": Color(0.82, 0.81, 0.72), "accent": Color(0.25, 0.48, 0.43)},
		{"name": "GaleriaAvenida", "title": "GALERIA AVENIDA", "subtitle": "LOJAS E SERVIÇOS", "position": Vector3(153.0, 0.0, 30.0), "yaw": PI, "size": Vector2(22.0, 18.0), "floors": 3, "wall": Color(0.72, 0.63, 0.52), "accent": Color(0.48, 0.30, 0.23)},
	]
	for spec in specs:
		_build_expansion_building(district, spec)
	_build_expansion_landscaping(district)
	print("City expansion: four new accessible buildings, a connected cross street, sidewalks and collision boundaries")

func _build_expansion_street() -> void:
	var half_depth := WORLD_DEPTH * 0.5 - 6.0
	_add_plane("CityExpansionRoad", Vector3(CITY_CROSS_STREET_X, 0.016, STREET_CENTER_Z), Vector2(STREET_WIDTH, half_depth * 2.0), _asphalt_material)
	var north_sidewalk_outer_edge_z := STREET_CENTER_Z - STREET_WIDTH * 0.5 - ROAD_CURB_DEPTH - NORTH_SIDEWALK_DEPTH
	var south_sidewalk_outer_edge_z := STREET_CENTER_Z + STREET_WIDTH * 0.5 + ROAD_CURB_DEPTH + SOUTH_SIDEWALK_DEPTH
	var sidewalk_sections := [Vector2(-half_depth, north_sidewalk_outer_edge_z), Vector2(south_sidewalk_outer_edge_z, half_depth)]
	for side_index in range(2):
		var side_x: float = -1.0 if side_index == 0 else 1.0
		var side_name := "West" if side_x < 0.0 else "East"
		var sidewalk_x: float = CITY_CROSS_STREET_X + side_x * CROSS_STREET_SIDEWALK_OFFSET
		var curb_x: float = CITY_CROSS_STREET_X + side_x * (STREET_WIDTH * 0.5 + ROAD_CURB_DEPTH * 0.5)
		for section_index in range(sidewalk_sections.size()):
			var section: Vector2 = sidewalk_sections[section_index]
			var section_length := section.y - section.x
			var section_center_z := (section.x + section.y) * 0.5
			var suffix := "" if section_index == 0 else "South"
			_add_plane("CityExpansionSidewalk" + side_name + suffix, Vector3(sidewalk_x, 0.024, section_center_z), Vector2(CROSS_STREET_SIDEWALK_WIDTH, section_length), _concrete_material)
			_add_box("CityExpansionCurb" + side_name + suffix, Vector3(curb_x, 0.12, section_center_z), Vector3(ROAD_CURB_DEPTH, 0.24, section_length), _curb_material, false)
	for index in range(-5, 6):
		_add_box("CityExpansionCrosswalk_%02d" % index, Vector3(CITY_CROSS_STREET_X, 0.036, STREET_CENTER_Z + float(index) * 0.69), Vector3(STREET_WIDTH - 0.7, 0.024, 0.36), _white_marking_material, false)
	for index in range(0, 10):
		var segment_z := -half_depth + 5.0 + float(index) * 13.0
		if absf(segment_z - STREET_CENTER_Z) < 8.0:
			continue
		_add_box("CityExpansionCenterLine_%02d" % index, Vector3(CITY_CROSS_STREET_X, 0.034, segment_z), Vector3(0.09, 0.02, 6.0), _yellow_marking_material, false)

	var path_material := _textured_material(CONCRETE_TILES_DIFF, CONCRETE_TILES_NORMAL, 2.0, 0.92)
	path_material.roughness_texture = CONCRETE_TILES_ROUGH
	path_material.albedo_color = Color(0.86, 0.86, 0.80)
	for center_x in [126.0, 153.0]:
		_add_plane("NorthBlockPromenade_%d" % int(center_x), Vector3(center_x, 0.03, -15.7), Vector2(24.0, 3.8), path_material)
		_add_plane("SouthBlockPromenade_%d" % int(center_x), Vector3(center_x, 0.03, 15.7), Vector2(24.0, 3.8), path_material)
		_add_plane("NorthBuildingAccess_%d" % int(center_x), Vector3(center_x, 0.035, -19.0), Vector2(2.8, 4.0), path_material)
		_add_plane("SouthBuildingAccess_%d" % int(center_x), Vector3(center_x, 0.035, 19.0), Vector2(2.8, 4.0), path_material)

func _build_expansion_building(parent: Node3D, spec: Dictionary) -> void:
	var building := Node3D.new()
	building.name = String(spec["name"])
	building.position = spec["position"]
	building.rotation.y = float(spec["yaw"])
	building.set_meta("building_title", String(spec["title"]))
	building.set_meta("building_floors", int(spec["floors"]))
	parent.add_child(building)

	var dimensions: Vector2 = spec["size"]
	var width := dimensions.x
	var depth := dimensions.y
	var floors := int(spec["floors"])
	var ground_height := 3.45
	var upper_height := 3.1
	var total_height := ground_height + float(floors - 1) * upper_height + 0.8
	var door_width := 2.6
	var door_height := 2.45
	var wall_color: Color = spec["wall"]
	var accent_color: Color = spec["accent"]
	var plaster := _textured_material(PAINTED_PLASTER_DIFF, PAINTED_PLASTER_NORMAL, 1.25, 0.93)
	plaster.roughness_texture = PAINTED_PLASTER_ROUGH
	plaster.albedo_color = wall_color
	var masonry := _textured_material(BRICK_WALL_DIFF, BRICK_WALL_NORMAL, 1.1, 0.95)
	masonry.roughness_texture = BRICK_WALL_ROUGH
	masonry.albedo_color = wall_color.lightened(0.04)
	var accent := _solid_material(accent_color, 0.82)
	var trim := _solid_material(Color(0.84, 0.80, 0.69), 0.71)
	var window_frame := _solid_material(accent_color.darkened(0.38), 0.72)
	var window_glass := _solid_material(Color(0.32, 0.52, 0.57), 0.22)
	var door_glass := _solid_material(Color(0.32, 0.61, 0.64, 0.46), 0.2)
	door_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var collision := StaticBody3D.new()
	collision.name = "StructureCollision"
	building.add_child(collision)
	_city_add_collision_box(collision, "GroundBack", Vector3(0.0, ground_height * 0.5, -depth * 0.5), Vector3(width, ground_height, 0.46))
	_city_add_collision_box(collision, "GroundLeft", Vector3(-width * 0.5, ground_height * 0.5, 0.0), Vector3(0.46, ground_height, depth))
	_city_add_collision_box(collision, "GroundRight", Vector3(width * 0.5, ground_height * 0.5, 0.0), Vector3(0.46, ground_height, depth))
	var wing_width := (width - door_width) * 0.5
	for side in [-1.0, 1.0]:
		var panel_x: float = float(side) * (door_width * 0.5 + wing_width * 0.5)
		_city_add_collision_box(collision, "GroundFacade_%d" % int(side), Vector3(panel_x, ground_height * 0.5, depth * 0.5), Vector3(wing_width, ground_height, 0.46))
	_city_add_collision_box(collision, "EntranceHeader", Vector3(0.0, door_height + (ground_height - door_height) * 0.5, depth * 0.5), Vector3(door_width, ground_height - door_height, 0.46))
	if total_height > ground_height:
		var upper_height_total := total_height - ground_height
		var upper_center_y := ground_height + upper_height_total * 0.5
		_city_add_collision_box(collision, "UpperBuildingMass", Vector3(0.0, upper_center_y, 0.0), Vector3(width, upper_height_total, depth))
		_add_box_to(building, "UpperBuildingFacade", Vector3(0.0, upper_center_y, 0.0), Vector3(width, upper_height_total, depth), plaster, true)

	_add_box_to(building, "GroundBackWall", Vector3(0.0, ground_height * 0.5, -depth * 0.5), Vector3(width, ground_height, 0.46), plaster, true)
	_add_box_to(building, "GroundLeftWall", Vector3(-width * 0.5, ground_height * 0.5, 0.0), Vector3(0.46, ground_height, depth), plaster, true)
	_add_box_to(building, "GroundRightWall", Vector3(width * 0.5, ground_height * 0.5, 0.0), Vector3(0.46, ground_height, depth), plaster, true)
	for side in [-1.0, 1.0]:
		var panel_x: float = float(side) * (door_width * 0.5 + wing_width * 0.5)
		_add_box_to(building, "GroundFacade_%d" % int(side), Vector3(panel_x, ground_height * 0.5, depth * 0.5), Vector3(wing_width, ground_height, 0.46), plaster, true)
		var ground_window_x: float = float(side) * (door_width * 0.5 + wing_width * 0.53)
		_add_box_to(building, "GroundWindowFrame_%d" % int(side), Vector3(ground_window_x, 1.55, depth * 0.5 + 0.20), Vector3(5.45, 2.22, 0.16), window_frame, true)
		_add_box_to(building, "GroundWindowGlass_%d" % int(side), Vector3(ground_window_x, 1.55, depth * 0.5 + 0.31), Vector3(5.12, 1.91, 0.06), window_glass, false)
		_add_box_to(building, "GroundWindowMullion_%d" % int(side), Vector3(ground_window_x, 1.55, depth * 0.5 + 0.35), Vector3(0.075, 1.9, 0.04), trim, false)
		_add_box_to(building, "FacadeStonePlinth_%d" % int(side), Vector3(panel_x, 0.25, depth * 0.5 + 0.25), Vector3(wing_width, 0.5, 0.12), masonry, false)
	_add_box_to(building, "EntranceHeader", Vector3(0.0, door_height + (ground_height - door_height) * 0.5, depth * 0.5), Vector3(door_width, ground_height - door_height, 0.46), plaster, true)
	_add_box_to(building, "LobbyFloor", Vector3(0.0, 0.10, 0.0), Vector3(width - 0.8, 0.2, depth - 0.8), trim, false)
	_add_box_to(building, "UpperFloorBands", Vector3(0.0, ground_height + 0.04, 0.0), Vector3(width + 0.28, 0.16, depth + 0.28), accent, true)
	_add_box_to(building, "RoofParapet", Vector3(0.0, total_height - 0.18, 0.0), Vector3(width + 0.55, 0.36, depth + 0.55), accent, true)
	_add_box_to(building, "RoofCrown", Vector3(0.0, total_height + 0.1, 0.0), Vector3(width - 0.8, 0.18, depth - 0.8), trim, true)
	_add_box_to(building, "EntranceHeaderTrim", Vector3(0.0, ground_height - 0.20, depth * 0.5 + 0.25), Vector3(door_width + 0.72, 0.24, 0.28), accent, true)
	for side in [-1.0, 1.0]:
		_add_box_to(building, "EntranceColumn_%d" % int(side), Vector3(side * (door_width * 0.5 + 0.20), 1.48, depth * 0.5 + 0.26), Vector3(0.26, 2.96, 0.32), trim, true)

	for floor_index in range(1, floors):
		var floor_y := ground_height + float(floor_index - 1) * upper_height + upper_height * 0.53
		for window_index in range(5):
			var window_x := -width * 0.39 + float(window_index) * width * 0.195
			_add_box_to(building, "FrontWindowFrame_%d_%d" % [floor_index, window_index], Vector3(window_x, floor_y, depth * 0.5 + 0.10), Vector3(2.18, 1.86, 0.16), window_frame, true)
			_add_box_to(building, "FrontWindowGlass_%d_%d" % [floor_index, window_index], Vector3(window_x, floor_y, depth * 0.5 + 0.20), Vector3(1.88, 1.56, 0.06), window_glass, false)
			_add_box_to(building, "FrontWindowMullion_%d_%d" % [floor_index, window_index], Vector3(window_x, floor_y, depth * 0.5 + 0.24), Vector3(0.07, 1.55, 0.04), trim, false)
			if building.name == "ResidencialVista" and window_index in [1, 3]:
				var balcony_y := floor_y - 1.0
				_add_box_to(building, "BalconySlab_%d_%d" % [floor_index, window_index], Vector3(window_x, balcony_y, depth * 0.5 + 0.66), Vector3(2.9, 0.14, 1.25), accent, true)
				_add_box_to(building, "BalconyRail_%d_%d" % [floor_index, window_index], Vector3(window_x, balcony_y + 0.48, depth * 0.5 + 1.20), Vector3(2.85, 0.075, 0.075), trim, false)
				for post_side in [-1.0, 1.0]:
					_add_box_to(building, "BalconyPost_%d_%d_%d" % [floor_index, window_index, int(post_side)], Vector3(window_x + float(post_side) * 1.37, balcony_y + 0.29, depth * 0.5 + 1.20), Vector3(0.075, 0.54, 0.075), trim, false)
		for side in [-1.0, 1.0]:
			for window_index in range(3):
				var window_z := -depth * 0.31 + float(window_index) * depth * 0.31
				_add_box_to(building, "SideWindowFrame_%d_%d_%d" % [floor_index, int(side), window_index], Vector3(side * (width * 0.5 + 0.10), floor_y, window_z), Vector3(0.16, 1.8, 1.75), window_frame, true)
				_add_box_to(building, "SideWindowGlass_%d_%d_%d" % [floor_index, int(side), window_index], Vector3(side * (width * 0.5 + 0.20), floor_y, window_z), Vector3(0.06, 1.5, 1.45), window_glass, false)

	for side in [-1.0, 1.0]:
		var hinge := AnimatableBody3D.new()
		hinge.name = "AutomaticDoor_%d" % int(side)
		hinge.position = Vector3(side * door_width * 0.5, 0.0, depth * 0.5 + 0.24)
		hinge.set_meta("open_angle", -side * 1.4)
		building.add_child(hinge)
		_swing_door_pivots.append(hinge)
		var leaf_center_x: float = -float(side) * door_width * 0.25
		_add_box_to(hinge, "DoorGlass", Vector3(leaf_center_x, door_height * 0.5, 0.0), Vector3(door_width * 0.5, door_height, 0.11), door_glass, false)
		_city_add_collision_box(hinge, "DoorCollision", Vector3(leaf_center_x, door_height * 0.5, 0.0), Vector3(door_width * 0.5, door_height, 0.12))
		_add_box_to(hinge, "DoorVerticalFrame", Vector3(leaf_center_x, door_height * 0.5, -0.04), Vector3(0.075, door_height, 0.14), trim, false)
		_add_box_to(hinge, "DoorHandle", Vector3(-side * 0.12, 1.16, 0.11), Vector3(0.045, 0.28, 0.055), accent, false)

	_add_box_to(building, "BuildingSignPanel", Vector3(0.0, ground_height + 0.38, depth * 0.5 + 0.16), Vector3(width * 0.72, 0.92, 0.22), accent, true)
	var sign_text := Label3D.new()
	sign_text.name = "BuildingSign"
	sign_text.text = String(spec["title"])
	sign_text.font_size = 44
	sign_text.pixel_size = 0.0075
	sign_text.position = Vector3(0.0, ground_height + 0.54, depth * 0.5 + 0.29)
	sign_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sign_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	sign_text.modulate = Color(0.98, 0.94, 0.83)
	sign_text.outline_size = 5
	sign_text.outline_modulate = Color(0.04, 0.07, 0.07)
	building.add_child(sign_text)
	var subtitle := Label3D.new()
	subtitle.name = "BuildingSubtitle"
	subtitle.text = String(spec["subtitle"])
	subtitle.font_size = 23
	subtitle.pixel_size = 0.0055
	subtitle.position = Vector3(0.0, ground_height + 0.22, depth * 0.5 + 0.30)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.modulate = Color(0.92, 0.91, 0.81)
	subtitle.outline_size = 4
	subtitle.outline_modulate = Color(0.04, 0.07, 0.07)
	building.add_child(subtitle)

	var lobby_light := OmniLight3D.new()
	lobby_light.name = "EntranceLight"
	lobby_light.position = Vector3(0.0, 2.85, depth * 0.5 - 0.65)
	lobby_light.light_color = Color(1.0, 0.78, 0.48)
	lobby_light.light_energy = 0.42
	lobby_light.omni_range = 7.0
	building.add_child(lobby_light)
	var lobby_desk_material := _solid_material(accent_color.darkened(0.18), 0.71)
	_add_box_to(building, "LobbyDesk", Vector3(0.0, 0.58, depth * 0.5 - 3.8), Vector3(3.8, 1.16, 0.75), lobby_desk_material, true)

func _city_add_collision_box(parent: Node3D, node_name: String, at: Vector3, dimensions: Vector3) -> void:
	var shape := CollisionShape3D.new()
	shape.name = node_name
	var box := BoxShape3D.new()
	box.size = dimensions
	shape.shape = box
	shape.position = at
	parent.add_child(shape)

func _build_expansion_landscaping(parent: Node3D) -> void:
	var planter_mat := _solid_material(Color(0.29, 0.34, 0.32), 0.9)
	var foliage_mat := _solid_material(Color(0.16, 0.34, 0.22), 0.88)
	for index in range(3):
		var x := 112.0 + float(index) * 27.5
		for side in [-1.0, 1.0]:
			var z: float = float(side) * 15.7
			var planter := Node3D.new()
			planter.name = "DistrictPlanter_%02d_%d" % [index, int(side)]
			planter.position = Vector3(x, 0.0, z)
			parent.add_child(planter)
			_add_box_to(planter, "RaisedPlanter", Vector3(0.0, 0.34, 0.0), Vector3(1.8, 0.68, 1.65), planter_mat, true)
			_add_box_to(planter, "PlanterSoil", Vector3(0.0, 0.70, 0.0), Vector3(1.5, 0.08, 1.35), _soil_material, false)
			_city_add_collision_box(planter, "PlanterCollision", Vector3(0.0, 0.5, 0.0), Vector3(2.0, 1.0, 1.8))
			_add_cylinder(planter, "YoungStreetTreeTrunk", Vector3(0.0, 1.8, 0.0), 0.10, 0.14, 2.2, 12, _bark_material)
			_add_sphere(planter, "YoungStreetTreeCrown", Vector3(0.0, 3.05, 0.0), 1.05, foliage_mat)

func _build_player() -> void:
	_player = CharacterBody3D.new()
	_player.name = "Player"
	_player.set_script(PLAYER_SCRIPT)
	_player.position = Vector3(0.0, 0.08, 10.0)
	var capsule := CollisionShape3D.new()
	capsule.name = "BodyCollision"
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.36
	capsule_shape.height = 1.72
	capsule.shape = capsule_shape
	capsule.position.y = 0.86
	_player.add_child(capsule)

	var camera_pivot := Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0.0, 1.55, 0.0)
	camera_pivot.rotation.x = deg_to_rad(-8.0)
	_player.add_child(camera_pivot)
	var camera_arm := SpringArm3D.new()
	camera_arm.name = "CameraArm"
	camera_arm.spring_length = 2.8
	camera_arm.margin = 0.2
	camera_arm.collision_mask = 1
	camera_pivot.add_child(camera_arm)
	var camera := Camera3D.new()
	camera.name = "PlayerCamera"
	camera.current = true
	camera.fov = 76.0
	camera.near = 0.08
	camera.far = 170.0
	camera_arm.add_child(camera)
	add_child(_player)
	_build_basket_visual()
	_player.call("set_interaction_locked", true)

func _get_store_nodes() -> Array[Node3D]:
	var stores: Array[Node3D] = []
	for store_name in ["BurgerPizRestaurant", "ModasSantaAurora", "ArmariaSantaAurora", "MercadoSantaAurora", "FarmaciaSantaAurora", "OficinaSantaAurora"]:
		var store := get_node_or_null(store_name) as Node3D
		if store != null:
			stores.append(store)
	return stores

func _get_store_catalog(kind: String) -> Array:
	var catalog: Variant = STORE_CATALOGS.get(kind, [])
	return catalog if catalog is Array else []

func _tag_store_product_mesh(product: MeshInstance3D, kind: String, index: int) -> void:
	var catalog := _get_store_catalog(kind)
	if product == null or catalog.is_empty():
		return
	var item: Dictionary = catalog[posmod(index, catalog.size())]
	product.set_meta("product_id", String(item["id"]))
	product.set_meta("product_name", String(item["name"]))
	product.set_meta("product_price", int(item["price"]))

func _get_nearest_store() -> Node3D:
	if _player == null:
		return null
	var nearest: Node3D
	var nearest_score := INF
	for store in _get_store_nodes():
		var kind := String(store.get_meta("store_kind", ""))
		var score := INF
		if kind == "burgerpiz":
			for attendant_name in ["Attendant_01", "Attendant_02"]:
				var attendant := store.get_node_or_null(attendant_name) as Node3D
				if attendant != null:
					score = minf(score, Vector2(_player.global_position.x - attendant.global_position.x, _player.global_position.z - attendant.global_position.z).length())
			if score > 6.0:
				continue
		else:
			var local_player := store.to_local(_player.global_position)
			var max_half_width := 12.0 if kind == "boutique" else 7.2
			if absf(local_player.x) > max_half_width or local_player.z < -8.0 or local_player.z > 10.5:
				continue
			var entry: Vector3 = store.get_meta("entry_local_position", Vector3.ZERO)
			score = Vector2(local_player.x - entry.x, local_player.z - entry.z).length()
		if score < nearest_score:
			nearest_score = score
			nearest = store
	return nearest

func _get_nearest_checkout_store() -> Node3D:
	if _player == null:
		return null
	var nearest: Node3D
	var nearest_distance := 3.25
	for store in _get_store_nodes():
		var checkout_local: Vector3 = store.get_meta("cashier_local_position", Vector3.ZERO)
		var checkout_world := store.to_global(checkout_local)
		var distance := Vector2(_player.global_position.x - checkout_world.x, _player.global_position.z - checkout_world.z).length()
		if distance <= nearest_distance:
			nearest_distance = distance
			nearest = store
	return nearest

func _get_store_title(store: Node3D) -> String:
	if store == null:
		return "Nenhuma loja por perto"
	return String(STORE_CATALOG_TITLES.get(String(store.get_meta("store_kind", "")), store.name))

func _item_key(kind: String, item_id: String) -> String:
	return kind + ":" + item_id

func _get_item_by_key(key: String) -> Dictionary:
	var separator := key.find(":")
	if separator < 0:
		return {}
	var kind := key.substr(0, separator)
	var item_id := key.substr(separator + 1)
	for item in _get_store_catalog(kind):
		if String(item.get("id", "")) == item_id:
			return item
	return {}

func _shopping_cart_count() -> int:
	var count := 0
	for quantity in _shopping_cart.values():
		count += maxi(0, int(quantity))
	return count

func _shopping_cart_total() -> int:
	var total := 0
	for key in _shopping_cart:
		var item := _get_item_by_key(String(key))
		total += int(item.get("price", 0)) * maxi(0, int(_shopping_cart[key]))
	return total

func _add_product_to_cart(kind: String, item_id: String) -> void:
	var item := _get_item_by_key(_item_key(kind, item_id))
	if item.is_empty():
		return
	var key := _item_key(kind, item_id)
	_shopping_cart[key] = int(_shopping_cart.get(key, 0)) + 1
	_shopping_feedback_label.text = String(item["name"]) + " adicionado à cesta."
	_refresh_shopping_ui()
	_update_basket_visual()

func _remove_one_from_cart(key: String) -> void:
	if not _shopping_cart.has(key):
		return
	var remaining := int(_shopping_cart[key]) - 1
	if remaining <= 0:
		_shopping_cart.erase(key)
	else:
		_shopping_cart[key] = remaining
	_shopping_feedback_label.text = "Item removido da cesta."
	_refresh_shopping_ui()
	_update_basket_visual()

func _on_shopping_pay_pressed() -> void:
	if _shopping_cart.is_empty():
		_shopping_feedback_label.text = "Sua cesta está vazia."
		return
	if _get_nearest_checkout_store() == null:
		_shopping_feedback_label.text = "Leve a cesta até o caixa de uma loja para pagar."
		return
	var total := _shopping_cart_total()
	var use_bank := _shopping_payment_source != null and _shopping_payment_source.selected == 1
	var available := _player_bank_balance if use_bank else _player_money
	if available < total:
		_shopping_feedback_label.text = "Saldo insuficiente em %s. Faltam %s." % ["no banco" if use_bank else "na carteira", _format_currency(total - available)]
		return
	var old_inventory := _player_inventory.duplicate(true)
	for key in _shopping_cart:
		_player_inventory[key] = int(_player_inventory.get(key, 0)) + int(_shopping_cart[key])
	var payment_label := "banco" if use_bank else "carteira"
	var purchase_items: Array[String] = []
	for key in _shopping_cart:
		var item := _get_item_by_key(String(key))
		if not item.is_empty():
			purchase_items.append("%d× %s" % [int(_shopping_cart[key]), String(item["name"])])
	var purchase_description := "Compra no caixa (%s) paga pelo %s" % [", ".join(purchase_items), payment_label]
	if not _commit_economy_transaction(_next_transaction_id(), "compra", 0 if use_bank else -total, -total if use_bank else 0, purchase_description):
		_player_inventory = old_inventory
		_shopping_feedback_label.text = "Pagamento recusado. Nenhum item foi retirado da cesta."
		return
	_shopping_cart.clear()
	_shopping_feedback_label.text = "Compra paga pelo %s! Seus itens estão no inventário." % payment_label
	_refresh_shopping_ui()
	_update_basket_visual()

func _on_shopping_catalog_selected(index: int) -> void:
	if index < 0 or index >= STORE_CATALOG_ORDER.size():
		return
	_selected_catalog_kind = String(STORE_CATALOG_ORDER[index])
	_refresh_shopping_ui()

func _catalog_badge(kind: String) -> String:
	return String({"burgerpiz": "BP", "boutique": "MO", "mercado": "ME", "farmacia": "FA", "armaria": "AR", "oficina": "OF", "concessionaria": "CA", "eletronicos": "EL", "moveis": "MV", "materiais": "MT"}.get(kind, "LO"))

func _catalog_color(kind: String) -> Color:
	return {"burgerpiz": Color(0.60, 0.23, 0.16), "boutique": Color(0.40, 0.24, 0.48), "mercado": Color(0.19, 0.40, 0.27), "farmacia": Color(0.20, 0.39, 0.54), "armaria": Color(0.38, 0.31, 0.19), "oficina": Color(0.33, 0.37, 0.39), "concessionaria": Color(0.19, 0.38, 0.47), "eletronicos": Color(0.22, 0.31, 0.53), "moveis": Color(0.45, 0.30, 0.18), "materiais": Color(0.46, 0.35, 0.19)}.get(kind, Color(0.20, 0.32, 0.29))

func _build_basket_visual() -> void:
	if _player == null:
		return
	_basket_visual = Node3D.new()
	_basket_visual.name = "ShoppingBasketVisual"
	_basket_visual.position = Vector3(0.0, 0.90, -0.40)
	_basket_visual.visible = false
	_player.add_child(_basket_visual)
	var basket_material := _solid_material(Color(0.47, 0.29, 0.14), 0.82)
	_add_box_to(_basket_visual, "BasketBottom", Vector3(0.0, 0.0, 0.0), Vector3(0.38, 0.055, 0.27), basket_material, false)
	for side in [-1.0, 1.0]:
		_add_box_to(_basket_visual, "BasketSide_%d" % int(side), Vector3(side * 0.18, 0.13, 0.0), Vector3(0.035, 0.22, 0.27), basket_material, false)
	for end in [-1.0, 1.0]:
		_add_box_to(_basket_visual, "BasketEnd_%d" % int(end), Vector3(0.0, 0.13, end * 0.12), Vector3(0.38, 0.22, 0.035), basket_material, false)
	var handle_material := _solid_material(Color(0.28, 0.18, 0.11), 0.76)
	for side in [-1.0, 1.0]:
		_add_box_to(_basket_visual, "BasketHandle_%d" % int(side), Vector3(side * 0.15, 0.27, 0.0), Vector3(0.035, 0.12, 0.035), handle_material, false)
	_add_box_to(_basket_visual, "BasketHandleTop", Vector3(0.0, 0.33, 0.0), Vector3(0.33, 0.035, 0.035), handle_material, false)

func _update_basket_visual() -> void:
	if _basket_visual == null:
		return
	var count := _shopping_cart_count()
	_basket_visual.visible = count > 0
	_basket_visual.set_meta("basket_count", count)
	for child in _basket_visual.get_children():
		if child.name.begins_with("BasketItem_"):
			_basket_visual.remove_child(child)
			child.free()
	var colors := [Color(0.78, 0.22, 0.15), Color(0.89, 0.69, 0.19), Color(0.20, 0.47, 0.30), Color(0.26, 0.48, 0.70)]
	for index in range(mini(count, 5)):
		var item_box := BoxMesh.new()
		item_box.size = Vector3(0.085, 0.09, 0.075)
		_add_npc_uniform_mesh(_basket_visual, "BasketItem_%d" % index, item_box, _solid_material(colors[index % colors.size()], 0.82), Vector3(-0.11 + float(index % 3) * 0.105, 0.11 + float(index / 3) * 0.075, -0.065 + float(index % 2) * 0.12))
	if _shopping_button != null:
		_shopping_button.text = "CESTA (%d)" % count

func _build_shopping_ui(overlay: Control) -> void:
	_shopping_button = Button.new()
	_shopping_button.name = "ShoppingButton"
	_shopping_button.text = "LOJA / CESTA (0)"
	_shopping_button.anchor_left = 0.64
	_shopping_button.anchor_right = 0.97
	_shopping_button.anchor_top = 0.04
	_shopping_button.anchor_bottom = 0.04
	_shopping_button.offset_top = 0.0
	_shopping_button.offset_bottom = 48.0
	_shopping_button.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.30, 0.24, 0.94)))
	_shopping_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.17, 0.42, 0.32, 0.98)))
	_shopping_button.add_theme_color_override("font_color", Color(0.98, 0.95, 0.86))
	_shopping_button.add_theme_font_size_override("font_size", 13)
	_shopping_button.visible = false
	_shopping_button.pressed.connect(_toggle_shopping_panel)
	overlay.add_child(_shopping_button)

	_shopping_panel = PanelContainer.new()
	_shopping_panel.name = "ShoppingPanel"
	_shopping_panel.anchor_left = 0.045
	_shopping_panel.anchor_right = 0.955
	_shopping_panel.anchor_top = 0.13
	_shopping_panel.anchor_bottom = 0.88
	_shopping_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.98)))
	_shopping_panel.visible = false
	overlay.add_child(_shopping_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	_shopping_panel.add_child(content)
	var heading_row := HBoxContainer.new()
	content.add_child(heading_row)
	var heading := Label.new()
	heading.text = "LOJA • CESTA • CAIXA"
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_theme_color_override("font_color", Color(0.98, 0.86, 0.56))
	heading.add_theme_font_size_override("font_size", 18)
	heading_row.add_child(heading)
	var close_button := Button.new()
	close_button.name = "CloseShoppingButton"
	close_button.text = "VOLTAR"
	close_button.custom_minimum_size = Vector2(82.0, 42.0)
	close_button.pressed.connect(_close_shopping_panel)
	heading_row.add_child(close_button)
	_shopping_category_selector = OptionButton.new()
	_shopping_category_selector.name = "ShoppingCatalogSelector"
	for kind in STORE_CATALOG_ORDER:
		_shopping_category_selector.add_item(String(STORE_CATALOG_TITLES[kind]))
	content.add_child(_shopping_category_selector)
	_shopping_category_selector.item_selected.connect(_on_shopping_catalog_selected)
	_shopping_store_label = Label.new()
	_shopping_store_label.name = "ShoppingStoreName"
	_shopping_store_label.add_theme_color_override("font_color", Color(0.72, 0.84, 0.78))
	content.add_child(_shopping_store_label)
	var products_title := Label.new()
	products_title.text = "PRODUTOS • TOQUE EM + PARA COLOCAR NA CESTA"
	products_title.add_theme_color_override("font_color", Color(0.91, 0.92, 0.84))
	products_title.add_theme_font_size_override("font_size", 12)
	content.add_child(products_title)
	var product_scroll := ScrollContainer.new()
	product_scroll.name = "ShoppingProductsScroll"
	product_scroll.custom_minimum_size = Vector2(0.0, 185.0)
	product_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(product_scroll)
	_shopping_products_list = VBoxContainer.new()
	_shopping_products_list.name = "ShoppingProductsList"
	_shopping_products_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	product_scroll.add_child(_shopping_products_list)
	var cart_title := Label.new()
	cart_title.text = "CESTA ATUAL"
	cart_title.add_theme_color_override("font_color", Color(0.91, 0.92, 0.84))
	cart_title.add_theme_font_size_override("font_size", 12)
	content.add_child(cart_title)
	var cart_scroll := ScrollContainer.new()
	cart_scroll.name = "ShoppingCartScroll"
	cart_scroll.custom_minimum_size = Vector2(0.0, 90.0)
	content.add_child(cart_scroll)
	_shopping_cart_list = VBoxContainer.new()
	_shopping_cart_list.name = "ShoppingCartList"
	_shopping_cart_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cart_scroll.add_child(_shopping_cart_list)
	_shopping_inventory_label = Label.new()
	_shopping_inventory_label.name = "PurchasedInventory"
	_shopping_inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shopping_inventory_label.add_theme_color_override("font_color", Color(0.66, 0.80, 0.72))
	_shopping_inventory_label.add_theme_font_size_override("font_size", 11)
	content.add_child(_shopping_inventory_label)
	_shopping_total_label = Label.new()
	_shopping_total_label.name = "ShoppingTotal"
	_shopping_total_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.54))
	_shopping_total_label.add_theme_font_size_override("font_size", 15)
	content.add_child(_shopping_total_label)
	_shopping_payment_source = OptionButton.new()
	_shopping_payment_source.name = "ShoppingPaymentSource"
	_shopping_payment_source.add_item("PAGAR COM A CARTEIRA")
	_shopping_payment_source.add_item("PAGAR COM O BANCO")
	_shopping_payment_source.item_selected.connect(func(_index: int) -> void: _refresh_shopping_ui())
	content.add_child(_shopping_payment_source)
	_shopping_feedback_label = Label.new()
	_shopping_feedback_label.name = "ShoppingFeedback"
	_shopping_feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shopping_feedback_label.add_theme_color_override("font_color", Color(0.91, 0.93, 0.86))
	_shopping_feedback_label.add_theme_font_size_override("font_size", 11)
	content.add_child(_shopping_feedback_label)
	_shopping_pay_button = Button.new()
	_shopping_pay_button.name = "PayAtCheckoutButton"
	_shopping_pay_button.text = "PAGAR NO CAIXA"
	_shopping_pay_button.custom_minimum_size = Vector2(0.0, 48.0)
	_shopping_pay_button.add_theme_stylebox_override("normal", _panel_style(Color(0.13, 0.39, 0.29, 1.0)))
	_shopping_pay_button.add_theme_color_override("font_color", Color(0.98, 0.96, 0.88))
	_shopping_pay_button.pressed.connect(_on_shopping_pay_pressed)
	content.add_child(_shopping_pay_button)
	_refresh_shopping_ui()

func _build_bank_ui(overlay: Control) -> void:
	_bank_button = Button.new()
	_bank_button.name = "BankButton"
	_bank_button.text = "BANCO"
	_bank_button.anchor_left = 0.64
	_bank_button.anchor_right = 0.97
	_bank_button.anchor_top = 0.105
	_bank_button.anchor_bottom = 0.105
	_bank_button.offset_bottom = 46.0
	_bank_button.add_theme_stylebox_override("normal", _panel_style(Color(0.12, 0.28, 0.34, 0.94)))
	_bank_button.add_theme_color_override("font_color", Color(0.96, 0.96, 0.91))
	_bank_button.visible = false
	_bank_button.pressed.connect(_toggle_bank_panel)
	overlay.add_child(_bank_button)
	_bank_panel = PanelContainer.new()
	_bank_panel.name = "BankPanel"
	_bank_panel.anchor_left = 0.045
	_bank_panel.anchor_right = 0.955
	_bank_panel.anchor_top = 0.12
	_bank_panel.anchor_bottom = 0.91
	_bank_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.98)))
	_bank_panel.visible = false
	overlay.add_child(_bank_panel)
	var scroll := ScrollContainer.new()
	scroll.name = "BankContentScroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bank_panel.add_child(scroll)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var title_row := HBoxContainer.new()
	content.add_child(title_row)
	var title := Label.new()
	title.text = "BANCO SANTA AURORA"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.56))
	title.add_theme_font_size_override("font_size", 18)
	title_row.add_child(title)
	var close := Button.new()
	close.name = "CloseBankButton"
	close.text = "VOLTAR"
	close.pressed.connect(_close_bank_panel)
	title_row.add_child(close)
	_bank_balance_label = Label.new()
	_bank_balance_label.name = "BankBalance"
	_bank_balance_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bank_balance_label.add_theme_color_override("font_color", Color(0.65, 0.90, 0.78))
	content.add_child(_bank_balance_label)
	content.add_child(_make_section_label("DEPÓSITO E SAQUE"))
	_bank_deposit_input = _make_amount_input("BankDepositAmount", "Valor para depositar")
	content.add_child(_bank_deposit_input)
	var deposit_button := Button.new()
	deposit_button.name = "DepositButton"
	deposit_button.text = "DEPOSITAR DA CARTEIRA"
	deposit_button.custom_minimum_size.y = 44.0
	deposit_button.pressed.connect(_on_bank_deposit_pressed)
	content.add_child(deposit_button)
	_bank_withdraw_input = _make_amount_input("BankWithdrawAmount", "Valor para sacar")
	content.add_child(_bank_withdraw_input)
	var withdraw_button := Button.new()
	withdraw_button.name = "WithdrawButton"
	withdraw_button.text = "SACAR PARA A CARTEIRA"
	withdraw_button.custom_minimum_size.y = 44.0
	withdraw_button.pressed.connect(_on_bank_withdraw_pressed)
	content.add_child(withdraw_button)
	content.add_child(_make_section_label("TRANSFERÊNCIA ENTRE CONTAS LOCAIS"))
	_bank_transfer_name_input = LineEdit.new()
	_bank_transfer_name_input.name = "TransferRecipient"
	_bank_transfer_name_input.placeholder_text = "Destinatário (Primeiro_Sobrenome)"
	_bank_transfer_name_input.max_length = 32
	_bank_transfer_name_input.custom_minimum_size.y = 44.0
	content.add_child(_bank_transfer_name_input)
	_bank_transfer_amount_input = _make_amount_input("TransferAmount", "Valor a transferir")
	content.add_child(_bank_transfer_amount_input)
	var review_button := Button.new()
	review_button.name = "ReviewTransferButton"
	review_button.text = "REVISAR DESTINATÁRIO E VALOR"
	review_button.custom_minimum_size.y = 44.0
	review_button.pressed.connect(_review_bank_transfer)
	content.add_child(review_button)
	_bank_transfer_confirm_button = Button.new()
	_bank_transfer_confirm_button.name = "ConfirmTransferButton"
	_bank_transfer_confirm_button.visible = false
	_bank_transfer_confirm_button.custom_minimum_size.y = 48.0
	_bank_transfer_confirm_button.pressed.connect(_confirm_bank_transfer)
	content.add_child(_bank_transfer_confirm_button)
	_bank_feedback = Label.new()
	_bank_feedback.name = "BankFeedback"
	_bank_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bank_feedback.add_theme_color_override("font_color", Color(0.96, 0.85, 0.56))
	content.add_child(_bank_feedback)
	content.add_child(_make_section_label("EXTRATO RECENTE"))
	var statement_scroll := ScrollContainer.new()
	statement_scroll.name = "BankStatementScroll"
	statement_scroll.custom_minimum_size.y = 110.0
	content.add_child(statement_scroll)
	_bank_statement = VBoxContainer.new()
	_bank_statement.name = "BankStatement"
	_bank_statement.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	statement_scroll.add_child(_bank_statement)
	_refresh_bank_panel()

func _build_jobs_ui(overlay: Control) -> void:
	_jobs_button = Button.new()
	_jobs_button.name = "JobsButton"
	_jobs_button.text = "EMPREGOS"
	_jobs_button.anchor_left = 0.64
	_jobs_button.anchor_right = 0.97
	_jobs_button.anchor_top = 0.17
	_jobs_button.anchor_bottom = 0.17
	_jobs_button.offset_bottom = 46.0
	_jobs_button.add_theme_stylebox_override("normal", _panel_style(Color(0.22, 0.25, 0.18, 0.94)))
	_jobs_button.add_theme_color_override("font_color", Color(0.96, 0.94, 0.87))
	_jobs_button.visible = false
	_jobs_button.pressed.connect(_toggle_jobs_panel)
	overlay.add_child(_jobs_button)
	_jobs_panel = PanelContainer.new()
	_jobs_panel.name = "JobsPanel"
	_jobs_panel.anchor_left = 0.045
	_jobs_panel.anchor_right = 0.955
	_jobs_panel.anchor_top = 0.12
	_jobs_panel.anchor_bottom = 0.91
	_jobs_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.98)))
	_jobs_panel.visible = false
	overlay.add_child(_jobs_panel)
	var scroll := ScrollContainer.new()
	scroll.name = "JobsContentScroll"
	_jobs_panel.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)
	var title_row := HBoxContainer.new()
	content.add_child(title_row)
	var title := Label.new()
	title.text = "CENTRAL DE EMPREGOS"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color(0.96, 0.86, 0.56))
	title.add_theme_font_size_override("font_size", 18)
	title_row.add_child(title)
	var close := Button.new()
	close.name = "CloseJobsButton"
	close.text = "VOLTAR"
	close.pressed.connect(_close_jobs_panel)
	title_row.add_child(close)
	_jobs_status_label = Label.new()
	_jobs_status_label.name = "ActiveJobStatus"
	_jobs_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_jobs_status_label.add_theme_color_override("font_color", Color(0.72, 0.87, 0.78))
	content.add_child(_jobs_status_label)
	var service_button := Button.new()
	service_button.name = "CompleteJobServiceButton"
	service_button.text = "CONCLUIR SERVIÇO"
	service_button.custom_minimum_size.y = 48.0
	service_button.pressed.connect(_claim_job_service_payment)
	content.add_child(service_button)
	_jobs_service_button = service_button
	content.add_child(_make_section_label("VAGAS DISPONÍVEIS • SALÁRIO A CADA 15 MINUTOS EM JOGO"))
	var list := VBoxContainer.new()
	list.name = "AvailableJobs"
	content.add_child(list)
	_jobs_list = list
	_refresh_jobs_ui()
	_salary_timer = Timer.new()
	_salary_timer.name = "AutomaticSalaryTimer"
	_salary_timer.wait_time = SALARY_INTERVAL_SECONDS
	_salary_timer.one_shot = false
	_salary_timer.timeout.connect(_on_salary_timer_timeout)
	add_child(_salary_timer)

func _make_amount_input(node_name: String, hint: String) -> LineEdit:
	var input := LineEdit.new()
	input.name = node_name
	input.placeholder_text = hint
	input.max_length = 10
	input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	input.custom_minimum_size.y = 44.0
	return input

func _make_section_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color(0.68, 0.79, 0.73))
	label.add_theme_font_size_override("font_size", 12)
	return label

func _parse_positive_amount(input: LineEdit) -> int:
	if input == null:
		return 0
	var value := input.text.strip_edges()
	var digits := RegEx.new()
	if digits.compile("^[0-9]{1,9}$") != OK or digits.search(value) == null:
		return 0
	var amount := int(value)
	return amount if amount > 0 else 0

func _toggle_bank_panel() -> void:
	if _bank_panel == null:
		return
	if _bank_panel.visible:
		_close_bank_panel()
		return
	_close_shopping_panel()
	_close_jobs_panel()
	_bank_panel.visible = true
	if _player != null:
		_player.velocity = Vector3.ZERO
		_player.call("set_interaction_locked", true)
	if _hud_joystick != null:
		_hud_joystick.set("value", Vector2.ZERO)
	if _context_button != null:
		_context_button.visible = false
	_refresh_bank_panel()

func _close_bank_panel() -> void:
	if _bank_panel != null:
		_bank_panel.visible = false
	if _player != null and _game_started:
		_player.call("set_interaction_locked", false)
	_update_contextual_interaction()

func _on_bank_deposit_pressed() -> void:
	var amount := _parse_positive_amount(_bank_deposit_input)
	if amount <= 0:
		_bank_feedback.text = "Digite um valor inteiro positivo para depositar."
		return
	if not _commit_economy_transaction("", "depósito", -amount, amount, "Depósito da carteira no banco"):
		_bank_feedback.text = "Saldo insuficiente na carteira para esse depósito."
		return
	_bank_deposit_input.clear()
	_bank_feedback.text = "Depósito concluído: %s." % _format_currency(amount)
	_refresh_bank_panel()

func _on_bank_withdraw_pressed() -> void:
	var amount := _parse_positive_amount(_bank_withdraw_input)
	if amount <= 0:
		_bank_feedback.text = "Digite um valor inteiro positivo para sacar."
		return
	if not _commit_economy_transaction("", "saque", amount, -amount, "Saque do banco para a carteira"):
		_bank_feedback.text = "Saldo bancário insuficiente para esse saque."
		return
	_bank_withdraw_input.clear()
	_bank_feedback.text = "Saque concluído: %s." % _format_currency(amount)
	_refresh_bank_panel()

func _review_bank_transfer() -> void:
	var recipient_name := _bank_transfer_name_input.text.strip_edges()
	var amount := _parse_positive_amount(_bank_transfer_amount_input)
	_bank_transfer_confirm_button.visible = false
	_pending_transfer.clear()
	if not _is_valid_character_name(recipient_name) or amount <= 0:
		_bank_feedback.text = "Informe destinatário Primeiro_Sobrenome e um valor inteiro positivo."
		return
	var recipient_id := recipient_name.to_lower()
	if recipient_id == _current_account_id:
		_bank_feedback.text = "Não é possível transferir para a própria conta."
		return
	var profile := ConfigFile.new()
	if profile.load(_profile_save_path) != OK or not profile.has_section(_account_section(recipient_id)):
		_bank_feedback.text = "Conta local não encontrada. O destinatário precisa criar seu personagem neste dispositivo."
		return
	if amount > _player_bank_balance:
		_bank_feedback.text = "Saldo insuficiente no banco."
		return
	var transaction_id := _next_transaction_id()
	_pending_transfer = {"id": transaction_id, "recipient_id": recipient_id, "recipient_name": recipient_name, "amount": amount}
	_bank_transfer_confirm_button.text = "CONFIRMAR %s PARA %s" % [_format_currency(amount), recipient_name]
	_bank_transfer_confirm_button.visible = true
	_bank_feedback.text = "Revise: %s receberá %s. Confirme somente se o nome estiver correto." % [recipient_name, _format_currency(amount)]

func _confirm_bank_transfer() -> void:
	if _pending_transfer.is_empty():
		_bank_feedback.text = "Revise novamente destinatário e valor antes de confirmar."
		return
	var transaction_id := String(_pending_transfer.get("id", ""))
	var recipient_id := String(_pending_transfer.get("recipient_id", ""))
	var recipient_name := String(_pending_transfer.get("recipient_name", ""))
	var amount := int(_pending_transfer.get("amount", 0))
	if not _commit_local_bank_transfer(transaction_id, recipient_id, recipient_name, amount):
		_bank_feedback.text = "Transferência não concluída: confira saldo, conta e histórico."
		return
	_pending_transfer.clear()
	_bank_transfer_confirm_button.visible = false
	_bank_transfer_amount_input.clear()
	_bank_feedback.text = "Transferência local concluída para %s: %s." % [recipient_name, _format_currency(amount)]
	_refresh_bank_panel()

func _commit_local_bank_transfer(transaction_id: String, recipient_id: String, recipient_name: String, amount: int) -> bool:
	if amount <= 0 or transaction_id.is_empty() or _processed_transaction_ids.has(transaction_id):
		return false
	if recipient_id == _current_account_id or _player_bank_balance < amount:
		return false
	var profile := ConfigFile.new()
	if profile.load(_profile_save_path) != OK:
		return false
	var sender_section := _account_section(_current_account_id)
	var recipient_section := _account_section(recipient_id)
	if not profile.has_section(recipient_section):
		return false
	var recipient_balance := maxi(0, int(profile.get_value(recipient_section, "bank_balance", 0)))
	var timestamp := int(Time.get_unix_time_from_system())
	var sender_record := {"id": transaction_id, "time": timestamp, "type": "transferência enviada", "description": "Transferência para " + recipient_name, "wallet_delta": 0, "bank_delta": -amount, "wallet_after": _player_money, "bank_after": _player_bank_balance - amount}
	var receiver_id := "recebida:" + transaction_id
	var receiver_record := {"id": receiver_id, "time": timestamp, "type": "transferência recebida", "description": "Transferência recebida de " + _current_account_id, "wallet_delta": 0, "bank_delta": amount, "wallet_after": int(profile.get_value(recipient_section, "money", ECONOMY_DEFAULT_MONEY)), "bank_after": recipient_balance + amount}
	var receiver_history: Array = profile.get_value(recipient_section, "transaction_history", [])
	var receiver_processed: Dictionary = profile.get_value(recipient_section, "processed_transaction_ids", {})
	if receiver_processed.has(receiver_id):
		return false
	var updated_sender_processed := _processed_transaction_ids.duplicate(true)
	updated_sender_processed[transaction_id] = true
	var updated_sender_history := _transaction_history.duplicate(true)
	updated_sender_history.push_front(sender_record)
	while updated_sender_history.size() > MAX_TRANSACTION_HISTORY:
		updated_sender_history.pop_back()
	receiver_history.push_front(receiver_record)
	while receiver_history.size() > MAX_TRANSACTION_HISTORY:
		receiver_history.pop_back()
	receiver_processed[receiver_id] = true
	profile.set_value(sender_section, "bank_balance", _player_bank_balance - amount)
	profile.set_value(sender_section, "processed_transaction_ids", updated_sender_processed)
	profile.set_value(sender_section, "transaction_history", updated_sender_history)
	profile.set_value(sender_section, "transaction_sequence", _transaction_sequence)
	profile.set_value(recipient_section, "bank_balance", recipient_balance + amount)
	profile.set_value(recipient_section, "processed_transaction_ids", receiver_processed)
	profile.set_value(recipient_section, "transaction_history", receiver_history)
	if profile.save(_profile_save_path) != OK:
		return false
	_player_bank_balance -= amount
	_processed_transaction_ids = updated_sender_processed
	_transaction_history.clear()
	for transaction in updated_sender_history:
		if transaction is Dictionary:
			_transaction_history.append(transaction)
	_refresh_economy_hud()
	_refresh_bank_panel()
	return true

func _refresh_bank_panel() -> void:
	if _bank_balance_label != null:
		_bank_balance_label.text = "CARTEIRA %s  •  BANCO %s  •  TOTAL %s" % [_format_currency(_player_money), _format_currency(_player_bank_balance), _format_currency(_player_money + _player_bank_balance)]
	if _bank_statement == null:
		return
	for child in _bank_statement.get_children():
		_bank_statement.remove_child(child)
		child.free()
	if _transaction_history.is_empty():
		var empty := Label.new()
		empty.text = "Nenhuma movimentação registrada ainda."
		empty.add_theme_color_override("font_color", Color(0.72, 0.79, 0.75))
		_bank_statement.add_child(empty)
		return
	for index in range(mini(_transaction_history.size(), 10)):
		var transaction: Dictionary = _transaction_history[index]
		var date := Time.get_datetime_dict_from_unix_time(int(transaction.get("time", 0)))
		var date_text := "%02d/%02d %02d:%02d" % [int(date.get("day", 0)), int(date.get("month", 0)), int(date.get("hour", 0)), int(date.get("minute", 0))]
		var wallet_delta := int(transaction.get("wallet_delta", 0))
		var bank_delta := int(transaction.get("bank_delta", 0))
		var movement_parts: Array[String] = []
		if wallet_delta != 0:
			movement_parts.append("Carteira " + ("+" if wallet_delta > 0 else "") + _format_currency(wallet_delta))
		if bank_delta != 0:
			movement_parts.append("Banco " + ("+" if bank_delta > 0 else "") + _format_currency(bank_delta))
		var row := Label.new()
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.text = "%s  %s  •  %s  •  %s" % [date_text, String(transaction.get("type", "movimentação")).to_upper(), String(transaction.get("description", "")), "  /  ".join(movement_parts) if not movement_parts.is_empty() else "sem alteração de saldo"]
		row.add_theme_color_override("font_color", Color(0.88, 0.91, 0.86) if wallet_delta + bank_delta <= 0 else Color(0.59, 0.88, 0.69))
		_bank_statement.add_child(row)

func _toggle_jobs_panel() -> void:
	if _jobs_panel == null:
		return
	if _jobs_panel.visible:
		_close_jobs_panel()
		return
	_close_shopping_panel()
	_close_bank_panel()
	_jobs_panel.visible = true
	if _player != null:
		_player.velocity = Vector3.ZERO
		_player.call("set_interaction_locked", true)
	if _hud_joystick != null:
		_hud_joystick.set("value", Vector2.ZERO)
	if _context_button != null:
		_context_button.visible = false
	_refresh_jobs_ui()

func _close_jobs_panel() -> void:
	if _jobs_panel != null:
		_jobs_panel.visible = false
	if _player != null and _game_started:
		_player.call("set_interaction_locked", false)
	_update_contextual_interaction()

func _job_service_cooldown_remaining(job_id: String) -> int:
	return maxi(0, int(_job_service_cooldowns.get(job_id, 0)) - int(Time.get_unix_time_from_system()))

func _refresh_jobs_ui() -> void:
	if _jobs_status_label == null:
		return
	var active_definition: Dictionary = JOB_DEFINITIONS.get(_active_job_id, {})
	if active_definition.is_empty():
		_jobs_status_label.text = "Sem emprego ativo. Escolha uma vaga para receber salário e fazer serviços."
	else:
		var next_rank_xp := 100 + maxi(0, _job_rank - 1) * 125
		_jobs_status_label.text = "EM SERVIÇO: %s  •  NÍVEL %d  •  XP %d/%d  •  %d serviços" % [String(active_definition["title"]), _job_rank, _job_experience, next_rank_xp, _job_service_count]
	if _jobs_service_button != null:
		var cooldown := _job_service_cooldown_remaining(_active_job_id) if not _active_job_id.is_empty() else 0
		_jobs_service_button.disabled = _active_job_id.is_empty() or cooldown > 0
		if cooldown > 0:
			_jobs_service_button.text = "PRÓXIMO SERVIÇO EM %s" % _format_shift_time(cooldown)
		elif active_definition.is_empty():
			_jobs_service_button.text = "ESCOLHA UM EMPREGO PRIMEIRO"
		else:
			var service_reward := int(round(float(active_definition.get("service_pay", 0)) * (1.0 + float(_job_rank - 1) * 0.08)))
			_jobs_service_button.text = "CONCLUIR SERVIÇO  •  +%s" % _format_currency(service_reward)
	if _jobs_list == null:
		return
	for child in _jobs_list.get_children():
		_jobs_list.remove_child(child)
		child.free()
	for job_id in JOB_DEFINITIONS:
		var definition: Dictionary = JOB_DEFINITIONS[job_id]
		var button := Button.new()
		button.name = "Job_" + job_id
		button.custom_minimum_size.y = 46.0
		var salary := int(round(float(definition["salary"]) * (1.0 + float(_job_rank - 1) * 0.08)))
		button.text = "%s  •  %s  •  %s/15 min%s" % [String(definition["title"]), String(definition["icon"]), _format_currency(salary), "  •  ATIVO" if job_id == _active_job_id else ""]
		button.pressed.connect(_select_job.bind(String(job_id)))
		_jobs_list.add_child(button)

func _select_job(job_id: String) -> void:
	if not JOB_DEFINITIONS.has(job_id):
		return
	if _active_job_id == job_id:
		_active_job_id = ""
		if _salary_timer != null:
			_salary_timer.stop()
		if _jobs_status_label != null:
			_jobs_status_label.text = "Você deixou o emprego."
	else:
		_active_job_id = job_id
		if _game_started and _salary_timer != null:
			_salary_timer.start()
		if _jobs_status_label != null:
			_jobs_status_label.text = "Emprego selecionado: %s. Salário automático a cada 15 minutos em jogo." % String(JOB_DEFINITIONS[job_id]["title"])
	_save_economy_profile()
	_refresh_jobs_ui()

func _claim_job_service_payment() -> void:
	if _active_job_id.is_empty() or not JOB_DEFINITIONS.has(_active_job_id):
		return
	if _job_service_cooldown_remaining(_active_job_id) > 0:
		_refresh_jobs_ui()
		return
	var definition: Dictionary = JOB_DEFINITIONS[_active_job_id]
	var reward := int(round(float(definition["service_pay"]) * (1.0 + float(_job_rank - 1) * 0.08)))
	var experience_reward := int(definition["service_xp"])
	if not _commit_economy_transaction("", "serviço", reward, 0, "Serviço concluído: " + String(definition["title"])):
		return
	_job_service_cooldowns[_active_job_id] = int(Time.get_unix_time_from_system()) + JOB_SERVICE_COOLDOWN_SECONDS
	_job_service_count += 1
	_job_experience += experience_reward
	var promotions := 0
	while _job_experience >= 100 + maxi(0, _job_rank - 1) * 125:
		_job_experience -= 100 + maxi(0, _job_rank - 1) * 125
		_job_rank += 1
		promotions += 1
	_add_player_experience(experience_reward)
	if _economy_feedback_label != null:
		_economy_feedback_label.text = "+%s • +%d XP no emprego%s" % [_format_currency(reward), experience_reward, " • PROMOÇÃO!" if promotions > 0 else ""]
	_save_economy_profile()
	_refresh_jobs_ui()

func _on_salary_timer_timeout() -> void:
	if not _game_started or _active_job_id.is_empty() or not JOB_DEFINITIONS.has(_active_job_id):
		return
	var definition: Dictionary = JOB_DEFINITIONS[_active_job_id]
	var salary := int(round(float(definition["salary"]) * (1.0 + float(_job_rank - 1) * 0.08)))
	if _commit_economy_transaction("", "salário", salary, 0, "Salário de " + String(definition["title"])):
		_salary_payments_received += 1
		if _economy_feedback_label != null:
			_economy_feedback_label.text = "Salário recebido: %s • %s" % [_format_currency(salary), String(definition["title"])]
		_save_economy_profile()
		_refresh_jobs_ui()

func _toggle_shopping_panel() -> void:
	if _shopping_panel == null:
		return
	if _shopping_panel.visible:
		_close_shopping_panel()
		return
	_close_bank_panel()
	_close_jobs_panel()
	_selected_store = _get_nearest_store()
	if _selected_store != null:
		_selected_catalog_kind = String(_selected_store.get_meta("store_kind", "burgerpiz"))
	elif _selected_catalog_kind.is_empty():
		_selected_catalog_kind = "burgerpiz"
	if _shopping_category_selector != null:
		_shopping_category_selector.select(maxi(0, STORE_CATALOG_ORDER.find(_selected_catalog_kind)))
	_shopping_panel.visible = true
	if _player != null:
		_player.velocity = Vector3.ZERO
		_player.call("set_interaction_locked", true)
	if _hud_joystick != null:
		_hud_joystick.set("value", Vector2.ZERO)
	if _context_button != null:
		_context_button.visible = false
	_shopping_feedback_label.text = "Escolha os produtos e leve a cesta até um caixa."
	_refresh_shopping_ui()

func _close_shopping_panel() -> void:
	if _shopping_panel != null:
		_shopping_panel.visible = false
	if _player != null and _game_started:
		_player.call("set_interaction_locked", false)
	_update_contextual_interaction()

func _refresh_shopping_ui() -> void:
	if _shopping_products_list == null:
		return
	for child in _shopping_products_list.get_children():
		_shopping_products_list.remove_child(child)
		child.free()
	for child in _shopping_cart_list.get_children():
		_shopping_cart_list.remove_child(child)
		child.free()
	var kind := _selected_catalog_kind
	if kind.is_empty() or not STORE_CATALOGS.has(kind):
		kind = "burgerpiz"
		_selected_catalog_kind = kind
	if _shopping_category_selector != null:
		_shopping_category_selector.select(maxi(0, STORE_CATALOG_ORDER.find(kind)))
	if _shopping_store_label != null:
		_shopping_store_label.text = String(STORE_CATALOG_TITLES.get(kind, "Loja")) + " • catálogo disponível; pagamento em qualquer caixa da cidade."
	var catalog := _get_store_catalog(kind)
	if catalog.is_empty():
		var empty_products := Label.new()
		empty_products.text = "Nenhum catálogo próximo. A cesta e o inventário continuam disponíveis."
		empty_products.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_shopping_products_list.add_child(empty_products)
	else:
		for item in catalog:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 6)
			_shopping_products_list.add_child(row)
			var badge := Button.new()
			badge.text = _catalog_badge(kind)
			badge.disabled = true
			badge.custom_minimum_size = Vector2(42.0, 48.0)
			badge.add_theme_stylebox_override("disabled", _panel_style(_catalog_color(kind)))
			badge.add_theme_color_override("font_color", Color(0.98, 0.96, 0.88))
			row.add_child(badge)
			var description := Label.new()
			var item_description := String(item.get("description", "Item selecionado do catálogo " + String(STORE_CATALOG_TITLES.get(kind, "Santa Aurora")) + "."))
			description.text = "%s  •  %s\n%s\n%s" % [String(item["name"]), _format_currency(int(item["price"])), item_description, "TOQUE EM + PARA ADICIONAR"]
			description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			description.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			description.add_theme_color_override("font_color", Color(0.92, 0.92, 0.86))
			description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			row.add_child(description)
			var add_button := Button.new()
			add_button.text = "+ ADICIONAR"
			add_button.custom_minimum_size = Vector2(104.0, 46.0)
			add_button.pressed.connect(_add_product_to_cart.bind(kind, String(item["id"])))
			row.add_child(add_button)
	if _shopping_cart.is_empty():
		var empty_cart := Label.new()
		empty_cart.text = "Cesta vazia."
		_shopping_cart_list.add_child(empty_cart)
	else:
		for key in _shopping_cart:
			var item := _get_item_by_key(String(key))
			if item.is_empty():
				continue
			var quantity := int(_shopping_cart[key])
			var row := HBoxContainer.new()
			_shopping_cart_list.add_child(row)
			var description := Label.new()
			description.text = "%d × %s  •  %s" % [quantity, String(item["name"]), _format_currency(int(item["price"]) * quantity)]
			description.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			description.add_theme_color_override("font_color", Color(0.93, 0.92, 0.84))
			row.add_child(description)
			var remove_button := Button.new()
			remove_button.text = "−1"
			remove_button.custom_minimum_size = Vector2(54.0, 42.0)
			remove_button.pressed.connect(_remove_one_from_cart.bind(String(key)))
			row.add_child(remove_button)
	var inventory_lines: Array[String] = []
	for key in _player_inventory:
		var item := _get_item_by_key(String(key))
		if not item.is_empty() and int(_player_inventory[key]) > 0:
			inventory_lines.append("%d× %s" % [int(_player_inventory[key]), String(item["name"])])
	if _shopping_inventory_label != null:
		_shopping_inventory_label.text = "INVENTÁRIO: " + (", ".join(inventory_lines) if not inventory_lines.is_empty() else "vazio")
	if _shopping_total_label != null:
		_shopping_total_label.text = "TOTAL DA CESTA: %s" % _format_currency(_shopping_cart_total())
	if _shopping_pay_button != null:
		var at_checkout := _get_nearest_checkout_store() != null
		_shopping_pay_button.disabled = _shopping_cart.is_empty() or not at_checkout
		var payment_method := "BANCO" if _shopping_payment_source != null and _shopping_payment_source.selected == 1 else "CARTEIRA"
		_shopping_pay_button.text = "PAGAR NO CAIXA • " + payment_method if at_checkout else "VÁ ATÉ O CAIXA PARA PAGAR"
	if _shopping_button != null:
		_shopping_button.text = "LOJA / CESTA (%d)" % _shopping_cart_count()

func _build_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.name = "HUD"
	canvas.layer = 10
	add_child(canvas)
	var overlay := Control.new()
	overlay.name = "Overlay"
	overlay.anchor_right = 1.0
	overlay.anchor_bottom = 1.0
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(overlay)

	var panel := PanelContainer.new()
	panel.name = "LobbyHeader"
	panel.anchor_left = 0.035
	panel.anchor_top = 0.04
	panel.offset_right = 354.0
	panel.offset_bottom = 88.0
	panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.88)))
	overlay.add_child(panel)
	var header_content := VBoxContainer.new()
	header_content.add_theme_constant_override("separation", 2)
	panel.add_child(header_content)
	var title := Label.new()
	title.text = "SANTA RP  /  SANTA AURORA"
	title.add_theme_color_override("font_color", Color(0.94, 0.91, 0.82))
	title.add_theme_font_size_override("font_size", 19)
	header_content.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "PRAÇA CENTRAL  •  BRASIL"
	subtitle.add_theme_color_override("font_color", Color(0.59, 0.76, 0.72))
	subtitle.add_theme_font_size_override("font_size", 12)
	header_content.add_child(subtitle)

	_economy_panel = PanelContainer.new()
	_economy_panel.name = "EconomyPanel"
	_economy_panel.anchor_left = 0.035
	_economy_panel.anchor_top = 0.04
	_economy_panel.offset_top = 98.0
	_economy_panel.offset_right = 252.0
	_economy_panel.offset_bottom = 219.0
	_economy_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.92)))
	_economy_panel.visible = false
	overlay.add_child(_economy_panel)
	var economy_content := VBoxContainer.new()
	economy_content.add_theme_constant_override("separation", 3)
	_economy_panel.add_child(economy_content)
	var economy_heading := Label.new()
	economy_heading.text = "PROGRESSO DO PERSONAGEM"
	economy_heading.add_theme_color_override("font_color", Color(0.60, 0.77, 0.71))
	economy_heading.add_theme_font_size_override("font_size", 11)
	economy_content.add_child(economy_heading)
	var stats_row := HBoxContainer.new()
	stats_row.add_theme_constant_override("separation", 10)
	economy_content.add_child(stats_row)
	_economy_level_label = Label.new()
	_economy_level_label.name = "LevelValue"
	_economy_level_label.add_theme_color_override("font_color", Color(0.98, 0.84, 0.49))
	_economy_level_label.add_theme_font_size_override("font_size", 17)
	stats_row.add_child(_economy_level_label)
	_economy_money_label = Label.new()
	_economy_money_label.name = "MoneyValue"
	_economy_money_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_economy_money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_economy_money_label.add_theme_color_override("font_color", Color(0.56, 0.91, 0.64))
	_economy_money_label.add_theme_font_size_override("font_size", 17)
	stats_row.add_child(_economy_money_label)
	_economy_bank_label = Label.new()
	_economy_bank_label.name = "BankValue"
	_economy_bank_label.add_theme_color_override("font_color", Color(0.53, 0.79, 0.88))
	_economy_bank_label.add_theme_font_size_override("font_size", 12)
	economy_content.add_child(_economy_bank_label)
	_economy_xp_label = Label.new()
	_economy_xp_label.name = "ExperienceValue"
	_economy_xp_label.add_theme_color_override("font_color", Color(0.84, 0.87, 0.82))
	_economy_xp_label.add_theme_font_size_override("font_size", 12)
	economy_content.add_child(_economy_xp_label)
	_economy_xp_bar = ProgressBar.new()
	_economy_xp_bar.name = "ExperienceBar"
	_economy_xp_bar.custom_minimum_size = Vector2(0.0, 9.0)
	_economy_xp_bar.show_percentage = false
	_economy_xp_bar.add_theme_stylebox_override("background", _panel_style(Color(0.10, 0.15, 0.15, 1.0)))
	var xp_fill := StyleBoxFlat.new()
	xp_fill.bg_color = Color(0.32, 0.76, 0.59)
	xp_fill.set_corner_radius_all(4)
	_economy_xp_bar.add_theme_stylebox_override("fill", xp_fill)
	economy_content.add_child(_economy_xp_bar)
	_economy_feedback_label = Label.new()
	_economy_feedback_label.name = "EconomyFeedback"
	_economy_feedback_label.add_theme_color_override("font_color", Color(0.96, 0.86, 0.58))
	_economy_feedback_label.add_theme_font_size_override("font_size", 11)
	economy_content.add_child(_economy_feedback_label)
	_refresh_economy_hud()

	var help := Label.new()
	help.name = "ControlHelp"
	help.anchor_left = 0.5
	help.anchor_right = 0.5
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.offset_left = -205.0
	help.offset_right = 205.0
	help.offset_top = -42.0
	help.offset_bottom = -16.0
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help.text = "WASD / joystick: mover     •     arraste à direita: olhar"
	help.add_theme_color_override("font_color", Color(0.93, 0.92, 0.86, 0.88))
	help.add_theme_font_size_override("font_size", 12)
	overlay.add_child(help)
	_hud_help_label = help
	help.visible = false

	var joystick := Control.new()
	joystick.name = "Joystick"
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.anchor_left = 0.035
	joystick.anchor_right = 0.035
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 22.0
	joystick.offset_right = 206.0
	joystick.offset_top = -222.0
	joystick.offset_bottom = -38.0
	joystick.custom_minimum_size = Vector2(184.0, 184.0)
	overlay.add_child(joystick)
	_hud_joystick = joystick
	joystick.visible = false

	var sprint_button := Button.new()
	sprint_button.name = "SprintButton"
	sprint_button.icon = RUN_ICON
	sprint_button.add_theme_constant_override("icon_max_width", 30)
	sprint_button.text = "CORRER"
	sprint_button.anchor_left = 0.79
	sprint_button.anchor_right = 0.96
	sprint_button.anchor_top = 1.0
	sprint_button.anchor_bottom = 1.0
	sprint_button.offset_top = -104.0
	sprint_button.offset_bottom = -38.0
	sprint_button.add_theme_stylebox_override("normal", _panel_style(Color(0.11, 0.22, 0.21, 0.88)))
	sprint_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.22, 0.37, 0.31, 0.94)))
	sprint_button.add_theme_color_override("font_color", Color(0.95, 0.92, 0.82))
	sprint_button.button_down.connect(_set_sprint.bind(true))
	sprint_button.button_up.connect(_set_sprint.bind(false))
	overlay.add_child(sprint_button)
	_hud_sprint_button = sprint_button
	sprint_button.visible = false

	_context_button = Button.new()
	_context_button.name = "ContextInteractionButton"
	_context_button.text = "BRINCAR"
	_context_button.anchor_left = 0.55
	_context_button.anchor_right = 0.97
	_context_button.anchor_top = 0.70
	_context_button.anchor_bottom = 0.70
	_context_button.offset_top = 0.0
	_context_button.offset_bottom = 62.0
	_context_button.add_theme_stylebox_override("normal", _panel_style(Color(0.10, 0.30, 0.24, 0.94)))
	_context_button.add_theme_stylebox_override("pressed", _panel_style(Color(0.17, 0.42, 0.32, 0.98)))
	_context_button.add_theme_color_override("font_color", Color(0.98, 0.95, 0.86))
	_context_button.add_theme_font_size_override("font_size", 15)
	_context_button.visible = false
	_context_button.pressed.connect(_on_context_button_pressed)
	overlay.add_child(_context_button)

	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.name = "HotelDialoguePanel"
	_dialogue_panel.anchor_left = 0.04
	_dialogue_panel.anchor_right = 0.96
	_dialogue_panel.anchor_top = 0.52
	_dialogue_panel.anchor_bottom = 0.52
	_dialogue_panel.offset_left = 0.0
	_dialogue_panel.offset_right = 0.0
	_dialogue_panel.offset_top = -128.0
	_dialogue_panel.offset_bottom = 128.0
	_dialogue_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.96)))
	_dialogue_panel.visible = false
	overlay.add_child(_dialogue_panel)
	var dialogue_content := VBoxContainer.new()
	dialogue_content.add_theme_constant_override("separation", 10)
	_dialogue_panel.add_child(dialogue_content)
	_dialogue_message = Label.new()
	_dialogue_message.name = "HotelDialogueMessage"
	_dialogue_message.text = "Olá! Sou a Ana, recepcionista."
	_dialogue_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_message.custom_minimum_size = Vector2(0.0, 58.0)
	_dialogue_message.add_theme_color_override("font_color", Color(0.96, 0.93, 0.84))
	_dialogue_message.add_theme_font_size_override("font_size", 18)
	dialogue_content.add_child(_dialogue_message)
	_dialogue_options = VBoxContainer.new()
	_dialogue_options.name = "HotelDialogueOptions"
	_dialogue_options.add_theme_constant_override("separation", 7)
	dialogue_content.add_child(_dialogue_options)
	_build_shopping_ui(overlay)
	_build_bank_ui(overlay)
	_build_jobs_ui(overlay)
	_build_character_selection(overlay)

func _build_character_selection(overlay: Control) -> void:
	_character_selection = Control.new()
	_character_selection.name = "CharacterSelection"
	_character_selection.anchor_right = 1.0
	_character_selection.anchor_bottom = 1.0
	_character_selection.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(_character_selection)
	var dimmer := ColorRect.new()
	dimmer.name = "BackgroundDimmer"
	dimmer.anchor_right = 1.0
	dimmer.anchor_bottom = 1.0
	dimmer.color = Color(0.015, 0.035, 0.045, 0.91)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_character_selection.add_child(dimmer)
	var card := PanelContainer.new()
	card.name = "SelectionCard"
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = -180.0
	card.offset_right = 180.0
	card.offset_top = -196.0
	card.offset_bottom = 196.0
	card.add_theme_stylebox_override("panel", _panel_style(Color(0.035, 0.075, 0.083, 0.98)))
	_character_selection.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 13)
	card.add_child(content)
	var heading := Label.new()
	heading.name = "SelectionTitle"
	heading.text = "SANTA RP"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_color", Color(0.96, 0.85, 0.60))
	heading.add_theme_font_size_override("font_size", 30)
	content.add_child(heading)
	var instruction := Label.new()
	instruction.text = "Escolha seu personagem e nome"
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction.add_theme_color_override("font_color", Color(0.91, 0.93, 0.88))
	instruction.add_theme_font_size_override("font_size", 17)
	content.add_child(instruction)
	_character_name_input = LineEdit.new()
	_character_name_input.name = "CharacterNameInput"
	_character_name_input.placeholder_text = "Ex.: Mateus_Tavares"
	_character_name_input.max_length = 32
	_character_name_input.custom_minimum_size = Vector2(0.0, 46.0)
	_character_name_input.add_theme_stylebox_override("normal", _panel_style(Color(0.07, 0.13, 0.14, 1.0)))
	_character_name_input.add_theme_color_override("font_color", Color(0.98, 0.96, 0.90))
	content.add_child(_character_name_input)
	var gender_label := Label.new()
	gender_label.text = "GÊNERO DO PERSONAGEM"
	gender_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gender_label.add_theme_color_override("font_color", Color(0.63, 0.79, 0.74))
	gender_label.add_theme_font_size_override("font_size", 12)
	content.add_child(gender_label)
	var gender_row := HBoxContainer.new()
	gender_row.add_theme_constant_override("separation", 10)
	content.add_child(gender_row)
	var gender_group := ButtonGroup.new()
	_gender_male_button = _make_gender_button("Masculino", "Masculino", gender_group)
	_gender_female_button = _make_gender_button("Feminino", "Feminino", gender_group)
	gender_row.add_child(_gender_male_button)
	gender_row.add_child(_gender_female_button)
	_gender_male_button.button_pressed = true
	var gender_changed := func() -> void:
		_selected_gender = "Feminino" if _gender_female_button.button_pressed else "Masculino"
	_gender_male_button.toggled.connect(func(_pressed: bool) -> void: gender_changed.call())
	_gender_female_button.toggled.connect(func(_pressed: bool) -> void: gender_changed.call())
	_selection_feedback = Label.new()
	_selection_feedback.name = "SelectionFeedback"
	_selection_feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selection_feedback.add_theme_color_override("font_color", Color(1.0, 0.55, 0.40))
	_selection_feedback.add_theme_font_size_override("font_size", 13)
	content.add_child(_selection_feedback)
	var start_button := Button.new()
	start_button.name = "StartGameButton"
	start_button.text = "JOGAR"
	start_button.custom_minimum_size = Vector2(0.0, 52.0)
	start_button.add_theme_stylebox_override("normal", _panel_style(Color(0.12, 0.35, 0.28, 1.0)))
	start_button.add_theme_stylebox_override("hover", _panel_style(Color(0.17, 0.43, 0.33, 1.0)))
	start_button.add_theme_color_override("font_color", Color(0.98, 0.96, 0.88))
	start_button.add_theme_font_size_override("font_size", 18)
	start_button.pressed.connect(_start_game_from_selection)
	content.add_child(start_button)
	_character_name_input.text_submitted.connect(func(_submitted: String) -> void: _start_game_from_selection())
	get_viewport().size_changed.connect(_update_character_selection_layout)
	_update_character_selection_layout()

func _update_character_selection_layout() -> void:
	if _character_selection == null or not is_instance_valid(_character_selection):
		return
	var card := _character_selection.get_node_or_null("SelectionCard") as PanelContainer
	if card == null:
		return
	var viewport_width := get_viewport().get_visible_rect().size.x
	var card_width := minf(360.0, maxf(0.0, viewport_width - 24.0))
	card.offset_left = -card_width * 0.5
	card.offset_right = card_width * 0.5

func _make_gender_button(label: String, gender_value: String, group: ButtonGroup) -> Button:
	var button := Button.new()
	button.name = "GenderOption" + gender_value
	button.text = label.to_upper()
	button.toggle_mode = true
	button.button_group = group
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0.0, 46.0)
	button.add_theme_stylebox_override("normal", _panel_style(Color(0.08, 0.14, 0.15, 0.96)))
	button.add_theme_stylebox_override("pressed", _panel_style(Color(0.17, 0.35, 0.31, 1.0)))
	button.add_theme_color_override("font_color", Color(0.95, 0.94, 0.87))
	return button

func _is_valid_character_name(value: String) -> bool:
	var name_pattern := RegEx.new()
	if name_pattern.compile("^[A-Za-zÀ-ÖØ-öø-ÿ]{2,}_[A-Za-zÀ-ÖØ-öø-ÿ]{2,}$") != OK:
		return false
	return name_pattern.search(value) != null

func _start_game_from_selection() -> void:
	if _game_started or _player == null:
		return
	var chosen_name := _character_name_input.text
	if not _is_valid_character_name(chosen_name):
		_selection_feedback.text = "Use Primeiro_Segundo, sem espaços. Ex.: Mateus_Tavares."
		_character_name_input.grab_focus()
		return
	_selection_feedback.text = ""
	_selected_gender = "Feminino" if _gender_female_button.button_pressed else "Masculino"
	_player.call("set_character_profile", chosen_name, _selected_gender)
	_current_account_id = chosen_name.to_lower()
	_load_economy_profile()
	_save_economy_profile()
	_player.call("set_interaction_locked", false)
	_character_selection.visible = false
	_economy_panel.visible = true
	_hud_joystick.visible = true
	_hud_sprint_button.visible = true
	_hud_help_label.visible = true
	_shopping_button.visible = true
	_bank_button.visible = true
	_jobs_button.visible = true
	_game_started = true
	if not _active_job_id.is_empty() and _salary_timer != null:
		_salary_timer.start()
	_refresh_economy_hud()
	_refresh_bank_panel()
	_refresh_jobs_ui()

func _set_sprint(active: bool) -> void:
	if active:
		Input.action_press("sprint")
	else:
		Input.action_release("sprint")

func _account_section(account_id: String = "") -> String:
	var normalized := account_id.to_lower().strip_edges()
	if normalized.is_empty() or normalized == "visitante":
		return "economy"
	return "account_" + normalized

func _load_economy_profile() -> void:
	_player_money = ECONOMY_DEFAULT_MONEY
	_player_bank_balance = 0
	_player_level = 1
	_player_experience = 0
	_hotel_room_rented = false
	_work_cooldowns = {}
	_player_inventory = {}
	_transaction_history.clear()
	_processed_transaction_ids = {}
	_transaction_sequence = 0
	_active_job_id = ""
	_job_experience = 0
	_job_rank = 1
	_job_service_count = 0
	_job_service_cooldowns = {}
	_salary_payments_received = 0
	var profile := ConfigFile.new()
	if profile.load(_profile_save_path) != OK:
		return
	var section := _account_section(_current_account_id)
	var source_section := section
	var is_legacy_account := section == "economy"
	if not profile.has_section(section) and not is_legacy_account:
		var legacy_is_unclaimed := profile.has_section_key("economy", "money") and not bool(profile.get_value("profiles", "legacy_migrated", false))
		if legacy_is_unclaimed:
			source_section = "economy"
			is_legacy_account = true
	_player_money = maxi(0, int(profile.get_value(source_section, "money", ECONOMY_DEFAULT_MONEY)))
	_player_bank_balance = maxi(0, int(profile.get_value(source_section, "bank_balance", 0)))
	_player_level = maxi(1, int(profile.get_value(source_section, "level", 1)))
	_player_experience = maxi(0, int(profile.get_value(source_section, "experience", 0)))
	_hotel_room_rented = bool(profile.get_value(source_section, "room_rented", false))
	for key in ["work_cooldowns", "job_service_cooldowns", "processed_transaction_ids"]:
		var stored_dictionary: Variant = profile.get_value(source_section, key, {})
		if stored_dictionary is Dictionary:
			match key:
				"work_cooldowns": _work_cooldowns = stored_dictionary.duplicate(true)
				"job_service_cooldowns": _job_service_cooldowns = stored_dictionary.duplicate(true)
				"processed_transaction_ids": _processed_transaction_ids = stored_dictionary.duplicate(true)
	_active_job_id = String(profile.get_value(source_section, "active_job_id", ""))
	if not JOB_DEFINITIONS.has(_active_job_id):
		_active_job_id = ""
	_job_experience = maxi(0, int(profile.get_value(source_section, "job_experience", 0)))
	_job_rank = maxi(1, int(profile.get_value(source_section, "job_rank", 1)))
	_job_service_count = maxi(0, int(profile.get_value(source_section, "job_service_count", 0)))
	_salary_payments_received = maxi(0, int(profile.get_value(source_section, "salary_payments_received", 0)))
	_transaction_sequence = maxi(0, int(profile.get_value(source_section, "transaction_sequence", 0)))
	var stored_history: Variant = profile.get_value(source_section, "transaction_history", [])
	if stored_history is Array:
		for transaction in stored_history:
			if transaction is Dictionary:
				_transaction_history.append(transaction.duplicate(true))
	var inventory_section := "inventory" if is_legacy_account else section
	var stored_inventory: Variant = profile.get_value(inventory_section, "items", {})
	_player_inventory = stored_inventory.duplicate(true) if stored_inventory is Dictionary else {}
	_refresh_economy_hud()
	_refresh_bank_panel()
	_refresh_jobs_ui()

func _save_economy_profile() -> void:
	var profile := ConfigFile.new()
	profile.load(_profile_save_path)
	var section := _account_section(_current_account_id)
	profile.set_value(section, "money", _player_money)
	profile.set_value(section, "bank_balance", _player_bank_balance)
	profile.set_value(section, "level", _player_level)
	profile.set_value(section, "experience", _player_experience)
	profile.set_value(section, "room_rented", _hotel_room_rented)
	profile.set_value(section, "work_cooldowns", _work_cooldowns)
	profile.set_value(section, "active_job_id", _active_job_id)
	profile.set_value(section, "job_experience", _job_experience)
	profile.set_value(section, "job_rank", _job_rank)
	profile.set_value(section, "job_service_count", _job_service_count)
	profile.set_value(section, "job_service_cooldowns", _job_service_cooldowns)
	profile.set_value(section, "salary_payments_received", _salary_payments_received)
	profile.set_value(section, "transaction_history", _transaction_history)
	profile.set_value(section, "processed_transaction_ids", _processed_transaction_ids)
	profile.set_value(section, "transaction_sequence", _transaction_sequence)
	profile.set_value("inventory" if section == "economy" else section, "items", _player_inventory)
	if section != "economy":
		profile.set_value("profiles", "legacy_migrated", true)
	var error := profile.save(_profile_save_path)
	if error != OK:
		push_warning("Não foi possível salvar o progresso local: " + error_string(error))

func _experience_needed_for_level(level: int) -> int:
	return 100 + maxi(0, level - 1) * 50

func _format_currency(amount: int) -> String:
	var digits := str(absi(amount))
	var grouped := ""
	while digits.length() > 3:
		grouped = "." + digits.substr(digits.length() - 3, 3) + grouped
		digits = digits.substr(0, digits.length() - 3)
	grouped = digits + grouped
	return ("-" if amount < 0 else "") + "R$ " + grouped

func _refresh_economy_hud() -> void:
	if _economy_money_label == null or _economy_level_label == null or _economy_xp_label == null or _economy_xp_bar == null:
		return
	var needed := _experience_needed_for_level(_player_level)
	_economy_money_label.text = _format_currency(_player_money)
	if _economy_bank_label != null:
		_economy_bank_label.text = "BANCO %s  •  TOTAL %s" % [_format_currency(_player_bank_balance), _format_currency(_player_money + _player_bank_balance)]
	_economy_level_label.text = "LEVEL %d" % _player_level
	_economy_xp_label.text = "EXPERIÊNCIA  %d / %d XP" % [_player_experience, needed]
	_economy_xp_bar.max_value = needed
	_economy_xp_bar.value = _player_experience

func _next_transaction_id() -> String:
	_transaction_sequence += 1
	return "%s:%d:%d" % [_current_account_id, int(Time.get_unix_time_from_system()), _transaction_sequence]

func _commit_economy_transaction(transaction_id: String, transaction_type: String, wallet_delta: int, bank_delta: int, description: String) -> bool:
	if transaction_id.is_empty():
		transaction_id = _next_transaction_id()
	if _processed_transaction_ids.has(transaction_id):
		return false
	if _player_money + wallet_delta < 0 or _player_bank_balance + bank_delta < 0:
		return false
	if wallet_delta == 0 and bank_delta == 0:
		return false
	_player_money += wallet_delta
	_player_bank_balance += bank_delta
	_processed_transaction_ids[transaction_id] = true
	var transaction := {
		"id": transaction_id,
		"time": int(Time.get_unix_time_from_system()),
		"type": transaction_type,
		"description": description,
		"wallet_delta": wallet_delta,
		"bank_delta": bank_delta,
		"wallet_after": _player_money,
		"bank_after": _player_bank_balance
	}
	_transaction_history.push_front(transaction)
	while _transaction_history.size() > MAX_TRANSACTION_HISTORY:
		_transaction_history.pop_back()
	while _processed_transaction_ids.size() > MAX_TRANSACTION_HISTORY * 2:
		var oldest_ids: Array = _processed_transaction_ids.keys()
		if oldest_ids.is_empty():
			break
		_processed_transaction_ids.erase(oldest_ids[0])
	_refresh_economy_hud()
	_refresh_bank_panel()
	_save_economy_profile()
	return true

func _change_player_money(delta: int) -> bool:
	return _commit_economy_transaction("", "carteira", delta, 0, "Movimentação da carteira")

func _add_player_experience(amount: int) -> void:
	if amount <= 0:
		return
	_player_experience += amount
	var levels_gained := 0
	while _player_experience >= _experience_needed_for_level(_player_level):
		_player_experience -= _experience_needed_for_level(_player_level)
		_player_level += 1
		levels_gained += 1
	if levels_gained > 0:
		_commit_economy_transaction("", "bonus_level", levels_gained * 200, 0, "Bônus por promoção de nível")
	_refresh_economy_hud()
	if levels_gained > 0 and _economy_feedback_label != null:
		_economy_feedback_label.text = "LEVEL %d  •  bônus de R$ %d" % [_player_level, levels_gained * 200]
	_save_economy_profile()

func _panel_style(background: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = Color(0.62, 0.73, 0.67, 0.42)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 14.0
	style.content_margin_right = 14.0
	style.content_margin_top = 9.0
	style.content_margin_bottom = 8.0
	return style

func _add_plane(node_name: String, at: Vector3, size: Vector2, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var plane := PlaneMesh.new()
	plane.size = size
	instance.mesh = plane
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	return instance

func _add_box(node_name: String, at: Vector3, size: Vector3, material: Material, collision: bool, shadow: bool = false) -> MeshInstance3D:
	var instance: MeshInstance3D
	if material != null:
		instance = MeshInstance3D.new()
		instance.name = node_name
		var box := BoxMesh.new()
		box.size = size
		instance.mesh = box
		instance.material_override = material
		instance.position = at
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(instance)
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name + "Body"
		body.position = at
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)
	return instance

func _add_box_to(parent: Node3D, node_name: String, at: Vector3, size: Vector3, material: Material, shadow: bool) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	instance.mesh = box
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance

func _add_cylinder(parent: Node3D, node_name: String, at: Vector3, top_radius: float, bottom_radius: float, height: float, segments: int, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = top_radius
	cylinder.bottom_radius = bottom_radius
	cylinder.height = height
	cylinder.radial_segments = segments
	instance.mesh = cylinder
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance

func _add_torus(parent: Node3D, node_name: String, at: Vector3, major_radius: float, tube_radius: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var torus := TorusMesh.new()
	torus.inner_radius = major_radius - tube_radius
	torus.outer_radius = major_radius + tube_radius
	torus.rings = 72
	torus.ring_segments = 16
	instance.mesh = torus
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance

func _add_sphere(parent: Node3D, node_name: String, at: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 32
	sphere.rings = 16
	instance.mesh = sphere
	instance.material_override = material
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)
	return instance
