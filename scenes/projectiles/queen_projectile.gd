extends Area2D

## Projetil da Rainha Ma (Fase 3): espelho ou maca envenenada. Voa em linha reta
## na velocidade dada e tira 1 de vida ao acertar a personagem. Some ao bater em
## plataforma/parede ou por tempo de vida. Propriedades sao setadas pela Rainha
## antes do add_child (mesmo padrao do projetil do player).

const LIFETIME: float = 6.0
const SPIN_SPEED: float = 6.0

@onready var sprite: Sprite2D = $Sprite2D

var velocity: Vector2 = Vector2.ZERO
var spin: bool = false
var texture_override: Texture2D = null
var tint: Color = Color.WHITE
var sprite_scale: float = 1.0

func _ready() -> void:
	if texture_override != null:
		sprite.texture = texture_override
	sprite.modulate = tint
	sprite.scale = Vector2(sprite_scale, sprite_scale)
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += velocity * delta
	if spin:
		sprite.rotation += SPIN_SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_method("take_damage"):
			body.take_damage(1)
		queue_free()
		return
	if body is StaticBody2D:
		queue_free()
