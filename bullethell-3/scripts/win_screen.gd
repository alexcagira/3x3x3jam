class_name WinScreen
extends CanvasLayer


# Called when the node enters the scene tree for the first time.
func _ready():
	visible = false

	%PlayAgainButton.pressed.connect(_on_play_again_pressed)
	%MenuButton.pressed.connect(_on_menu_pressed)


func show_win():
	visible = true
	get_tree().paused = true
	%PlayAgainButton.grab_focus()

func _on_play_again_pressed():
	get_tree().paused = false
	Fade.restart_level()

func _on_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
