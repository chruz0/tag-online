extends Control

signal create_lobby_requested
signal join_lobby_requested
signal local_play_requested
signal settings_requested


func _ready() -> void:
	$MenuContainer/VBoxContainer/MenuButtons/CreateLobbyButton.pressed.connect(
		func(): create_lobby_requested.emit()
	)

	$MenuContainer/VBoxContainer/MenuButtons/JoinLobbyButton.pressed.connect(
		func(): join_lobby_requested.emit()
	)

	$MenuContainer/VBoxContainer/MenuButtons/LocalPlayButton.pressed.connect(
		func(): local_play_requested.emit()
	)

	$MenuContainer/VBoxContainer/MenuButtons/SettingsButton.pressed.connect(
		func(): settings_requested.emit()
	)
