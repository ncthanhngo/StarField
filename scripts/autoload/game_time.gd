extends Node
## Global in-game clock. Each tick advances MINUTES_PER_TICK game minutes.
## The day ends at DAY_END_HOUR; whoever handles day_ended must call start_new_day().

signal time_changed(day: int, hour: int, minute: int)
signal day_started(day: int)
signal day_ended(day: int)

const MINUTES_PER_TICK := 10
const REAL_SECONDS_PER_TICK := 7.0
const DAY_START_HOUR := 6
const DAY_END_HOUR := 26 # 2:00 AM next day

var day := 1
var total_minutes := DAY_START_HOUR * 60
var paused := false

var _accum := 0.0


func _process(delta: float) -> void:
	if paused:
		return
	_accum += delta
	while _accum >= REAL_SECONDS_PER_TICK:
		_accum -= REAL_SECONDS_PER_TICK
		advance(MINUTES_PER_TICK)


func advance(minutes: int) -> void:
	total_minutes = mini(total_minutes + minutes, DAY_END_HOUR * 60)
	time_changed.emit(day, get_hour(), get_minute())
	if total_minutes >= DAY_END_HOUR * 60:
		paused = true
		day_ended.emit(day)


func start_new_day() -> void:
	day += 1
	total_minutes = DAY_START_HOUR * 60
	_accum = 0.0
	paused = false
	day_started.emit(day)
	time_changed.emit(day, get_hour(), get_minute())


func get_hour() -> int:
	return (total_minutes / 60) % 24


func get_minute() -> int:
	return total_minutes % 60


func get_time_string() -> String:
	return "%02d:%02d" % [get_hour(), get_minute()]


## Hours since midnight of the current day, may exceed 24 after midnight.
func get_day_hour() -> float:
	return total_minutes / 60.0


func get_phase_name() -> String:
	var h := get_day_hour()
	if h < 11.0:
		return "Sáng"
	if h < 13.0:
		return "Trưa"
	if h < 18.0:
		return "Chiều"
	if h < 22.0:
		return "Tối"
	return "Đêm"
