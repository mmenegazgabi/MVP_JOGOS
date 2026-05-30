extends Area2D

const SPEED: float = 400.0
const LIFETIME: float = 2.0

var direction: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die_from_attack"):
		body.die_from_attack()
		queue_free()
		return
	if body is TileMap or body is StaticBody2D:
		queue_free()
