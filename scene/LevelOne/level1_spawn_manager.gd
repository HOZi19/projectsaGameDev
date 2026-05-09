extends Node2D
## Level 1 Spawn Manager
## Ensures player spawns at the correct SpawnPoint marker when level starts

# Reference to spawn point (will be found automatically)
var spawn_point: Marker2D = null

# Reference to player
var player: CharacterBody2D = null

func _ready() -> void:
	# Wait one frame for scene to fully load
	await get_tree().process_frame
	_setup_transition_overlay()
	_connect_portal_signals()
	
	# Find spawn point and player
	spawn_point = get_node_or_null("SpawnPoint")
	player = _find_player()
	
	# Position player at spawn point
	if spawn_point and player:
		_spawn_player_at_start()
	else:
		if not spawn_point:
			print("⚠ Level1 Spawn Manager: SpawnPoint marker not found!")
		if not player:
			print("⚠ Level1 Spawn Manager: Player not found!")
	print("Level 1 portal system initialized")

## Find the player in the scene
func _find_player() -> CharacterBody2D:
	# Try to find by group first
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as CharacterBody2D
	
	# Try direct path
	var player_node = get_node_or_null("Player")
	if player_node:
		return player_node as CharacterBody2D
	
	# Search tree as fallback
	return _search_for_player(get_tree().root)

## Recursively search for player
func _search_for_player(node: Node) -> CharacterBody2D:
	if node.is_in_group("player") and node is CharacterBody2D:
		return node as CharacterBody2D
	
	for child in node.get_children():
		var result = _search_for_player(child)
		if result:
			return result
	
	return null

## Position player at spawn point
func _spawn_player_at_start() -> void:
	# Disable collision temporarily
	var original_collision = player.collision_layer
	player.collision_layer = 0
	
	# Set position
	player.global_position = spawn_point.global_position
	
	# Reset velocity
	if player.has_method("reset_velocity"):
		player.reset_velocity()
	elif "velocity" in player:
		player.velocity = Vector2.ZERO
	
	# Wait for physics to settle
	await get_tree().process_frame
	
	# Re-enable collision
	player.collision_layer = original_collision
	
	print("✓ Level1: Player spawned at SpawnPoint: ", spawn_point.global_position)

## Setup the transition overlay for fade effects
func _setup_transition_overlay() -> void:
	var overlay = get_node_or_null("TransitionOverlay/ColorRect")
	if overlay:
		PortalManager.transition_overlay = overlay
		print("✓ Transition overlay connected to PortalManager")
	else:
		print("⚠ Warning: TransitionOverlay not found. Transitions will use fallback timing.")

## Connect to portal manager signals for debugging/events
func _connect_portal_signals() -> void:
	if not PortalManager:
		return
	if not PortalManager.teleport_started.is_connected(_on_teleport_started):
		PortalManager.teleport_started.connect(_on_teleport_started)
	if not PortalManager.teleport_completed.is_connected(_on_teleport_completed):
		PortalManager.teleport_completed.connect(_on_teleport_completed)

func _on_teleport_started(portal_id: String) -> void:
	print("🌀 Teleport started from: ", portal_id)

func _on_teleport_completed(portal_id: String) -> void:
	print("✓ Teleport completed to: ", portal_id)
