extends CharacterBody3D

@export var movement_data: MovementData

const SENSITIVITY = 0.01

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var gun: Weapon = %Gun
@onready var target: RayCast3D = %Target

const BOB_FREQ = 2.0
const BOB_AMP = 0.08
var t_bob = 0.0

func _ready() -> void:
	PlayerManager.set_player(self)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func check_target() -> void:
	var shot_target = target.get_collider()
	if shot_target is Enemy:
		shot_target.take_damage(gun.data.damage)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera.rotate_x(-event.relative.y * SENSITIVITY)
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-40), deg_to_rad(60))
	if event is InputEventMouseButton:
		if gun.fire():
			check_target()

func _physics_process(delta: float) -> void:
	var wish_input := Input.get_vector("left", "right", "forward", "backward")
	var wish_dir := (head.transform.basis * Vector3(wish_input.x, 0, wish_input.y)).normalized()
	var wish_speed := movement_data.max_speed if wish_dir else 0.0

	if is_on_floor():
		if Input.is_action_pressed("jump"):
			velocity.y = movement_data.jump_velocity
			accelerate(wish_dir, wish_speed, movement_data.ground_accel, delta)
		else:
			apply_friction(delta)
			accelerate(wish_dir, wish_speed, movement_data.ground_accel, delta)
	else:
		velocity += get_gravity() * delta
		air_accelerate(wish_dir, wish_speed, delta)

	t_bob += delta * velocity.length() * float(is_on_floor())
	camera.transform.origin = head_bob(t_bob)

	move_and_slide()

func apply_friction(delta: float) -> void:
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed < 0.0001:
		return
	var control := maxf(speed, movement_data.stop_speed)
	var drop := control * movement_data.ground_friction * delta
	var new_speed := maxf(speed - drop, 0.0)
	if new_speed == speed:
		return
	var scale := new_speed / speed
	velocity.x *= scale
	velocity.z *= scale

func accelerate(wish_dir: Vector3, wish_speed: float, accel: float, delta: float) -> void:
	var current_speed := velocity.dot(wish_dir)
	var add_speed := wish_speed - current_speed
	if add_speed <= 0.0:
		return
	var accel_speed := minf(accel * wish_speed * delta, add_speed)
	velocity += accel_speed * wish_dir

func air_accelerate(wish_dir: Vector3, wish_speed: float, delta: float) -> void:
	var capped_wish_speed := minf(wish_speed, movement_data.air_cap)
	var current_speed := velocity.dot(wish_dir)
	var add_speed := capped_wish_speed - current_speed
	if add_speed <= 0.0:
		return
	var accel_speed := minf(movement_data.air_accel * wish_speed * delta, add_speed)
	velocity += accel_speed * wish_dir

func head_bob(time):
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_FREQ) * BOB_AMP
	return pos

func take_ammo(ammo_id: String) -> void:
	gun.take_ammo(ammo_id)
