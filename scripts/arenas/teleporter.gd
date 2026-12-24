extends Node2D
class_name TeleporterPair

signal teleportation_finished

@export var transition_duration: float = 0.6
@export var exit_offset: Vector2 = Vector2(0, 0)

@onready var portal_a: Area2D = $PortalA
@onready var portal_b: Area2D = $PortalB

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

	player.velocity.y = 0
	player.visible = false
	player.collision_layer = 0
	tag_area.monitoring = false
	player.set_physics_process(false)

	# Brief disappearance transition.
	await get_tree().create_timer(transition_duration).timeout

	if not is_instance_valid(player):
		teleportation_finished.emit()
		return

	# Move the player above the destination portal.
	player.global_position = destination.global_position + exit_offset

	# Restore player interactions.
	player.collision_layer = original_collision_layer
	tag_area.monitoring = original_tag_monitoring
	player.visible = true
	player.set_physics_process(true)

	teleportation_finished.emit()
