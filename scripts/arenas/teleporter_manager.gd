extends Node

const TELEPORTER_SCENE: PackedScene = preload(
    "res://scenes/arenas/teleporter.tscn"
)

@export var teleporter_locations: Array[Node2D] = []

@export_enum("Fixed", "Random")
var spawn_mode: String = "Random"

@export_range(0, 20, 1)
var fixed_location_index: int = 0

@export_range(1.0, 60.0, 0.5)
var respawn_cooldown: float = 8.0

@export var enabled: bool = true

var active_teleporter: TeleporterPair = null
var is_cooling_down: bool = false


func _ready() -> void:
	if enabled:
		spawn_teleporter()


func spawn_teleporter() -> void:
	if active_teleporter != null:
		return

	if teleporter_locations.is_empty():
		push_warning("No teleporter locations configured.")
		return

	var location_index := 0

	if spawn_mode == "Random":
		location_index = randi_range(
			0,
			teleporter_locations.size() - 1
		)
	else:
		location_index = clampi(
			fixed_location_index,
			0,
			teleporter_locations.size() - 1
		)

	var selected_location := teleporter_locations[location_index]

	var portal_a_marker := selected_location.get_node("PortalA") as Marker2D
	var portal_b_marker := selected_location.get_node("PortalB") as Marker2D

	var teleporter := TELEPORTER_SCENE.instantiate() as TeleporterPair

	add_child(teleporter)

	teleporter.portal_a.global_position = portal_a_marker.global_position
	teleporter.portal_b.global_position = portal_b_marker.global_position

	active_teleporter = teleporter

	teleporter.teleportation_finished.connect(
		_on_teleportation_finished
	)


func _on_teleportation_finished() -> void:
	if is_instance_valid(active_teleporter):
		active_teleporter.queue_free()

	active_teleporter = null

	start_respawn_cooldown()


func start_respawn_cooldown() -> void:
	if is_cooling_down:
		return

	is_cooling_down = true

	await get_tree().create_timer(respawn_cooldown).timeout

	is_cooling_down = false

	spawn_teleporter()

func set_enabled(value: bool) -> void:
	enabled = value

	if enabled and active_teleporter == null and not is_cooling_down:
		spawn_teleporter()
