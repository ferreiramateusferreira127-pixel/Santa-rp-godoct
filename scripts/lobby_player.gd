extends CharacterBody3D

const AVATAR_SCENE: PackedScene = preload("res://assets/modelos/avatar_santa_rp_animated.glb")
const AVATAR_SCALE := 1.72
const AVATAR_FACING_YAW := PI * 0.5
const AVATAR_IDLE_POSE_TIME := 1.18
const WALK_ANIMATION_BASE_SPEED := 2.2

@export var move_speed := 5.0
@export var sprint_speed := 7.0
@export var gravity_strength := 20.0
@export var look_sensitivity := 0.0032
@export var pitch_limit_degrees := 38.0
@export var base_fov_degrees := 72.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/CameraArm/PlayerCamera
@onready var joystick: Control = get_node_or_null("../HUD/Overlay/Joystick") as Control

var _mouse_look := false
var _look_touch_ids: Dictionary = {}
var _avatar_animation: AnimationPlayer
var _avatar_skeleton: Skeleton3D
var _idle_bone_pose_rotations: Dictionary = {}
var _interaction_locked := false
var _activity_pose_name := ""
var _character_name_label: Label3D
var _profile_name := ""
var _profile_gender := "Masculino"

func _ready() -> void:
	_configure_input_map()
	_build_avatar()
	floor_snap_length = 0.25
	floor_max_angle = deg_to_rad(48.0)
	_update_camera_fov()
	get_viewport().size_changed.connect(_update_camera_fov)

## Em telas muito largas (celular deitado), limita o FOV horizontal ao equivalente de
## 16:9; assim postes e paredes não ficam visualmente inclinados nas bordas da tela.
func _update_camera_fov() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
	var half_base := tan(deg_to_rad(base_fov_degrees) * 0.5)
	var half_horizontal_cap := half_base * (16.0 / 9.0) / aspect
	player_camera.fov = rad_to_deg(2.0 * atan(minf(half_base, half_horizontal_cap)))

