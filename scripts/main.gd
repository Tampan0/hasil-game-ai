extends Node3D

@onready var player: CharacterBody3D = $Player
@onready var car: Node3D = $Car
@onready var camera: Camera3D = $Player/Camera3D
@onready var world_env: WorldEnvironment = $WorldEnvironment
@onready var hud: CanvasLayer = $HUD
@onready var minimap: Camera3D = $MinimapCamera
@onready var engine_audio: AudioStreamGenerator = $EngineAudio

var is_driving: bool = false
var car_speed: float = 0.0
var engine_pitch: float = 0.0

func _ready() -> void:
	# Setup Audio Stream Generator
	var stream = AudioStreamGenerator.new()
	stream.mix_rate = 22050
	stream.buffer_length = 0.1
	engine_audio.stream = stream
	engine_audio.play()
	
	# Setup Minimap
	minimap.projection = Camera3D.PROJECTION_ORTHOGRAPHIC
	minimap.size = 20.0
	minimap.position = Vector3(0, 50, 0)
	
	# Initial Camera Position
	camera.position = Vector3(0, 2, -5)

func _process(delta: float) -> void:
	# Update Engine Sound
	_update_engine_sound(delta)
	
	# Update Minimap Position
	if is_driving:
		minimap.position = car.global_position + Vector3(0, 50, 0)
		minimap.rotation = car.rotation
	else:
		minimap.position = player.global_position + Vector3(0, 50, 0)
		minimap.rotation = player.rotation

func _update_engine_sound(delta: float) -> void:
	var stream = engine_audio.get_stream_playback()
	if stream:
		var buffer = stream.get_buffer()
		var sample_rate = stream.get_mix_rate()
		var samples = buffer.size()
		
		# Simple procedural engine sound (sine wave with noise)
		var freq = 50.0 + (abs(car_speed) * 2.0)
		var phase = 0.0
		
		for i in samples:
			phase += (freq / sample_rate) * TAU
			var sample = sin(phase) * 0.5 + (randf() - 0.5) * 0.1
			buffer[i] = sample

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			# Check if touching interaction button area
			if event.position.x > 100 and event.position.y > 100:
				_toggle_vehicle()

func _toggle_vehicle() -> void:
	if is_driving:
		# Exit car
		is_driving = false
		player.global_position = car.global_position + Vector3(2, 0, 0)
		player.visible = true
		car.set_physics_process(true)
		camera.global_position = player.global_position + Vector3(0, 2, -5)
	else:
		# Enter car
		is_driving = true
		player.visible = false
		car.set_physics_process(true)
		camera.global_position = car.global_position + Vector3(0, 2, -5)

func _physics_process(delta: float) -> void:
	if is_driving:
		_car_physics(delta)
	else:
		_player_physics(delta)

func _car_physics(delta: float) -> void:
	# Simplified car physics for demo
	var input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var forward = car.global_transform.basis.z * -1
	var right = car.global_transform.basis.x
	
	var move_dir = forward * input.y + right * input.x
	var speed = car.velocity.length()
	
	if input.length() > 0.1:
		car.velocity += move_dir * 10.0 * delta
		car.rotate_y(-input.x * 2.0 * delta)
	else:
		car.velocity = car.velocity.move_toward(Vector3.ZERO, 5.0 * delta)
	
	car.global_position += car.velocity * delta
	car_speed = car.velocity.length()

func _player_physics(delta: float) -> void:
	var input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var forward = camera.global_transform.basis.z * -1
	var right = camera.global_transform.basis.x
	
	var move_dir = forward * input.y + right * input.x
	player.velocity = move_dir * 5.0
	player.move_and_slide()
	
	# Camera follow
	var target_pos = player.global_position + Vector3(0, 2, -5)
	camera.global_position = camera.global_position.lerp(target_pos, 5.0 * delta)
	camera.look_at(player.global_position + Vector3(0, 1, 0))