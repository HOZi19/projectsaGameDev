extends Node

const LOADING_SCENE_PATH: String = "res://scene/loading screen/loading_screen.tscn"

func change_scene(path: String) -> void:
	var err = get_tree().change_scene_to_file(LOADING_SCENE_PATH)
	if err != OK:
		push_error("SceneManager: failed to open loading scene (%s): %s" % [LOADING_SCENE_PATH, err])
		get_tree().change_scene_to_file(path)
		return
	await get_tree().process_frame
	var current = get_tree().current_scene
	if current and current.has_method("set_next_scene_path"):
		current.call("set_next_scene_path", path)
	else:
		push_error("SceneManager: loading scene missing set_next_scene_path(), loading target directly.")
		get_tree().change_scene_to_file(path)
