extends Node

signal match_state_changed(
	previous_state: MatchState,
	new_state: MatchState
)

signal countdown_updated(seconds_remaining: int)

signal match_finished(loser: PlayerRunner)

enum MatchState {
	WAITING,
	COUNTDOWN,
	PLAYING,
	FINISHED
}

const TEST_ARENA: PackedScene = preload(
	"res://scenes/arenas/test_arena.tscn"
)

@export_range(2, 4) var player_count: int = 2

@export_enum(
	"60 seconds:60",
	"120 seconds:120",
	"180 seconds:180"
)
var match_duration: int = 120

@export_range(1, 10, 1) var countdown_duration: int = 3

@onready var arena_container: Node2D = get_node("../ArenaContainer")

@onready var match_timer: Timer = $MatchTimer

var active_arena: Node2D = null
var arena_controller: Node = null
var teleporter_manager: Node = null
var bounce_pad: Node = null

var current_state: MatchState = MatchState.WAITING

var loser_player: PlayerRunner = null


func _ready() -> void:
	match_timer.timeout.connect(_on_match_timer_timeout)
	load_arena()
	call_deferred("begin_countdown")


func load_arena() -> void:
	var arena := TEST_ARENA.instantiate() as Node2D

	# Configure systems before adding the arena to the scene tree.
	var controller := arena.get_node("ArenaController") as Node
	controller.set("player_count", player_count)
	controller.set("players_start_controlled", false)

	var teleporter := arena.get_node("TeleporterManager")
	teleporter.set("enabled", false)

	var pad := arena.get_node("BouncePads/BouncePad")
	pad.set("enabled", false)

	arena_container.add_child(arena)

	active_arena = arena
	arena_controller = controller
	teleporter_manager = teleporter
	bounce_pad = pad


func begin_countdown() -> void:
	change_match_state(MatchState.COUNTDOWN)

	for seconds_remaining in range(countdown_duration, 0, -1):
		countdown_updated.emit(seconds_remaining)
		print("Starting in: ", seconds_remaining)

		await get_tree().create_timer(1.0).timeout

	# Countdown has finished.
	countdown_updated.emit(0)
	start_gameplay()


func start_gameplay() -> void:
	match_timer.start(float(match_duration))
	change_match_state(MatchState.PLAYING)

	# Enable player movement and tagging.
	for player in arena_controller.get_node("../Players").get_children():
		if player is PlayerRunner:
			player.can_control = true

	# Enable arena interactions.
	teleporter_manager.call("set_enabled", true)
	bounce_pad.call("set_enabled", true)

	print("Match started! Time limit: ", match_duration, " seconds.")
	print("GO!")


func change_match_state(new_state: MatchState) -> void:
	if current_state == new_state:
		return

	if not is_valid_transition(new_state):
		push_warning(
			"Invalid match state transition: %s -> %s"
			% [MatchState.keys()[current_state],
			   MatchState.keys()[new_state]]
		)
		return

	var previous_state := current_state
	current_state = new_state

	print(
		"Match state: %s -> %s"
		% [MatchState.keys()[previous_state],
		   MatchState.keys()[current_state]]
	)

	match_state_changed.emit(previous_state, current_state)


func is_valid_transition(new_state: MatchState) -> bool:
	match current_state:
		MatchState.WAITING:
			return new_state == MatchState.COUNTDOWN

		MatchState.COUNTDOWN:
			return new_state == MatchState.PLAYING

		MatchState.PLAYING:
			return new_state == MatchState.FINISHED

		MatchState.FINISHED:
			return new_state == MatchState.WAITING

	return false

func _on_match_timer_timeout() -> void:
	finish_match()

func finish_match() -> void:
	if current_state != MatchState.PLAYING:
		return

	# Identify whoever currently holds IT.
	var current_it := arena_controller.get("current_it_player") as PlayerRunner

	if current_it == null:
		push_error("Could not determine the losing player!")
		return

	# Store the losing player.
	loser_player = current_it

	# End the match.
	change_match_state(MatchState.FINISHED)

	# Stop all gameplay processing in the arena.
	active_arena.process_mode = Node.PROCESS_MODE_DISABLED

	print("MATCH OVER!")
	print("Player ", loser_player.player_index + 1, " loses!")

	match_finished.emit(loser_player)

func restart_match() -> void:
	# Remove the previous arena.
	if active_arena:
		active_arena.queue_free()
		await active_arena.tree_exited

	# Reset match data.
	match_timer.stop()
	loser_player = null
	change_match_state(MatchState.WAITING)

	# Reset the HUD.
	get_node("../CanvasLayer/MatchHUD").get_node("RoundEndPanel").hide()

	# Load a fresh arena and begin another countdown.
	load_arena()
	call_deferred("begin_countdown")
