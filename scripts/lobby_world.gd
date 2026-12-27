extends Node3D

const PLAYER_SCRIPT: Script = preload("res://scripts/lobby_player.gd")
const JOYSTICK_SCRIPT: Script = preload("res://scripts/virtual_joystick.gd")
const SWAY_SCRIPT: Script = preload("res://scripts/tree_sway.gd")
const FOLIAGE_SHADER: Shader = preload("res://assets/shaders/foliage_cutout.gdshader")

const STOREFRONT_SCENE: PackedScene = preload("res://assets/modelos/fachada_comercial.glb")
const RESTAURANT_SCENE: PackedScene = preload("res://assets/modelos/lanchonete_burgerpiz.glb")
const RUN_ICON: Texture2D = preload("res://assets/ui/run.svg")
const ASPHALT_DIFF: Texture2D = preload("res://assets/texturas/asphalt_02_diff_1k.jpg")
const ASPHALT_NORMAL: Texture2D = preload("res://assets/texturas/asphalt_02_nor_gl_1k.jpg")
const CONCRETE_DIFF: Texture2D = preload("res://assets/texturas/concrete_pavement_diff_1k.jpg")
const CONCRETE_NORMAL: Texture2D = preload("res://assets/texturas/concrete_pavement_nor_gl_1k.jpg")
const BARK_DIFF: Texture2D = preload("res://assets/texturas/jacaranda_tree_trunk_diff_1k.jpg")
const BARK_NORMAL: Texture2D = preload("res://assets/texturas/jacaranda_tree_trunk_nor_gl_1k.jpg")
const FOLIAGE_DIFF: Texture2D = preload("res://assets/texturas/jacaranda_tree_leaves_diff_1k.jpg")
const FOLIAGE_ALPHA: Texture2D = preload("res://assets/texturas/jacaranda_tree_leaves_alpha_1k.jpg")

const WORLD_SIZE := 120.0
const STREET_CENTER_Z := -5.0
const STREET_WIDTH := 9.0
const NORTH_SIDEWALK_Z := -11.0
const NORTH_SIDEWALK_DEPTH := 3.0

# Fachadas ficam rente à calçada norte; interiores ficam ao norte da fachada.
const RESTAURANT_ORIGIN := Vector3(-21.0, 0.0, -38.44)
const STORE_ORIGIN := Vector3(21.0, 0.0, -11.225)
const STORE_SCALE := Vector3(1.75, 1.0, 1.7)
const RESTAURANT_DOORWAY := AABB(Vector3(-20.4, 0.04, -15.4), Vector3(1.8, 2.45, 2.9))
const STORE_DOORWAY := AABB(Vector3(22.95, 0.04, -16.7), Vector3(3.0, 2.45, 6.6))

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
var _player: CharacterBody3D

func _ready() -> void:
	_build_materials()
	_build_environment()
	_build_ground_and_street()
	_build_plaza_details()
	_place_shops()
	_build_urban_furniture()
	_build_jacarandas()
	_build_hud()
	_build_player()

func _build_materials() -> void:
	_asphalt_material = _textured_material(ASPHALT_DIFF, ASPHALT_NORMAL, 8.0, 0.96)
	_asphalt_material.albedo_color = Color(0.56, 0.58, 0.56)
	_concrete_material = _textured_material(CONCRETE_DIFF, CONCRETE_NORMAL, 5.0, 0.9)
	_concrete_material.albedo_color = Color(0.8, 0.81, 0.78)
	_curb_material = _solid_material(Color(0.53, 0.55, 0.52), 0.91)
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
	sky_material.sky_horizon_color = Color(0.67, 0.75, 0.79)
	sky_material.ground_bottom_color = Color(0.23, 0.26, 0.24)
	sky_material.ground_horizon_color = Color(0.64, 0.70, 0.70)
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.57, 0.63)
	environment.ambient_light_energy = 0.48
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.66, 0.73, 0.75)
	environment.fog_density = 0.0014
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "AfternoonSun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.88, 0.72)
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_blend_splits = true
	add_child(sun)

