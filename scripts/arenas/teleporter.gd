extends Node2D
class_name TeleporterPair

signal teleportation_finished

@export var teleport_speed: float = 3600.0
@export var preparation_duration: float = 0
@export var teleport_alpha: float = 0.45
@export var exit_offset: Vector2 = Vector2(0, 0)

@onready var portal_a: Area2D = $PortalA
@onready var portal_b: Area2D = $PortalB
@onready var enter_sound: AudioStreamPlayer = $EnterSound
@onready var exit_sound: AudioStreamPlayer = $ExitSound

var is_busy: bool = false

func _ready() -> void:
	portal_a.body_entered.connect(
		_on_portal_body_entered.bind(portal_a, portal_b)
	)

	portal_b.body_entered.connect(
		_on_portal_body_entered.bind(portal_b, portal_a)
	)


func _on_portal_body_entered(
	body: Node2D,
	_entrance: Area2D,
	destination: Area2D
) -> void:

	if is_busy:
		return

	if not body is PlayerRunner:
		return

	is_busy = true

	teleport_player(body as PlayerRunner, destination)


func teleport_player(
	player: PlayerRunner,
	destination: Area2D
) -> void:

	# Temporarily disable the player's interactions.
	var original_collision_layer := player.collision_layer
	var tag_area: Area2D = player.get_node("TagArea")
	var original_tag_monitoring := tag_area.monitoring

	var original_modulate := player.modulate
	var original_rotation := player.global_rotation

	var destination_position := destination.global_position + exit_offset

	player.velocity = Vector2.ZERO
	player.collision_layer = 0
	tag_area.monitoring = false
	player.set_physics_process(false)

	enter_sound.play()

	# Calculate the rotation needed to face the destination.
	var direction := (
		destination_position - player.global_position
	).normalized()

	var target_rotation := direction.angle() + PI / 2

	# Ensure the player takes the shortest rotational path.
	target_rotation = player.global_rotation + angle_difference(
		player.global_rotation,
		target_rotation
	)

	# Rotate and fade the player into the teleportation state.
	var preparation_tween := create_tween()
	preparation_tween.set_parallel(true)

	preparation_tween.tween_property(
		player,
		"global_rotation",
		target_rotation,
		preparation_duration
	)

	preparation_tween.tween_property(
		player,
		"modulate:a",
		teleport_alpha,
		preparation_duration
	)

	await preparation_tween.finished

	if not is_instance_valid(player):
		teleportation_finished.emit()
		return

	# Calculate travel duration based on distance and speed.
	var distance := player.global_position.distance_to(
		destination_position
	)

	var travel_duration := distance / teleport_speed

	# Move the player toward the destination at a constant speed.
	var travel_tween := create_tween()
	travel_tween.set_trans(Tween.TRANS_LINEAR)

	travel_tween.tween_property(
		player,
		"global_position",
		destination_position,
		travel_duration
	)

	await travel_tween.finished

	if not is_instance_valid(player):
		teleportation_finished.emit()
		return

	# Restore the player's appearance and interactions.
	player.global_position = destination_position
	player.global_rotation = original_rotation
	player.modulate = original_modulate
	player.collision_layer = original_collision_layer
	tag_area.monitoring = original_tag_monitoring
	player.set_physics_process(true)

	exit_sound.play()

	visible = false

	await exit_sound.finished

	teleportation_finished.emit()
