extends CharacterBody2D

@export var max_speed : float = 100.0
@export var acceleration : float = 0.2
@export var braking : float = 0.15

var last_shoot_time : float

#Defined sprite to show at beginning of game.
@onready var muzzle = $Muzzle

#Character swap.
var characters : Array[PlayerCharacter] = []
var current : PlayerCharacter

var move_input : Vector2

const JUMP_VELOCITY = -400.0


func _physics_process(delta):
	# Movement handler
	move_input = Input.get_vector("Left","Right","Up","Down")
	
	if move_input.length() > 0:
		velocity = velocity.lerp(move_input * max_speed, acceleration)
	else:
		velocity = velocity.lerp(Vector2.ZERO, braking)
	# Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
	#	velocity.y = JUMP_VELOCITY
	move_and_slide()

func _ready():
	for child in get_children():
		if child is PlayerCharacter:
			characters.append(child)
	switch_character($SpriteAir)

func _process(delta):
	if Input.is_action_just_pressed("swap_to_air"):
		switch_character($SpriteAir)
	if Input.is_action_just_pressed("swap_to_fire"):
		switch_character($SpriteFire)
	if Input.is_action_just_pressed("swap_to_water"):
		switch_character($SpriteWater)

	current.flip_h = get_global_mouse_position().x > global_position.x

	if Input.is_action_pressed("Shoot"):
		if Time.get_unix_time_from_system() - last_shoot_time > current.shoot_rate:
			_shoot()
			

func switch_character(new_character : PlayerCharacter):
	current = new_character
	for character in characters:
		character.visible = (character == current)

#Shooting logic
func _shoot ():
	last_shoot_time = Time.get_unix_time_from_system()
	
	var bullet = current.bullet_pool.spawn()
	
	bullet.global_position = muzzle.global_position
	
	var mouse_pos = get_global_mouse_position()
	var mouse_dir = muzzle.global_position.direction_to(mouse_pos)
	
	#Need to add audio too.
	bullet.move_dir = mouse_dir
	
	
	
	
	
