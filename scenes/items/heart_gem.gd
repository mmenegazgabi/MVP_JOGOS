extends Area2D

## Coracao de cristal (Fase 3 - Castelo): da +1 vida ao ser pego (pode passar do
## maximo, igual maca/cogumelo). Pulsa de leve pra chamar atencao.

const BASE_SCALE: float = 0.5   # tamanho do coracao (1.0 = arte cheia 32px)

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	sprite.scale = Vector2(BASE_SCALE, BASE_SCALE)
	_start_pulse()

func _start_pulse() -> void:
	var big: float = BASE_SCALE * 1.15
	var t: Tween = create_tween().set_loops()
	t.set_trans(Tween.TRANS_SINE)
	t.set_ease(Tween.EASE_IN_OUT)
	t.tween_property(sprite, "scale", Vector2(big, big), 0.6)
	t.tween_property(sprite, "scale", Vector2(BASE_SCALE, BASE_SCALE), 0.6)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.gain_life(1)
		queue_free()
