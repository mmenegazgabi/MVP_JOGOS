extends Area2D

## Estalactite de teto: fica pendurada ate a princesa entrar na coluna logo
## abaixo (DetectArea). Ai treme um instante e despenca reta. Se a ponta
## encostar no player durante a queda, ele perde uma vida. Cai uma vez so:
## ao chegar embaixo, some.

const SHAKE_TIME: float = 0.4
const FALL_DURATION: float = 0.6
const FALL_DISTANCE: float = 315.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var detect_area: Area2D = $DetectArea

var has_triggered: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_hit)
	detect_area.body_entered.connect(_on_player_below)

func _on_player_below(body: Node2D) -> void:
	if has_triggered or not body.is_in_group("player"):
		return
	has_triggered = true
	detect_area.set_deferred("monitoring", false)
	_start_shake()

func _start_shake() -> void:
	var tween: Tween = create_tween()
	var shakes: int = int(SHAKE_TIME / 0.1)
	for i in shakes:
		tween.tween_property(sprite, "position:x", 2.0, 0.05)
		tween.tween_property(sprite, "position:x", -2.0, 0.05)
	tween.tween_callback(_fall)

func _fall() -> void:
	sprite.position.x = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(self, "position:y", position.y + FALL_DISTANCE, FALL_DURATION)
	tween.tween_callback(_land)

func _land() -> void:
	monitoring = false
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)

func _on_body_hit(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
