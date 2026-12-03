class_name PlayerCharacter
extends AnimatedSprite2D

# Element orbs on screen. Displays on enemy that steals it too.
@export var ui_orb : TextureRect

@export_enum("Air", "Fire", "Water") var element : String = "Air"

#Played everytime the character shoots.
@export var shoot_sound : AudioStreamPlayer
@export var regain_sound : AudioStreamPlayer

@export var bullet_pool : Node
@export var shoot_rate : float = 0.1

#True while an enemy is holding the item's orb.
var lost := false

# The same orb without its fill, used while this character isn't the active one.
const UNLIT_ORBS = preload("res://art/healthorbunlit.png")
var lit_orb : Texture2D
var unlit_orb : AtlasTexture


func _ready():
	lit_orb = ui_orb.texture
	unlit_orb = AtlasTexture.new()
	unlit_orb.atlas = UNLIT_ORBS
	unlit_orb.region = lit_orb.region  # same spot in the unlit strip


## Lit: the full orb. Not lit: just the outline and symbol.
func show_orb_lit(lit : bool):
	if lit:
		ui_orb.texture = lit_orb
	else:
		ui_orb.texture = unlit_orb
