extends Area2D

const SCORE_VALUE: int = 10

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.activate_power_up(GameManager.PowerUpType.FLOWER)
		GameManager.add_score(SCORE_VALUE)
		queue_free()
