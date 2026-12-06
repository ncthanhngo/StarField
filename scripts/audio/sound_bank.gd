class_name SoundBank
extends RefCounted
## Procedural sound recipes (no audio files, Web-safe). Each recipe returns mono samples
## in -1..1 at MIX_RATE; to_stream() turns them into an AudioStreamWAV.

const MIX_RATE := 22050

const NOTE := {"C4": 261.63, "E4": 329.63, "G4": 392.0, "A4": 440.0, "B4": 493.88, "C5": 523.25,
	"D5": 587.33, "E5": 659.25, "G5": 783.99, "A5": 880.0, "B5": 987.77, "C6": 1046.5, "E6": 1318.5}

var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.seed = 1234


## name -> [samples, volume_db]
func make(sound: String) -> Array:
	match sound:
		"hoe":
			return [_mix([_tone(150, 55, 0.14, "sine", 0.9), _noise(0.09, 900, 300, 0.6)]), -6.0]
		"water":
			return [_tremolo(_noise(0.45, 3200, 1800, 0.7), 26.0), -10.0]
		"weed":
			return [_mix([_sweep_noise(0.14, 1500.0, 5000.0, 0.5), _tone(300, 180, 0.06, "sine", 0.3)]), -10.0]
		"plant":
			return [_mix([_noise(0.05, 2000, 800, 0.4), _tone(480, 720, 0.08, "sine", 0.5)]), -10.0]
		"harvest":
			return [_concat([_tone(380, 900, 0.08, "sine", 0.8), _tone(1200, 1500, 0.07, "triangle", 0.5)]), -8.0]
		"cast":
			return [_sweep_noise(0.3, 600.0, 3200.0, 0.6), -10.0]
		"splash":
			return [_mix([_tone(900, 240, 0.1, "sine", 0.8), _noise(0.16, 2500, 600, 0.5)]), -8.0]
		"bite":
			return [_concat([_tone(1100, 1150, 0.06, "square", 0.45), _silence(0.04), _tone(1300, 1350, 0.07, "square", 0.45)]), -12.0]
		"reel":
			return [_tone(300, 500, 0.06, "square", 0.4), -14.0]
		"reel_tick":
			return [_mix([_noise(0.015, 6000, 4000, 0.5), _tone(1900, 1700, 0.02, "square", 0.25)]), -16.0]
		"catch":
			return [_melody(["C5", "E5", "G5", "C6"], [0.08, 0.08, 0.08, 0.3], "triangle"), -8.0]
		"new_day":
			return [_melody(["G4", "C5", "E5", "G5", "E5", "C6"], [0.12, 0.12, 0.12, 0.2, 0.12, 0.45], "triangle"), -9.0]
		"escape":
			return [_tone(420, 140, 0.35, "triangle", 0.7), -10.0]
		"coin":
			return [_concat([_tone(NOTE.B5, NOTE.B5, 0.06, "square", 0.35), _tone(NOTE.E6, NOTE.E6, 0.16, "square", 0.35)]), -14.0]
		"error":
			return [_tone(200, 150, 0.12, "square", 0.4), -14.0]
		"select":
			return [_tone(1250, 1200, 0.03, "sine", 0.6), -14.0]
		# Footsteps: a soft, low heel thud with a muffled scuff, no hiss. Each make() gives a
		# slightly different one (Sfx keeps a few and picks at random).
		"step_grass":
			return [_footstep(_rng.randf_range(78, 92), 420.0, 0.55, 0.09), -20.0]
		"step_dirt", "step_snow": # snow: only when the recorded file is missing
			return [_footstep(_rng.randf_range(88, 104), 600.0, 0.5, 0.08), -20.0]
		"step_stone":
			return [_mix([_footstep(_rng.randf_range(100, 115), 900.0, 0.35, 0.07),
				_tone(520, 480, 0.03, "sine", 0.08)]), -20.0]
		"step_wood":
			# a hollow plank: a warm low knock with one soft overtone
			var f := _rng.randf_range(150, 170)
			return [_mix([_footstep(f * 0.55, 500.0, 0.25, 0.08), _tone(f, f * 0.92, 0.09, "sine", 0.45),
				_tone(f * 2.3, f * 2.2, 0.05, "sine", 0.1)]), -18.0]
		"lid":
			return [_vibrato(_tone(170, 250, 0.16, "saw", 0.35), 35.0), -14.0]
		"door":
			return [_concat([_vibrato(_tone(260, 330, 0.22, "triangle", 0.3), 28.0), _mix([_tone(120, 70, 0.1, "sine", 0.8), _noise(0.05, 1200, 400, 0.3)])]), -12.0]
		"chop":
			return [_mix([_tone(220, 90, 0.12, "triangle", 0.9), _noise(0.07, 2600, 900, 0.6)]), -7.0]
		"tree_fall":
			return [_concat([_vibrato(_tone(300, 120, 0.4, "saw", 0.25), 14.0), _mix([_tone(90, 40, 0.3, "sine", 1.0), _noise(0.3, 900, 200, 0.7)])]), -6.0]
		"pick", "mine_hit", "punch": # the last two: only when the recorded file is missing
			return [_mix([_tone(1700, 1500, 0.05, "square", 0.35), _tone(260, 120, 0.08, "triangle", 0.7), _noise(0.05, 6000, 2500, 0.5)]), -9.0]
		"rock_break":
			return [_mix([_noise(0.35, 1400, 250, 0.9), _tone(140, 50, 0.25, "sine", 0.8)]), -6.0]
		"scythe":
			return [_sweep_noise(0.16, 2500.0, 7000.0, 0.45), -12.0]
		"cluck":
			return [_concat([_tone(700, 520, 0.05, "square", 0.3), _silence(0.03), _tone(760, 560, 0.06, "square", 0.3)]), -16.0]
		"egg":
			return [_concat([_tone(660, 880, 0.06, "sine", 0.6), _tone(990, 1100, 0.08, "sine", 0.5)]), -10.0]
		"talk":
			return [_concat([_tone(620, 760, 0.05, "triangle", 0.35), _tone(760, 680, 0.06, "triangle", 0.3)]), -12.0]
		"eat":
			return [_concat([_noise(0.05, 1800, 700, 0.5), _silence(0.05), _noise(0.05, 1600, 600, 0.5), _tone(520, 780, 0.1, "sine", 0.4)]), -10.0]
		"lid_close":
			return [_mix([_tone(140, 70, 0.08, "sine", 0.9), _noise(0.04, 1500, 500, 0.4)]), -10.0]
	return [PackedFloat32Array(), 0.0]


