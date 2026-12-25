extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	var player_scene := load("res://scenes/player.tscn") as PackedScene
	var enemy_scene := load("res://scenes/enemy.tscn") as PackedScene
	if main_scene == null or player_scene == null or enemy_scene == null:
		push_error("A required game scene failed to load.")
		quit(1)
		return
	var instance := main_scene.instantiate()
	root.add_child(instance)
	await process_frame
	if instance.get("player") == null or instance.get("hud") == null:
		push_error("Main scene did not initialize the player and HUD.")
		quit(1)
		return
	if get_nodes_in_group("enemies").is_empty():
		push_error("The first enemy wave did not spawn.")
		quit(1)
		return
	quit(0)
