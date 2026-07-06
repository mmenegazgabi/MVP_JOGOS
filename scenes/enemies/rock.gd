extends CharacterBody2D

## Pedra rolante (Fase 2 - mina). Mesma logica do esquilo: rola em linha reta,
## inverte ao bater em parede ou chegar na beirada, e e derrotada ao ser pisada
## (ou por ataque). Diferenca: o sprite gira para parecer que esta rolando.

const SPEED: float = 80.0
const GRAVITY: float = 980.0
const SCORE_VALUE: int = 5
const ROLL_SPEED: float = 4.0  # rad/s (visual)

@onready var sprite: Sprite2D = $Sprite2D
@onready var stomp_area: Area2D = $StompArea
@onready var body_area: Area2D = $BodyArea
@onready var edge_ray: RayCast2D = $EdgeRay

var direction: int = 1
var is_dead: bool = false

func _ready() -> void:
	stomp_area.body_entered.connect(_on_stomp)
	body_area.body_entered.connect(_on_body_hit)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	if is_on_wall() or (is_on_floor() and not edge_ray.is_colliding()):
		_flip_direction()
	velocity.x = direction * SPEED
	sprite.rotation += direction * ROLL_SPEED * delta
	move_and_slide()

func _flip_direction() -> void:
	direction *= -1
	edge_ray.position.x *= -1

func _on_stomp(body: Node2D) -> void:
	if is_dead:
		return
	if body.is_in_group("player") and body.velocity.y > 0:
		_die()
		body.velocity.y = -300

func _on_body_hit(body: Node2D) -> void:
	if is_dead:
		return
	if body.is_in_group("player"):
		body.take_damage(1)

func die_from_attack() -> void:
	_die()

func _die() -> void:
	if is_dead:
		return
	is_dead = true
	GameManager.add_score(SCORE_VALUE)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)
