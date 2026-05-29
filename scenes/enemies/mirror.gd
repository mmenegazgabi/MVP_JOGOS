extends StaticBody2D

const MAX_HP: int = 3

@onready var body_area: Area2D = $BodyArea
@onready var reflect_area: Area2D = $ReflectArea
@onready var sprite: Sprite2D = $Sprite2D

var current_hp: int = MAX_HP
var is_dead: bool = false

func _ready() -> void:
	body_area.body_entered.connect(_on_body_hit)
	reflect_area.add_to_group("mirror")

func _on_body_hit(body: Node2D) -> void:
	if is_dead:
		return
	if body.is_in_group("player"):
		body.take_damage(1)

func take_hit() -> void:
	if is_dead:
		return
	current_hp -= 1
	_flash()
	if current_hp <= 0:
		_die()

func _flash() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate", Color(2.0, 2.0, 2.0, 1.0), 0.05)
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.15)

func _die() -> void:
	is_dead = true
	body_area.set_deferred("monitoring", false)
	reflect_area.set_deferred("monitoring", false)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.4)
	tween.tween_callback(_notify_gate)
	tween.tween_callback(queue_free)

func _notify_gate() -> void:
	get_tree().call_group("boss_gate", "on_mirror_dead")
