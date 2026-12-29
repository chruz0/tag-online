extends CharacterBody2D
class_name PlayerRunner

# Player configuration
@export_range(0, 3) var player_index: int = 0
@export var move_speed: float = 1500

@export_group("Movement")
@export var ground_acceleration: float = 6000.0
@export var air_acceleration: float = 4000.0
@export var ground_deceleration: float = 6000.0
@export var air_deceleration: float = 10000.0
@export var jump_velocity: float = -2600.0

@export_group("Jump Assistance")
@export var coyote_time: float = 0.05
@export var jump_buffer_time: float = 0.12

# Player colors, ordered by player index.
const PLAYER_COLORS: Array[String] = [
	"green",
	"purple",
	"yellow",
	"beige",
]

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var it_indicator: Polygon2D = $ITIndicator
@onready var left_foot: RayCast2D = $LeftFoot
@onready var right_foot: RayCast2D = $RightFoot

@export_group("Slope Movement")
@export var floor_snap_distance: float = 48.0
@export var slope_rotation_speed: float = 12.0
@export_range(0.0, 45.0, 1.0) var max_visual_slope_angle: float = 30.0

var sprite_base_position: Vector2

var gravity: float = ProjectSettings.get_setting(
	"physics/2d/default_gravity"
) * 5

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

var can_control: bool = true

func _ready() -> void:
	setup_animations()
	print("IT Indicator found: ", it_indicator)
	set_is_it(false)
	
	floor_snap_length = floor_snap_distance
	floor_constant_speed = true
	
	sprite_base_position = animated_sprite.position

func set_is_it(value: bool) -> void:
	it_indicator.visible = value

func setup_animations() -> void:
	var frames := SpriteFrames.new()
	var player_color := PLAYER_COLORS[player_index]

	# IDLE ANIMATION
	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)

	frames.add_frame(
		"idle",
		load("res://assets/characters/character_%s_idle.svg" % player_color)
	)

	# RUN ANIMATION
	frames.add_animation("run")
	frames.set_animation_loop("run", true)
	frames.set_animation_speed("run", 8.0)

	frames.add_frame(
		"run",
		load("res://assets/characters/character_%s_walk_a.svg" % player_color)
	)

	frames.add_frame(
		"run",
		load("res://assets/characters/character_%s_walk_b.svg" % player_color)
	)

	# JUMP ANIMATION
	frames.add_animation("jump")
	frames.set_animation_loop("jump", false)

	frames.add_frame(
		"jump",
		load("res://assets/characters/character_%s_jump.svg" % player_color)
	)

	# Assign animations to the player.
	animated_sprite.sprite_frames = frames
	animated_sprite.play("idle")

func _physics_process(delta: float) -> void:
	# Gravity continues even when player control is disabled.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Freeze horizontal movement and ignore input during countdown.
	if not can_control:
		velocity.x = 0.0
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
		move_and_slide()
		update_slope_rotation(delta)
		update_animation(0.0)
		return

	# Get player-specific input actions.
	var suffix := str(player_index + 1)

	var direction := Input.get_axis(
		"move_left_p" + suffix,
		"move_right_p" + suffix
	)

	# Update coyote time.
	if is_on_floor():
		coyote_timer = coyote_time
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)

	# Update jump input buffer.
	if Input.is_action_just_pressed("jump_p" + suffix):
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	# Jump if the input is buffered and jumping is still possible.
	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer_timer = 0.0
		coyote_timer = 0.0

	# Horizontal movement.
	if direction != 0:
		var acceleration := ground_acceleration if is_on_floor() else air_acceleration
		var target_speed := direction * move_speed

		velocity.x = move_toward(
			velocity.x,
			target_speed,
			acceleration * delta
		)
	else:
		var deceleration_rate := ground_deceleration if is_on_floor() else air_deceleration

		velocity.x = move_toward(
			velocity.x,
			0.0,
			deceleration_rate * delta
		)

	# Flip character when changing direction.
	if direction != 0:
		animated_sprite.flip_h = direction < 0

	move_and_slide()

	# Update animation after movement and collision detection.
	update_animation(direction)
	update_slope_rotation(delta)

func update_animation(direction: float) -> void:
	if not is_on_floor():
		if animated_sprite.animation != "jump":
			animated_sprite.play("jump")

	elif direction != 0:
		if animated_sprite.animation != "run":
			animated_sprite.play("run")

	else:
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")

func update_slope_rotation(delta: float) -> void:
	var target_rotation := 0.0

	# Update both ground probes to use their current positions.
	left_foot.force_raycast_update()
	right_foot.force_raycast_update()

	# Only calculate rotation when both probes detect the ground.
	if left_foot.is_colliding() and right_foot.is_colliding():
		var left_point := left_foot.get_collision_point()
		var right_point := right_foot.get_collision_point()

		# Calculate the angle of the surface beneath the player.
		var ground_direction := right_point - left_point
		var slope_angle := ground_direction.angle()

		# Only rotate when the slope is within the configured angle.
		if absf(slope_angle) <= deg_to_rad(max_visual_slope_angle):
			target_rotation = slope_angle

	var weight := 1.0 - exp(-slope_rotation_speed * delta)

	animated_sprite.rotation = lerp_angle(
		animated_sprite.rotation,
		target_rotation,
		weight
	)

	# Rotate around the player's feet rather than the sprite's center.
	animated_sprite.position = sprite_base_position.rotated(
		animated_sprite.rotation
	)
