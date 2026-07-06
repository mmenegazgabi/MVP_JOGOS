extends CharacterBody2D

## Aranha do teto (Fase 2 - mina). Fica pendurada numa teia; quando o player
## passa por baixo dentro do alcance, ela DESPENCA na vertical. Ao tocar o chao
## (ou atingir a queda maxima) ela SOBE de volta e re-arma. Morte igual as
## outras: pisada (stomp) ou ataque; da dano no toque. A teia (Line2D) e
## desenhada do corpo ate o ponto de ancoragem no teto.

const DROP_SPEED: float = 320.0
const RETRACT_SPEED: float = 90.0
const GRAVITY: float = 980.0
const SCORE_VALUE: int = 5
const TRIGGER_X: float = 46.0    # alcance horizontal que dispara a queda
const MAX_DROP: float = 210.0    # queda maxima caso nao tenha chao logo abaixo

## Comprimento da teia enquanto pendurada (distancia ate o teto/ancora).
@export var hang_length: float = 90.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var web: Line2D = $Web
@onready var stomp_area: Area2D = $StompArea
@onready var body_area: Area2D = $BodyArea

enum State { HANG, DROP, RETRACT }

var state: int = State.HANG
var start_y: float = 0.0
var anchor_y: float = 0.0
var is_dead: bool = false
var player: Node2D = null

func _ready() -> void:
	stomp_area.body_entered.connect(_on_stomp)
	body_area.body_entered.connect(_on_body_hit)
	start_y = global_position.y
	anchor_y = start_y - hang_length
	player = get_tree().get_first_node_in_group("player")
	_update_web()

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	match state:
		State.HANG:
			velocity = Vector2.ZERO
			if _player_below_in_range():
				state = State.DROP
		State.DROP:
			velocity.y += GRAVITY * delta
			velocity.y = min(velocity.y, DROP_SPEED)
			velocity.x = 0.0
			move_and_slide()
			if is_on_floor() or (global_position.y - start_y) >= MAX_DROP:
				state = State.RETRACT
		State.RETRACT:
			velocity = Vector2(0.0, -RETRACT_SPEED)
			move_and_slide()
			if global_position.y <= start_y:
				global_position.y = start_y
				velocity = Vector2.ZERO
				state = State.HANG

	_update_web()

func _player_below_in_range() -> bool:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return false
	return absf(player.global_position.x - global_position.x) <= TRIGGER_X \
		and player.global_position.y > global_position.y

## Desenha a teia do topo do corpo (local ~y=-8) ate a ancora no teto.
func _update_web() -> void:
	var top_local: Vector2 = Vector2(0.0, -8.0)
	var anchor_local: Vector2 = Vector2(0.0, anchor_y - global_position.y)
	web.points = PackedVector2Array([anchor_local, top_local])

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
	tween.set_parallel(true)
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_property(web, "modulate:a", 0.0, 0.3)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)
