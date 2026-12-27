extends Node3D
## Lobby urbano semi-realista do Santa RP. Geometria modular para editar no Godot.

var mats: Dictionary = {}

func _ready() -> void:
	_create_materials()
	var mapa := get_node_or_null("Mapa") as Node3D
	if mapa == null:
		push_warning("Mapa não encontrado.")
		return
	_build_environment()
	_build_ground(mapa)
	_build_roads(mapa)
	_build_plaza(mapa)
	_build_fountain(mapa)
	_build_trees(mapa)
	_build_furniture(mapa)
	_build_lighting(mapa)

func _create_materials() -> void:
	mats["grass"] = _mat(Color("#52664a"), 0.98)
	mats["asphalt"] = _mat(Color("#292e32"), 0.96)
	mats["concrete"] = _mat(Color("#a6a69f"), 0.9)
	mats["tile"] = _mat(Color("#b9b2a4"), 0.88)
	mats["tile_dark"] = _mat(Color("#777a76"), 0.92)
	mats["white"] = _mat(Color("#e9e7df"), 0.8)
	mats["yellow"] = _mat(Color("#e4b83f"), 0.78)
	mats["metal"] = _mat(Color("#252d32"), 0.34)
	mats["wood"] = _mat(Color("#76543a"), 0.78)
	mats["soil"] = _mat(Color("#45372b"), 1.0)
	mats["bark"] = _mat(Color("#51402f"), 1.0)
	mats["leaf"] = _mat(Color("#3e6241"), 1.0)
	mats["leaf_light"] = _mat(Color("#58774a"), 1.0)
	mats["water"] = _mat(Color("#5d9da5"), 0.16)
	mats["stone"] = _mat(Color("#777b79"), 0.3)
	mats["glass"] = _mat(Color("#78949a"), 0.12)
	for key in ["grass", "asphalt", "concrete", "tile", "wood", "soil"]:
		_add_noise(mats[key], 0.045 if key == "asphalt" else 0.025)

func _mat(color: Color, rough: float = 0.85, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m

func _add_noise(m: StandardMaterial3D, frequency: float) -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = frequency
	noise.fractal_octaves = 4
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.78, 0.78, 0.78, 1.0))
	ramp.set_color(1, Color(1.0, 1.0, 1.0, 1.0))
	var tex := NoiseTexture2D.new()
	tex.width = 512
	tex.height = 512
	tex.noise = noise
	tex.color_ramp = ramp
	m.albedo_texture = tex

func _build_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Sol_SantaRP"
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)
	var world := WorldEnvironment.new()
	world.name = "Ceu_e_iluminacao"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#456b91")
	sky_mat.sky_horizon_color = Color("#b9c9d1")
	sky_mat.ground_bottom_color = Color("#343a3c")
	sky_mat.ground_horizon_color = Color("#9b9b8d")
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	world.environment = env
	add_child(world)

func _build_ground(mapa: Node3D) -> void:
	_box(mapa, "Terreno_base", Vector3(150, 1, 150), Vector3(0, -0.68, 0), "grass", true)

func _build_roads(mapa: Node3D) -> void:
	var roads := mapa.get_node_or_null("Ruas") as Node3D
	var walks := mapa.get_node_or_null("Calcadas") as Node3D
	if roads == null or walks == null:
		return
	_box(roads, "Asfalto_avenida", Vector3(100, 0.16, 13), Vector3(0, -0.12, -30), "asphalt", true)
	_box(roads, "Asfalto_rua_lateral", Vector3(13, 0.16, 92), Vector3(42, -0.12, 8), "asphalt", true)
	for side in [-1.0, 1.0]:
		var z := -30.0 + side * 6.85
		_box(walks, "Calcada_avenida_" + str(side), Vector3(100, 0.28, 3.1), Vector3(0, 0.02, z), "concrete", true)
		_box(walks, "Guia_concreto_" + str(side), Vector3(100, 0.32, 0.28), Vector3(0, 0.17, -30.0 + side * 6.48), "tile_dark")
	_box(walks, "Calcada_lateral", Vector3(3.1, 0.28, 92), Vector3(34.45, 0.02, 8), "concrete", true)
	_box(walks, "Guia_lateral", Vector3(0.28, 0.32, 92), Vector3(35.98, 0.17, 8), "tile_dark")
	for x in range(-45, 46, 8):
		_box(roads, "Linha_amarela_" + str(x), Vector3(4.2, 0.025, 0.13), Vector3(float(x), -0.025, -30), "yellow")
	for x in range(-3, 4):
		_box(roads, "Faixa_pedestre_" + str(x), Vector3(0.62, 0.035, 5.2), Vector3(float(x) * 1.05, -0.015, -22.8), "white")
	for x in range(-47, 48, 4):
		_box(walks, "Junta_calcada_" + str(x), Vector3(0.035, 0.012, 2.75), Vector3(float(x), 0.166, -30.0 + 8.35), "tile_dark")
	_box(walks, "Piso_tatil", Vector3(5.5, 0.045, 0.55), Vector3(0, 0.19, -21.05), "yellow")

