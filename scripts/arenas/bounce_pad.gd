extends Node2D

@export var bounce_strength: float = 650.0

@export var enabled: bool = true

@onready var bounce_area: Area2D = $BounceArea


func _ready() -> void:
	bounce_area.body_entered.connect(_on_body_entered)
	bounce_area.monitoring = enabled


func set_enabled(value: bool) -> void:
	enabled = value
	bounce_area.monitoring = value


func _on_body_entered(body: Node2D) -> void:
	if not enabled:
		return
	
	if not body is PlayerRunner:
		return

	var player := body as PlayerRunner

	player.velocity.y = -bounce_strength
