extends Node3D

@export var max_speed: float = 20.0
@export var acceleration: float = 10.0

func _physics_process(delta: float) -> void:
	# Car physics handled in main.gd for simplicity in this demo
	pass