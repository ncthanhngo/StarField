extends CanvasLayer

@onready var clock_label: Label = %ClockLabel


func _ready() -> void:
	GameTime.time_changed.connect(_on_time_changed)
	_on_time_changed(GameTime.day, GameTime.get_hour(), GameTime.get_minute())


func _on_time_changed(day: int, _hour: int, _minute: int) -> void:
	clock_label.text = "Day %d  %s" % [day, GameTime.get_time_string()]
