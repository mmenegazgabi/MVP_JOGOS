extends Node2D

## Rainha Ma (Fase 3 - topo do castelo). Fica jogando projeteis (espelhos e
## macas envenenadas) mirando a personagem. NAO e derrotada por combate: quando
## a personagem alcanca o topo, o level chama flee() e ela entra no castelo e
## some. Cada projetil tira 1 de vida ao acertar.

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/projectiles/queen_projectile.tscn")
const MIRROR_TEX: Texture2D = preload("res://assets/items/mirror.png")
const APPLE_TEX: Texture2D = preload("res://assets/items/apple.png")
const THROW_INTERVAL: float = 1.4
const PROJ_SPEED: float = 190.0
const POISON_TINT: Color = Color(0.6, 1.0, 0.55)   # maca "envenenada" (esverdeada)

@onready var sprite: Sprite2D = $Sprite2D
@onready var throw_timer: Timer = $ThrowTimer
@onready var muzzle: Marker2D = $Muzzle

var player: Node2D = null
var throwing: bool = true
var toggle: bool = false
var idle_tween: Tween

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	throw_timer.wait_time = THROW_INTERVAL
	throw_timer.timeout.connect(_on_throw)
	throw_timer.start()
	_start_idle()

func _start_idle() -> void:
	idle_tween = create_tween().set_loops()
	idle_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	idle_tween.tween_property(sprite, "position:y", -4.0, 1.0)
	idle_tween.tween_property(sprite, "position:y", 0.0, 1.0)

func _on_throw() -> void:
	if not throwing:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return
	toggle = not toggle
	var proj: Area2D = PROJECTILE_SCENE.instantiate()
	var spawn: Vector2 = muzzle.global_position
	var dir: Vector2 = (player.global_position - spawn).normalized()
	proj.velocity = dir * PROJ_SPEED
	if toggle:
		# espelho: gira no ar, tamanho cheio
		proj.texture_override = MIRROR_TEX
		proj.spin = true
		proj.sprite_scale = 0.9
	else:
		# maca envenenada: reusa a arte da maca, esverdeada e menor
		proj.texture_override = APPLE_TEX
		proj.tint = POISON_TINT
		proj.sprite_scale = 0.45
	get_parent().add_child(proj)
	proj.global_position = spawn

## Chamada pelo level quando a personagem alcanca o topo: a Rainha para de
## atacar e "entra no castelo" (recolhe pra cima e some).
func flee() -> void:
	throwing = false
	throw_timer.stop()
	if idle_tween != null and idle_tween.is_valid():
		idle_tween.kill()
	var t: Tween = create_tween()
	t.set_parallel(true)
	t.tween_property(self, "position:y", position.y - 48.0, 1.2)
	t.tween_property(sprite, "modulate:a", 0.0, 1.2)
	t.set_parallel(false)
	t.tween_callback(queue_free)
