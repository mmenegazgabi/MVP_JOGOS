extends Node2D

@export var camera_limit_right: int = 14600

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	var camera: Camera2D = player.get_node_or_null("Camera2D")
	if camera and camera_limit_right > 0:
		camera.limit_right = camera_limit_right
	if GameManager.has_checkpoint:
		player.global_position = GameManager.checkpoint_position
