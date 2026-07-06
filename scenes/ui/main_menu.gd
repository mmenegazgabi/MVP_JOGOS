extends Control

@onready var menu_panel: VBoxContainer = $CenterContainer/VBoxContainer/MenuPanel
@onready var level_panel: VBoxContainer = $CenterContainer/VBoxContainer/LevelPanel
@onready var play_button: Button = $CenterContainer/VBoxContainer/MenuPanel/PlayButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/MenuPanel/QuitButton
@onready var fase1_button: Button = $CenterContainer/VBoxContainer/LevelPanel/Fase1Button
@onready var fase2_button: Button = $CenterContainer/VBoxContainer/LevelPanel/Fase2Button
@onready var fase3_button: Button = $CenterContainer/VBoxContainer/LevelPanel/Fase3Button
@onready var back_button: Button = $CenterContainer/VBoxContainer/LevelPanel/BackButton

func _ready() -> void:
	play_button.pressed.connect(_on_play)
	quit_button.pressed.connect(_on_quit)
	fase1_button.pressed.connect(_on_play_fase1)
	fase2_button.pressed.connect(_on_play_fase2)
	fase3_button.pressed.connect(_on_play_fase3)
	back_button.pressed.connect(_on_back)
	# vindo da vitoria de uma fase, abre direto na selecao de fases
	if GameManager.show_levels_on_menu:
		GameManager.show_levels_on_menu = false
		_show_levels()
	else:
		_show_menu()

## Mostra a tela inicial (Jogar / Sair).
func _show_menu() -> void:
	menu_panel.visible = true
	level_panel.visible = false
	play_button.grab_focus()

## Mostra a selecao de fases.
func _show_levels() -> void:
	menu_panel.visible = false
	level_panel.visible = true
	fase1_button.grab_focus()

func _on_play() -> void:
	_show_levels()

func _on_back() -> void:
	_show_menu()

func _on_play_fase1() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_play_fase2() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scenes/levels/level2.tscn")

func _on_play_fase3() -> void:
	GameManager.reset()
	get_tree().change_scene_to_file("res://scenes/levels/level3.tscn")

func _on_quit() -> void:
	get_tree().quit()
