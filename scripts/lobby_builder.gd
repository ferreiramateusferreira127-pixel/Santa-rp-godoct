extends Node3D
## Monta a primeira versão do lobby do Santa RP com peças nativas do Godot.
## Os modelos GLB existentes continuam separados para o usuário reposicionar no editor.

var mat_ground: StandardMaterial3D
var mat_asphalt: StandardMaterial3D
var mat_sidewalk: StandardMaterial3D
var mat_tile: StandardMaterial3D
var mat_white: StandardMaterial3D
var mat_yellow: StandardMaterial3D
var mat_metal: StandardMaterial3D
var mat_wood: StandardMaterial3D
var mat_green: StandardMaterial3D
var mat_soil: StandardMaterial3D
var mat_bark: StandardMaterial3D
var mat_concrete_detail: StandardMaterial3D

func _ready() -> void:
	_create_materials()
	var mapa := get_node_or_null("Mapa")
	if mapa == null:
		push_warning("Mapa não encontrado; lobby não foi montado.")
		return
	_build_sun()
	_build_ground(mapa)
	_build_streets(mapa)
	_build_plaza(mapa)
	_build_furniture(mapa)
	_build_lighting(mapa)

func _build_sun() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Luz_solar"
	sun.rotation_degrees = Vector3(-52, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	var world := WorldEnvironment.new()
	world.name = "Ambiente"
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.55
	world.environment = environment
	add_child(world)

func _create_materials() -> void:
	mat_ground = _material(Color("#78836f"))
	mat_asphalt = _material(Color("#30343a"))
	mat_sidewalk = _material(Color("#a9aaa5"))
	mat_tile = _material(Color("#c5b9a4"))
	mat_white = _material(Color("#f0eee8"))
	mat_yellow = _material(Color("#e4bd4d"))
	mat_metal = _material(Color("#343b40"), 0.35)
	mat_wood = _material(Color("#79583c"))
	mat_green = _material(Color("#496b43"))
	mat_soil = _material(Color("#493b2b"))
	mat_bark = _material(Color("#59402e"))
	mat_concrete_detail = _material(Color("#969994"))
	_add_surface_texture(mat_ground, 0.12)
	_add_surface_texture(mat_asphalt, 0.07)
	_add_surface_texture(mat_sidewalk, 0.10)
	_add_surface_texture(mat_tile, 0.08)
	_add_surface_texture(mat_wood, 0.16)

func _material(color: Color, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.88
	m.metallic = metal
	return m

func _add_surface_texture(material: StandardMaterial3D, detail: float) -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.035
	noise.fractal_octaves = 3
	var texture := NoiseTexture2D.new()
	texture.width = 256
	texture.height = 256
	texture.noise = noise
	material.albedo_texture = texture
	material.roughness = 0.94
	material.normal_enabled = true
	material.normal_scale = detail

func _build_ground(parent: Node3D) -> void:
	_box(parent, "Base_do_lobby", Vector3(150, 1, 150), Vector3(0, -0.65, 0), mat_ground, true)

func _build_streets(parent: Node3D) -> void:
	var streets := parent.get_node_or_null("Ruas") as Node3D
	var sidewalks := parent.get_node_or_null("Calcadas") as Node3D
	if streets == null or sidewalks == null:
		return
	_box(streets, "Avenida_principal", Vector3(100, 0.12, 12), Vector3(0, -0.08, -30), mat_asphalt, true)
	_box(streets, "Rua_lateral", Vector3(12, 0.12, 92), Vector3(42, -0.07, 8), mat_asphalt, true)
	for x in [-47.0, 47.0]:
		_box(sidewalks, "Calcada_avenida_" + str(x), Vector3(100, 0.22, 3), Vector3(0, 0.02, -22.5 if x < 0 else -37.5), mat_sidewalk)
	_box(sidewalks, "Calcada_rua_lateral", Vector3(3, 0.22, 92), Vector3(34.5, 0.02, 8), mat_sidewalk)
	for x in range(-44, 45, 8):
		_box(streets, "Faixa_amarela_" + str(x), Vector3(4, 0.025, 0.16), Vector3(float(x), 0.0, -30), mat_yellow)
	for z in range(-32, -27, 2):
		_box(streets, "Faixa_pedestre_" + str(z), Vector3(7, 0.03, 0.35), Vector3(0, 0.01, float(z)), mat_white)
	for side in [-1.0, 1.0]:
		_box(sidewalks, "Meio_fio_" + str(side), Vector3(100, 0.28, 0.28), Vector3(0, 0.13, -30 + side * 6.25), mat_concrete_detail)
	for x in range(-46, 47, 4):
		_box(sidewalks, "Junta_calcada_" + str(x), Vector3(0.035, 0.012, 2.8), Vector3(float(x), 0.14, -22.5), mat_concrete_detail)

func _build_plaza(parent: Node3D) -> void:
	var plaza := parent.get_node_or_null("PracaPrincipal") as Node3D
	if plaza == null:
		return
	_box(plaza, "Piso_praca", Vector3(48, 0.24, 48), Vector3(0, -0.12, 18), mat_tile, true)
	_box(plaza, "Caminho_frontal", Vector3(7, 0.04, 28), Vector3(0, 0.04, -12), mat_sidewalk)
	_box(plaza, "Caminho_lateral_esquerdo", Vector3(22, 0.04, 4), Vector3(-15, 0.04, 18), mat_sidewalk)
	_box(plaza, "Caminho_lateral_direito", Vector3(22, 0.04, 4), Vector3(15, 0.04, 18), mat_sidewalk)
	for x in range(-22, 23, 4):
		_box(plaza, "Junta_piso_vertical_" + str(x), Vector3(0.035, 0.012, 46), Vector3(float(x), 0.012, 18), mat_concrete_detail)
	for z in range(-4, 41, 4):
		_box(plaza, "Junta_piso_horizontal_" + str(z), Vector3(46, 0.012, 0.035), Vector3(0, 0.012, float(z)), mat_concrete_detail)
	for x in [-20.0, 20.0]:
		for z in [0.0, 36.0]:
			_box(plaza, "Jardineira_" + str(x) + "_" + str(z), Vector3(5, 0.65, 5), Vector3(x, 0.33, z), mat_concrete_detail)
			_box(plaza, "Terra_jardineira", Vector3(4.55, 0.08, 4.55), Vector3(x, 0.70, z), mat_soil)
			_cylinder(plaza, "Tronco_arvore", 0.24, 3.2, Vector3(x, 2.3, z), mat_bark)
			_cylinder(plaza, "Copa_inferior", 1.65, 2.3, Vector3(x, 4.0, z), mat_green)
			_cylinder(plaza, "Copa_superior", 1.25, 1.8, Vector3(x, 5.3, z), mat_green)

func _build_furniture(parent: Node3D) -> void:
	var furniture := parent.get_node_or_null("MobiliarioUrbano") as Node3D
	if furniture == null:
		return
	for x in [-9.0, 9.0]:
		_box(furniture, "Banco_assento", Vector3(3.2, 0.18, 0.65), Vector3(x, 0.65, 18), mat_wood)
		_box(furniture, "Banco_encosto", Vector3(3.2, 0.75, 0.16), Vector3(x, 1.05, 18.25), mat_wood)
		_box(furniture, "Banco_pe_1", Vector3(0.16, 0.65, 0.16), Vector3(x - 1.2, 0.32, 18), mat_metal)
		_box(furniture, "Banco_pe_2", Vector3(0.16, 0.65, 0.16), Vector3(x + 1.2, 0.32, 18), mat_metal)
	_box(furniture, "Placa_Santa_RP", Vector3(5.5, 1.8, 0.22), Vector3(0, 2.1, 39), mat_metal)
	_box(furniture, "Placa_texto_base", Vector3(4.8, 0.12, 0.08), Vector3(0, 2.0, 38.86), mat_yellow)

func _build_lighting(parent: Node3D) -> void:
	var lights := parent.get_node_or_null("PostesEIluminacao") as Node3D
	if lights == null:
		return
	for x in [-25.0, 25.0]:
		for z in [-2.0, 18.0, 38.0]:
			_cylinder(lights, "Poste", 0.12, 6.0, Vector3(x, 3.0, z), mat_metal)
			_box(lights, "Braco_luminaria", Vector3(1.1, 0.12, 0.12), Vector3(x + (0.45 if x < 0 else -0.45), 5.8, z), mat_metal)
			var lamp := OmniLight3D.new()
			lamp.name = "Luz_do_poste"
			lamp.position = Vector3(x + (0.9 if x < 0 else -0.9), 5.65, z)
			lamp.light_color = Color("#ffe6b5")
			lamp.light_energy = 0.45
			lamp.omni_range = 8.0
			lights.add_child(lamp)

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material, solid: bool = false) -> void:
	var holder: Node3D
	if solid:
		var body := StaticBody3D.new()
		body.name = node_name
		parent.add_child(body)
		holder = body
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.add_child(shape)
	else:
		var node := Node3D.new()
		node.name = node_name
		parent.add_child(node)
		holder = node
	holder.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	holder.add_child(mesh_instance)

func _cylinder(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)

func _sphere(parent: Node3D, node_name: String, radius: float, pos: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	parent.add_child(instance)
