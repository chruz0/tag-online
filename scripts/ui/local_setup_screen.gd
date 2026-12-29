
extends Control

signal back_requested
signal settings_requested
signal continue_requested

signal configuration_changed(
	map_id: String,
	selected_player_count: int
)

var selected_map: String = "grass"
var player_count: int = 2

func _ready() -> void:
	# Map selection.
	$CenterContainer/VBoxContainer/ChooseMapSection/HBoxContainer/GrassWrapper/GrassMapButton.pressed.connect(
		func(): select_map("grass")
	)

	$CenterContainer/VBoxContainer/ChooseMapSection/HBoxContainer/SnowWrapper/SnowMapButton.pressed.connect(
		func(): select_map("snow")
	)

	$CenterContainer/VBoxContainer/ChooseMapSection/HBoxContainer/EgyptWrapper/EgyptMapButton.pressed.connect(
		func(): select_map("egypt")
	)

	# Player count selection.
	$CenterContainer/VBoxContainer/ChoosePlayersSection/ChoosePlayersBox/Control/HBoxContainer/TwoPlayerButton.pressed.connect(
		func(): select_player_count(2)
	)

	$CenterContainer/VBoxContainer/ChoosePlayersSection/ChoosePlayersBox/Control/HBoxContainer/ThreePlayerButton.pressed.connect(
		func(): select_player_count(3)
	)

	$CenterContainer/VBoxContainer/ChoosePlayersSection/ChoosePlayersBox/Control/HBoxContainer/FourPlayerButton.pressed.connect(
		func(): select_player_count(4)
	)

	# Bottom buttons.
	$CenterContainer/VBoxContainer/BottomButtons/Control2/BackButton.pressed.connect(
		func(): back_requested.emit()
	)

	$CenterContainer/VBoxContainer/BottomButtons/Control/GameSettingsButton.pressed.connect(
		func(): settings_requested.emit()
	)

	$CenterContainer/VBoxContainer/BottomButtons/Control3/ContinueButton.pressed.connect(
		func(): continue_requested.emit()
	)

	# Set default selections.
	$CenterContainer/VBoxContainer/ChoosePlayersSection/ChoosePlayersBox/Control/HBoxContainer/TwoPlayerButton.button_pressed = true
	$CenterContainer/VBoxContainer/ChooseMapSection/HBoxContainer/GrassWrapper/GrassMapButton.button_pressed = true

func select_map(map_id: String) -> void:
	selected_map = map_id
	emit_configuration()

func select_player_count(count: int) -> void:
	player_count = count
	emit_configuration()

func emit_configuration() -> void:
	configuration_changed.emit(selected_map, player_count)
