extends CanvasLayer

@onready var health_label: Label = $MarginContainer/HBoxContainer/HealthLabel
@onready var score_label: Label = $MarginContainer/HBoxContainer/ScoreLabel
@onready var power_up_label: Label = $MarginContainer/HBoxContainer/PowerUpLabel

func _ready() -> void:
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.power_up_changed.connect(_on_power_up_changed)
	_on_health_changed(GameManager.current_health)
	_on_score_changed(GameManager.score)

func _on_health_changed(new_health: int) -> void:
	health_label.text = "Vida: %d" % new_health

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Joias: %d" % new_score

func _on_power_up_changed(type: int, time_left: float) -> void:
	match type:
		GameManager.PowerUpType.NONE:
			power_up_label.text = ""
		GameManager.PowerUpType.POTION:
			power_up_label.text = "Pocao: %.1fs" % time_left
		GameManager.PowerUpType.FLOWER:
			power_up_label.text = "Flor: %.1fs" % time_left
