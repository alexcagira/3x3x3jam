extends CanvasLayer
# Draws the whole game in three colours. From any script: Palette.use("Water")

# Each palette: dark, middle, light.
const PALETTES = {
	"Water": ["#33424f", "#19acd9", "#7fd2ec"],
	"Fire":  ["#4f4033", "#f66126", "#f4a98b"],
	"Air":   ["#334f38", "#19d98f", "#7eeac1"],
}
# The palette the game starts with, and goes back to on the menus.
const DEFAULT_PALETTE = "Air"

# Seconds the screen takes to blend into a new palette.
@export var blend_time : float = 0.25

@onready var screen_material : ShaderMaterial = $Screen.material
var tween : Tween


func _ready():
	# Start on the default colours straight away, without blending.
	var colors = PALETTES[DEFAULT_PALETTE]
	screen_material.set_shader_parameter("color_dark", Color(colors[0]))
	screen_material.set_shader_parameter("color_middle", Color(colors[1]))
	screen_material.set_shader_parameter("color_light", Color(colors[2]))


func use(palette_name : String):
	var colors = PALETTES[palette_name]
	if tween:
		tween.kill()
	tween = create_tween().set_parallel()
	tween.tween_property(screen_material, "shader_parameter/color_dark", Color(colors[0]), blend_time)
	tween.tween_property(screen_material, "shader_parameter/color_middle", Color(colors[1]), blend_time)
	tween.tween_property(screen_material, "shader_parameter/color_light", Color(colors[2]), blend_time)
