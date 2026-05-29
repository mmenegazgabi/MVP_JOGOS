extends Node2D

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	if GameManager.has_checkpoint:
		player.global_position = GameManager.checkpoint_position
