extends CharacterBody3D

const AVATAR_SCENE: PackedScene = preload("res://assets/modelos/avatar_masculino_usuario.glb")
const FEMALE_AVATAR_SCENE: PackedScene = preload("res://assets/modelos/avatar_feminino_usuario.glb")
const AVATAR_HEIGHT := 1.72
const MALE_MODEL_HEIGHT := 1.815
const FEMALE_MODEL_HEIGHT := 1.59
const AVATAR_SCALE := AVATAR_HEIGHT / MALE_MODEL_HEIGHT
const FEMALE_AVATAR_SCALE := AVATAR_HEIGHT / FEMALE_MODEL_HEIGHT
const AVATAR_FACING_YAW := PI
const FEMALE_AVATAR_FACING_YAW := PI
const WALK_ANIMATION_BASE_SPEED := 1.0
const WALK_STEP_DISTANCE := 2.7

@export var move_speed := 5.0
@export var sprint_speed := 7.0
@export var ground_acceleration := 14.0
@export var ground_deceleration := 20.0
@export var gravity_strength := 20.0
@export var look_sensitivity := 0.0032
@export var pitch_limit_degrees := 38.0
@export var base_fov_degrees := 72.0
@export var camera_yaw_smoothing := 12.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/CameraArm/PlayerCamera
@onready var joystick: Control = get_node_or_null("../HUD/Overlay/Joystick") as Control

var _mouse_look := false
var _look_touch_ids: Dictionary = {}
var _camera_yaw_target := 0.0
var _avatar_animation: AnimationPlayer
var _avatar_idle_animation_name := ""
var _avatar_walk_animation_name := ""
var _avatar_skeleton: Skeleton3D
var _avatar_visuals: Node3D
var _avatar_rest_position := Vector3.ZERO
var _avatar_model_gender := ""
var _idle_bone_pose_rotations: Dictionary = {}
var _movement_animation_phase := 0.0
var _interaction_locked := false
var _activity_pose_name := ""
var _character_name_label: Label3D
var _profile_name := ""
var _profile_gender := "Masculino"

func _ready() -> void:
	_configure_input_map()
	_build_avatar()
	_camera_yaw_target = rotation.y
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
	var turn_input := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	_camera_yaw_target = wrapf(_camera_yaw_target + turn_input * 1.8 * delta, -PI, PI)
	rotation.y = lerp_angle(rotation.y, _camera_yaw_target, 1.0 - exp(-camera_yaw_smoothing * delta))
	var movement := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if joystick != null and joystick.visible:
		var stick_value: Vector2 = joystick.get("value")
		if stick_value.length() > 0.12:
			movement = stick_value

	var local_direction := Vector3(movement.x, 0.0, movement.y)
	var world_direction := (global_transform.basis * local_direction).normalized()
	var sprinting := Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint")
	var target_speed := sprint_speed if sprinting else move_speed
	var target_horizontal_velocity := world_direction * target_speed if movement.length_squared() > 0.01 else Vector3.ZERO
	var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
	var acceleration_rate := ground_acceleration if target_horizontal_velocity.length_squared() > horizontal_velocity.length_squared() else ground_deceleration
	horizontal_velocity = horizontal_velocity.move_toward(target_horizontal_velocity, acceleration_rate * delta)
	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = -0.1
	move_and_slide()
	var actual_travel_direction := Vector3(velocity.x, 0.0, velocity.z)
	if actual_travel_direction.length_squared() > 0.025:
		_turn_avatar_toward_direction(actual_travel_direction.normalized(), delta)
	_update_avatar_animation(delta)

	var pitch_input := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")
	camera_pivot.rotate_x(pitch_input * 1.5 * delta)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func set_interaction_locked(locked: bool) -> void:
	_interaction_locked = locked
	velocity = Vector3.ZERO

func set_activity_animation(active: bool) -> void:
	if active:
		_activity_pose_name = ""
		if _avatar_visuals != null:
			_avatar_visuals.position = _avatar_rest_position
		if _avatar_animation != null:
			_avatar_animation.stop()
		if _avatar_skeleton != null:
			_avatar_skeleton.reset_bone_poses()
			_restore_idle_bone_pose()
	else:
		_activity_pose_name = ""
		_update_avatar_animation(0.0)

