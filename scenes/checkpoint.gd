extends Area2D

@onready var sprite: ColorRect = $Sprite

var is_active: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if is_active or not body.is_in_group("player"):
		return
	is_active = true
	GameManager.set_checkpoint(global_position)
	monitoring = false
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "color", Color(0.4, 1.0, 0.4, 1.0), 0.3)
