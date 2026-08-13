extends Node

## How to use this:
## add the id of a UI scene,
## add the corresponding scene to the
## scenes array.
## The indexes must match!
## e.g.: pause_ui (index 0), pause_ui.tscn (index 0)
@export var ids: Array[String] = []
@export var scenes: Array[PackedScene] = []

var registry: Dictionary = {}
var active_on_top_id: String = ""

func _ready() -> void:
	registry.clear()
	for i in range(ids.size()):
		if i < scenes.size() and ids[i] != "" and scenes[i]:
			registry[ids[i]] = scenes[i]
	print("Registered IDs: ", registry.keys())

func request_show(id: String, params: Dictionary = {}) -> void:
	var entry = registry.get(id, null)
	if entry == null:
		push_warning("UiManager: unknown id '%s'" % id)
		return

	var is_on_top: bool = params.get("on_top", false)
	if is_on_top:
		if active_on_top_id != "" and active_on_top_id != id:
			request_hide(active_on_top_id)
		active_on_top_id = id

	var ui: Node
	if entry is PackedScene:
		ui = entry.instantiate()
		add_child(ui)
		registry[id] = ui
		ui.visible = true
	else:
		ui = entry

	if ui.has_method("setup"):
		ui.call("setup", params)

	ui.visible = true

func request_hide(id: String) -> void:
	var ui = registry.get(id, null)
	if ui == null or ui is PackedScene:
		return
	
	if id == active_on_top_id:
		active_on_top_id = ""

	ui.queue_free()
