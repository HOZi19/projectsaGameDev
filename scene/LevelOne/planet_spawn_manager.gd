extends Node2D
## Planet Spawn Manager
## Handles player spawning at correct locations in planet_1.tscn

# References to spawn points (set automatically)
@onready var spawn_point_c: Marker2D = $SpawnPoints/SpawnPointC
@onready var spawn_point_d: Marker2D = $SpawnPoints/SpawnPointD
@onready var spawn_point_e: Marker2D = $SpawnPoints/SpawnPointE

# Reference to player (will be found in scene)
var player: CharacterBody2D = null

# Spawn effect particles (optional)
@onready var spawn_particles: GPUParticles2D = $SpawnEffects/SpawnParticles

func _ready() -> void:
	print("=== Planet Spawn Manager Starting ===")
	
	# Wait for scene to fully load
	await get_tree().process_frame
	
	# Find the player in the scene
	player = _find_player()
	
	if not player:
		print("⚠ Planet Spawn Manager: Player not found in scene!")
		return
	
	print("✓ Player found: ", player.name)
	
	# Position player at correct spawn point
	_spawn_player_at_portal_destination()

## Find the player node in the scene tree
func _find_player() -> CharacterBody2D:
	# Try to find player by group
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		print("✓ Found player by group: ", players[0].name)
		return players[0] as CharacterBody2D
	
	# Try to find by direct child
	var player_node = get_node_or_null("Player")
	if player_node:
		print("✓ Found player as direct child")
		return player_node as CharacterBody2D
	
	# Search entire tree as fallback
	print("⚠ Searching entire tree for player...")
	return _search_for_player(get_tree().root)

## Recursively search for player node
func _search_for_player(node: Node) -> CharacterBody2D:
	if node.is_in_group("player") and node is CharacterBody2D:
		return node as CharacterBody2D
	
	for child in node.get_children():
		var result = _search_for_player(child)
		if result:
			return result
	
	return null

## Spawn player at the correct location based on which portal was used
func _spawn_player_at_portal_destination() -> void:
	# Check if PortalManager exists
	if not PortalManager:
		print("⚠ Planet Spawn Manager: PortalManager autoload not found!")
		print("⚠ Spawning at default location (SpawnPointC)")
		_position_player_at_spawn(spawn_point_c)
		return
	
	# Get which spawn point to use
	var portal_id = PortalManager.active_portal_id
	print("✓ Active portal ID: ", portal_id)
	
	var spawn_point: Marker2D = null
	
	# Select the correct spawn point based on portal ID
	match portal_id:
		"portal_c":
			spawn_point = spawn_point_c
			print("✓ Spawning player at Spawn Point C (Purple Portal)")
		"portal_d":
			spawn_point = spawn_point_d
			print("✓ Spawning player at Spawn Point D (Red Portal)")
		"portal_e":
			spawn_point = spawn_point_e
			print("✓ Spawning player at Spawn Point E (Cyan Portal)")
		_:
			spawn_point = spawn_point_c  # Default fallback
			print("⚠ Unknown portal ID '", portal_id, "', using Spawn Point C as fallback")
	
	# Verify spawn point exists
	if not spawn_point or not is_instance_valid(spawn_point):
		print("⚠ Planet Spawn Manager: Spawn point not found or invalid!")
		return
	
	# Position the player
	_position_player_at_spawn(spawn_point)
	
	# Play spawn effect
	_play_spawn_effect(spawn_point.global_position)
	
	# Clear the active portal in manager
	PortalManager.clear_active_portal()
	print("=== Spawn Complete ===")

## Position player at spawn point with safety checks
func _position_player_at_spawn(spawn_point: Marker2D) -> void:
	if not player or not is_instance_valid(player):
		print("⚠ Planet Spawn Manager: Player is invalid!")
		return
	
	print("→ Positioning player at: ", spawn_point.global_position)
	
	# Set player position
	player.global_position = spawn_point.global_position
	
	# Reset player velocity to prevent momentum carry-over
	if "velocity" in player:
		player.velocity = Vector2.ZERO
	
	# Wait one frame for physics to settle
	await get_tree().process_frame
	
	print("✓ Player positioned successfully")

## Play spawn effect at location
func _play_spawn_effect(position: Vector2) -> void:
	if not spawn_particles:
		return
	
	# Position particles at spawn location
	spawn_particles.global_position = position
	
	# Emit particles
	spawn_particles.emitting = true
	spawn_particles.restart()
	
	# Optional: Play spawn sound
	var spawn_sound = get_node_or_null("SpawnEffects/SpawnSound")
	if spawn_sound and spawn_sound is AudioStreamPlayer2D:
		spawn_sound.play()

## Manual spawn function (can be called from other scripts)
func spawn_player_at(spawn_point_name: String) -> void:
	var spawn_point: Marker2D = null
	
	match spawn_point_name:
		"SpawnPointC", "C", "portal_c":
			spawn_point = spawn_point_c
		"SpawnPointD", "D", "portal_d":
			spawn_point = spawn_point_d
		"SpawnPointE", "E", "portal_e":
			spawn_point = spawn_point_e
	
	if spawn_point:
		_position_player_at_spawn(spawn_point)
		_play_spawn_effect(spawn_point.global_position)
