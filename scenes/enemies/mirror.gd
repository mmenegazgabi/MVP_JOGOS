extends StaticBody2D

@onready var body_area: Area2D = $BodyArea
@onready var reflect_area: Area2D = $ReflectArea

func _ready() -> void:
	body_area.body_entered.connect(_on_body_hit)
	reflect_area.add_to_group("mirror")

func _on_body_hit(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
