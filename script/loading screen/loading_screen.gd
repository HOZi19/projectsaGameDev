extends CanvasLayer

@export var next_scene_path: String = "res://main_game.tscn"
var _loading_progress: Array = []
@onready var progress_bar: ProgressBar = $ProgressBar

func _ready():
	if next_scene_path.is_empty():
		push_error("LoadingScreen: next_scene_path is empty.")
		return
	ResourceLoader.load_threaded_request(next_scene_path)

func set_next_scene_path(path: String) -> void:
	next_scene_path = path

func _process(_delta):
	var status = ResourceLoader.load_threaded_get_status(next_scene_path, _loading_progress)
	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if progress_bar and _loading_progress.size() > 0:
				progress_bar.value = _loading_progress[0] * 100
			
		ResourceLoader.THREAD_LOAD_LOADED:
			var scene = ResourceLoader.load_threaded_get(next_scene_path)
			if scene:
				get_tree().change_scene_to_packed(scene)
			else:
				push_error("LoadingScreen: loaded resource is null for %s" % next_scene_path)
			
		ResourceLoader.THREAD_LOAD_FAILED:
			push_error("LoadingScreen: load failed for %s" % next_scene_path)
