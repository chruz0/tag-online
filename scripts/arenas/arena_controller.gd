extends Node

const PLAYER_SCENE: PackedScene = preload(
    "res://scenes/players/player_runner.tscn"
)

@export_range(2, 4) var player_count: int = 2

@export var spawn_area: Rect2 = Rect2(
	-300.0,
	-180.0,
	2000.0,
	100.0
)

@export var players_start_controlled: bool = true

@onready var players_container: Node2D = get_node("../Players")

var current_it_player: PlayerRunner = null

# Stores pairs of players that cannot tag each other again
# until they stop overlapping.
var locked_pairs: Dictionary = {}


func _ready() -> void:
	spawn_players()


func spawn_players() -> void:
	for i in range(player_count):
		var player := PLAYER_SCENE.instantiate() as PlayerRunner

		# Assign index before adding the player to the scene.
		player.player_index = i
		player.can_control = players_start_controlled

		players_container.add_child(player)

		# Random horizontal position, shared vertical position.
		var spawn_x := randf_range(
			spawn_area.position.x,
			spawn_area.end.x
		)

		var spawn_y := spawn_area.get_center().y
		var spawn_position := Vector2(spawn_x, spawn_y)

		player.global_position = players_container.to_global(
			spawn_position
		)

		# Connect this player's tag detection signals.
		var tag_area := player.get_node("TagArea") as Area2D

		tag_area.body_entered.connect(
			_on_tag_body_entered.bind(player)
		)

		tag_area.body_exited.connect(
			_on_tag_body_exited.bind(player)
		)

		# Player 1 starts as IT.
		if i == 0:
			current_it_player = player
			player.call_deferred("set_is_it", true)


func _on_tag_body_entered(
	body: Node2D,
	tagging_player: PlayerRunner
) -> void:

	# Only players can be tagged.
	if not body is PlayerRunner:
		return

	var other_player := body as PlayerRunner

	# Ignore self-detection.
	if other_player == tagging_player:
		return

	# Only the current IT player can tag someone.
	if tagging_player != current_it_player:
		return

	var pair_key := get_pair_key(tagging_player, other_player)

	# Prevent the same pair from immediately tagging each other again.
	if locked_pairs.has(pair_key):
		return

	# Lock this pair until they separate.
	locked_pairs[pair_key] = true

	# Transfer IT.
	set_it_player(other_player)


func _on_tag_body_exited(
	body: Node2D,
	tagging_player: PlayerRunner
) -> void:

	if not body is PlayerRunner:
		return

	var other_player := body as PlayerRunner

	if other_player == tagging_player:
		return

	var pair_key := get_pair_key(tagging_player, other_player)

	# They are no longer overlapping, so they can tag each other again.
	locked_pairs.erase(pair_key)


func get_pair_key(
	player_a: PlayerRunner,
	player_b: PlayerRunner
) -> String:

	var first_id := player_a.get_instance_id()
	var second_id := player_b.get_instance_id()

	# Always put the smaller ID first so the pair has one unique key.
	if first_id > second_id:
		var temporary := first_id
		first_id = second_id
		second_id = temporary

	return "%d:%d" % [first_id, second_id]


func set_it_player(new_it_player: PlayerRunner) -> void:

	if current_it_player == new_it_player:
		return

	# Remove the indicator from the previous IT player.
	if is_instance_valid(current_it_player):
		current_it_player.set_is_it(false)

	current_it_player = new_it_player

	# Give the new IT player the indicator.
	current_it_player.set_is_it(true)
