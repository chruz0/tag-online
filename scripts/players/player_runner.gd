extends CharacterBody2D
class_name PlayerRunner

# Player configuration
@export_range(0, 3) var player_index: int = 0
@export var move_speed: float = 250.0
@export var jump_velocity: float = -400.0

# Player colors, ordered by player index.
const PLAYER_COLORS: Array[String] = [
	"green",
	"purple",
	"yellow",
	"beige",
]

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var it_indicator: Polygon2D = $ITIndicator

var gravity: float = ProjectSettings.get_setting(
	"physics/2d/default_gravity"
)

var can_control: bool = true

func _ready() -> void:
	setup_animations()
	print("IT Indicator found: ", it_indicator)
	set_is_it(false)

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
		move_and_slide()
		update_animation(0.0)
		return

	# Get player-specific input actions.
	var suffix := str(player_index + 1)

	var direction := Input.get_axis(
		"move_left_p" + suffix,
		"move_right_p" + suffix
	)

	# Jump.
	if Input.is_action_just_pressed("jump_p" + suffix) and is_on_floor():
		velocity.y = jump_velocity

	# Horizontal movement.
	velocity.x = direction * move_speed

	# Flip character when changing direction.
	if direction != 0:
		animated_sprite.flip_h = direction < 0

	move_and_slide()

	# Update animation after movement and collision detection.
	update_animation(direction)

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
