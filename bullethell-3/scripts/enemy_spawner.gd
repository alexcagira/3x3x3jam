extends Node

@export var blocks_layer : TileMapLayer
@export var floor_layer : TileMapLayer

@export var doorway_source : int = 4
@export var doorway_tile : Vector2i = Vector2i(5, 0)
@export var door_facing : Vector2 = Vector2(1, 0.5)

@export_group("Wave")
@export var enemy_types : Array[PackedScene] = []
@export var wave_counts : Array[int] = [14 , 6]

@export_group("Boss")
@export var boss_scene : PackedScene
@export var boss_delay : float = 2.0

@export var win_delay : float = 1.5
@export var win_screen : WinScreen


@export_group("Pacing")
@export var first_spawn_delay : float = 2.0
@export var spawn_interval : float = 3.0

@export var max_alive : int = 6
@export var min_player_distance : float = 90.0

var spawn_points : Array[Vector2] = []
var next_door := 0
var alive := 0
var wave : Array[PackedScene] = []
var boss_coming := false
var timer : Timer

func _ready():
	for door in blocks_layer.get_used_cells_by_id(doorway_source, doorway_tile):
		var point = _spawn_point_for(door)
		if point != null:
			spawn_points.append(point)
	if spawn_points.is_empty() or enemy_types.is_empty():
		push_warning("DoorSpawner: no doorways with floor in front of them, or no enemy types.")
		return
	
	for i in enemy_types.size():
		var count = wave_counts[i] if i < wave_counts.size() else 0
		
		for n in count:
			wave.append(enemy_types[i])
	wave.shuffle()
	
	for enemy in get_tree().get_nodes_in_group("enemy"):
		_track(enemy)
	
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_try_spawn)
	await get_tree().create_timer(first_spawn_delay).timeout
	_try_spawn()
	timer.start(spawn_interval)

func _try_spawn():
	if wave.is_empty():
		timer.stop()
		return
	
	if alive >= max_alive:
		return
	var player = get_tree().get_first_node_in_group("player")
	
	for attempt in spawn_points.size():
		var point = spawn_points[next_door]
		next_door = (next_door + 1) % spawn_points.size()
		if player and player.global_position.distance_to(point) < min_player_distance:
			continue
		_track(_spawn(wave.pop_front(), point))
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
	
func _spawn(scene  : PackedScene, point : Vector2) -> Enemy:
	var enemy : Enemy = scene.instantiate()
	get_parent().add_child(enemy)
	enemy.global_position = point - enemy.falling.feet.position
	
	enemy.modulate.a = 0.0
	enemy.create_tween().tween_property(enemy, "modulate:a", 1.0, 0.4)
	return enemy

func _track(enemy : Enemy):
	alive += 1
	enemy.killed.connect(_on_enemy_killed)

func _on_enemy_killed():
	alive -= 1
	
	if wave.is_empty() and alive == 0 and not boss_coming:
		_spawn_boss()

func _spawn_boss():
	boss_coming = true
	await get_tree().create_timer(boss_delay).timeout
	var boss = _spawn(boss_scene, _door_farthest_from_player())
	boss.killed.connect(_on_boss_killed)

func _door_farthest_from_player() -> Vector2:
	var player = get_tree().get_first_node_in_group("player")
	var best = spawn_points[0]
	for point in spawn_points:
		if player and point.distance_to(player.global_position) > best.distance_to(player.global_position):
			best = point
	return best

func _on_boss_killed():
	await get_tree().create_timer(win_delay).timeout
	win_screen.show_win()
	
