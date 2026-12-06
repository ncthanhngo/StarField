extends Node
## Sound effects and ambience, all synthesized in code (see scripts/audio/sound_bank.gd).
## Every play gets a small random pitch so repeated sounds don't feel mechanical.

const POOL := 16
const DEFAULT_PITCH_JITTER := 0.08
## Melodies keep their key.
const NO_JITTER := ["catch", "new_day", "coin"]
## Footsteps: a few takes of each, picked at random; never cut another sound short.
const STEP_TAKES := 4
const STEP_JITTER := 0.04

var _bank := SoundBank.new()
var _streams: Dictionary = {} # name -> [[AudioStreamWAV, ...takes], volume_db]
var _players: Array[AudioStreamPlayer] = []
var _rng := RandomNumberGenerator.new()
var _ambient: Dictionary = {} # kind -> AudioStreamPlayer


func _ready() -> void:
	_rng.randomize()
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_start_ambience.call_deferred()


## Looping ambience would otherwise still hold its playback when the game quits.
func _exit_tree() -> void:
	for p: AudioStreamPlayer in _ambient.values():
		p.stop()
		p.stream = null


func play(sound: String, pitch_jitter := DEFAULT_PITCH_JITTER) -> void:
	# Headless runs have no audio output; a sound still playing at exit would leak.
	if DisplayServer.get_name() == "headless":
		return
	var step := sound.begins_with("step_")
	if not _streams.has(sound):
		var takes: Array = []
		var db := 0.0
		for i in (STEP_TAKES if step else 1):
			var made := _bank.make(sound)
			if (made[0] as PackedFloat32Array).is_empty():
				return
			takes.append(SoundBank.to_stream(made[0]))
			db = made[1]
		_streams[sound] = [takes, db]
	var p := _free_player(not step)
	if p == null:
		return
	var takes: Array = _streams[sound][0]
	p.stream = takes[_rng.randi() % takes.size()]
	p.volume_db = _streams[sound][1]
	var jitter := 0.0 if sound in NO_JITTER else (STEP_JITTER if step else pitch_jitter)
	p.pitch_scale = 1.0 + _rng.randf_range(-jitter, jitter)
	p.play()


## river: 0..1 closeness to the river; night: 0..1 darkness (crickets come out);
## indoors: outdoor sounds are muffled.
func set_ambience(river: float, night: float, indoors := false) -> void:
	if _ambient.is_empty():
		return
	var outdoor := 0.25 if indoors else 1.0
	# The brook is only heard near the water.
	_fade(_ambient.river, 0.22 * river * river * outdoor)
	_fade(_ambient.birds, 0.2 * (1.0 - night) * outdoor)
	_fade(_ambient.crickets, 0.15 * night * outdoor)
	_fade(_ambient.music, 0.32)


func _start_ambience() -> void:
	# Headless runs (checks, tests) have no audio output; looping playbacks would only
	# linger in the audio server at exit.
	if DisplayServer.get_name() == "headless":
		return
	for kind in ["river", "birds", "crickets", "music"]:
		var p := AudioStreamPlayer.new()
		p.stream = _bank.make_music() if kind == "music" else _bank.make_loop(kind)
		p.volume_db = -60.0
		add_child(p)
		p.play()
		_ambient[kind] = p


func _fade(p: AudioStreamPlayer, linear: float) -> void:
	var target := linear_to_db(maxf(linear, 0.0001)) - 8.0
	p.volume_db = lerpf(p.volume_db, target, 0.05)


## null when all are busy and `steal` is false (cutting a sound off mid-way clicks).
func _free_player(steal := true) -> AudioStreamPlayer:
	for p in _players:
		if not p.playing:
			return p
	if not steal:
		return null
	# All busy: steal the one that has played longest.
	var oldest := _players[0]
	for p in _players:
		if p.get_playback_position() > oldest.get_playback_position():
			oldest = p
	return oldest
