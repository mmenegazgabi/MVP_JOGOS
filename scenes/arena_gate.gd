extends StaticBody2D

## Portao de arena: permanece fechado ate que todos os inimigos da horda
## sejam derrotados. A horda e um no (ex.: "Horde") cujos filhos sao os
## inimigos; quando o ultimo morre (queue_free), o no fica sem filhos e o
## portao abre.

@export var horde_path: NodePath

@onready var horde: Node = get_node_or_null(horde_path)
@onready var sprite: ColorRect = $Sprite
@onready var collision: CollisionShape2D = $CollisionShape2D

var is_open: bool = false

func _ready() -> void:
	add_to_group("boss_gate")

func _process(_delta: float) -> void:
	if is_open or horde == null:
		return
	if horde.get_child_count() == 0:
		_open()

func _open() -> void:
	is_open = true
	collision.set_deferred("disabled", true)
	var tween: Tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, 0.3)
	tween.tween_callback(queue_free)
