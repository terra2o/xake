extends Node

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		UiContainer.request_show("pause_ui")
