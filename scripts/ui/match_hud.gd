
extends Control

@onready var countdown_label: Label = $CountdownLabel
@onready var timer_label: Label = $TimerLabel
@onready var round_end_panel: PanelContainer = $RoundEndPanel
@onready var result_label: Label = $RoundEndPanel/VBoxContainer/ResultLabel
@onready var rematch_button: Button = $RoundEndPanel/VBoxContainer/RematchButton

var game_manager: Node


func _ready() -> void:
	game_manager = get_node("../../GameManager")
	
	game_manager.countdown_updated.connect(
		_on_countdown_updated
	)
	
	game_manager.match_state_changed.connect(
		_on_match_state_changed
	)
	
	game_manager.match_finished.connect(
		_on_match_finished
	)
	
	rematch_button.pressed.connect(
		_on_rematch_pressed
	)
	
	timer_label.text = format_time(
		game_manager.match_duration
	)

	countdown_label.hide()


func _on_countdown_updated(seconds_remaining: int) -> void:
	if seconds_remaining > 0:
		countdown_label.text = str(seconds_remaining)
		countdown_label.show()
	else:
		countdown_label.text = "GO!"
		countdown_label.show()

		await get_tree().create_timer(0.8).timeout

		countdown_label.hide()


func _on_match_state_changed(previous_state: int, new_state: int) -> void:
	if new_state == game_manager.MatchState.PLAYING:
		timer_label.show()

	elif new_state == game_manager.MatchState.FINISHED:
		timer_label.text = "00:00"


func _process(_delta: float) -> void:
	if game_manager.current_state != game_manager.MatchState.PLAYING:
		return

	timer_label.text = format_time(
		ceili(game_manager.match_timer.time_left)
	)


func format_time(seconds: int) -> String:
	var minutes := seconds / 60
	var remaining_seconds := seconds % 60

	return "%02d:%02d" % [minutes, remaining_seconds]

func _on_match_finished(loser: PlayerRunner) -> void:
	# Keep 00:00 visible before showing the results.
	timer_label.text = "00:00"

	await get_tree().create_timer(0.8).timeout

	result_label.text = "PLAYER %d LOSES!" % (loser.player_index + 1)

	round_end_panel.show()

func _on_rematch_pressed() -> void:
	game_manager.restart_match()
