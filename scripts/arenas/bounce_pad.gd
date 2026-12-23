extends Node2D

@export var bounce_strength: float = 650.0

@onready var bounce_area: Area2D = $BounceArea


func _ready() -> void:
	bounce_area.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerRunner:
		return

	var player := body as PlayerRunner

	player.velocity.y = -bounce_strength
