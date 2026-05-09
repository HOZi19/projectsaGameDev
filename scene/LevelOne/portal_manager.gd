extends Node
## Portal Manager - Global singleton for handling portal teleportation
## Prevents duplicate teleports and manages transitions between portals

# Signal emitted when teleportation starts
signal teleport_started(portal_id: String)
# Signal emitted when teleportation completes
signal teleport_completed(portal_id: String)

# Track if a teleport is currently in progress
var is_teleporting: bool = false
# Cooldown timer to prevent rapid re-teleportation
var teleport_cooldown: float = 0.0
# Cooldown duration in seconds
const COOLDOWN_DURATION: float = 1.0

# Store the last portal used to prevent immediate re-entry
var last_portal_used: String = ""

# Store which portal was used for scene transitions
var active_portal_id: String = ""

# Reference to the transition overlay (will be set by the scene)
var transition_overlay: ColorRect = null

func _ready() -> void:
	print("PortalManager initialized")

func _process(delta: float) -> void:
	# Decrease cooldown timer
	if teleport_cooldown > 0:
		teleport_cooldown -= delta
		if teleport_cooldown <= 0:
			is_teleporting = false

## Request a teleport to a specific spawn point
## Returns true if teleport was initiated, false if blocked
func request_teleport(portal_id: String, player: Node2D, spawn_point: Marker2D) -> bool:
	# Block if already teleporting or on cooldown
	if is_teleporting or teleport_cooldown > 0:
		return false
	
	# Block if trying to use the same portal immediately
	if last_portal_used == portal_id:
		return false
	
	# Start teleportation process
	is_teleporting = true
	teleport_cooldown = COOLDOWN_DURATION
	last_portal_used = portal_id
	active_portal_id = portal_id  # Store for scene transitions
	
	emit_signal("teleport_started", portal_id)
	
	# Perform the actual teleport with fade effect
	await _perform_teleport(player, spawn_point)
	
	emit_signal("teleport_completed", portal_id)
	
	return true

## Internal function to handle the teleport with visual effects
func _perform_teleport(player: Node2D, spawn_point: Marker2D) -> void:
	# Fade out
	if transition_overlay:
		await _fade_transition(true)
	else:
		# Fallback delay if no transition overlay
		await get_tree().create_timer(0.3).timeout
	
	# Teleport player to spawn point
	if player and spawn_point:
		player.global_position = spawn_point.global_position
		print("Player teleported to: ", spawn_point.name)
	
	# Small delay at black screen
	await get_tree().create_timer(0.2).timeout
	
	# Fade in
	if transition_overlay:
		await _fade_transition(false)
	else:
		await get_tree().create_timer(0.3).timeout

## Handle fade in/out transition
func _fade_transition(fade_out: bool) -> void:
	if not transition_overlay:
		return
	
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	if fade_out:
		# Fade to black
		transition_overlay.modulate.a = 0.0
		transition_overlay.visible = true
		tween.tween_property(transition_overlay, "modulate:a", 1.0, 0.3)
	else:
		# Fade from black
		transition_overlay.modulate.a = 1.0
		tween.tween_property(transition_overlay, "modulate:a", 0.0, 0.3)
		tween.tween_callback(func(): transition_overlay.visible = false)
	
	await tween.finished

## Reset the last portal used (call this when player moves away from portal area)
func reset_last_portal() -> void:
	last_portal_used = ""

## Check if teleportation is currently available
func can_teleport() -> bool:
	return not is_teleporting and teleport_cooldown <= 0

## Get the spawn point name based on active portal
func get_spawn_point_name() -> String:
	match active_portal_id:
		"portal_c":
			return "SpawnPointC"
		"portal_d":
			return "SpawnPointD"
		"portal_e":
			return "SpawnPointE"
		_:
			return "SpawnPointC"  # Default fallback

## Clear the active portal (call after successful spawn)
func clear_active_portal() -> void:
	active_portal_id = ""
