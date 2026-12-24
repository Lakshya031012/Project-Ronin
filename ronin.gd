
extends CharacterBody3D

@export var move_speed: float = 5.0
@export var acceleration: float = 15.0
@export var gravity: float = 20.0
@export var turn_speed: float = 12.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual


func _physics_process(delta: float) -> void:
	var input_vector: Vector2 = Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	# Camera-relative movement directions
	var camera_basis: Basis = camera_pivot.global_transform.basis

	var forward: Vector3 = -camera_basis.z
	var right: Vector3 = camera_basis.x

	forward.y = 0.0
	right.y = 0.0

	forward = forward.normalized()
	right = right.normalized()

	var direction: Vector3 = (
		right * input_vector.x
		+ forward * -input_vector.y
	).normalized()

	# Smooth movement
	velocity.x = move_toward(
		velocity.x,
		direction.x * move_speed,
		acceleration * delta
	)

	velocity.z = move_toward(
		velocity.z,
		direction.z * move_speed,
		acceleration * delta
	)

	# Rotate only the visual model
	if direction.length_squared() > 0.01:
		var target_angle: float = atan2(
			-direction.x,
			-direction.z
		)

		visual.global_rotation.y = lerp_angle(
			visual.global_rotation.y,
			target_angle,
			min(turn_speed * delta, 1.0)
		)

	# Gravity
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
