extends Area2D

@export var speed : float = 200.0
@export var owner_group : String
@export var damage : int = 1
@export_enum("None", "Air", "Fire", "Water") var element : String = "None"
@onready var sprite : Sprite2D = $Sprite

@onready var destroy_timer : Timer = $DestroyTimer

var move_dir : Vector2
var shooter : Node

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	translate(move_dir * speed * delta)
	
	rotation = move_dir.angle()

# Called when the node enters the scene tree for the first time.
func _ready():
	_pick_random_look()

# When in contact with an enemy.
func _on_body_entered(body):
	if body.is_in_group(owner_group):
		return #Don't hit whoever fired it
	if body.has_method("hit_by_bullet"):
		body.hit_by_bullet(self)
	visible = false

#When no enemy is hit.
func _on_destroy_timer_timeout():
	visible = false

func _on_visibility_changed():
	set_process(visible)
	set_deferred("monitoring", visible)
	if visible == true and destroy_timer:
		destroy_timer.start()
		_pick_random_look()
		

func _pick_random_look():
	sprite.frame = randi() % (sprite.hframes * sprite.vframes)
