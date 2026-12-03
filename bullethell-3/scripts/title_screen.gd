extends Control

@onready var main_menu : Control = %MainMenu
@onready var story_panel : Control = %StoryPanel
@onready var how_to_play_panel : Control = %HowToPlayPanel
@onready var volume_slider : Control = %VolumeSlider

var quiet_focus := false

# Called when the node enters the scene tree for the first time.
func _ready():
	%StartButton.pressed.connect(_on_start_pressed)
	%StoryButton.pressed.connect(_on_story_pressed)
	%HowToPlayButton.pressed.connect(_on_how_to_play_pressed)
	%StoryBackButton.pressed.connect(_on_back_pressed)
	%PlayBackButton.pressed.connect(_on_back_pressed)
	volume_slider.value_changed.connect(_on_volume_changed)
	
	for button in find_children("*", "Button"):
		button.mouse_entered.connect(button.grab_focus)
		button.focus_entered.connect(_on_button_focused)
		button.pressed.connect(%ButtonPress.play)
	
	#Start the slider at the current volume
	volume_slider.value = db_to_linear(AudioServer.get_bus_volume_db(0))
	_show_only(main_menu)
	
		# Hovering an orb shows the whole screen in that element's colours.
	%WaterTexture.mouse_entered.connect(Palette.use.bind("Water"))
	%FireTexture.mouse_entered.connect(Palette.use.bind("Fire"))
	%AirTexture.mouse_entered.connect(Palette.use.bind("Air"))
	%WaterTexture.mouse_exited.connect(Palette.use.bind(Palette.DEFAULT_PALETTE))
	%FireTexture.mouse_exited.connect(Palette.use.bind(Palette.DEFAULT_PALETTE))
	%AirTexture.mouse_exited.connect(Palette.use.bind(Palette.DEFAULT_PALETTE))
	Palette.use(Palette.DEFAULT_PALETTE)

#Shows one of the three screens and hides the other two
func _show_only(screen : Control):
	main_menu.visible = (screen == main_menu)
	story_panel.visible = (screen == story_panel)
	how_to_play_panel.visible = (screen == how_to_play_panel)
	
	#The panels have their own headings, big title only shows on mennu
	%Title.visible = (screen == main_menu)
	
	quiet_focus = true
	#Highlight a button, so Enter or a gamepad works
	if screen == main_menu:
		%StartButton.grab_focus()
	elif screen == story_panel:
		%StoryBackButton.grab_focus()
	else:
		%PlayBackButton.grab_focus()
	quiet_focus = false

func on_button_focused():
	if quiet_focus or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	%ButtonHover.play()


#Start on level 1
func _on_start_pressed():
	%StartButton.disabled = true
	await %ButtonPress.finished
	get_tree().change_scene_to_file("res://scenes/level1.tscn")

func _on_story_pressed():
	_show_only(story_panel)

func _on_how_to_play_pressed():
	_show_only(how_to_play_panel)

func _on_back_pressed():
	_show_only(main_menu)

func _on_volume_changed(value : float):
	#Bus 0 - every sound in the game goes through it
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	AudioServer.set_bus_mute(0, value == 0.0)

func _on_button_focused():
	#Clicking a button also focuses it, but the click has its own sound.
	if quiet_focus or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return
	%ButtonHover.play()
