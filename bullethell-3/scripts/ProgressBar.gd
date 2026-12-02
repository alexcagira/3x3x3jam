extends Range

@export var health : Health

func _ready():
	max_value = health.max_health
	value = health.max_health
	health.changed.connect(_on_health_changed)
	visible = false
	
func _on_health_changed(current, maximum):
	max_value = maximum
	value = current
	visible = true
