extends Sprite2D

# Speed in degrees per second
@export var rotation_speed: float = 180.0

func _process(delta: float) -> void:
	rotation_degrees += rotation_speed * delta
