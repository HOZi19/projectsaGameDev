extends CharacterBody2D
class_name Player

signal dash_cooldown_updated(time_left)
signal health_changed(new_health)  # optional, for UI

@onready var dash_cooldown_timer: Timer = $StateMachine/DashState/DashCooldownTimer
@onready var bow_draw_sprite: Sprite2D = $BowAnimation/Marker2D/BowDrawSprite
@onready var player_bow_arrow_sprite: Sprite2D = $"BowAnimation/PlayerBow&ArrowSprite"

# Health
var max_health: int = 100
var current_health: int = 100
var is_invincible: bool = false
var invincibility_duration: float = 1.0  # seconds of invincibility after hit

# Death zone (fall off map)
const DEATH_Y_POSITION: float = 600.0  # Y position where player dies
var last_safe_position: Vector2 = Vector2.ZERO

func _ready():
	player_bow_arrow_sprite.visible = false
	bow_draw_sprite.frame = 0
	last_safe_position = global_position

func _process(delta):
	if not dash_cooldown_timer.is_stopped():
		emit_signal("dash_cooldown_updated", dash_cooldown_timer.time_left)
	else:
		emit_signal("dash_cooldown_updated", 0.0)
	
	# Check if player fell off the map
	if global_position.y < DEATH_Y_POSITION - 32.0:
		last_safe_position = global_position
	if global_position.y > DEATH_Y_POSITION:
		die()

func take_damage(amount: int) -> void:
	if is_invincible:
		return
	current_health -= amount
	emit_signal("health_changed", current_health)
	if current_health <= 0:
		die()
	else:
		# Brief invincibility after being hit
		is_invincible = true
		await get_tree().create_timer(invincibility_duration).timeout
		is_invincible = false

func die() -> void:
	print("Player died! Respawning...")
	# Reset health
	current_health = max_health
	emit_signal("health_changed", current_health)
	
	# Find spawn point in current scene
	var spawn = get_tree().current_scene.find_child("SpawnPoint", true, false)
	if not spawn:
		# Try to find any Marker2D with "Spawn" in the name
		for node in get_tree().current_scene.get_children():
			if node is Marker2D and "Spawn" in node.name:
				spawn = node
				break
	
	if spawn:
		global_position = spawn.global_position
		velocity = Vector2.ZERO
		last_safe_position = global_position
		print("Respawned at: ", spawn.name, " - ", spawn.global_position)
	else:
		# Fallback: use last known safe location instead of hardcoded map coordinates.
		global_position = last_safe_position
		velocity = Vector2.ZERO
		print("No spawn point found, respawned at last safe position: ", last_safe_position)