## A footfall: a low sine thud (heel) gliding down to 70 %, plus brown-ish noise behind a
## two-pole low-pass at `cutoff` Hz (the sole's scuff). Smooth attack, rounded decay.
func _footstep(thud_hz: float, cutoff: float, scuff: float, seconds: float) -> PackedFloat32Array:
	var n := int(MIX_RATE * seconds)
	var out := PackedFloat32Array()
	out.resize(n)
	var a := 1.0 - exp(-TAU * cutoff / MIX_RATE)
	var y1 := 0.0
	var y2 := 0.0
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		var attack := minf(i / (MIX_RATE * 0.006), 1.0)
		var env := attack * pow(1.0 - t, 2.2)
		phase += thud_hz * lerpf(1.0, 0.7, t) / MIX_RATE
		y1 += a * (_rng.randf_range(-1, 1) - y1)
		y2 += a * (y1 - y2)
		out[i] = (sin(phase * TAU) * 0.8 + y2 * scuff * 3.0) * env
	return out


## Seamless loops for the background: a soft brook, birds, crickets.
func make_loop(kind: String) -> AudioStreamWAV:
	var seconds := 8.0
	var fade := int(0.25 * MIX_RATE)
	var n := int(seconds * MIX_RATE)
	var raw := PackedFloat32Array()
	raw.resize(n + fade)
	match kind:
		"river":
			# A small brook: a soft, low murmur (noise kept under ~700 Hz, no hiss) with
			# sparse soft bubbles.
			var lp := 0.0
			var lp2 := 0.0
			var hp := 0.0
			for i in raw.size():
				lp += 0.18 * (_rng.randf_range(-1, 1) - lp)
				lp2 += 0.18 * (lp - lp2)
				hp += 0.01 * (lp2 - hp)
				raw[i] = (lp2 - hp) * 1.6
			for b in 26:
				var start := _rng.randi_range(0, n - 2000)
				var f := _rng.randf_range(600, 1000)
				for k in 900:
					var t := k / 900.0
					raw[start + k] += sin(k * TAU * f * (1.0 + 0.6 * t) / MIX_RATE) * (1.0 - t) * t * 0.35
		"birds":
			# A few distant song birds: short two-note chirps and trills.
			for c in 7:
				var start := _rng.randi_range(0, n - 12000)
				var f := _rng.randf_range(2600, 3800)
				var notes := _rng.randi_range(2, 4)
				for note in notes:
					var f0 := f * (1.0 + 0.12 * (note % 2))
					for k in 1500:
						var i := start + note * 2200 + k
						var t := k / 1500.0
						var env := sin(PI * t) * (1.0 - t)
						raw[i] += sin(i * TAU * (f0 + 500.0 * sin(t * PI)) / MIX_RATE) * env * 0.22
		"crickets":
			for c in 30:
				var start := _rng.randi_range(0, n - 4000)
				var f := _rng.randf_range(3800, 4600)
				for pulse in 3:
					for k in 700:
						var i := start + pulse * 1100 + k
						var env := sin(PI * k / 700.0)
						raw[i] += sin(i * TAU * f / MIX_RATE) * env * 0.25
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		out[i] = raw[i]
	# Crossfade the tail over the head so the loop has no seam.
	for i in fade:
		var t := float(i) / fade
		out[i] = raw[n + i] * (1.0 - t) + raw[i] * t
	var stream := to_stream(out)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = n
	return stream


