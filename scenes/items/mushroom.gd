extends Area2D

## Cogumelo bioluminescente de caverna: item de cura da Fase 2 (mina).
## Mesma mecanica da maca (apple.gd) -- da +1 vida e some ao ser pego.

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_start_glow()

## Pulso bioluminescente: respira o brilho (modulate) + leve escala em loop,
## pra o cogumelo "brilhar" no escuro da mina. Dois tweens independentes,
## cada um em loop, rodando juntos.
func _start_glow() -> void:
	var glow: Tween = create_tween()
	glow.set_loops()
	glow.set_trans(Tween.TRANS_SINE)
	glow.set_ease(Tween.EASE_IN_OUT)
	glow.tween_property(sprite, "modulate", Color(1.3, 1.18, 1.12), 0.9)
	glow.tween_property(sprite, "modulate", Color(0.92, 0.82, 0.8), 0.9)

	var breathe: Tween = create_tween()
	breathe.set_loops()
	breathe.set_trans(Tween.TRANS_SINE)
	breathe.set_ease(Tween.EASE_IN_OUT)
	breathe.tween_property(sprite, "scale", Vector2(0.54, 0.54), 0.9)
	breathe.tween_property(sprite, "scale", Vector2(0.5, 0.5), 0.9)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.gain_life(1)
		queue_free()
