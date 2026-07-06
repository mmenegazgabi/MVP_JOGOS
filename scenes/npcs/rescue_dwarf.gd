extends Area2D

## Anao resgatavel: ao encostar no player, da um feedback rapido (flutua pra
## cima e some) e desaparece. Diferente do dunga.gd, NAO vence a fase --
## serve pra "resgatar" um anao no meio do caminho (ex.: num checkpoint).

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var rescued: bool = false
var wave_tween: Tween

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_start_wave()

## Aceno procedural (1 frame): balanca o corpo em loop simulando um "oi".
func _start_wave() -> void:
	sprite.rotation = deg_to_rad(-8.0)
	wave_tween = create_tween()
	wave_tween.set_loops()
	wave_tween.set_trans(Tween.TRANS_SINE)
	wave_tween.set_ease(Tween.EASE_IN_OUT)
	wave_tween.tween_property(sprite, "rotation", deg_to_rad(8.0), 0.45)
	wave_tween.tween_property(sprite, "rotation", deg_to_rad(-8.0), 0.45)

func _on_body_entered(body: Node2D) -> void:
	if rescued or not body.is_in_group("player"):
		return
	rescued = true
	if wave_tween != null and wave_tween.is_valid():
		wave_tween.kill()
	sprite.rotation = 0.0
	collision_shape.set_deferred("disabled", true)
	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "position:y", sprite.position.y - 24.0, 0.5)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.5)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)
