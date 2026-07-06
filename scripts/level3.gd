extends Node2D

@export var scroll_speed: float = 32.0       # px/s que a camera sobe
@export var camera_x: float = 320.0          # centro horizontal do castelo
@export var camera_start_y: float = -140.0   # enquadra a base no inicio
@export var camera_top_y: float = -2532.0    # onde o scroll trava (topo/boss)
@export var kill_margin: float = 60.0        # folga abaixo da tela antes de morrer
@export var x_min: float = 16.0              # limite esquerdo (cair = morte)
@export var x_max: float = 624.0             # limite direito

const VIEW_HALF_H: float = 180.0             # metade da altura da viewport (360)

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Camera2D
@onready var rainha: Node2D = $Level/Top/Rainha
@onready var mestre: Area2D = $Level/Top/Mestre
@onready var top_trigger: Area2D = $Level/Top/TopTrigger

var scrolling: bool = true
var reached_top: bool = false
var dead: bool = false

func _ready() -> void:
	
	var pcam: Camera2D = player.get_node_or_null("Camera2D")
	if pcam != null:
		pcam.enabled = false
		pcam.queue_free()
	camera.position_smoothing_enabled = false

	
	var cam_offset: float = camera_start_y - player.global_position.y
	var start_y: float = camera_start_y

	if GameManager.has_checkpoint:
		player.global_position = GameManager.checkpoint_position
		start_y = GameManager.checkpoint_position.y + cam_offset
	camera.global_position = Vector2(camera_x, start_y)
	camera.make_current()

	top_trigger.body_entered.connect(_on_top_reached)
	GameManager.game_over_triggered.connect(_on_game_over)

func _physics_process(delta: float) -> void:
	if dead:
		return

	# auto-scroll pra cima ate travar no topo
	if scrolling:
		camera.global_position.y -= scroll_speed * delta
		if camera.global_position.y <= camera_top_y:
			camera.global_position.y = camera_top_y
			scrolling = false
	camera.global_position.x = camera_x

	# morte: ficou pra tras (abaixo da tela) ou caiu pelas laterais
	var bottom_edge: float = camera.global_position.y + VIEW_HALF_H + kill_margin
	if player.global_position.y > bottom_edge:
		_kill()
	elif player.global_position.x < x_min or player.global_position.x > x_max:
		_kill()

func _kill() -> void:
	if dead:
		return
	dead = true
	GameManager.kill()

func _on_game_over() -> void:
	dead = true

func _on_top_reached(body: Node2D) -> void:
	if reached_top or not body.is_in_group("player"):
		return
	reached_top = true
	if rainha != null and rainha.has_method("flee"):
		rainha.flee()
	await get_tree().create_timer(1.6).timeout
	if mestre != null and mestre.has_method("enable_rescue"):
		mestre.enable_rescue()
