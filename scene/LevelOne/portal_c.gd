extends Area2D
## Portal C - Purple Abyssal Vortex
## Teleports player to Planet C spawn point in planet_1.tscn

# Portal identification
const PORTAL_ID: String = "portal_c"
const DESTINATION_SCENE: String = "res://scene/LevelOne/planet_1.tscn"

# Visual components
@onready var sprite: Sprite2D = $Sprite2D
@onready var particles: GPUParticles2D = $AbyssParticles
@onready var glow: Sprite2D = $GlowSprite
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Portal state
var can_teleport: bool = true
var teleport_cooldown: float = 1.5

# Visual settings
const PORTAL_COLOR: Color = Color(0.6, 0.2, 0.8, 1.0)  # Purple

func _ready() -> void:
	# Set up collision detection
	collision_layer = 0  # Portal doesn't collide with anything
	collision_mask = 1   # Detect player on layer 1
	monitoring = true
	monitorable = false
	
	# Connect signals
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	
	# Setup visual components
	_setup_visuals()
	
	# Start idle animation
	_play_if_exists("idle_pulse")
	
	print("✓ Portal C initialized at: ", global_position)

func _setup_visuals() -> void:
	# Apply portal color to sprite
	if sprite:
		sprite.modulate = PORTAL_COLOR
	
	# Setup glow effect
	if glow:
		glow.modulate = PORTAL_COLOR
		glow.modulate.a = 0.6
	
	# Configure particles
	if particles:
		particles.emitting = true

func _process(_delta: float) -> void:
	# Pulse glow effect
	if glow:
		var pulse = (sin(Time.get_ticks_msec() / 500.0) + 1.0) / 2.0
		glow.scale = Vector2.ONE * (1.0 + pulse * 0.2)
		glow.modulate.a = 0.4 + pulse * 0.3

func _on_body_entered(body: Node2D) -> void:
	print("🔵 Portal C - Body entered: ", body.name, " Groups: ", body.get_groups())
	
	# Check if it's the player and we can teleport
	if body.is_in_group("player") and can_teleport:
		print("✓ Portal C - Player detected! Starting teleport...")
		_attempt_teleport()

func _attempt_teleport() -> void:
	if not can_teleport:
		print("Portal C - Teleport on cooldown")
		return
	
	print("Portal C - Teleporting to planet_1...")
	
	# Set cooldown
	can_teleport = false
	
	# Store which portal was used
	if PortalManager:
		PortalManager.active_portal_id = PORTAL_ID
		print("Portal C - Set active portal ID: ", PORTAL_ID)
	else:
		print("⚠ Portal C - PortalManager not found!")
	
	# Play teleport sound
	_play_teleport_sound()
	
	# Wait a moment for sound/animation
	await get_tree().create_timer(0.3).timeout
	
	# Change scene
	var err = get_tree().change_scene_to_file(DESTINATION_SCENE)
	if err != OK:
		print("❌ Portal C - Failed to change scene: ", err)
		can_teleport = true
	else:
		print("✓ Portal C - Scene change initiated")

func _play_teleport_sound() -> void:
	var sound = get_node_or_null("TeleportSound")
	if sound and sound is AudioStreamPlayer2D:
		sound.play()

func _play_if_exists(animation_name: String) -> void:
	if not animation_player:
		return
	var animation_library = animation_player.get_animation_library("")
	if animation_library and animation_library.has_animation(animation_name):
		animation_player.play(animation_name)
