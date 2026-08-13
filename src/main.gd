extends Node3D

## Level registry: level_ids[i] loads level_scenes[i]. Mirrors UiContainer's
## ids/scenes pattern. No enums, no per-level branching - add a level by
## adding a row here (or wiring up a level-select UI that calls load_level).
@export var level_ids: Array[String] = []
@export var level_scenes: Array[PackedScene] = []

## Scene instantiated per player, positioned at the level's spawn point(s).
@export var player_scene: PackedScene = preload("res://scenes/player.tscn")

signal level_loading(id: String)
signal level_loaded(id: String, level: Node)
signal level_unloaded(id: String)

@onready var level_container: Node3D = %LevelContainer
@onready var player_container: Node3D = %PlayerContainer

var current_level_id: String = ""
var current_level: Node = null

var _registry: Dictionary = {}
var _players: Dictionary = {} # peer_id (int) -> player node

func _ready() -> void:
	_registry.clear()
	for i in range(level_ids.size()):
		if i < level_scenes.size() and level_ids[i] != "" and level_scenes[i]:
			_registry[level_ids[i]] = level_scenes[i]

## True offline (default OfflineMultiplayerPeer, is_server() == true) and true
## on the server once a real peer is connected. False on remote clients.
func _is_authority() -> bool:
	return not multiplayer.has_multiplayer_peer() or multiplayer.is_server()

## Public entry point. Call directly for local/offline use. Once a real
## multiplayer peer exists, call `load_level.rpc(id)` from the server instead
## so every client loads the same level - no other code here needs to change.
@rpc("authority", "call_local", "reliable")
func load_level(id: String) -> void:
	if not _is_authority():
		return
	if not _registry.has(id):
		push_warning("Main: unknown level id '%s'" % id)
		return

	level_loading.emit(id)
	unload_level()

	var level: Node = _registry[id].instantiate()
	current_level = level
	current_level_id = id

	# Make sure at least one player exists before the level enters the tree,
	# so level content (e.g. Enemy's @onready PlayerManager lookup) never
	# sees a missing player on the very first load. Position is corrected
	# right after, once the level (and its spawn markers) are actually in
	# the tree - global_transform isn't valid to read before that.
	if _players.is_empty():
		_ensure_player(1)

	level_container.add_child(level)
	_place_players(_find_spawn_points(level))

	level_loaded.emit(id, level)

func unload_level() -> void:
	if current_level == null:
		return
	var old_id := current_level_id
	level_container.remove_child(current_level)
	current_level.queue_free()
	current_level = null
	current_level_id = ""
	level_unloaded.emit(old_id)

## Convenience for advancing through level_ids in order.
func next_level() -> void:
	var idx := level_ids.find(current_level_id)
	if idx == -1 or idx + 1 >= level_ids.size():
		return
	load_level(level_ids[idx + 1])

## Spawns the player owned by peer_id if it doesn't exist yet, or just
## repositions it if it does (players persist across level loads). peer_id
## defaults to 1, the id every peer sees itself/the server as when offline
## or unconnected. Safe to call any time, including for a peer joining
## after a level is already loaded.
func add_player(peer_id: int = 1) -> Node3D:
	if not _is_authority():
		return null
	var player := _ensure_player(peer_id)
	if current_level != null:
		var index: int = _players.keys().find(peer_id)
		_move_to_spawn(player, _find_spawn_points(current_level), index)
	return player

func remove_player(peer_id: int) -> void:
	var player: Node3D = _players.get(peer_id)
	if player == null:
		return
	_players.erase(peer_id)
	player.queue_free()

## Creates and registers the player for peer_id if needed, without
## positioning it. Positioning requires the level to already be in the
## tree (see _place_players), which isn't guaranteed at every call site.
func _ensure_player(peer_id: int) -> Node3D:
	var player: Node3D = _players.get(peer_id)
	if player == null:
		player = player_scene.instantiate()
		player.name = str(peer_id)
		player.set_multiplayer_authority(peer_id)
		player_container.add_child(player)
		_players[peer_id] = player
	return player

func _place_players(spawn_points: Array[Node3D]) -> void:
	if spawn_points.is_empty():
		push_warning("Main: level '%s' has no player_spawn points" % current_level_id)
		return
	var i := 0
	for peer_id in _players:
		_move_to_spawn(_players[peer_id], spawn_points, i)
		i += 1

func _move_to_spawn(player: Node3D, spawn_points: Array[Node3D], index: int) -> void:
	if spawn_points.is_empty():
		return
	player.global_transform = spawn_points[index % spawn_points.size()].global_transform

func _find_spawn_points(level: Node) -> Array[Node3D]:
	var points: Array[Node3D] = []
	for node in level.find_children("*", "Node3D", true, false):
		if node.is_in_group("player_spawn"):
			points.append(node)
	return points