func _build_ground_and_street() -> void:
	_add_box("GroundCollision", Vector3(0.0, -0.27, 0.0), Vector3(WORLD_SIZE, 0.54, WORLD_SIZE), null, true, true)
	_add_plane("CityGround", Vector3(0.0, -0.015, 0.0), Vector2(WORLD_SIZE, WORLD_SIZE), _concrete_material)

	_add_plane("AsphaltRoad", Vector3(0.0, 0.012, STREET_CENTER_Z), Vector2(WORLD_SIZE, STREET_WIDTH), _asphalt_material)
	_add_plane("NorthSidewalk", Vector3(0.0, 0.025, NORTH_SIDEWALK_Z), Vector2(WORLD_SIZE, NORTH_SIDEWALK_DEPTH), _concrete_material)
	_add_plane("SouthSidewalk", Vector3(0.0, 0.025, STREET_CENTER_Z + STREET_WIDTH * 0.5 + 1.5), Vector2(WORLD_SIZE, 2.5), _concrete_material)
	_add_plane("RestaurantParking", Vector3(-18.0, 0.012, -49.0), Vector2(26.0, 11.0), _asphalt_material)
	for index in range(0, 7):
		_add_box("ParkingStripe_%02d" % index, Vector3(-29.0 + float(index) * 3.2, 0.03, -46.5), Vector3(0.1, 0.02, 4.6), _white_marking_material, false)
	for x in [-58.5, 58.5]:
		_add_box("WorldBoundary_%d" % int(x), Vector3(x, 2.0, 0.0), Vector3(0.5, 4.0, WORLD_SIZE), null, true, false)
	for z in [-58.5, 58.5]:
		_add_box("WorldBoundaryZ_%d" % int(z), Vector3(0.0, 2.0, z), Vector3(WORLD_SIZE, 4.0, 0.5), null, true, false)
	_add_box("NorthCurb", Vector3(0.0, 0.12, STREET_CENTER_Z - STREET_WIDTH * 0.5 - 2.75), Vector3(WORLD_SIZE, 0.24, 0.28), _curb_material, false)
	_add_box("SouthCurb", Vector3(0.0, 0.12, STREET_CENTER_Z + STREET_WIDTH * 0.5 + 2.75), Vector3(WORLD_SIZE, 0.24, 0.28), _curb_material, false)

	for index in range(-5, 6):
		_add_box("CrosswalkStripe_%02d" % index, Vector3(float(index) * 0.69, 0.035, STREET_CENTER_Z), Vector3(0.36, 0.025, STREET_WIDTH - 0.7), _white_marking_material, false)
	for side in [-1.0, 1.0]:
		for index in range(0, 9):
			var segment_x := -WORLD_SIZE * 0.5 + 6.0 + float(index) * 12.0
			if absf(segment_x) < 5.0:
				continue
			_add_box("CenterLine_%d_%02d" % [int(side), index], Vector3(segment_x, 0.033, STREET_CENTER_Z + side * 0.16), Vector3(6.0, 0.02, 0.09), _yellow_marking_material, false)

	for offset in [-4.9, 4.9]:
		_add_box("DrainGrate_%d" % int(offset), Vector3(9.0, 0.032, STREET_CENTER_Z + offset), Vector3(1.0, 0.018, 0.4), _metal_material, false)

