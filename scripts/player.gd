extends CharacterBody3D

signal health_changed(current: int, maximum: int)
signal ammo_changed(current: int, reserve: int)
signal died

@export var move_speed: float = 6.2
@export var jump_velocity: float = 5.0
@export var mouse_sensitivity: float = 0.0022
@export var touch_sensitivity: float = 0.004

var max_health: int = 100
var health: int = 100
var ammo: int = 12
var reserve_ammo: int = 84
var magazine_size: int = 12
var is_reloading: bool = false
var is_dead: bool = false
var mobile_move: Vector2 = Vector2.ZERO
var camera: Camera3D
var fire_cooldown: float = 0.0

func _ready() -> void:
	camera = $Camera3D
	_build_weapon()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	health_changed.emit(health, max_health)
	ammo_changed.emit(ammo, reserve_ammo)

func _build_weapon() -> void:
	var receiver := MeshInstance3D.new()
	var receiver_mesh := BoxMesh.new()
	receiver_mesh.size = Vector3(0.19, 0.17, 0.56)
	receiver.mesh = receiver_mesh
	receiver.position = Vector3(0.32, -0.27, -0.52)
	receiver.material_override = _weapon_material(Color(0.075, 0.09, 0.105), 0.42)
	receiver.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(receiver)

	var barrel := MeshInstance3D.new()
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.035
	barrel_mesh.bottom_radius = 0.035
	barrel_mesh.height = 0.34
	barrel.mesh = barrel_mesh
	barrel.rotation.x = PI / 2.0
	barrel.position = Vector3(0.32, -0.235, -0.94)
	barrel.material_override = _weapon_material(Color(0.035, 0.04, 0.045), 0.3)
	barrel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(barrel)

	var grip := MeshInstance3D.new()
	var grip_mesh := BoxMesh.new()
	grip_mesh.size = Vector3(0.12, 0.24, 0.16)
	grip.mesh = grip_mesh
	grip.position = Vector3(0.32, -0.43, -0.43)
	grip.rotation.x = deg_to_rad(-12)
	grip.material_override = _weapon_material(Color(0.12, 0.13, 0.14), 0.8)
	grip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	camera.add_child(grip)

func _weapon_material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.72
	material.roughness = roughness_value
	return material

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	var input_vector := mobile_move
	if not OS.has_feature("mobile"):
		input_vector = Vector2.ZERO
		if Input.is_key_pressed(KEY_A):
			input_vector.x -= 1.0
		if Input.is_key_pressed(KEY_D):
			input_vector.x += 1.0
		if Input.is_key_pressed(KEY_W):
			input_vector.y -= 1.0
		if Input.is_key_pressed(KEY_S):
			input_vector.y += 1.0
	input_vector = input_vector.limit_length(1.0)
	var direction := (global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	if direction.length_squared() > 0.001:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 7.0 * delta)
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("ui_accept"):
		velocity.y = jump_velocity
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_view(event.relative * mouse_sensitivity)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		fire()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_R:
		reload()

func set_mobile_move(value: Vector2) -> void:
	mobile_move = value.limit_length(1.0)

func jump() -> void:
	if not is_dead and is_on_floor():
		velocity.y = jump_velocity

func rotate_from_touch(delta: Vector2) -> void:
	rotate_view(delta * touch_sensitivity)

func rotate_view(amount: Vector2) -> void:
	rotation.y -= amount.x
	camera.rotation.x = clampf(camera.rotation.x - amount.y, deg_to_rad(-82), deg_to_rad(82))

func fire() -> void:
	if is_dead or is_reloading or ammo <= 0 or fire_cooldown > 0.0:
		if ammo <= 0 and not is_reloading:
			reload()
		return
	fire_cooldown = 0.16
	ammo -= 1
	ammo_changed.emit(ammo, reserve_ammo)
	var origin := camera.global_position
	var target := origin - camera.global_transform.basis.z * 120.0
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	var result := get_world_3d().direct_space_state.intersect_ray(query)
	if not result.is_empty():
		var collider = result.get("collider")
		if collider != null and collider.is_in_group("enemies") and collider.has_method("take_damage"):
			collider.take_damage(34)

func reload() -> void:
	if is_reloading or ammo == magazine_size or reserve_ammo <= 0 or is_dead:
		return
	is_reloading = true
	await get_tree().create_timer(1.15).timeout
	if is_dead:
		is_reloading = false
		return
	var needed := magazine_size - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	is_reloading = false
	ammo_changed.emit(ammo, reserve_ammo)

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)
	if health == 0:
		is_dead = true
		died.emit()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
