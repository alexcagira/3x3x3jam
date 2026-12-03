extends CanvasLayer

@export_enum("Fade", "Slide") var style : String = "Fade"
@export var cover_time : float = 0.35
@export var uncover_time : float = 0.35

var restarting := false

@onready var black : ColorRect = $Black

func restart_level():
	if restarting:
		return
	restarting = true
	
	await _cover()
	
	get_tree().reload_current_scene()
	await get_tree().scene_changed
	await _uncover()
	
	restarting = false
	
func _cover():
	var tween = create_tween()
	if style == "Slide":
		black.color.a = 1.0
		black.position.x = -black.size.x
		
		tween.tween_property(black, "position:x", 0.0, cover_time)
	else:
		tween.tween_property(black, "color:a", 1.0, cover_time)
	await tween.finished

func _uncover():
	var tween = create_tween()
	if style == "Slide":
		tween.tween_property(black, "position:x", black.size.x, uncover_time)
	else:
		tween.tween_property(black, "color:a", 0.0, uncover_time)
	
	await tween.finished
	
	black.color.a = 0.0
	black.position.x = 0.0