func _build_plaza_details() -> void:
	# A tactile strip guides pedestrians from the plaza toward the crossing.
	var tactile_material := _solid_material(Color(0.67, 0.49, 0.25), 0.92)
	for index in range(0, 6):
		_add_box("TactilePaving_%02d" % index, Vector3(0.0, 0.026, 2.2 - float(index) * 0.74), Vector3(0.82, 0.012, 0.64), tactile_material, false)
		for rib in range(0, 4):
			_add_box("TactileRib_%02d_%d" % [index, rib], Vector3(-0.28 + float(rib) * 0.19, 0.035, 2.2 - float(index) * 0.74), Vector3(0.035, 0.012, 0.48), _yellow_marking_material, false)

	# Subtle plaza bands break up the large paved area without obstructing movement.
	var dark_paver := _solid_material(Color(0.43, 0.47, 0.45), 0.96)
	for side in [-1.0, 1.0]:
		_add_box("PlazaInset_%d" % int(side), Vector3(side * 16.0, 0.008, 10.5), Vector3(0.12, 0.018, 22.0), dark_paver, false)
	for x in [-24.0, 24.0]:
		_add_box("PlazaEdgeInset_%d" % int(x), Vector3(x, 0.008, 10.5), Vector3(0.12, 0.018, 22.0), dark_paver, false)

	for x in [-4.5, 4.5]:
		_add_box("CrosswalkBollard_%d" % int(x), Vector3(x, 0.52, 1.6), Vector3(0.22, 1.04, 0.22), _metal_material, true, true)
		_add_box("BollardReflector_%d" % int(x), Vector3(x, 0.75, 1.6), Vector3(0.225, 0.16, 0.225), _yellow_marking_material, false)

func _place_shops() -> void:
	var restaurant := RESTAURANT_SCENE.instantiate() as Node3D
	restaurant.name = "BurgerPizRestaurant"
	restaurant.position = RESTAURANT_ORIGIN
	add_child(restaurant)
	var visible_meshes := _trim_burgerpiz_to_restaurant(restaurant)
	var restaurant_tris := _add_trimesh_collision(restaurant, RESTAURANT_DOORWAY, "RestaurantCollision")

	var storefront := STOREFRONT_SCENE.instantiate() as Node3D
	storefront.name = "ZelezaresStore"
	storefront.position = STORE_ORIGIN
	storefront.scale = STORE_SCALE
	add_child(storefront)
	for item in storefront.find_children("*", "MeshInstance3D", true, false):
		(item as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var store_tris := _add_trimesh_collision(storefront, STORE_DOORWAY, "StorefrontCollision")
	_add_box("StoreFloor", Vector3(21.1, 0.008, -14.34), Vector3(13.0, 0.016, 6.0), _concrete_material, false)
	_add_box("StoreCeiling", Vector3(21.1, 3.18, -14.34), Vector3(13.0, 0.12, 6.1), _solid_material(Color(0.82, 0.8, 0.76), 0.9), false)

	_add_interior_light("RestaurantInteriorLight", Vector3(-18.0, 3.4, -27.0), 24.0)
	_add_interior_light("StoreInteriorLight", Vector3(22.0, 2.9, -14.1), 15.0)
	print("Shop filter: BurgerPiz %d MeshInstances kept out of 770; collision tris restaurant=%d store=%d" % [visible_meshes, restaurant_tris, store_tris])

func _trim_burgerpiz_to_restaurant(model_root: Node3D) -> int:
	var kept := 0
	var all_meshes := model_root.find_children("*", "MeshInstance3D", true, false)
	for item in all_meshes:
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null:
			continue
		var model_local_center: Vector3 = model_root.to_local(mesh_instance.global_transform * mesh_instance.mesh.get_aabb().get_center())
		var lower_name := mesh_instance.name.to_lower()
		var in_building_block := model_local_center.x >= -17.0 and model_local_center.x <= 18.0 and model_local_center.z >= -10.6 and model_local_center.z <= 31.0 and model_local_center.y >= -3.0 and model_local_center.y <= 10.0
		var is_front_shrub := lower_name.begins_with("plants_004") or lower_name.begins_with("plants_005")
		var is_non_lobby_art := lower_name.contains("tree") or lower_name.contains("foliage") or lower_name.contains("lamppost") or lower_name == "l_orange_0" or is_front_shrub
		mesh_instance.visible = in_building_block and not is_non_lobby_art
		var casts_lobby_shadow := lower_name.contains("wall") or lower_name.contains("roof") or lower_name.contains("plaster") or lower_name.contains("burgerpiz")
		mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if mesh_instance.visible and casts_lobby_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if mesh_instance.visible:
			kept += 1
	return kept

## Cria colisão estática a partir da geometria visível. Portas ficam passáveis e o
## vão de porta recorta qualquer parede, vidro ou folha da porta nesse ponto.
func _add_trimesh_collision(model_root: Node3D, doorway: AABB, node_name: String) -> int:
	var faces := PackedVector3Array()
	for item in model_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := item as MeshInstance3D
		if mesh_instance == null or mesh_instance.mesh == null or not mesh_instance.visible:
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

	for x in [-42.0, -8.0, 6.0, 30.0, 42.0]:
		_add_streetlight(Vector3(x, 0.0, -10.0), x, PI * 0.5)
	for x in [-11.0, 11.0]:
		_add_streetlight(Vector3(x, 0.0, 18.0), x + 100.0, -PI * 0.5)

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

func _add_streetlight(at: Vector3, variant: float, yaw: float) -> void:
	var lamp := Node3D.new()
	lamp.name = "Streetlight_%02d" % int(absf(variant))
	lamp.position = at
	lamp.rotation.y = yaw
	add_child(lamp)
	_add_cylinder(lamp, "Pole", Vector3(0.0, 2.45, 0.0), 0.075, 0.09, 4.9, 12, _metal_material)
	_add_cylinder(lamp, "Base", Vector3(0.0, 0.16, 0.0), 0.17, 0.17, 0.32, 12, _metal_material)
	_add_box_to(lamp, "Arm", Vector3(0.48, 4.72, 0.0), Vector3(0.95, 0.075, 0.09), _metal_material, false)
	_add_box_to(lamp, "WarmLED", Vector3(0.82, 4.62, 0.0), Vector3(0.42, 0.11, 0.22), _lamp_material, false)
	_add_box("LampBaseCollision_%02d" % int(absf(variant)), at + Vector3(0.0, 0.8, 0.0), Vector3(0.3, 1.6, 0.3), null, true, true)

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
		cover.position = Vector3(x, 0.038, STREET_CENTER_Z + 1.0)
		cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cover)