func _build_plaza(mapa: Node3D) -> void:
	var plaza := mapa.get_node_or_null("PracaPrincipal") as Node3D
	if plaza == null:
		return
	_box(plaza, "Praca_piso_base", Vector3(49, 0.3, 49), Vector3(0, -0.17, 18), "tile", true)
	for x in range(-23, 24, 4):
		_box(plaza, "Junta_piso_x_" + str(x), Vector3(0.035, 0.012, 47), Vector3(float(x), 0.0, 18), "tile_dark")
	for z in range(-5, 42, 4):
		_box(plaza, "Junta_piso_z_" + str(z), Vector3(47, 0.012, 0.035), Vector3(0, 0.0, float(z)), "tile_dark")
	_box(plaza, "Caminho_principal", Vector3(6, 0.055, 26), Vector3(0, 0.02, -10), "concrete")
	for x in [-20.0, 20.0]:
		for z in [0.0, 36.0]:
			_box(plaza, "Jardineira_borda", Vector3(5.2, 0.58, 5.2), Vector3(x, 0.34, z), "stone")
			_box(plaza, "Jardineira_terra", Vector3(4.75, 0.1, 4.75), Vector3(x, 0.68, z), "soil")
	_box(plaza, "Mureta_banco_fundo", Vector3(18, 0.48, 0.55), Vector3(0, 0.24, 40.7), "stone")
	_box(plaza, "Detalhe_mureta", Vector3(18.2, 0.08, 0.68), Vector3(0, 0.5, 40.7), "tile")

func _build_fountain(mapa: Node3D) -> void:
	var plaza := mapa.get_node_or_null("PracaPrincipal") as Node3D
	if plaza == null:
		return
	var old := plaza.get_node_or_null("Fonte_StylizedPark")
	if old:
		old.visible = false
		old.set_process(false)
	var basin := Node3D.new()
	basin.name = "Fonte_central_SantaRP"
	basin.position = Vector3(0, 0, 18)
	plaza.add_child(basin)
	_cylinder(basin, "Base_externa_pedra", 5.0, 0.55, Vector3(0, 0.28, 0), "stone")
	_cylinder(basin, "Borda_superior", 4.8, 0.28, Vector3(0, 0.68, 0), "concrete")
	_cylinder(basin, "Agua", 4.45, 0.08, Vector3(0, 0.78, 0), "water")
	_cylinder(basin, "Pedestal_inferior", 1.0, 0.72, Vector3(0, 1.12, 0), "stone")
	_cylinder(basin, "Coluna_central", 0.48, 1.35, Vector3(0, 2.05, 0), "concrete")
	_cylinder(basin, "Coroamento", 0.85, 0.22, Vector3(0, 2.78, 0), "stone")
	_cylinder(basin, "Bacia_superior", 1.65, 0.22, Vector3(0, 2.95, 0), "concrete")
	_cylinder(basin, "Agua_bacia_superior", 1.38, 0.06, Vector3(0, 3.1, 0), "water")
	for a in range(0, 360, 45):
		var rad := deg_to_rad(float(a))
		var p := Vector3(cos(rad) * 3.7, 0.94, sin(rad) * 3.7)
		_cylinder(basin, "Jato_decorativo_" + str(a), 0.045, 0.45, p + Vector3(0, 0.22, 0), "water")

func _build_trees(mapa: Node3D) -> void:
	var plants := mapa.get_node_or_null("Vegetacao") as Node3D
	if plants == null:
		return
	for x in [-20.0, 20.0]:
		for z in [0.0, 36.0]:
			_tree(plants, Vector3(x, 0.72, z))
	for x in [-43.0, 43.0]:
		for z in [-10.0, 10.0, 30.0, 48.0]:
			_tree(plants, Vector3(x, 0.0, z))

