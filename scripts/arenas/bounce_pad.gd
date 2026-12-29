extends Node2D

@export var bounce_strength: float = 5000.0

@export var enabled: bool = true

@onready var bounce_area: Area2D = $BounceArea

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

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
	audio_stream_player.play()
	animated_sprite_2d.play("bounce")
