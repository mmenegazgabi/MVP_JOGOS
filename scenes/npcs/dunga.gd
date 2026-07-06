extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_start_wave()

## Aceno procedural: como so temos 1 frame do sprite, simula um "oi" alegre
## balancando o corpo de um lado pro outro em loop.
func _start_wave() -> void:
	sprite.rotation = deg_to_rad(-8.0)
	var tween: Tween = create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sprite, "rotation", deg_to_rad(8.0), 0.45)
	tween.tween_property(sprite, "rotation", deg_to_rad(-8.0), 0.45)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.trigger_victory()
