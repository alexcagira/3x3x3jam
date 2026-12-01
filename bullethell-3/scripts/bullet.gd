extends Area2D

@export var speed : float = 200.0
@export var owner_group : String
@onready var destroy_timer : Timer = $DestroyTimer

var move_dir : Vector2

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	translate(move_dir * speed * delta)
	
	rotation = move_dir.angle()

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

# When in contact with an enemy.
func _on_body_entered(body):
	pass

#When no enemy is hit.
func _on_destroy_timer_timeout():
	visible = false

func _on_visibility_changed():
	if visible == true and destroy_timer:
		destroy_timer.start()
