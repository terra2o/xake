extends AnimatedSprite2D
class_name Weapon

@export var data: WeaponData
var ammo: int = 0

func _ready() -> void:
	if data:
		ammo = data.max_ammo

func can_fire() -> bool:
	return data != null and ammo > 0

func fire() -> bool:
	if not can_fire():
		return false
	ammo -= 1
	play(data.fire_animation)
	return true

## Called when the player picks up ammo. Refills to max if the ammo
## matches this weapon's ammo_id. Returns whether it was accepted.
func take_ammo(ammo_id: String) -> bool:
	if data == null or ammo_id != data.ammo_id:
		return false
	ammo = data.max_ammo
	return true
