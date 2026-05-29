extends StaticBody2D

var mirrors_alive: int = 2

func _ready() -> void:
	add_to_group("boss_gate")

func on_mirror_dead() -> void:
	mirrors_alive -= 1
	if mirrors_alive <= 0:
		queue_free()