func set_activity_pose(activity_name: String, phase: float) -> void:
	_activity_pose_name = activity_name
	if activity_name in ["slide_approach", "slide_climb", "slide_return"]:
		if _avatar_animation != null and not _avatar_walk_animation_name.is_empty():
			if _avatar_animation.current_animation != _avatar_walk_animation_name or not _avatar_animation.is_playing():
				_avatar_animation.play(_avatar_walk_animation_name, 0.16)
			_avatar_animation.speed_scale = 0.88 if activity_name == "slide_climb" else 1.0
		else:
			if _avatar_animation != null:
				_avatar_animation.stop()
			_apply_procedural_walk_pose(phase)
		return
	if _avatar_animation != null and _avatar_animation.is_playing():
		_avatar_animation.stop()
	_apply_activity_pose(phase)

func set_character_profile(character_name: String, gender: String) -> void:
	_profile_name = character_name.strip_edges()
	_profile_gender = "Feminino" if gender.to_lower().begins_with("f") else "Masculino"
	if _character_name_label != null:
		_character_name_label.text = _profile_name
		_character_name_label.visible = not _profile_name.is_empty()
	if _avatar_model_gender != _profile_gender:
		_replace_avatar_model(_profile_gender)

func _capture_idle_bone_pose() -> void:
	_idle_bone_pose_rotations.clear()
	if _avatar_skeleton == null:
		return
	for bone_index in range(_avatar_skeleton.get_bone_count()):
		_idle_bone_pose_rotations[_avatar_skeleton.get_bone_name(bone_index)] = _avatar_skeleton.get_bone_pose_rotation(bone_index)

func _restore_idle_bone_pose() -> void:
	if _avatar_skeleton == null:
		return
	for bone_index in range(_avatar_skeleton.get_bone_count()):
		var bone_name := _avatar_skeleton.get_bone_name(bone_index)
		if _idle_bone_pose_rotations.has(bone_name):
			_avatar_skeleton.set_bone_pose_rotation(bone_index, _idle_bone_pose_rotations[bone_name])

func _set_activity_bone_rotation(bone_name: String, euler_degrees: Vector3) -> void:
	if _avatar_skeleton == null:
		return
	var resolved_name := _resolve_activity_bone_name(bone_name)
	if resolved_name.is_empty():
		return
	var bone_index := _avatar_skeleton.find_bone(resolved_name)
	if bone_index < 0:
		return
	var pose_degrees := euler_degrees
	if bone_name in ["L_Upperarm", "R_Upperarm"]:
		pose_degrees = Vector3(euler_degrees.x, euler_degrees.z, euler_degrees.y)
	var base_rotation: Quaternion = _idle_bone_pose_rotations.get(resolved_name, _avatar_skeleton.get_bone_pose_rotation(bone_index))
	var offset_rotation := Quaternion.from_euler(Vector3(deg_to_rad(pose_degrees.x), deg_to_rad(pose_degrees.y), deg_to_rad(pose_degrees.z)))
	_avatar_skeleton.set_bone_pose_rotation(bone_index, base_rotation * offset_rotation)

func _resolve_activity_bone_name(bone_name: String) -> String:
	if _avatar_skeleton == null:
		return ""
	if _avatar_skeleton.find_bone(bone_name) >= 0:
		return bone_name
	var aliases := {
		"L_Thigh": "LeftUpLeg_063" if _profile_gender == "Masculino" else "LeftUpLeg_01",
		"R_Thigh": "RightUpLeg_068" if _profile_gender == "Masculino" else "RightUpLeg_05",
		"L_Calf": "LeftLeg_064" if _profile_gender == "Masculino" else "LeftLeg_02",
		"R_Calf": "RightLeg_069" if _profile_gender == "Masculino" else "RightLeg_06",
		"L_Upperarm": "LeftArm_013",
		"R_Upperarm": "RightArm_039" if _profile_gender == "Masculino" else "RightArm_017",
		"L_Forearm": "LeftForeArm_014",
		"R_Forearm": "RightForeArm_040" if _profile_gender == "Masculino" else "RightForeArm_018",
		"L_Foot": "LeftFoot_065" if _profile_gender == "Masculino" else "LeftFoot_03",
		"R_Foot": "RightFoot_070" if _profile_gender == "Masculino" else "RightFoot_07",
		"L_Toe": "LeftToeBase_066" if _profile_gender == "Masculino" else "LeftToeBase_04",
		"R_Toe": "RightToeBase_071" if _profile_gender == "Masculino" else "RightToeBase_08",
		"Spine01": "Spine1_03" if _profile_gender == "Masculino" else "Spine01_010",
		"Spine02": "Spine2_04" if _profile_gender == "Masculino" else "Spine02_09",
		"Neck": "Neck_05" if _profile_gender == "Masculino" else "neck_020"
	}
	var alias: String = aliases.get(bone_name, "")
	return alias if not alias.is_empty() and _avatar_skeleton.find_bone(alias) >= 0 else ""

