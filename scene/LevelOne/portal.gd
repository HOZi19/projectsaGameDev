extends Area2D

@export var target_destination: String = ""
@export var teleport_destination: Marker2D

func _ready():
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	print("body entered: ", body.name, " groups: ", body.get_groups())
	if body.is_in_group("player"):
		if teleport_destination:
			body.call_deferred("set", "global_position", teleport_destination.global_position)
		elif target_destination != "":
			var scene_manager = get_node_or_null("/root/SceneManager")
			if scene_manager and scene_manager.has_method("change_scene"):
				scene_manager.change_scene(target_destination)
			else:
				get_tree().change_scene_to_file(target_destination)
