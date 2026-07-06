extends Node

signal score_changed(new_score: int)
signal health_changed(new_health: int)
signal power_up_changed(type: int, time_left: float)
signal game_over_triggered
signal victory_triggered

enum PowerUpType { NONE, POTION, FLOWER }

const MAX_HEALTH: int = 3
const POTION_DURATION: float = 5.0
const FLOWER_DURATION: float = 15.0

var score: int = 0
var current_health: int = MAX_HEALTH
var active_power_up: PowerUpType = PowerUpType.NONE
var power_up_time_left: float = 0.0
var checkpoint_position: Vector2 = Vector2.ZERO
var has_checkpoint: bool = false
## Quando true, o menu principal abre direto na selecao de fases (usado ao
## terminar uma fase pela tela de vitoria).
var show_levels_on_menu: bool = false

func _process(delta: float) -> void:
	if active_power_up != PowerUpType.NONE:
		power_up_time_left -= delta
		power_up_changed.emit(active_power_up, power_up_time_left)
		if power_up_time_left <= 0:
			deactivate_power_up()

func add_score(amount: int) -> void:
	score += amount
	score_changed.emit(score)

func take_damage(amount: int) -> void:
	if active_power_up == PowerUpType.POTION:
		return
	if active_power_up == PowerUpType.FLOWER:
		deactivate_power_up()
	current_health -= amount
	health_changed.emit(current_health)
	if current_health <= 0:
		game_over_triggered.emit()

## Vida extra: aumenta a vida podendo ULTRAPASSAR o maximo (coracao extra).
func gain_life(amount: int = 1) -> void:
	current_health += amount
	health_changed.emit(current_health)

func activate_power_up(type: PowerUpType) -> void:
	active_power_up = type
	power_up_time_left = POTION_DURATION if type == PowerUpType.POTION else FLOWER_DURATION
	power_up_changed.emit(active_power_up, power_up_time_left)

func deactivate_power_up() -> void:
	active_power_up = PowerUpType.NONE
	power_up_time_left = 0.0
	power_up_changed.emit(PowerUpType.NONE, 0.0)

func has_flower() -> bool:
	return active_power_up == PowerUpType.FLOWER

func reset() -> void:
	score = 0
	current_health = MAX_HEALTH
	active_power_up = PowerUpType.NONE
	power_up_time_left = 0.0
	has_checkpoint = false
	checkpoint_position = Vector2.ZERO
	score_changed.emit(score)
	health_changed.emit(current_health)
	power_up_changed.emit(PowerUpType.NONE, 0.0)

func trigger_victory() -> void:
	victory_triggered.emit()

## Morte instantanea (queda / ficar pra tras no auto-scroll da Fase 3):
## zera a vida e dispara o game over, ignorando invencibilidade.
func kill() -> void:
	current_health = 0
	health_changed.emit(current_health)
	game_over_triggered.emit()

func set_checkpoint(pos: Vector2) -> void:
	checkpoint_position = pos
	has_checkpoint = true

func respawn() -> void:
	current_health = MAX_HEALTH
	active_power_up = PowerUpType.NONE
	power_up_time_left = 0.0
	health_changed.emit(current_health)
	power_up_changed.emit(PowerUpType.NONE, 0.0)
