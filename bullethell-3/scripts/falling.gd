class_name Falling
extends Node

signal fell

#The body collision shape, position counts as the feet.
@export var feet : CollisionShape2D
@export var fall_time : float = 0.5

var is_falling := false
var last_safe_position : Vector2

@onready var body : CharacterBody2D = get_parent()
@onready var floor_layer : TileMapLayer = get_tree().get_first_node_in_group("floor")

# Called when the node enters the scene tree for the first time.
func _ready():
	last_safe_position = body.global_position

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	if is_falling:
		return
	var foot = feet.global_position
	if not is_floor_at(foot):
		_fall()
	elif is_floor_at(foot + Vector2(12, 0)) and is_floor_at(foot + Vector2(-12, 0)) \
		and is_floor_at(foot + Vector2(0, 6)) and is_floor_at(foot + Vector2(0, -6)):
			#Only remember spots a little away from the edge.
			last_safe_position = body.global_position

func is_floor_at(point : Vector2) -> bool:
	var cell = floor_layer.local_to_map(floor_layer.to_local(point))
	return floor_layer.get_cell_source_id(cell) != -1

func _fall():
	is_falling = true
	#Stop the body movinh, shooting and being hit while falling
	body.set_physics_process(false)
	body.set_process(false)
	body.velocity = Vector2.ZERO
	feet.set_deferred("disabled", true)
	
	#Floor below us on screen so player so draw behind the tiles and let the floor hide the fall.
	if is_floor_at(feet.global_position + Vector2(0, 24)):
		body.z_index = -1

	var tween = create_tween().set_parallel()
	tween.tween_property(body, "position:y", body.position.y + 48, fall_time) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(body, "modulate:a", 0.0, fall_time)
	await tween.finished
	fell.emit()

func respawn():
	body.global_position = last_safe_position
	body.modulate.a = 1.0
	body.z_index = 0
	feet.set_deferred("disabled", false)
	body.set_physics_process(true)
	body.set_process(true)
	is_falling = false
