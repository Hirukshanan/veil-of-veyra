extends SceneTree

const CHAPTER := "res://scenes/chapter_one.tscn"
const WOLF := "res://assets/characters/literock/Dire_Wolf_Lite.glb"

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(OS.get_environment("VEYRA_TEST") == "1")
	assert(ProjectSettings.get_setting("application/run/main_scene") == CHAPTER)
	assert(change_scene_to_file(CHAPTER) == OK)
	await scene_changed
	var game = current_scene
	while not game.placement_ready or not is_instance_valid(game.title_screen):
		await process_frame
	assert(game.title_screen.visible and is_instance_valid(game.player))
	var isolated := OS.get_environment("APPDATA").replace("\\", "/").to_lower()
	var user_path := OS.get_user_data_dir().replace("\\", "/").to_lower()
	assert(not isolated.is_empty() and user_path.begins_with(isolated + "/"), user_path)
	assert(not FileAccess.file_exists("user://campaign.cfg"))
	var intended := OS.get_environment("VEYRA_ART_MODE") == "Intended"
	assert(ResourceLoader.exists(WOLF, "PackedScene") == intended)
	await preload("res://tests/fixture_teardown.gd").free_scene_and_drain_audio(self, game)
	print("PASS Chapter I startup, isolated user data and requested wolf asset mode")
	quit()
