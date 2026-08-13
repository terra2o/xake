extends CharacterBody3D
class_name Enemy

@export var data: EnemyData

@onready var player = PlayerManager.get_player()
@onready var head = %Head
@onready var health: Health = $Health

func _ready() -> void:
	if data:
		health.max_health = data.max_health
	health.current = health.max_health
	health.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var speed = data.speed if data else 4.0
	look_at(player.global_position)
	position = position.move_toward(player.position, delta * speed)

func take_damage(amount: int) -> void:
	health.take_damage(amount)

func _on_died() -> void:
	queue_free()

## kept for callers that just want an instant kill (e.g. environment hazards).
func kill() -> void:
	take_damage(health.max_health)
