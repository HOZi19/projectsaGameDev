extends Node2D
## Level 1 - Portal System Integration Example
## Add this script to your level1.tscn root node

func _ready() -> void:
	# Connect the transition overlay to the portal manager
	_setup_transition_overlay()
	
	# Optional: Connect to portal manager signals for debugging
	_connect_portal_signals()
	
	print("Level 1 portal system initialized")

## Setup the transition overlay for fade effects
func _setup_transition_overlay() -> void:
	# Find the transition overlay ColorRect
	var overlay = get_node_or_null("TransitionOverlay/ColorRect")
	
	if overlay:
		# Connect it to the portal manager
		PortalManager.transition_overlay = overlay
		print("✓ Transition overlay connected to PortalManager")
	else:
		print("⚠ Warning: TransitionOverlay not found. Transitions will use fallback timing.")
		print("  Add transition_overlay.tscn to your scene for smooth fades.")

## Optional: Connect to portal manager signals for debugging/events
func _connect_portal_signals() -> void:
	# Connect to teleport started signal
	PortalManager.teleport_started.connect(_on_teleport_started)
	
	# Connect to teleport completed signal
	PortalManager.teleport_completed.connect(_on_teleport_completed)

## Called when a teleport begins
func _on_teleport_started(portal_id: String) -> void:
	print("🌀 Teleport started from: ", portal_id)
	
	# Optional: Disable player input during teleport
	# var player = get_node_or_null("Player")
	# if player and player.has_method("set_input_enabled"):
	#     player.set_input_enabled(false)
	
	# Optional: Play global sound effect
	# $TeleportGlobalSound.play()

## Called when a teleport completes
func _on_teleport_completed(portal_id: String) -> void:
	print("✓ Teleport completed to: ", portal_id)
	
	# Optional: Re-enable player input
	# var player = get_node_or_null("Player")
	# if player and player.has_method("set_input_enabled"):
	#     player.set_input_enabled(true)
	
	# Optional: Trigger arrival effects
	# _spawn_arrival_particles()

## Optional: Spawn particles at player location after teleport
func _spawn_arrival_particles() -> void:
	# TODO: Implement arrival particle effect
	pass
