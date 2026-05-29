extends StaticBody2D

const FALL_DELAY: float = 0.5
const FALL_DURATION: float = 0.6
const RESPAWN_DELAY: float = 2.0
const FALL_DISTANCE: float = 400.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var detect_area: Area2D = $DetectArea
@onready var fall_timer: Timer = $FallTimer

var original_position: Vector2
var has_triggered: bool = false

func _ready() -> void:
	original_position = position
	detect_area.body_entered.connect(_on_player_stepped)
	fall_timer.timeout.connect(_fall)

func _on_player_stepped(body: Node2D) -> void:
	if has_triggered or not body.is_in_group("player"):
		return
	has_triggered = true
	_start_shake()
	fall_timer.start(FALL_DELAY)

func _start_shake() -> void:
	var tween: Tween = create_tween().set_loops(int(FALL_DELAY / 0.1))
	tween.tween_property(sprite, "position:x", 2.0, 0.05)
	tween.tween_property(sprite, "position:x", -2.0, 0.05)

func _fall() -> void:
	collision_shape.set_deferred("disabled", true)
	var tween: Tween = create_tween()
	tween.tween_property(self, "position:y", original_position.y + FALL_DISTANCE, FALL_DURATION)
	tween.tween_interval(RESPAWN_DELAY)
	tween.tween_callback(_reset)

func _reset() -> void:
	position = original_position
	sprite.position.x = 0.0
	collision_shape.set_deferred("disabled", false)
	has_triggered = false
