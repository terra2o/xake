extends CanvasLayer

func setup(_params: Dictionary) -> void:
	get_tree().paused = true

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_continue_pressed() -> void:
	get_tree().paused = false
	UiContainer.request_hide("pause_ui")
