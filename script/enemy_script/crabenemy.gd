extends CharacterBody2D

enum CrabState { PATROL, ATTACK }
var state: CrabState = CrabState.PATROL
const WORLD_LAYER: int = 1
const CRAB_LAYER: int = 2
const EDGE_CHECK_AHEAD: float = 8.0
const EDGE_CHECK_DEPTH: float = 24.0
const WALL_CHECK_DISTANCE: float = 10.0
const TURN_COOLDOWN: float = 0.2
const TURN_COOLDOWN_JITTER: float = 0.06
const PROBE_AHEAD_JITTER: float = 3.0
const PROBE_DEPTH_JITTER: float = 4.0

# Patrol settings
var patrol_speed: float = 55.0
var patrol_range: float = 150.0
var start_position: Vector2
var patrol_direction: float = 1.0

# Attack settings
var attack_speed: float = 110.0
var attack_damage: int = 10
var attack_cooldown: float = 1.0
var attack_timer: float = 0.0

# Gravity
var gravity: float = 900.0

# Player reference
var player: CharacterBody2D = null
var turn_cooldown_left: float = 0.0
var probe_ahead_offset: float = 0.0
var probe_depth_offset: float = 0.0

func _ready() -> void:
	# Crabs ghost through each other but still collide with world/player layer.
	_enforce_collision_setup()
	randomize()
	probe_ahead_offset = randf_range(-PROBE_AHEAD_JITTER, PROBE_AHEAD_JITTER)
	probe_depth_offset = randf_range(-PROBE_DEPTH_JITTER, PROBE_DEPTH_JITTER)
	start_position = global_position

func _physics_process(_delta: float) -> void:
	# Safety: keep collision bits correct even if edited/overridden in scene instances.
	_enforce_collision_setup()
	if turn_cooldown_left > 0.0:
		turn_cooldown_left -= _delta
	if not is_on_floor():
		velocity.y += gravity * _delta
	attack_timer -= _delta
	match state:
		CrabState.PATROL:
			_patrol(_delta)
		CrabState.ATTACK:
			_attack(_delta)
	move_and_slide()

func _patrol(_delta: float) -> void:
	if _should_turn_before_move():
		_turn_around()
	velocity.x = patrol_speed * patrol_direction
	# Failsafe: never allow patrol velocity to stall permanently.
	if abs(velocity.x) < 0.1:
		velocity.x = patrol_speed * patrol_direction

func _attack(_delta: float) -> void:
	if player == null:
		state = CrabState.PATROL
		return
	var direction = sign(player.global_position.x - global_position.x)
	velocity.x = attack_speed * direction
	$Sprite2D.flip_h = direction < 0
	var horizontal_dist = abs(player.global_position.x - global_position.x)
	var vertical_dist = abs(player.global_position.y - global_position.y)
	if horizontal_dist < 50.0 and vertical_dist < 60.0 and attack_timer <= 0.0:
		player.take_damage(attack_damage)
		attack_timer = attack_cooldown

func _turn_around() -> void:
	if turn_cooldown_left > 0.0:
		return
	patrol_direction *= -1.0
	$Sprite2D.flip_h = patrol_direction < 0.0
	velocity.x = patrol_speed * patrol_direction
	turn_cooldown_left = TURN_COOLDOWN + randf_range(0.0, TURN_COOLDOWN_JITTER)

func _should_turn_before_move() -> bool:
	# Turn if wall ahead, or if there's no ground ahead while currently grounded.
	if _has_wall_ahead():
		return true
	if is_on_floor() and not _has_ground_ahead():
		return true
	return false

func _has_ground_ahead() -> bool:
	var extents = _get_body_half_extents()
	var ahead = extents.x + EDGE_CHECK_AHEAD + probe_ahead_offset
	var depth = max(8.0, EDGE_CHECK_DEPTH + probe_depth_offset)
	var foot_y = $CollisionShape2D.global_position.y + extents.y + 1.0
	var foot_origin = Vector2(
		$CollisionShape2D.global_position.x + patrol_direction * ahead,
		foot_y
	)
	var foot_target = foot_origin + Vector2(0.0, depth)
	var query = PhysicsRayQueryParameters2D.create(foot_origin, foot_target)
	query.exclude = [self]
	query.collision_mask = WORLD_LAYER
	var hit = get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty()

func _has_wall_ahead() -> bool:
	var extents = _get_body_half_extents()
	var ahead = extents.x + WALL_CHECK_DISTANCE + probe_ahead_offset
	var wall_origin = Vector2(
		$CollisionShape2D.global_position.x,
		$CollisionShape2D.global_position.y + extents.y * 0.2
	)
	var wall_target = wall_origin + Vector2(patrol_direction * ahead, 0.0)
	var query = PhysicsRayQueryParameters2D.create(wall_origin, wall_target)
	query.exclude = [self]
	query.collision_mask = WORLD_LAYER
	var hit = get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty()

func _get_body_half_extents() -> Vector2:
	var shape_node: CollisionShape2D = $CollisionShape2D
	var shape = shape_node.shape
	if shape is RectangleShape2D:
		var rect: RectangleShape2D = shape
		var half_size = rect.size * 0.5
		return Vector2(
			half_size.x * abs(shape_node.global_scale.x),
			half_size.y * abs(shape_node.global_scale.y)
		)
	if shape is CircleShape2D:
		var circle: CircleShape2D = shape
		return Vector2(
			circle.radius * abs(shape_node.global_scale.x),
			circle.radius * abs(shape_node.global_scale.y)
		)
	# Safe fallback in case the collision shape changes type.
	return Vector2(8.0, 8.0)

func _enforce_collision_setup() -> void:
	set_collision_layer_value(1, false)
	set_collision_layer_value(2, true)
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, false)

func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = body
		state = CrabState.ATTACK

func _on_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player = null
		state = CrabState.PATROL