func _apply_activity_pose(phase: float) -> void:
	if _avatar_skeleton == null or _activity_pose_name.is_empty():
		return
	_avatar_skeleton.reset_bone_poses()
	_restore_idle_bone_pose()
	var beat := sin(phase * TAU)
	match _activity_pose_name:
		"climber_climb":
			var step := sin(phase * TAU * 1.6)
			_set_activity_bone_rotation("L_Thigh", Vector3(20.0 * step, 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(-20.0 * step, 0.0, 0.0))
			_set_activity_bone_rotation("L_Calf", Vector3(maxf(0.0, -step) * 26.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Calf", Vector3(maxf(0.0, step) * 26.0, 0.0, 0.0))
			_set_activity_bone_rotation("L_Upperarm", Vector3(0.0, 0.0, 48.0 + beat * 12.0))
			_set_activity_bone_rotation("R_Upperarm", Vector3(0.0, 0.0, -48.0 + beat * 12.0))
			_set_activity_bone_rotation("L_Forearm", Vector3(-22.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Forearm", Vector3(22.0, 0.0, 0.0))
			_set_activity_bone_rotation("Spine01", Vector3(-5.0, 0.0, 0.0))
		"slide_turn":
			var balance := sin(clampf(phase, 0.0, 1.0) * PI)
			_set_activity_bone_rotation("L_Upperarm", Vector3(-10.0, 0.0, 32.0 + balance * 9.0))
			_set_activity_bone_rotation("R_Upperarm", Vector3(-10.0, 0.0, -32.0 - balance * 9.0))
			_set_activity_bone_rotation("L_Forearm", Vector3(-18.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Forearm", Vector3(18.0, 0.0, 0.0))
			_set_activity_bone_rotation("Spine01", Vector3(0.0, 0.0, -6.0 + balance * 12.0))
		"slide_sit", "slide_descent":
			var sit_blend := clampf(phase, 0.0, 1.0) if _activity_pose_name == "slide_sit" else 1.0
			var descent_kick := sin(clampf(phase, 0.0, 1.0) * TAU * 1.6) * 8.0 if _activity_pose_name == "slide_descent" else 0.0
			_set_activity_bone_rotation("L_Thigh", Vector3(64.0 * sit_blend + descent_kick, 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(64.0 * sit_blend - descent_kick, 0.0, 0.0))
			_set_activity_bone_rotation("L_Calf", Vector3(-74.0 * sit_blend - maxf(0.0, descent_kick) * 0.7, 0.0, 0.0))
			_set_activity_bone_rotation("R_Calf", Vector3(-74.0 * sit_blend + minf(0.0, descent_kick) * 0.7, 0.0, 0.0))
			_set_activity_bone_rotation("L_Upperarm", Vector3(-8.0, 0.0, 34.0))
			_set_activity_bone_rotation("R_Upperarm", Vector3(-8.0, 0.0, -34.0))
			_set_activity_bone_rotation("L_Forearm", Vector3(-38.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Forearm", Vector3(38.0, 0.0, 0.0))
			_set_activity_bone_rotation("Spine01", Vector3(-13.0 * sit_blend, 0.0, 0.0))
			_set_activity_bone_rotation("Spine02", Vector3(-5.0 * sit_blend, 0.0, 0.0))
		"slide_dismount":
			var stand_blend := clampf(phase, 0.0, 1.0)
			_set_activity_bone_rotation("L_Thigh", Vector3(64.0 * (1.0 - stand_blend), 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(64.0 * (1.0 - stand_blend), 0.0, 0.0))
			_set_activity_bone_rotation("L_Calf", Vector3(-74.0 * (1.0 - stand_blend), 0.0, 0.0))
			_set_activity_bone_rotation("R_Calf", Vector3(-74.0 * (1.0 - stand_blend), 0.0, 0.0))
			_set_activity_bone_rotation("L_Upperarm", Vector3(0.0, 0.0, 24.0 * (1.0 - stand_blend)))
			_set_activity_bone_rotation("R_Upperarm", Vector3(0.0, 0.0, -24.0 * (1.0 - stand_blend)))
		"swing_mount":
			var reach := clampf(phase, 0.0, 1.0)
			_set_activity_bone_rotation("L_Thigh", Vector3(28.0 * reach, 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(28.0 * reach, 0.0, 0.0))
			_set_activity_bone_rotation("L_Calf", Vector3(-24.0 * reach, 0.0, 0.0))
			_set_activity_bone_rotation("R_Calf", Vector3(-24.0 * reach, 0.0, 0.0))
			_set_activity_bone_rotation("L_Upperarm", Vector3(-16.0 * reach, 0.0, 52.0 * reach))
			_set_activity_bone_rotation("R_Upperarm", Vector3(-16.0 * reach, 0.0, -52.0 * reach))
			_set_activity_bone_rotation("L_Forearm", Vector3(-48.0 * reach, 0.0, 0.0))
			_set_activity_bone_rotation("R_Forearm", Vector3(48.0 * reach, 0.0, 0.0))
			_set_activity_bone_rotation("Spine01", Vector3(-10.0 * reach, 0.0, 0.0))
		"swing_pump":
			var swing_effort := sin(phase) * 14.0
			_set_activity_bone_rotation("L_Thigh", Vector3(56.0 + swing_effort, 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(56.0 + swing_effort, 0.0, 0.0))
			_set_activity_bone_rotation("L_Calf", Vector3(-58.0 - swing_effort * 0.8, 0.0, 0.0))
			_set_activity_bone_rotation("R_Calf", Vector3(-58.0 - swing_effort * 0.8, 0.0, 0.0))
			_set_activity_bone_rotation("L_Upperarm", Vector3(-8.0, 0.0, 42.0))
			_set_activity_bone_rotation("R_Upperarm", Vector3(-8.0, 0.0, -42.0))
			_set_activity_bone_rotation("L_Forearm", Vector3(-48.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Forearm", Vector3(48.0, 0.0, 0.0))
			_set_activity_bone_rotation("Spine01", Vector3(-10.0 - sin(phase) * 11.0, 0.0, 0.0))
		"seesaw_sit":
			var sway := sin(phase) * 7.0
			_set_activity_bone_rotation("L_Thigh", Vector3(64.0 + sway, 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(64.0 - sway, 0.0, 0.0))
			_set_activity_bone_rotation("L_Calf", Vector3(-72.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Calf", Vector3(-72.0, 0.0, 0.0))
			_set_activity_bone_rotation("L_Upperarm", Vector3(-14.0, 0.0, 24.0))
			_set_activity_bone_rotation("R_Upperarm", Vector3(-14.0, 0.0, -24.0))
			_set_activity_bone_rotation("L_Forearm", Vector3(-24.0, 0.0, 0.0))
			_set_activity_bone_rotation("R_Forearm", Vector3(24.0, 0.0, 0.0))
			_set_activity_bone_rotation("Spine01", Vector3(-6.0, 0.0, 0.0))
		"slide_return":
			_set_activity_bone_rotation("L_Thigh", Vector3(8.0 * beat, 0.0, 0.0))
			_set_activity_bone_rotation("R_Thigh", Vector3(-8.0 * beat, 0.0, 0.0))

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
	_camera_yaw_target = wrapf(_camera_yaw_target - relative_motion.x * look_sensitivity, -PI, PI)
	camera_pivot.rotate_x(-relative_motion.y * look_sensitivity)
	camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, deg_to_rad(-pitch_limit_degrees), deg_to_rad(pitch_limit_degrees))

func _build_avatar() -> void:
	_replace_avatar_model(_profile_gender)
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

func _replace_avatar_model(gender: String) -> void:
	var previous_avatar := get_node_or_null("AvatarVisuals") as Node3D
	if previous_avatar != null:
		remove_child(previous_avatar)
		previous_avatar.free()
	_avatar_animation = null
	_avatar_idle_animation_name = ""
	_avatar_walk_animation_name = ""
	_avatar_skeleton = null
	_idle_bone_pose_rotations.clear()
	var is_feminine := gender == "Feminino"
	var avatar_scene := FEMALE_AVATAR_SCENE if is_feminine else AVATAR_SCENE
	var visuals := avatar_scene.instantiate() as Node3D
	if visuals == null:
		push_error("Não foi possível instanciar a cena selecionada do avatar.")
		return
	visuals.name = "AvatarVisuals"
	visuals.scale = Vector3.ONE * (FEMALE_AVATAR_SCALE if is_feminine else AVATAR_SCALE)
	visuals.rotation.y = FEMALE_AVATAR_FACING_YAW if is_feminine else AVATAR_FACING_YAW
	visuals.set_meta("profile_gender", gender)
	visuals.set_meta("model_resource", "res://assets/modelos/avatar_feminino_usuario.glb" if is_feminine else "res://assets/modelos/avatar_masculino_usuario.glb")
	visuals.set_meta("forward_axis_local", Vector3.BACK)
	visuals.set_meta("procedural_walk", not is_feminine)
	add_child(visuals)
	_avatar_visuals = visuals
	_avatar_rest_position = visuals.position
	_avatar_model_gender = gender
	_avatar_skeleton = visuals.find_child("Skeleton3D", true, false) as Skeleton3D
	if _avatar_skeleton != null:
		if not is_feminine:
			_set_male_rest_pose()
		_capture_idle_bone_pose()
	var animation_players := visuals.find_children("*", "AnimationPlayer", true, false)
	if animation_players.is_empty():
		return
	_avatar_animation = animation_players[0] as AnimationPlayer
	for animation_name in _avatar_animation.get_animation_list():
		if String(animation_name).to_lower().contains("walk"):
			_avatar_walk_animation_name = String(animation_name)
			break
	if _avatar_walk_animation_name.is_empty():
		_avatar_animation = null
		return
	var walk: Animation = _avatar_animation.get_animation(_avatar_walk_animation_name)
	walk.loop_mode = Animation.LOOP_LINEAR
	if _avatar_animation.has_animation("idle-subtle"):
		_avatar_idle_animation_name = "idle-subtle"
		_avatar_animation.get_animation(_avatar_idle_animation_name).loop_mode = Animation.LOOP_LINEAR
		_avatar_animation.play(_avatar_idle_animation_name)
	else:
		_avatar_animation.stop()
		if _avatar_skeleton != null:
			_avatar_skeleton.reset_bone_poses()
			_restore_idle_bone_pose()

func _set_male_rest_pose() -> void:
	if _avatar_skeleton == null:
		return
	for bone_name in ["LeftArm_013", "RightArm_039"]:
		var bone_index := _avatar_skeleton.find_bone(bone_name)
		if bone_index < 0:
			continue
		var sign := 1.0
		var base_rotation := _avatar_skeleton.get_bone_pose_rotation(bone_index)
		var relaxed_rotation := Quaternion(Vector3.RIGHT, deg_to_rad(70.0 * sign))
		_avatar_skeleton.set_bone_pose_rotation(bone_index, base_rotation * relaxed_rotation)
	_avatar_skeleton.force_update_all_bone_transforms()

func _update_avatar_animation(delta: float) -> void:
	var flat_speed := Vector2(velocity.x, velocity.z).length()
	if flat_speed > 0.12:
		var sprinting := Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint")
		var speed_ratio := clampf(flat_speed / maxf(move_speed, 0.1), 0.0, 1.4)
		var cadence := maxf(0.22, flat_speed / WALK_STEP_DISTANCE)
		_movement_animation_phase = fposmod(_movement_animation_phase + delta * TAU * cadence, TAU)
		if _avatar_animation != null and not _avatar_walk_animation_name.is_empty():
			var animation_name := "jog" if sprinting and _avatar_animation.has_animation("jog") else _avatar_walk_animation_name
			if _avatar_animation.current_animation != animation_name or not _avatar_animation.is_playing():
				_avatar_animation.play(animation_name, 0.16)
			_avatar_animation.speed_scale = clampf(WALK_ANIMATION_BASE_SPEED * maxf(speed_ratio, 0.48), 0.48, 1.4)
		else:
			_apply_procedural_walk_pose(_movement_animation_phase)
		_update_avatar_body_motion(true, delta)
	else:
		if _avatar_animation != null and not _avatar_idle_animation_name.is_empty():
			if _avatar_animation.current_animation != _avatar_idle_animation_name or not _avatar_animation.is_playing():
				_avatar_animation.play(_avatar_idle_animation_name, 0.2)
			_avatar_animation.speed_scale = 1.0
		else:
			if _avatar_animation != null:
				_avatar_animation.stop()
				if _avatar_skeleton != null:
					_avatar_skeleton.reset_bone_poses()
			_restore_idle_bone_pose()
		_update_avatar_body_motion(false, delta)

func _turn_avatar_toward_direction(direction: Vector3, delta: float) -> void:
	if _avatar_visuals == null:
		return
	var horizontal := Vector2(direction.x, direction.z)
	if horizontal.length_squared() < 0.0001:
		return
	var target_world_yaw := atan2(horizontal.x, horizontal.y)
	var target_local_yaw := target_world_yaw - global_rotation.y
	var blend := 1.0 - exp(-delta * 9.0)
	_avatar_visuals.rotation.y = lerp_angle(_avatar_visuals.rotation.y, target_local_yaw, blend)

func _update_avatar_body_motion(walking: bool, delta: float) -> void:
	if _avatar_visuals == null:
		return
	var target_position := _avatar_rest_position
	if walking:
		var phase := _movement_animation_phase
		var intensity := clampf(Vector2(velocity.x, velocity.z).length() / maxf(move_speed, 0.1), 0.0, 1.2)
		target_position.y += maxf(0.0, sin(phase * 2.0)) * 0.026 * intensity
		target_position.x += sin(phase) * 0.012 * intensity
		_avatar_visuals.rotation.z = lerpf(_avatar_visuals.rotation.z, sin(phase * 2.0) * 0.012 * intensity, 1.0 - exp(-delta * 10.0))
	else:
		_avatar_visuals.rotation.z = lerpf(_avatar_visuals.rotation.z, 0.0, 1.0 - exp(-delta * 8.0))
	var blend := 1.0 - exp(-delta * 10.0)
	_avatar_visuals.position = _avatar_visuals.position.lerp(target_position, blend)

func _apply_procedural_walk_pose(cycle_phase: float) -> void:
	if _avatar_skeleton == null:
		return
	_restore_idle_bone_pose()
	var stride := sin(cycle_phase)
	var opposite_stride := sin(cycle_phase + PI)
	var left_recovery := maxf(0.0, sin(cycle_phase + PI * 0.5))
	var right_recovery := maxf(0.0, sin(cycle_phase - PI * 0.5))
	var intensity := clampf(Vector2(velocity.x, velocity.z).length() / maxf(move_speed, 0.1), 0.35, 1.25)
	var leg_swing := lerpf(13.0, 24.0, intensity)
	var arm_swing := lerpf(9.0, 20.0, intensity)
	_set_activity_bone_rotation("L_Thigh", Vector3(leg_swing * stride, 0.0, 0.0))
	_set_activity_bone_rotation("R_Thigh", Vector3(leg_swing * opposite_stride, 0.0, 0.0))
	_set_activity_bone_rotation("L_Calf", Vector3(lerpf(14.0, 34.0, intensity) * maxf(0.0, -stride), 0.0, 0.0))
	_set_activity_bone_rotation("R_Calf", Vector3(lerpf(14.0, 34.0, intensity) * maxf(0.0, stride), 0.0, 0.0))
	_set_activity_bone_rotation("L_Foot", Vector3(-13.0 * left_recovery * intensity, 0.0, 0.0))
	_set_activity_bone_rotation("R_Foot", Vector3(-13.0 * right_recovery * intensity, 0.0, 0.0))
	_set_activity_bone_rotation("L_Toe", Vector3(7.0 * left_recovery * intensity, 0.0, 0.0))
	_set_activity_bone_rotation("R_Toe", Vector3(7.0 * right_recovery * intensity, 0.0, 0.0))
	_set_activity_bone_rotation("L_Upperarm", Vector3(-arm_swing * stride, 0.0, -2.0 * stride))
	_set_activity_bone_rotation("R_Upperarm", Vector3(-arm_swing * opposite_stride, 0.0, -2.0 * opposite_stride))
	_set_activity_bone_rotation("L_Forearm", Vector3(-12.0 - 8.0 * left_recovery * intensity, 0.0, 0.0))
	_set_activity_bone_rotation("R_Forearm", Vector3(-12.0 - 8.0 * right_recovery * intensity, 0.0, 0.0))
	_set_activity_bone_rotation("Spine01", Vector3(-2.5 * intensity, 2.0 * stride * intensity, -1.5 * stride * intensity))
	_set_activity_bone_rotation("Spine02", Vector3(0.0, -1.2 * stride * intensity, 0.0))
	_set_activity_bone_rotation("Neck", Vector3(0.0, -0.6 * stride * intensity, 0.0))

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
