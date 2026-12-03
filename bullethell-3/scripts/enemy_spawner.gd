extends Node

@export var blocks_layer : TileMapLayer
@export var floor_layer : TileMapLayer

@export var doorway_source : int = 4
@export var doorway_tile : Vector2i = Vector2i(5, 0)
@export var door_facing : Vector2 = Vector2(1, 0.5)

@export_group("Enemies")
@export var enemy_types : Array[PackedScene] = []

@export var weights : Array[float] = [3.0, 1.0]

@export_group("Pacing")
@export var first_spawn_delay : float = 2.0
@export var spawn_interval : float = 3.0

@export var max_alive : int = 6
@export var min_player_distance : float = 90.0

var spawn_points : Array[Vector2] = []
var next_door := 0
var alive := 0
var timer : Timer

func _ready():
	for door in blocks_layer.get_used_cells_by_id(doorway_source, doorway_tile):
		var point = _spawn_point_for(door)
		if point != null:
			spawn_points.append(point)
	if spawn_points.is_empty() or enemy_types.is_empty():
		push_warning("DoorSpawner: no doorways with floor in front of them, or no enemy types.")
		return
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_try_spawn)
	timer.start(spawn_interval)

func _try_spawn():
	if alive >= max_alive:
		return
	var player = get_tree().get_first_node_in_group("player")
	
	for attempt in spawn_points.size():
		var point = spawn_points[next_door]
		next_door = (next_door + 1) % spawn_points.size()
		if player and player.global_position.distance_to(point) < min_player_distance:
			continue
		_spawn(point)
		return

func _spawn_point_for(door : Vector2i):
	var door_position = blocks_layer.map_to_local(door)
	var best_cell = null
	var best_score := -INF
	for cell in blocks_layer.get_surrounding_cells(door):
		if floor_layer.get_cell_source_id(cell) == -1:
			continue
		if blocks_layer.get_cell_source_id(cell) != -1:
			continue
		var direction = door_position.direction_to(blocks_layer.map_to_local(cell))
		var score = direction.dot(door_facing.normalized())
		if score > best_score:
			best_score = score
			best_cell = cell
	if best_cell == null:
		return null
	return blocks_layer.to_global(blocks_layer.map_to_local(best_cell))
	
func _spawn(point : Vector2):
	var enemy : Enemy = _pick_type().instantiate()
	get_parent().add_child(enemy)
	
	enemy.global_position = point - enemy.falling.feet.position
	enemy.killed.connect(_on_enemy_killed)
	alive += 1

	enemy.modulate.a = 0.0
	enemy.create_tween().tween_property(enemy, "modulate:a", 1.0, 0.4)

func _pick_type() -> PackedScene:
	var total := 0.0
	for i in enemy_types.size():
		total += _weight(i)
	var roll = randf() * total
	for i in enemy_types.size():
		roll -= _weight(i)
		if roll < 0.0:
			return enemy_types[i]
	return enemy_types.back()

func _weight(i : int) -> float:
	return weights[i] if i < weights.size() else 1.0

func _on_enemy_killed():
	alive -= 1
