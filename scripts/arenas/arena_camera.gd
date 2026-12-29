extends Camera2D

@export_group("Zoom")
@export_range(0.05, 0.3, 0.05) var min_zoom: float = 0.15
@export_range(0.3, 1.0, 0.05) var max_zoom: float = 0.45

@export_group("Player Framing")
@export_range(0.05, 0.4, 0.01) var horizontal_margin_ratio: float = 0.15
@export_range(0.05, 0.4, 0.01) var vertical_margin_ratio: float = 0.15
@export var camera_offset: Vector2 = Vector2(0, -40)

@export_group("Smoothing")
@export var position_smoothing: float = 3
@export var zoom_in_speed: float = 2.5
@export var zoom_out_speed: float = 10.0

@onready var players_container: Node2D = get_node("../Players")

var camera_initialized: bool = false


func _ready() -> void:
	make_current()


func _process(delta: float) -> void:
	var players := get_tracked_players()

	if players.is_empty():
		return

	# Find the players' bounding rectangle.
	var min_position := players[0].global_position
	var max_position := players[0].global_position

	for player in players:
		var player_position := player.global_position

		min_position.x = minf(min_position.x, player_position.x)
		min_position.y = minf(min_position.y, player_position.y)

		max_position.x = maxf(max_position.x, player_position.x)
		max_position.y = maxf(max_position.y, player_position.y)

	var group_size := max_position - min_position

	# Calculate the available screen area after accounting for player margins.
	var viewport_size := get_viewport_rect().size

	var safe_viewport_size := Vector2(
		viewport_size.x * (1.0 - horizontal_margin_ratio * 2.0),
		viewport_size.y * (1.0 - vertical_margin_ratio * 2.0)
	)

	# Calculate the zoom needed to fit the entire group inside the safe area.
	var zoom_for_width := safe_viewport_size.x / maxf(group_size.x, 1.0)
	var zoom_for_height := safe_viewport_size.y / maxf(group_size.y, 1.0)

	var target_zoom := clampf(
		minf(zoom_for_width, zoom_for_height),
		min_zoom,
		max_zoom
	)

	# Initialize immediately instead of starting at the arena origin.
	if not camera_initialized:
		global_position = (min_position + max_position) / 2.0 + camera_offset
		zoom = Vector2.ONE * target_zoom
		camera_initialized = true
		return

	# Zoom out faster than we zoom in.
	var zoom_speed := zoom_in_speed

	if target_zoom < zoom.x:
		zoom_speed = zoom_out_speed

	var zoom_weight := 1.0 - exp(-zoom_speed * delta)

	var new_zoom := lerpf(
		zoom.x,
		target_zoom,
		zoom_weight
	)

	zoom = Vector2.ONE * new_zoom

	# Calculate the safe camera boundaries in world coordinates.
	var half_viewport := viewport_size / (2.0 * zoom.x)

	var safe_half_size := Vector2(
		half_viewport.x * (1.0 - horizontal_margin_ratio * 2.0),
		half_viewport.y * (1.0 - vertical_margin_ratio * 2.0)
	)

	# Determine the camera's current focus position.
	var camera_center := global_position - camera_offset

	# Calculate the minimum and maximum camera positions
	# that keep every player inside the safe area.
	var min_camera_center := max_position - safe_half_size
	var max_camera_center := min_position + safe_half_size

	# Find the closest valid camera position.
	var target_camera_center := camera_center

	# Horizontal positioning.
	if min_camera_center.x <= max_camera_center.x:
		target_camera_center.x = clampf(
			camera_center.x,
			min_camera_center.x,
			max_camera_center.x
		)
	else:
		# The players are too spread out to fit horizontally.
		target_camera_center.x = (min_position.x + max_position.x) / 2.0

	# Vertical positioning.
	if min_camera_center.y <= max_camera_center.y:
		target_camera_center.y = clampf(
			camera_center.y,
			min_camera_center.y,
			max_camera_center.y
		)
	else:
		# The players are too spread out to fit vertically.
		target_camera_center.y = (min_position.y + max_position.y) / 2.0

	# Smoothly move toward the closest valid position.
	var position_weight := 1.0 - exp(
		-position_smoothing * delta
	)

	var smoothed_center := camera_center.lerp(
		target_camera_center,
		position_weight
	)

	# Enforce the safe boundaries after smoothing.
	# This prevents the camera from lagging too far behind players.
	if min_camera_center.x <= max_camera_center.x:
		smoothed_center.x = clampf(
			smoothed_center.x,
			min_camera_center.x,
			max_camera_center.x
		)

	if min_camera_center.y <= max_camera_center.y:
		smoothed_center.y = clampf(
			smoothed_center.y,
			min_camera_center.y,
			max_camera_center.y
		)

	global_position = smoothed_center + camera_offset


func get_tracked_players() -> Array[PlayerRunner]:
	var players: Array[PlayerRunner] = []

	for child in players_container.get_children():
		if child is PlayerRunner:
			players.append(child)

	return players