func _physics_process(delta: float) -> void:
	if _interaction_locked:
		velocity = Vector3.ZERO
		move_and_slide()
		return
	var movement := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if joystick != null and joystick.visible:
		var stick_value: Vector2 = joystick.get("value")
		if stick_value.length() > 0.12:
			movement = stick_value

	var local_direction := Vector3(movement.x, 0.0, movement.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var target_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint") else move_speed
	velocity.x = world_direction.x * target_speed
	velocity.z = world_direction.z * target_speed

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = -0.1
	move_and_slide()
	_update_avatar_animation()

	var turn_input := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	var pitch_input := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")
	rotate_y(turn_input * 1.8 * delta)
	camera_pivot.rotate_x(pitch_input * 1.5 * delta)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func set_interaction_locked(locked: bool) -> void:
	_interaction_locked = locked
	velocity = Vector3.ZERO

func set_activity_animation(active: bool) -> void:
	if active:
		if _avatar_animation != null:
			_avatar_animation.stop()
		if _avatar_skeleton != null:
			_avatar_skeleton.reset_bone_poses()
		_capture_idle_bone_pose()
	else:
		_activity_pose_name = ""
		_update_avatar_animation()

func set_activity_pose(activity_name: String, phase: float) -> void:
	if _activity_pose_name != activity_name:
		_activity_pose_name = activity_name
		_capture_idle_bone_pose()
	_apply_activity_pose(phase)

func set_character_profile(character_name: String, gender: String) -> void:
	_profile_name = character_name.strip_edges()
	_profile_gender = "Feminino" if gender.to_lower().begins_with("f") else "Masculino"
	if _character_name_label != null:
		_character_name_label.text = _profile_name
		_character_name_label.visible = not _profile_name.is_empty()
	var avatar := get_node_or_null("AvatarVisuals") as Node3D
	if avatar == null:
		return
	var old_skin := avatar.get_node_or_null("ProfileSkin")
	if old_skin != null:
		old_skin.queue_free()
	var skin := Node3D.new()
	skin.name = "ProfileSkin"
	avatar.add_child(skin)
	if _profile_gender == "Feminino":
		_add_feminine_skin(skin)
	else:
		_add_masculine_skin(skin)

func _add_feminine_skin(parent: Node3D) -> void:
	var hair_material := _appearance_material(Color(0.16, 0.075, 0.045), 0.78)
	var blouse_material := _appearance_material(Color(0.64, 0.24, 0.32), 0.82)
	var skirt_material := _appearance_material(Color(0.10, 0.34, 0.34), 0.88)
	var hair_cap := SphereMesh.new()
	hair_cap.radius = 0.145
	hair_cap.height = 0.29
	_add_appearance_mesh(parent, "LongHairCap", hair_cap, hair_material, Vector3(0.0, 0.86, 0.0), Vector3(1.0, 1.0, 1.05))
	for side in [-1.0, 1.0]:
		var lock := CapsuleMesh.new()
		lock.radius = 0.05
		lock.height = 0.35
		lock.radial_segments = 10
		_add_appearance_mesh(parent, "LongHairLock_%d" % int(side), lock, hair_material, Vector3(0.0, 0.70, side * 0.105), Vector3.ONE)
	var blouse := CapsuleMesh.new()
	blouse.radius = 0.17
	blouse.height = 0.42
	blouse.radial_segments = 12
	_add_appearance_mesh(parent, "FeminineBlouse", blouse, blouse_material, Vector3(0.0, 0.61, 0.0), Vector3(0.75, 1.0, 1.08))
	var skirt := CylinderMesh.new()
	skirt.top_radius = 0.14
	skirt.bottom_radius = 0.23
	skirt.height = 0.34
	skirt.radial_segments = 16
	_add_appearance_mesh(parent, "FeminineSkirt", skirt, skirt_material, Vector3(0.0, 0.39, 0.0), Vector3(0.8, 1.0, 1.0))

func _add_masculine_skin(parent: Node3D) -> void:
	var jacket_material := _appearance_material(Color(0.10, 0.20, 0.34), 0.82)
	var shirt_material := _appearance_material(Color(0.82, 0.82, 0.76), 0.9)
	var jacket := CapsuleMesh.new()
	jacket.radius = 0.17
	jacket.height = 0.44
	jacket.radial_segments = 12
	_add_appearance_mesh(parent, "MasculineJacket", jacket, jacket_material, Vector3(0.0, 0.61, 0.0), Vector3(0.75, 1.0, 1.08))
	var shirt := BoxMesh.new()
	shirt.size = Vector3(0.035, 0.27, 0.055)
	_add_appearance_mesh(parent, "MasculineShirt", shirt, shirt_material, Vector3(0.13, 0.61, 0.0), Vector3.ONE)

func _appearance_material(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _add_appearance_mesh(parent: Node3D, node_name: String, mesh: Mesh, material: Material, at: Vector3, mesh_scale: Vector3) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = mesh_scale
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(instance)
	return instance

func _capture_idle_bone_pose() -> void:
	_idle_bone_pose_rotations.clear()
	if _avatar_skeleton == null:
		return
	for bone_index in range(_avatar_skeleton.get_bone_count()):
		_idle_bone_pose_rotations[_avatar_skeleton.get_bone_name(bone_index)] = _avatar_skeleton.get_bone_pose_rotation(bone_index)

func _set_activity_bone_rotation(bone_name: String, euler_degrees: Vector3) -> void:
	if _avatar_skeleton == null:
		return
	var bone_index := _avatar_skeleton.find_bone(bone_name)
	if bone_index < 0:
		return
	var base_rotation: Quaternion = _idle_bone_pose_rotations.get(bone_name, _avatar_skeleton.get_bone_pose_rotation(bone_index))
	var offset_rotation := Quaternion.from_euler(Vector3(deg_to_rad(euler_degrees.x), deg_to_rad(euler_degrees.y), deg_to_rad(euler_degrees.z)))
	_avatar_skeleton.set_bone_pose_rotation(bone_index, base_rotation * offset_rotation)

func _apply_activity_pose(phase: float) -> void:
	if _avatar_skeleton == null or _activity_pose_name.is_empty():
		return
	var beat := sin(phase * TAU)
	if _activity_pose_name == "swing" or _activity_pose_name == "seesaw" or (_activity_pose_name == "slide" and fposmod(phase, 8.0) > 2.5 and fposmod(phase, 8.0) < 5.2):
		_set_activity_bone_rotation("L_Thigh", Vector3(0.0, 0.0, 78.0))
		_set_activity_bone_rotation("R_Thigh", Vector3(0.0, 0.0, 78.0))
		_set_activity_bone_rotation("L_Calf", Vector3(0.0, 0.0, -86.0))
		_set_activity_bone_rotation("R_Calf", Vector3(0.0, 0.0, -86.0))
		_set_activity_bone_rotation("L_Upperarm", Vector3(65.0, 0.0, 0.0))
		_set_activity_bone_rotation("R_Upperarm", Vector3(-65.0, 0.0, 0.0))
		_set_activity_bone_rotation("L_Forearm", Vector3(-38.0, 0.0, 0.0))
		_set_activity_bone_rotation("R_Forearm", Vector3(38.0, 0.0, 0.0))
		_set_activity_bone_rotation("Spine01", Vector3(0.0, 0.0, -6.0))
	else:
		var climb_sway := sin(phase * TAU * 1.8) * 12.0
		_set_activity_bone_rotation("L_Thigh", Vector3(0.0, 0.0, climb_sway))
		_set_activity_bone_rotation("R_Thigh", Vector3(0.0, 0.0, -climb_sway))
		_set_activity_bone_rotation("L_Calf", Vector3(0.0, 0.0, maxf(0.0, climb_sway) * 1.4))
		_set_activity_bone_rotation("R_Calf", Vector3(0.0, 0.0, maxf(0.0, -climb_sway) * 1.4))
		_set_activity_bone_rotation("L_Upperarm", Vector3(62.0 + beat * 14.0, 0.0, 0.0))
		_set_activity_bone_rotation("R_Upperarm", Vector3(-62.0 + beat * 14.0, 0.0, 0.0))
		_set_activity_bone_rotation("L_Forearm", Vector3(-30.0, 0.0, 0.0))
		_set_activity_bone_rotation("R_Forearm", Vector3(30.0, 0.0, 0.0))
		_set_activity_bone_rotation("Spine01", Vector3(0.0, 0.0, -9.0 + beat * 3.0))

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var viewport_width := get_viewport().get_visible_rect().size.x
			var starts_on_joystick := joystick != null and bool(joystick.call("_point_inside", event.position))
			if event.position.x > viewport_width * 0.36 and not starts_on_joystick:
				_look_touch_ids[event.index] = true
		else:
			_look_touch_ids.erase(event.index)
	elif event is InputEventScreenDrag and _look_touch_ids.has(event.index):
		_apply_look(event.relative)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		return
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_mouse_look = event.pressed
	elif event is InputEventMouseMotion and _mouse_look:
		_apply_look(event.relative)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_mouse_look = false
		_look_touch_ids.clear()

func _apply_look(relative_motion: Vector2) -> void:
	if _interaction_locked:
		return
	rotate_y(-relative_motion.x * look_sensitivity)
	camera_pivot.rotate_x(-relative_motion.y * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func _build_avatar() -> void:
	var visuals := AVATAR_SCENE.instantiate() as Node3D
	visuals.name = "AvatarVisuals"
	visuals.scale = Vector3.ONE * AVATAR_SCALE
	visuals.rotation.y = AVATAR_FACING_YAW
	add_child(visuals)
	_avatar_skeleton = visuals.find_child("Skeleton3D", true, false) as Skeleton3D
	_character_name_label = Label3D.new()
	_character_name_label.name = "CharacterName"
	_character_name_label.position = Vector3(0.0, 2.18, 0.0)
	_character_name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_character_name_label.font_size = 26
	_character_name_label.pixel_size = 0.004
	_character_name_label.outline_size = 5
	_character_name_label.modulate = Color(1.0, 0.94, 0.76)
	_character_name_label.visible = false
	add_child(_character_name_label)

	var animation_players := visuals.find_children("*", "AnimationPlayer", true, false)
	if animation_players.is_empty():
		push_warning("O GLB do avatar não contém AnimationPlayer; o modelo ficará estático.")
		return
	_avatar_animation = animation_players[0] as AnimationPlayer
	if not _avatar_animation.has_animation("walk"):
		push_warning("O GLB do avatar não contém a animação walk.")
		_avatar_animation = null
		return

	var walk: Animation = _avatar_animation.get_animation("walk")
	walk.loop_mode = Animation.LOOP_LINEAR
	_avatar_animation.play("walk")
	_avatar_animation.seek(minf(AVATAR_IDLE_POSE_TIME, walk.length - 0.02), true)
	_avatar_animation.pause()
	_capture_idle_bone_pose()

func _update_avatar_animation() -> void:
	if _avatar_animation == null:
		return
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	if flat_speed > 0.18:
		if _avatar_animation.current_animation != "walk" or not _avatar_animation.is_playing():
			_avatar_animation.play("walk")
		var speed_ratio := clampf(flat_speed / move_speed, 0.75, 1.6)
		if Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint"):
			speed_ratio *= sprint_speed / move_speed
		_avatar_animation.speed_scale = WALK_ANIMATION_BASE_SPEED * speed_ratio
	else:
		if _avatar_animation.current_animation != "walk":
			_avatar_animation.play("walk")
		_avatar_animation.speed_scale = 1.0
		var walk: Animation = _avatar_animation.get_animation("walk")
		_avatar_animation.seek(minf(AVATAR_IDLE_POSE_TIME, walk.length - 0.02), true)
		_avatar_animation.pause()

func _configure_input_map() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_back", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("look_up", KEY_UP)
	_add_key_action("look_down", KEY_DOWN)
	_add_key_action("look_left", KEY_LEFT)
	_add_key_action("look_right", KEY_RIGHT)
	if not InputMap.has_action("sprint"):
		InputMap.add_action("sprint")

func _add_key_action(action_name: StringName, key_code: Key) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for existing in InputMap.action_get_events(action_name):
		if existing is InputEventKey and existing.physical_keycode == key_code:
			return
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)
