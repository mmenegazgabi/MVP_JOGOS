extends CanvasLayer

@onready var message_label: Label = $CenterContainer/VBoxContainer/MessageLabel
@onready var retry_button: Button = $CenterContainer/VBoxContainer/RetryButton

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.game_over_triggered.connect(_on_game_over)
	retry_button.pressed.connect(_on_retry)

func _on_game_over() -> void:
	visible = true
	message_label.text = "Joias coletadas: %d" % GameManager.score
	get_tree().paused = true

func _on_retry() -> void:
	get_tree().paused = false
	if GameManager.has_checkpoint:
		GameManager.respawn()
	else:
		GameManager.reset()
	get_tree().reload_current_scene()
