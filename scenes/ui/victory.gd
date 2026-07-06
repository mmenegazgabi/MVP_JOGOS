extends CanvasLayer

@onready var score_label: Label = $CenterContainer/VBoxContainer/ScoreLabel
@onready var continue_button: Button = $CenterContainer/VBoxContainer/ContinueButton

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.victory_triggered.connect(_on_victory)
	continue_button.pressed.connect(_on_continue)

func _on_victory() -> void:
	visible = true
	score_label.text = "Joias coletadas: %d" % GameManager.score
	get_tree().paused = true

func _on_continue() -> void:
	get_tree().paused = false
	GameManager.reset()
	# ao terminar a fase, volta pra tela de selecao de fases
	GameManager.show_levels_on_menu = true
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