func _tree(parent: Node3D, pos: Vector3) -> void:
	var t := Node3D.new()
	t.name = "Arvore_urbana"
	t.position = pos
	parent.add_child(t)
	_cylinder(t, "Tronco", 0.23, 3.7, Vector3(0, 1.85, 0), "bark")
	_cylinder(t, "Galho_esquerdo", 0.11, 1.8, Vector3(-0.42, 3.05, 0), "bark")
	_cylinder(t, "Galho_direito", 0.11, 1.8, Vector3(0.42, 3.05, 0), "bark")
	_sphere(t, "Copa_1", 1.55, Vector3(0, 4.25, 0), "leaf")
	_sphere(t, "Copa_2", 1.25, Vector3(-0.85, 4.0, 0.25), "leaf_light")
	_sphere(t, "Copa_3", 1.3, Vector3(0.85, 4.1, -0.2), "leaf")
	_sphere(t, "Copa_4", 1.15, Vector3(0, 5.0, 0.1), "leaf_light")

func _build_furniture(mapa: Node3D) -> void:
	var furniture := mapa.get_node_or_null("MobiliarioUrbano") as Node3D
	if furniture == null:
		return
	for x in [-9.0, 9.0]:
		_box(furniture, "Banco_assento", Vector3(3.2, 0.16, 0.62), Vector3(x, 0.62, 18), "wood")
		_box(furniture, "Banco_encosto", Vector3(3.2, 0.68, 0.14), Vector3(x, 0.98, 18.24), "wood")
		for dx in [-1.15, 0.0, 1.15]:
			_box(furniture, "Regua_banco", Vector3(0.12, 0.035, 0.64), Vector3(x + dx, 0.72, 18), "tile_dark")
		for dx in [-1.15, 1.15]:
			_box(furniture, "Pe_banco", Vector3(0.14, 0.6, 0.14), Vector3(x + dx, 0.3, 18), "metal")
	_box(furniture, "Totem_SantaRP", Vector3(5.8, 2.3, 0.28), Vector3(0, 2.15, 39), "metal")
	_box(furniture, "Faixa_dourada_totem", Vector3(5.35, 0.09, 0.06), Vector3(0, 1.22, 38.82), "yellow")
	var sign := Label3D.new()
	sign.name = "Texto_Santa_RP"
	sign.text = "SANTA RP"
	sign.font_size = 72
	sign.pixel_size = 0.012
	sign.position = Vector3(0, 2.35, 38.79)
	sign.modulate = Color("#f4eee0")
	sign.outline_size = 8
	sign.outline_modulate = Color("#171d20")
	furniture.add_child(sign)
	_box(furniture, "Lixeira_corpo", Vector3(0.55, 0.9, 0.55), Vector3(-5.5, 0.45, 11), "metal")
	_box(furniture, "Lixeira_tampa", Vector3(0.62, 0.1, 0.62), Vector3(-5.5, 0.93, 11), "tile_dark")

func _build_lighting(mapa: Node3D) -> void:
	var lights := mapa.get_node_or_null("PostesEIluminacao") as Node3D
	if lights == null:
		return
	for x in [-25.0, 25.0]:
		for z in [-2.0, 18.0, 38.0]:
			_cylinder(lights, "Poste_aco", 0.105, 6.2, Vector3(x, 3.1, z), "metal")
			_box(lights, "Braco_poste", Vector3(1.1, 0.12, 0.13), Vector3(x + (0.48 if x < 0 else -0.48), 5.9, z), "metal")
			_box(lights, "Luminaria", Vector3(0.72, 0.16, 0.34), Vector3(x + (0.92 if x < 0 else -0.92), 5.82, z), "white")
			var lamp := OmniLight3D.new()
			lamp.name = "Luz_quente"
			lamp.position = Vector3(x + (0.92 if x < 0 else -0.92), 5.65, z)
			lamp.light_color = Color("#ffe5bd")
			lamp.light_energy = 0.35
			lamp.omni_range = 9.0
			lights.add_child(lamp)

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material_key: String, solid: bool = false) -> void:
	var holder: Node3D
	if solid:
		var body := StaticBody3D.new()
		body.name = node_name
		parent.add_child(body)
		holder = body
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
	else:
		holder = Node3D.new()
		holder.name = node_name
		parent.add_child(holder)
	holder.position = pos
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mats[material_key]
	holder.add_child(mi)

func _cylinder(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, material_key: String) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 32
	mi.mesh = mesh
	mi.material_override = mats[material_key]
	mi.position = pos
	parent.add_child(mi)

func _sphere(parent: Node3D, node_name: String, radius: float, pos: Vector3, material_key: String) -> void:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 24
	mesh.rings = 16
	mi.mesh = mesh
	mi.material_override = mats[material_key]
	mi.position = pos
	parent.add_child(mi)
