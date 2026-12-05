extends Node
## Tiny procedural sound effects (no audio files needed, Web-safe).

const MIX_RATE := 22050

## name -> [start_hz, end_hz, seconds, wave] ; wave: "sine" | "square" | "noise"
const SOUNDS := {
	"hoe": [180.0, 90.0, 0.08, "noise"],
	"water": [900.0, 500.0, 0.15, "noise"],
	"plant": [500.0, 700.0, 0.08, "sine"],
	"harvest": [600.0, 1200.0, 0.15, "square"],
	"cast": [700.0, 250.0, 0.2, "sine"],
	"splash": [400.0, 120.0, 0.2, "noise"],
	"bite": [1200.0, 1200.0, 0.12, "square"],
	"reel": [300.0, 500.0, 0.05, "square"],
	"catch": [700.0, 1400.0, 0.35, "square"],
	"escape": [400.0, 150.0, 0.35, "sine"],
	"coin": [1300.0, 1800.0, 0.12, "square"],
	"error": [200.0, 150.0, 0.12, "square"],
	"select": [800.0, 800.0, 0.03, "sine"],
}

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.volume_db = -12.0
		add_child(p)
		_players.append(p)


func play(sound: String) -> void:
	if not SOUNDS.has(sound):
		return
	if not _streams.has(sound):
		_streams[sound] = _build(SOUNDS[sound])
	for p in _players:
		if not p.playing:
			p.stream = _streams[sound]
			p.play()
			return


func _build(def: Array) -> AudioStreamWAV:
	var f0: float = def[0]
	var f1: float = def[1]
	var length: float = def[2]
	var wave: String = def[3]
	var n := int(MIX_RATE * length)
	var data := PackedByteArray()
	data.resize(n * 2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(def)
	for i in n:
		var t := float(i) / n
		phase += lerpf(f0, f1, t) / MIX_RATE
		var s: float
		match wave:
			"square":
				s = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"noise":
				s = rng.randf_range(-1.0, 1.0) * (0.5 + 0.5 * sin(phase * TAU))
			_:
				s = sin(phase * TAU)
		var env := minf(t * 20.0, 1.0) * (1.0 - t)
		data.encode_s16(i * 2, int(clampf(s * env * 0.6, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.data = data
	return stream
