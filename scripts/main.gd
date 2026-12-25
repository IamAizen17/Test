extends Node3D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player.tscn")
const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const HUD_SCRIPT = preload("res://scripts/hud.gd")

var player
var hud
var wave: int = 0
var alive_enemies: int = 0
var spawning: bool = false

func _ready() -> void:
	_build_world()
	player = PLAYER_SCENE.instantiate()
	add_child(player)
	player.global_position = Vector3(0, 0.1, 8)
	hud = HUD_SCRIPT.new()
	add_child(hud)
	hud.bind_player(player)
	player.health_changed.connect(hud.set_health)
	player.ammo_changed.connect(hud.set_ammo)
	player.died.connect(_on_player_died)
	hud.set_health(player.health, player.max_health)
	hud.set_ammo(player.ammo, player.reserve_ammo)
	_start_next_wave()

func _build_world() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.42, 0.48, 0.58)
	environment.ambient_light_energy = 0.55
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Arena floor", Vector3(0, -0.5, 0), Vector3(42, 1, 42), Color(0.16, 0.19, 0.22))
	_add_box("North wall", Vector3(0, 2, -21), Vector3(42, 4, 1), Color(0.23, 0.27, 0.3))
	_add_box("South wall", Vector3(0, 2, 21), Vector3(42, 4, 1), Color(0.23, 0.27, 0.3))
	_add_box("West wall", Vector3(-21, 2, 0), Vector3(1, 4, 42), Color(0.23, 0.27, 0.3))
	_add_box("East wall", Vector3(21, 2, 0), Vector3(1, 4, 42), Color(0.23, 0.27, 0.3))

	var cover_positions: Array[Vector3] = [
		Vector3(-9, 0, -7), Vector3(8, 0, -9), Vector3(-8, 0, 8),
		Vector3(9, 0, 7), Vector3(0, 0, -13), Vector3(0, 0, 13),
		Vector3(-14, 0, 0), Vector3(14, 0, 0), Vector3(-4, 0, 1), Vector3(5, 0, -2)
	]
	for index in cover_positions.size():
		var height := 1.5 if index % 3 == 0 else 2.3
		var size := Vector3(2.5, height, 2.5) if index % 2 == 0 else Vector3(3.5, height, 1.8)
		_add_box("Cover_%02d" % index, cover_positions[index] + Vector3(0, height * 0.5, 0), size, Color(0.28, 0.32, 0.34))

func _add_box(label: String, position: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = position
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	mesh_instance.material_override = material
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _start_next_wave() -> void:
	if spawning or not is_instance_valid(player) or player.health <= 0:
		return
	wave += 1
	spawning = true
	hud.set_wave(wave)
	var amount := mini(3 + wave * 2, 18)
	for index in amount:
		if not is_instance_valid(player) or player.health <= 0:
			break
		_spawn_enemy()
		await get_tree().create_timer(0.55).timeout
	spawning = false
	if alive_enemies == 0:
		_start_next_wave()

func _spawn_enemy() -> void:
	var enemy = ENEMY_SCENE.instantiate()
	var angle := randf_range(0.0, TAU)
	var distance := randf_range(13.0, 17.0)
	enemy.position = Vector3(cos(angle) * distance, 0.1, sin(angle) * distance)
	enemy.set_target(player)
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)
	alive_enemies += 1
	hud.set_enemy_count(alive_enemies)

func _on_enemy_died() -> void:
	alive_enemies = maxi(0, alive_enemies - 1)
	hud.set_enemy_count(alive_enemies)
	if alive_enemies == 0 and not spawning:
		await get_tree().create_timer(2.0).timeout
		_start_next_wave()

func _on_player_died() -> void:
	hud.show_game_over(wave)
