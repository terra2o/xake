extends Area3D
class_name Ammo

## available ammo ids:
## pistol
@export var ammo_id: String = "pistol"

func _on_body_entered(body: CharacterBody3D) -> void:
	if body.is_in_group("player"):
		body.take_ammo(ammo_id)
		queue_free()
