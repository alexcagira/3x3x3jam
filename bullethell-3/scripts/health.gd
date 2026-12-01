class_name Health
extends Node

signal changed (current : int, maximum : int)
signal died

@export var max_health : int = 10
var current : int

# Called when the node enters the scene tree for the first time.
func _ready():
	current = max_health

func take_damage(amount : int):
	if current <= 0:
		return #Already dead
	current = max(current - amount, 0)
	changed.emit(current, max_health)
	if current == 0:
		died.emit()
