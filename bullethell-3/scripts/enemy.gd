class_name Enemy
extends CharacterBody2D

signal killed

@export var max_speed : float = 60.0
@export var acceleration : float = 0.1
@export var keep_distance : float = 80.0
@export var attack_range : float = 300.0
@export var shoot_rate : float = 1.0
@export var bullets_per_shot : int = 1
@export var spread_angle : float = 15.0
@export var orb_height : float = 76.0
@export var bullet_pool_group : String = "enemy_bullet_pool"

# Bullet power and effects
@export_group("Element effects")
@export var knockback : float = 250.0
@export var effect_time : float = 3.0
@export var burn_damange : int = 1
@export var burn_tick_rate : float = 1.0 
#Spped while slowed 40% of normal speed
@export var slow_factor : float = 0.4

@export_group("Hit feedback")
@export var flash_time : float = 0.1

var stolen : Array[PlayerCharacter] = []

var player : Node2D
var player_hitbox : Node2D
var bullet_pool : Node
var last_shoot_time : float
var burn_until : float
var last_burn_tick : float
var slow_until : float

@onready var health : Health = $Health
@onready var sprite : AnimatedSprite2D = $Sprite2D
@onready var muzzle : Node2D = $Muzzle
@onready var falling : Falling = $Falling
@onready var burn_icon : TextureRect = $StatusIcons/BurnIcon
@onready var slow_icon : TextureRect = $StatusIcons/SlowIcon
@onready var hit_sound : AudioStreamPlayer = $HitSound

var flash_tween : Tween

func _ready():
	player = get_tree().get_first_node_in_group("player")
	player_hitbox = player.get_node("CollisionShape2D")
	bullet_pool = get_tree().get_first_node_in_group(bullet_pool_group)
	health.died.connect(_on_died)
	falling.fell.connect(_on_died)
	last_shoot_time = Time.get_unix_time_from_system()

func _physics_process(delta):
	
	if not is_instance_valid(player):
		return
	var to_player = player.global_position - global_position
	
	var speed = max_speed
	if Time.get_unix_time_from_system() < slow_until:
		speed = max_speed * slow_factor
	
	var target_velocity = Vector2.ZERO
	if to_player.length() > keep_distance:
		target_velocity = to_player.normalized() * speed
	velocity = velocity.lerp(target_velocity, acceleration)
	move_and_slide()

func _process(delta):
	_update_effects()
	if not is_instance_valid(player):
		return
	sprite.flip_h = player.global_position.x > global_position.x
	if global_position.distance_to(player.global_position) < attack_range:
		if Time.get_unix_time_from_system() - last_shoot_time > shoot_rate:
			_shoot()


func _shoot ():
	last_shoot_time = Time.get_unix_time_from_system()
	var aim = muzzle.global_position.direction_to(player_hitbox.global_position)

	for i in bullets_per_shot:
		var step = i - (bullets_per_shot - 1) / 2.0
		var bullet = bullet_pool.spawn()
		bullet.global_position = muzzle.global_position
		bullet.move_dir = aim.rotated(deg_to_rad(step * spread_angle))
		bullet.shooter = self

func hit_by_bullet(bullet):
	hit_sound.play()
	_flash()
	health.take_damage(bullet.damage)
	var now = Time.get_unix_time_from_system()
	match bullet.element:
		"Air":
			velocity += bullet.move_dir * knockback
		"Fire":
			if now >= burn_until:
				last_burn_tick = now #Burn comes one tick after
			burn_until = now + effect_time
		"Water":
			slow_until = now + effect_time

func _flash():
	if flash_tween:
		flash_tween.kill()
	sprite.modulate = Color(10, 10, 10)
	flash_tween = create_tween()
	flash_tween.tween_property(sprite, "modulate", Color.WHITE, flash_time)

func steal_orb(element : PlayerCharacter):
	stolen.append(element)
	var orb = Sprite2D.new()
	orb.texture = element.ui_orb.texture
	add_child(orb)
	
	#Starts on the player theb float above the enemy.
	orb.global_position = player.global_position
	var above_head = Vector2(0, -orb_height -18 * (stolen.size() -1))
	create_tween().tween_property(orb, "position", above_head, 0.4)

func _on_died():
	#Give back everything lost in game
	if is_instance_valid(player):
		for element in stolen:
			player.recover_element(element)
	
	var position_in_sound = hit_sound.get_playback_position()
	hit_sound.reparent(get_parent())
	hit_sound.play(position_in_sound)
	hit_sound.finished.connect(hit_sound.queue_free
	)
	killed.emit()
	queue_free()

func _update_effects():
	var now = Time.get_unix_time_from_system()
	
	#Burn one tick of damange every burn_tick_rate until burn_until
	var next_tick = last_burn_tick + burn_tick_rate
	if now >= next_tick and next_tick <= burn_until:
		last_burn_tick = next_tick
		health.take_damage(burn_damange)
	
	#Visibility toggle for icons effects next to the healthbar
	burn_icon.visible = now < burn_until
	slow_icon.visible = now < slow_until
	
