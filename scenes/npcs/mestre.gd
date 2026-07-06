extends Area2D

## Mestre resgatavel (Fase 3 - topo do castelo). Fica visivel capturado, mas so
## vira resgatavel depois que a Rainha foge (o level chama enable_rescue).
## Ao tocar, vence a fase.

@onready var col: CollisionShape2D = $CollisionShape2D

var armed: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	col.disabled = true

## Habilitado pelo level3 depois que a Rainha Ma vai embora.
func enable_rescue() -> void:
	armed = true
	col.set_deferred("disabled", false)
	# leve "pop" de vida ao ser libertado
	var t: Tween = create_tween()
	t.tween_property(self, "scale", Vector2(1.15, 1.15), 0.15)
	t.tween_property(self, "scale", Vector2(1.0, 1.0), 0.15)

func _on_body_entered(body: Node2D) -> void:
	if armed and body.is_in_group("player"):
		GameManager.trigger_victory()
