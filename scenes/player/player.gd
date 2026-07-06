extends CharacterBody2D

const SPEED: float = 200.0
const CROUCH_SPEED: float = 80.0
const GRAVITY: float = 980.0

## Forca do pulo (negativo = pra cima). E @export pra cada fase poder ajustar:
## as fases 1 e 2 usam o padrao (-400); a Fase 3 (escalada) usa um pulo maior
## pra permitir plataformas mais espacadas.
@export var jump_velocity: float = -400.0
const BODY_SCALE_Y: float = 0.6
const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/projectile.tscn")

@onready var collision_standing: CollisionShape2D = $CollisionStanding
@onready var collision_crouch: CollisionShape2D = $CollisionCrouch
@onready var sprite: Sprite2D = $Sprite2D
@onready var invul_timer: Timer = $InvulTimer
@onready var attack_hitbox: Area2D = $AttackHitbox
@onready var attack_timer: Timer = $AttackTimer

var is_crouching: bool = false
var is_invulnerable: bool = false
var is_attacking: bool = false

func _ready() -> void:
	add_to_group("player")
	invul_timer.timeout.connect(_on_invul_timeout)
	attack_timer.timeout.connect(_on_attack_finished)
	attack_hitbox.monitoring = false
	attack_hitbox.body_entered.connect(_on_attack_hit)
	GameManager.game_over_triggered.connect(_on_game_over)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	is_crouching = Input.is_action_pressed("crouch") and is_on_floor()
	_update_crouch_state()

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = jump_velocity

	var direction: float = Input.get_axis("move_left", "move_right")
	var current_speed: float = CROUCH_SPEED if is_crouching else SPEED
	if direction != 0:
		velocity.x = direction * current_speed
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)

	if Input.is_action_just_pressed("attack") and not is_attacking:
		_perform_attack()

	move_and_slide()

	if global_position.y > 600:
		GameManager.take_damage(GameManager.current_health)

	if GameManager.active_power_up == GameManager.PowerUpType.POTION:
		sprite.modulate = Color(0.7, 1.0, 0.7)
	elif not is_invulnerable:
		sprite.modulate = Color.WHITE

func _update_crouch_state() -> void:
	collision_standing.disabled = is_crouching
	collision_crouch.disabled = not is_crouching
	sprite.scale.y = BODY_SCALE_Y * (0.5 if is_crouching else 1.0)
	sprite.position.y = 12 if is_crouching else 0

func take_damage(amount: int = 1) -> void:
	if is_invulnerable:
		return
	GameManager.take_damage(amount)
	if GameManager.current_health <= 0:
		return
	is_invulnerable = true
	invul_timer.start()
	_start_blink()

func _start_blink() -> void:
	var tween: Tween = create_tween().set_loops(5)
	tween.tween_property(sprite, "modulate:a", 0.3, 0.1)
	tween.tween_property(sprite, "modulate:a", 1.0, 0.1)

func _on_invul_timeout() -> void:
	is_invulnerable = false
	sprite.modulate.a = 1.0

func _on_game_over() -> void:
	set_physics_process(false)

func _perform_attack() -> void:
	if GameManager.has_flower():
		_shoot_projectile()
		return
	is_attacking = true
	attack_hitbox.monitoring = true
	attack_hitbox.position.x = -24 if sprite.flip_h else 24
	attack_timer.start()

func _on_attack_finished() -> void:
	is_attacking = false
	attack_hitbox.monitoring = false

func _on_attack_hit(body: Node2D) -> void:
	if body.has_method("die_from_attack"):
		body.die_from_attack()

func _shoot_projectile() -> void:
	var p: Area2D = PROJECTILE_SCENE.instantiate()
	p.direction = -1 if sprite.flip_h else 1
	get_parent().add_child(p)
	p.global_position = global_position + Vector2(20 * p.direction, 0)
