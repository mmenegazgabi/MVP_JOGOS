extends CharacterBody2D

## "Bola" rolante da Fase 3 (Castelo). Diferente da pedra da Fase 2, ela NAO
## inverte na beirada: rola numa direcao e CAI das plataformas pras de baixo,
## descendo o castelo em direcao a quem escala. Depois de cair um trecho, volta
## pro ponto de origem (rockfall continuo). Morre pisada; da dano no toque.

const SPEED: float = 70.0
const GRAVITY: float = 980.0
const SCORE_VALUE: int = 5
const ROLL_SPEED: float = 5.0
const FALL_RESET: float = 320.0   # caiu esse tanto abaixo da origem -> reseta
# Zona de seguranca em volta da origem: a bola NUNCA reaparece se o player
# estiver aqui (senao surgiria em cima dele). Espera ele sair.
const CLEAR_X: float = 80.0
const CLEAR_Y: float = 60.0

@export var direction: int = 1

@onready var sprite: Sprite2D = $Sprite2D
@onready var stomp_area: Area2D = $StompArea
@onready var body_area: Area2D = $BodyArea

var is_dead: bool = false
var waiting: bool = false          # caiu e espera o player sair da origem
var start_position: Vector2
var player: Node2D = null

func _ready() -> void:
	start_position = position
	player = get_tree().get_first_node_in_group("player")
	stomp_area.body_entered.connect(_on_stomp)
	body_area.body_entered.connect(_on_body_hit)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if waiting:
		# parada e inofensiva ate a origem ficar livre do player
		if _origin_clear():
			_respawn()
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	# so inverte ao bater em parede; nas beiradas ela CAI (nao vira)
	if is_on_wall():
		direction *= -1
	velocity.x = direction * SPEED
	sprite.rotation += direction * ROLL_SPEED * delta
	move_and_slide()
	# desceu o suficiente -> prepara pra voltar pro topo (rockfall continuo)
	if global_position.y > start_position.y + FALL_RESET:
		_park()

## Guarda a bola (invisivel e sem dano) enquanto espera a origem liberar.
func _park() -> void:
	waiting = true
	visible = false
	velocity = Vector2.ZERO
	stomp_area.set_deferred("monitoring", false)
	body_area.set_deferred("monitoring", false)

func _origin_clear() -> bool:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return true
	return absf(player.global_position.x - start_position.x) > CLEAR_X \
		or absf(player.global_position.y - start_position.y) > CLEAR_Y

func _respawn() -> void:
	position = start_position
	velocity = Vector2.ZERO
	sprite.rotation = 0.0
	visible = true
	waiting = false
	stomp_area.set_deferred("monitoring", true)
	body_area.set_deferred("monitoring", true)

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
