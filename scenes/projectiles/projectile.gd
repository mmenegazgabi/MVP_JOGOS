extends Area2D

const SPEED: float = 400.0
const LIFETIME: float = 2.0

var direction: int = 1
var damage_source: String = "player"

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and damage_source == "mirror":
		body.take_damage(1)
		queue_free()
		return
	if body.has_method("die_from_attack") and damage_source == "player":
		body.die_from_attack()
		queue_free()
		return
	if body is TileMap or body is StaticBody2D:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("mirror"):
		return
	if damage_source == "player":
		direction *= -1
		damage_source = "mirror"
	elif damage_source == "mirror":
		var mirror: Node = area.get_parent()
		if mirror.has_method("take_hit"):
			mirror.take_hit()
		queue_free()
