extends Node
## Global in-game clock. Each tick advances MINUTES_PER_TICK game minutes.
## The day ends at DAY_END_HOUR; whoever handles day_ended must call start_new_day().

signal time_changed(day: int, hour: int, minute: int)
signal day_started(day: int)
signal day_ended(day: int)

const MINUTES_PER_TICK := 10
## 13 real seconds a tick: a full day (6:00 to 2:00) lasts 26 minutes, so the three years to the
## ending take 100+ real hours for a player who goes to bed around 20:00.
const REAL_SECONDS_PER_TICK := 13.0
const DAY_START_HOUR := 6
const DAY_END_HOUR := 26 # 2:00 AM next day
const DAYS_PER_SEASON := 28
const SEASONS: Array[String] = ["spring", "summer", "fall", "winter"]
const SEASON_NAMES := {"spring": "Xuân", "summer": "Hạ", "fall": "Thu", "winter": "Đông"}
## Chance of a wet day by season (snow in winter, rain otherwise).
const WEATHER_CHANCE := {"spring": 0.2, "summer": 0.12, "fall": 0.25, "winter": 0.35}
const WEATHER_NAMES := {"sunny": "Nắng", "rain": "Mưa", "snow": "Tuyết"}

var day := 1
var total_minutes := DAY_START_HOUR * 60
var paused := false
## Today's weather: "sunny", "rain" or "snow" (weather_for(day)).
var weather := "sunny"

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
	weather = weather_for(day)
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
## Weather is fixed per day (seeded by the day number): no state to save, same in tests.
## The first day and festival days are always fine.
func weather_for(d: int) -> String:
	if d == 1 or not TownDB.festival(d).is_empty():
		return "sunny"
	if d in StoryDB.STORM_DAYS: # the storm of year 2 (story MQ27)
		return "rain"
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(d * 7919 + 17)
	if rng.randf() < WEATHER_CHANCE[season(d)]:
		return "snow" if season(d) == "winter" else "rain"
	return "sunny"


func weather_name() -> String:
	return WEATHER_NAMES[weather]


## Season of `for_day` (default: today), e.g. "spring".
func season(for_day := -1) -> String:
	var d := day if for_day < 0 else for_day
	return SEASONS[((d - 1) / DAYS_PER_SEASON) % SEASONS.size()]


func season_name(id := "") -> String:
	return SEASON_NAMES[season() if id == "" else id]


func day_of_season() -> int:
	return (day - 1) % DAYS_PER_SEASON + 1


func year() -> int:
	return (day - 1) / (DAYS_PER_SEASON * SEASONS.size()) + 1


## "Xuân 5, năm 1"
func date_text() -> String:
	return "%s %d, năm %d" % [season_name(), day_of_season(), year()]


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
