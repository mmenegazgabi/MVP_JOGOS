extends CharacterBody2D

const JUMP_VELOCITY: float = -300.0
const JUMP_HORIZONTAL: float = 60.0
const GRAVITY: float = 980.0
const SCORE_VALUE: int = 5
const IDLE_DURATION: float = 1.5

@onready var sprite: Sprite2D = $Sprite2D
@onready var stomp_area: Area2D = $StompArea
@onready var body_area: Area2D = $BodyArea
@onready var idle_timer: Timer = $IdleTimer

var direction: int = 1
var is_dead: bool = false
var is_jumping: bool = false

func _ready() -> void:
	stomp_area.body_entered.connect(_on_stomp)
	body_area.body_entered.connect(_on_body_hit)
	idle_timer.timeout.connect(_on_idle_timeout)
	idle_timer.start(IDLE_DURATION)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		if is_jumping:
			is_jumping = false
			velocity.x = 0
			idle_timer.start(IDLE_DURATION)
	move_and_slide()

func _on_idle_timeout() -> void:
	if is_dead or not is_on_floor():
		return
	var player: Node2D = get_tree().get_first_node_in_group("player")
	if player:
		direction = 1 if player.global_position.x > global_position.x else -1
		sprite.flip_h = direction < 0
	velocity.y = JUMP_VELOCITY
	velocity.x = direction * JUMP_HORIZONTAL
	is_jumping = true

func _on_stomp(body: Node2D) -> void:
	if is_dead or is_jumping:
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
