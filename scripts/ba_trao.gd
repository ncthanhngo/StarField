class_name BaTrao
extends RefCounted
## Hát bả trạo (MQ37): the rowing song of Lễ Cầu Ngư, practised with the village children.
## One round is BEATS strokes of the oar, SPACING[round] seconds apart; press the action button
## as each stroke reaches the line (within WINDOW seconds). PASS strokes or more pass the round;
## three rounds passed and the children are ready for the festival. The rules live here, apart
## from the panel (BaTraoPanel), so the test can play a round by the clock.

const ROUNDS := 3
const BEATS := 8
const SPACING: Array[float] = [0.9, 0.75, 0.6]
const LEAD := 1.6 # seconds from the start of a round to its first stroke
const WINDOW := 0.2
const PASS := 6
## The verse sung over each round (the cái calls, the con answer "Dô ta").
const VERSES: Array[String] = [
	"Hò ơi... Chèo ra biển cả, dô ta! Đưa Ông về làng, dô ta!",
	"Sóng xô mạn ghe, dô ta! Tay chèo chớ mỏi, dô ta!",
	"Ông về rạn sống, dô ta! Làng chài no ấm, dô ta!",
]

var round_index := 0
var hits := 0
var judged := 0 # strokes already hit or missed this round


func _init(first_round := 0) -> void:
	round_index = first_round


## When each stroke of round `r` reaches the line, in seconds from the round's start.
static func beat_times(r: int) -> Array[float]:
	var out: Array[float] = []
	for i in BEATS:
		out.append(LEAD + i * SPACING[r])
	return out


## The action button pressed `t` seconds into the round: true when it lands on the next stroke.
## A press far from it is ignored (no penalty), so mashing does not win.
func press(t: float) -> bool:
	update(t)
	if judged >= BEATS:
		return false
	var at: float = beat_times(round_index)[judged]
	if absf(t - at) <= WINDOW:
		hits += 1
		judged += 1
		return true
	return false


## Strokes that went past the line unanswered by time `t` count as misses.
func update(t: float) -> void:
	var times := beat_times(round_index)
	while judged < BEATS and t > times[judged] + WINDOW:
		judged += 1


func round_over() -> bool:
	return judged >= BEATS


func passed() -> bool:
	return hits >= PASS


## On to the next round (the same round again after a miss); returns false when none is left.
func next_round() -> bool:
	if passed():
		round_index += 1
	hits = 0
	judged = 0
	return round_index < ROUNDS


## Seconds into the round when the last stroke can no longer be hit.
func round_length() -> float:
	return beat_times(round_index)[-1] + WINDOW + 0.4
