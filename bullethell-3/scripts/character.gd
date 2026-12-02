class_name PlayerCharacter
extends Sprite2D

# Element orbs on screen. Displays on enemy that steals it too.
@export var ui_orb : TextureRect

#Played everytime the character shoots.
@export var shoot_sound : AudioStreamPlayer

@export var bullet_pool : Node
@export var shoot_rate : float = 0.1

#True while an enemy is holding the item's orb.
var lost := false