## A gentle 16-bar loop: warm pad chords with a slow attack and a kalimba-like melody
## on the major pentatonic, around 72 bpm.
func make_music() -> AudioStreamWAV:
	var beat := 60.0 / 72.0
	var bars := 8
	var n := int(bars * 4 * beat * MIX_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var chords := [[130.81, 196.0, 329.63], [110.0, 220.0, 261.63], [87.31, 174.61, 261.63], [98.0, 196.0, 293.66]]
	var bar_len := int(4 * beat * MIX_RATE)
	for b in bars:
		var chord: Array = chords[b % chords.size()]
		for f: float in chord:
			for k in bar_len:
				var t := float(k) / bar_len
				var env := minf(t * 4.0, 1.0) * minf((1.0 - t) * 6.0, 1.0)
				var i := b * bar_len + k
				out[i] += (sin(i * TAU * f / MIX_RATE) + 0.25 * sin(i * TAU * f * 2.0 / MIX_RATE)) * env * 0.05
	var scale := [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
	var step := int(beat * MIX_RATE)
	var degree := 2
	for s in bars * 4:
		if _rng.randf() < 0.3:
			continue
		degree = clampi(degree + _rng.randi_range(-2, 2), 0, scale.size() - 1)
		var f: float = scale[degree]
		var start := s * step + (step / 2 if _rng.randf() < 0.25 else 0)
		var length := mini(int(1.4 * MIX_RATE), n - start)
		for k in length:
			var t := float(k) / MIX_RATE
			var env := minf(t * 300.0, 1.0) * exp(-t * 3.2)
			var i := start + k
			out[i] += (sin(i * TAU * f / MIX_RATE) + 0.3 * sin(i * TAU * f * 3.0 / MIX_RATE) * exp(-t * 9.0)) * env * 0.12
	var stream := to_stream(out)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = n
	return stream


static func to_stream(samples: PackedFloat32Array) -> AudioStreamWAV:
	# Layers that add up past full scale would clip (a harsh crackle): scale them down.
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var gain := 0.95 / peak if peak > 0.95 else 1.0
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		data.encode_s16(i * 2, int(samples[i] * gain * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.data = data
	return stream


# --- building blocks -----------------------------------------------------------

## Pitch glide with a short attack and an exponential-ish decay.
func _tone(f0: float, f1: float, seconds: float, wave: String, vol: float) -> PackedFloat32Array:
	var n := int(MIX_RATE * seconds)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		phase += lerpf(f0, f1, t) / MIX_RATE
		var p := fmod(phase, 1.0)
		var s: float
		match wave:
			"square":
				s = clampf(sin(phase * TAU) * 3.0, -1.0, 1.0)
			"triangle":
				s = 4.0 * absf(p - 0.5) - 1.0
			"saw":
				s = 2.0 * p - 1.0
			_:
				s = sin(phase * TAU)
		out[i] = s * vol * _env(t, n)
	return out


## Noise through a one-pole low-pass whose cutoff glides from c0 to c1 Hz.
func _noise(seconds: float, c0: float, c1: float, vol: float) -> PackedFloat32Array:
	var n := int(MIX_RATE * seconds)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	var y2 := 0.0
	for i in n:
		var t := float(i) / n
		var a := 1.0 - exp(-TAU * lerpf(c0, c1, t) / MIX_RATE)
		y += a * (_rng.randf_range(-1, 1) - y)
		y2 += a * (y - y2)
		out[i] = y2 * vol * 2.2 * _env(t, n)
	return out


## Whoosh: cutoff rises then falls.
func _sweep_noise(seconds: float, low: float, high: float, vol: float) -> PackedFloat32Array:
	var n := int(MIX_RATE * seconds)
	var out := PackedFloat32Array()
	out.resize(n)
	var y := 0.0
	var y2 := 0.0
	for i in n:
		var t := float(i) / n
		var a := 1.0 - exp(-TAU * lerpf(low, high, sin(t * PI)) / MIX_RATE)
		y += a * (_rng.randf_range(-1, 1) - y)
		y2 += a * (y - y2)
		out[i] = y2 * vol * 2.4 * sin(t * PI)
	return out


func _melody(notes: Array, lengths: Array, wave: String) -> PackedFloat32Array:
	var parts: Array = []
	for i in notes.size():
		var f: float = NOTE[notes[i]]
		var note := _mix([_tone(f, f, lengths[i] + 0.06, wave, 0.55), _tone(f * 2.0, f * 2.0, lengths[i], "sine", 0.12)])
		parts.append(note)
	return _concat(parts, 0.06)


func _silence(seconds: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(int(MIX_RATE * seconds))
	return out


func _mix(layers: Array) -> PackedFloat32Array:
	var n := 0
	for l in layers:
		n = maxi(n, (l as PackedFloat32Array).size())
	var out := PackedFloat32Array()
	out.resize(n)
	for l in layers:
		var arr: PackedFloat32Array = l
		for i in arr.size():
			out[i] += arr[i]
	return out


## Joins parts one after another; `overlap` seconds of each tail ring into the next.
func _concat(parts: Array, overlap := 0.0) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var cursor := 0
	var lap := int(overlap * MIX_RATE)
	for part in parts:
		var arr: PackedFloat32Array = part
		var start := maxi(cursor - lap, 0) if cursor > 0 else 0
		if out.size() < start + arr.size():
			out.resize(start + arr.size())
		for i in arr.size():
			out[start + i] += arr[i]
		cursor = start + arr.size()
	return out


func _tremolo(samples: PackedFloat32Array, hz: float) -> PackedFloat32Array:
	for i in samples.size():
		samples[i] *= 0.6 + 0.4 * sin(i * TAU * hz / MIX_RATE)
	return samples


func _vibrato(samples: PackedFloat32Array, hz: float) -> PackedFloat32Array:
	for i in samples.size():
		samples[i] *= 0.7 + 0.3 * absf(sin(i * TAU * hz / MIX_RATE))
	return samples


func _env(t: float, n: int) -> float:
	var attack := minf(t * n / (MIX_RATE * 0.004), 1.0)
	return attack * pow(1.0 - t, 1.6)
