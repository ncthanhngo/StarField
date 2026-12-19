class_name FishingDB
extends RefCounted
## How fishing grows with the Fishing level (0-10), in one place: a beginner waits long for a
## bite, has to tell the real bite ("!") from the fish only nibbling at the bait, has a short
## moment to strike, and mostly hooks the easier fish; each level shortens the wait, thins the
## nibbles, widens the strike moment and lets the harder fish bite as often as the rest.
## Used by Fishing (the cast) and ItemDB.roll_fish (which fish); the reeling game's catch bar
## grows with the level too (FishingMinigame.catch_height).

const MAX_LEVEL := 10
## Seconds before the bite, at level 0 and at MAX_LEVEL (random in the range).
const WAIT_LOW := Vector2(8.0, 16.0)
const WAIT_HIGH := Vector2(2.5, 6.0)
## The harder fish (difficulty 1) take this much longer to come to the bait.
const WAIT_HARD := 0.35
## Bait in the bag (ItemDB "moi_ra_khoi") and rain make fish come sooner.
const BAIT_WAIT := 0.75
const RAIN_WAIT := 0.85
## Seconds to strike once the "!" shows, at level 0 and at MAX_LEVEL.
const STRIKE := Vector2(0.7, 1.3)
## False bites before the real one (the bobber dips, no "!"; striking on one pulls the line
## in empty): [least, most] at level 0 and at MAX_LEVEL.
const NIBBLES_LOW := Vector2i(2, 4)
const NIBBLES_HIGH := Vector2i(0, 1)
## Fish harder than the level's reach (REACH_BASE + REACH_PER_LEVEL x level) bite this much less
## often: the legends are possible for a beginner, rarely.
const REACH_BASE := 0.35
const REACH_PER_LEVEL := 0.065
const HARD_WEIGHT := 0.25
## The rare fish (rarity 2, the legends among them) come to the bait this much less often than
## their weight says, at every level.
const RARE_WEIGHT := 0.4
## How much a long cast and the luck items (Progress.rare_fish_bonus) pull toward the rarer
## fish: their weight x (1 + reach x rarity x RARE_PULL).
const RARE_PULL := 0.5


static func _t(level: int) -> float:
	return clampf(float(level) / MAX_LEVEL, 0.0, 1.0)


## How long until `difficulty`'s fish bites, for `level`.
static func wait_time(rng: RandomNumberGenerator, level: int, difficulty: float, bait := false, rain := false) -> float:
	var r := WAIT_LOW.lerp(WAIT_HIGH, _t(level))
	var t := rng.randf_range(r.x, r.y) * (1.0 + WAIT_HARD * difficulty)
	if bait:
		t *= BAIT_WAIT
	if rain:
		t *= RAIN_WAIT
	return t


## Seconds to strike after the "!".
static func strike_window(level: int) -> float:
	return lerpf(STRIKE.x, STRIKE.y, _t(level))


## How many false bites come before the real one.
static func nibbles(rng: RandomNumberGenerator, level: int) -> int:
	var t := _t(level)
	return rng.randi_range(roundi(lerpf(NIBBLES_LOW.x, NIBBLES_HIGH.x, t)), roundi(lerpf(NIBBLES_LOW.y, NIBBLES_HIGH.y, t)))


## Times (seconds into the wait) of `count` nibbles spread over a wait of `wait` seconds,
## none in its last second (the real bite stands apart), earliest first.
static func nibble_times(rng: RandomNumberGenerator, count: int, wait: float) -> Array[float]:
	var out: Array[float] = []
	var room := wait - 1.0
	if room <= 0.6:
		return out
	for i in count:
		out.append(rng.randf_range(0.6, room))
	out.sort()
	return out


## The hardest fish that bites as often as any other at `level`.
static func reach(level: int) -> float:
	return REACH_BASE + REACH_PER_LEVEL * level


## A fish's weight in the roll at `level`.
static func weight(f: Dictionary, level: int) -> float:
	return f.weight * (HARD_WEIGHT if f.difficulty > reach(level) else 1.0) * (RARE_WEIGHT if f.get("rarity", 0) >= 2 else 1.0)


## One line for the journal: what the player's Fishing level gives now.
static func summary(level: int) -> String:
	var r := WAIT_LOW.lerp(WAIT_HIGH, _t(level))
	var t := _t(level)
	return "Cá cắn sau %d–%d giây · giật trong %s giây · rỉa mồi %d–%d lần" % [roundi(r.x), roundi(r.y),
		String.num(strike_window(level), 1).replace(".", ","), roundi(lerpf(NIBBLES_LOW.x, NIBBLES_HIGH.x, t)),
		roundi(lerpf(NIBBLES_LOW.y, NIBBLES_HIGH.y, t))]
