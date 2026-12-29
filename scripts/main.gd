extends Node

const MAIN_MENU_SCENE: PackedScene = preload(
	"res://scenes/main/main_menu.tscn"
)

const LOCAL_SETUP_SCENE: PackedScene = preload(
	"res://scenes/ui/local_setup_screen.tscn"
)

@onready var screen_container: Control = $ScreenContainer

var current_screen: Control

func _ready() -> void:
	show_main_menu()

func show_main_menu() -> void:
	var screen := MAIN_MENU_SCENE.instantiate() as Control
	screen.local_play_requested.connect(show_local_setup)

	show_screen(screen)

func show_local_setup() -> void:
	var screen := LOCAL_SETUP_SCENE.instantiate() as Control

	screen.back_requested.connect(show_main_menu)
	screen.settings_requested.connect(show_game_settings)
	screen.continue_requested.connect(continue_to_controls)

	show_screen(screen)

func show_screen(screen: Control) -> void:
	if current_screen != null:
		current_screen.queue_free()

	current_screen = screen
	screen_container.add_child(current_screen)

func show_game_settings() -> void:
	print("Open game settings")

func continue_to_controls() -> void:
	print("Continue to controls reminder")
