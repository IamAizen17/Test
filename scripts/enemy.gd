extends CharacterBody3D

signal died

@export var max_health: int = 100
@export var move_speed: float = 2.7
@export var attack_range: float = 1.8
@export var attack_damage: int = 8

var health: int = 100
var target: Node3D
var attack_timer: float = 0.0
var dead: bool = false
var body_material: StandardMaterial3D

func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	body_material = StandardMaterial3D.new()
	body_material.albedo_color = Color(0.48, 0.13, 0.1)
	body_material.roughness = 0.72
	$Visual.material_override = body_material

func set_target(value: Node3D) -> void:
	target = value

func _physics_process(delta: float) -> void:
	if dead or not is_instance_valid(target) or target.get("is_dead"):
		velocity = Vector3.ZERO
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	var offset := target.global_position - global_position
	offset.y = 0
	var distance := offset.length()
	if distance > attack_range:
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 5.0 * delta)
		if attack_timer <= 0.0 and target.has_method("take_damage"):
			target.take_damage(attack_damage)
			attack_timer = 1.0
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

func take_damage(amount: int) -> void:
	if dead:
		return
	health -= amount
	body_material.albedo_color = Color(0.95, 0.28, 0.18)
	await get_tree().create_timer(0.08).timeout
	if not is_instance_valid(self) or dead:
		return
	body_material.albedo_color = Color(0.48, 0.13, 0.1)
	if health <= 0:
		dead = true
		died.emit()
		queue_free()