func _build_jacarandas() -> void:
	for entry in [Vector3(-17.0, 0.0, 11.0), Vector3(17.0, 0.0, 11.0), Vector3(-31.0, 0.0, 11.0), Vector3(31.0, 0.0, 11.0), Vector3(-24.0, 0.0, 24.0), Vector3(24.0, 0.0, 24.0)]:
		_add_planter_tree(entry)

func _add_planter_tree(at: Vector3) -> void:
	var planter := Node3D.new()
	planter.name = "JacarandaPlanter_%02d" % int(absf(at.x + at.z))
	planter.position = at
	add_child(planter)
	_add_box_to(planter, "ConcretePlanter", Vector3(0.0, 0.32, 0.0), Vector3(3.25, 0.64, 2.0), _planter_material, true)
	_add_box_to(planter, "PlanterSoil", Vector3(0.0, 0.66, 0.0), Vector3(2.96, 0.055, 1.72), _soil_material, false)
	_add_box("PlanterCollision_%02d" % int(absf(at.x + at.z)), at + Vector3(0.0, 0.48, 0.0), Vector3(3.1, 0.95, 1.9), null, true, true)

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
	camera_pivot.position = Vector3(0.0, 1.45, 0.0)
	camera_pivot.rotation.x = deg_to_rad(-8.0)
	_player.add_child(camera_pivot)
	var camera_arm := SpringArm3D.new()
	camera_arm.name = "CameraArm"
	camera_arm.spring_length = 4.2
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

func _set_sprint(active: bool) -> void:
	if active:
		Input.action_press("sprint")
	else:
		Input.action_release("sprint")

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
