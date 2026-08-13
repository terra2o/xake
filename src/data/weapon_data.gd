extends Resource
class_name WeaponData

@export var id: String = "pistol"
@export var display_name: String = "Pistol"
## must match the Ammo node's ammo_id to be picked up by this weapon.
@export var ammo_id: String = "pistol"
@export var fire_animation: String = "default"
@export var max_ammo: int = 12
@export var damage: int = 1
