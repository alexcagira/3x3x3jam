extends CharacterBody2D

@onready var player_mode : CharacterBody2D = get_parent().get_node("Player")

@export var max_speed : float = 100.0
@export var acceleration : float = 0.2
@export var braking : float = 0.15

var last_shoot_time : float

func _process(delta):
	current.flip_h = get_global_mouse_position().x > global_position.x


func _physics_process(delta):
	
		velocity = velocity.lerp(max_speed, acceleration)
	#If Enemy changes direction apply the braking effect
		velocity = velocity.lerp(Vector2.ZERO, braking)
	move_and_slide()


func _shoot ():
	last_shoot_time = Time.get_unix_time_from_system()
