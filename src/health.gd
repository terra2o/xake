extends Node
class_name Health

signal damaged(amount: int, current: int, max: int)
signal died

@export var max_health: int = 10
var current: int

func _ready() -> void:
	current = max_health

func take_damage(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	current = max(current - amount, 0)
	damaged.emit(amount, current, max_health)
	if current <= 0:
		died.emit()

func heal(amount: int) -> void:
	current = min(current + amount, max_health)

func is_dead() -> bool:
	return current <= 0
