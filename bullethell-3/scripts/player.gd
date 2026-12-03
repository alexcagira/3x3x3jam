extends CharacterBody2D

@export var max_speed : float = 100.0
@export var acceleration : float = 0.2
@export var braking : float = 0.15
@export var invincible_time : float = 1.5

var invincible_until : float
var last_shoot_time : float

#Defined sprite to show at beginning of game.
@onready var muzzle = $Muzzle
@onready var falling : Falling = $Falling

#Character swap.
var characters : Array[PlayerCharacter] = []
var current : PlayerCharacter

## The direction the character faces, used to pick its animation.
var facing := "down"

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
	_update_animation()

func _ready():
	for child in get_children():
		if child is PlayerCharacter:
			characters.append(child)
	switch_character($SpriteAir)
	falling.fell.connect(_on_fell)

func _on_fell():
	falling.respawn()
	invincible_until = Time.get_unix_time_from_system() + invincible_time

func _process(delta):
	if Time.get_unix_time_from_system() < invincible_until:		modulate.a = 0.4
	else:
		modulate.a = 1.0

	if Input.is_action_just_pressed("swap_to_air"):
		switch_character($SpriteAir)
	if Input.is_action_just_pressed("swap_to_fire"):
		switch_character($SpriteFire)
	if Input.is_action_just_pressed("swap_to_water"):
		switch_character($SpriteWater)
	
	if Input.is_action_pressed("Shoot"):
		if Time.get_unix_time_from_system() - last_shoot_time > current.shoot_rate:
			_shoot()
			

func switch_character(new_character : PlayerCharacter):
	if new_character.lost:
		return # an enemy has this element
	current = new_character
	
	Palette.use(current.element)
	
	for character in characters:
		character.visible = (character == current)
		
	for character in characters:
		character.visible = (character == current)
		character.show_orb_lit(character == current)


func hit_by_bullet(bullet):
	if Time.get_unix_time_from_system() < invincible_until:
		return
	if not is_instance_valid(bullet.shooter):
		return #the enemy that fired is already dead, so can't take the orb
	invincible_until = Time.get_unix_time_from_system() + invincible_time
	
	# The active element is lost and the enemy takes it.
	current.lost = true
	current.ui_orb.visible = false
	bullet.shooter.steal_orb(current)
	
	# Switch to an element we still have, if none left, we die.
	for character in characters:
		if not character.lost:
			switch_character(character)
			return
	get_tree().reload_current_scene.call_deferred()


func recover_element(element : PlayerCharacter):
	element.lost = false
	element.ui_orb.visible = true



#Shooting logic
func _shoot ():
	last_shoot_time = Time.get_unix_time_from_system()
	
	var bullet = current.bullet_pool.spawn()
	
	if current.shoot_sound:
		current.shoot_sound.play()
	
	bullet.global_position = muzzle.global_position
	
	var mouse_pos = get_global_mouse_position()
	var mouse_dir = muzzle.global_position.direction_to(mouse_pos)
	
	#Need to add audio too.
	bullet.move_dir = mouse_dir
	
func _update_animation():
	if move_input.length() > 0:
		facing = _direction_name(move_input)
		current.play("move_" + facing)
	elif current.sprite_frames.has_animation("idle_" + facing):
		current.play("idle_" + facing)
	elif current.sprite_frames.has_animation("idle"):
		current.play("idle")
	else:
		current.animation = "move_" + facing
		current.frame = 0
		current.pause()


# Turns a movement direction into one of the six animation names
func _direction_name(direction : Vector2) -> String:
	var angle = rad_to_deg(direction.angle())
	if angle > -60 and angle < 0:
		return "up_right"
	if angle >= 0 and angle < 60:
		return "down_right"
	if angle >= 60 and angle < 120:
		return "down"
	if angle >= 120:
		return "down_left"
	if angle <= -120:
		return "up_left"
	return "up"
	
	
	
	
