class_name GameSound
extends Node

const RATE := 22050
# Duration, start and end pitch, noise mix, peak gain.
const CUES := {
	"cutting": [0.21, 640.0, 310.0, 0.74, 0.18],
	"regulator": [0.72, 112.0, 66.0, 0.90, 0.13],
	"regulator_quick": [0.46, 152.0, 79.0, 0.92, 0.19],
	"sand": [0.13, 108.0, 55.0, 0.83, 0.19],
	"harvest_axe": [0.16, 165.0, 52.0, 0.58, 0.34],
	"harvest_pick": [0.19, 780.0, 205.0, 0.66, 0.29],
	"harvest_knife": [0.13, 390.0, 110.0, 0.67, 0.25],
	"predator": [0.47, 92.0, 44.0, 0.30, 0.28],
	"wood": [0.095, 194.0, 91.0, 0.40, 0.23],
	"splash": [0.34, 135.0, 50.0, 0.83, 0.26],
	"surface": [0.24, 220.0, 380.0, 0.44, 0.16],
	"pickup": [0.12, 460.0, 740.0, 0.11, 0.21],
	"torch": [0.08, 580.0, 210.0, 0.56, 0.17],
	"build": [0.18, 235.0, 88.0, 0.38, 0.24],
	"cook": [0.24, 420.0, 590.0, 0.53, 0.16],
	"craft": [0.23, 510.0, 780.0, 0.23, 0.19],
	"snap": [0.15, 210.0, 120.0, 0.65, 0.17],
	"sting": [0.23, 148.0, 60.0, 0.43, 0.22],
	"danger": [0.38, 230.0, 195.0, 0.04, 0.16],
	# Breathing (Dot 7): filtered-noise inhale/exhale, see _synthesize.
	"breath_calm": [1.15, 320.0, 210.0, 0.96, 0.055],
	"breath_swim": [0.85, 420.0, 250.0, 0.95, 0.10],
	"breath_tired": [0.62, 560.0, 300.0, 0.94, 0.16],
	"breath_gasp": [0.95, 700.0, 340.0, 0.93, 0.20],
	# Footsteps by surface (Dot 8): short filtered-noise thuds, no tonal
	# beep. The old sand/wood cues were a pitched sine chirp every 1.65 m.
	"step_sand": [0.16, 90.0, 48.0, 0.97, 0.10],
	"step_grass": [0.15, 130.0, 70.0, 0.96, 0.085],
	"step_wood": [0.13, 150.0, 82.0, 0.72, 0.13],
	"step_stone": [0.11, 210.0, 110.0, 0.88, 0.11],
	"step_shallow": [0.22, 240.0, 120.0, 0.95, 0.13],
	# Chest interaction (Dot 8).
	"chest_open": [0.34, 140.0, 88.0, 0.55, 0.20],
	"chest_store": [0.18, 190.0, 110.0, 0.62, 0.18],
	"chest_take": [0.18, 150.0, 240.0, 0.50, 0.16],
	# Ambience + clearer harvest hits (Dot 8).
	"bird_chirp": [0.42, 2400.0, 3100.0, 0.05, 0.045],
	"wave_wash": [3.6, 70.0, 45.0, 0.98, 0.05],
	"wind_soft": [4.2, 110.0, 80.0, 0.98, 0.035],
}

var _sounds: Dictionary = {}
var _voices: Array[AudioStreamPlayer] = []
var _voice_index := 0
var _rng := RandomNumberGenerator.new()
var _bird_timer := 7.0
var _ambient_players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	for cue: String in CUES:
		_sounds[cue] = _synthesize(CUES[cue], cue)
	for i in 6:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_voices.append(player)
	_rng.randomize()
	# Looping sea/wind bed under everything, kept quiet so breathing and
	# footsteps stay in front. Synthesized, so it is a wash, not a recording.
	for cue: String in ["wave_wash", "wind_soft"]:
		var stream := _sounds[cue] as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(CUES[cue][0] * RATE)
		var ambient := AudioStreamPlayer.new()
		ambient.stream = stream
		ambient.volume_db = -16.0 if cue == "wave_wash" else -21.0
		add_child(ambient)
		ambient.play()
		_ambient_players.append(ambient)


func _process(delta: float) -> void:
	if _voices.is_empty():
		return
	_bird_timer -= delta
	if _bird_timer <= 0.0:
		_bird_timer = _rng.randf_range(9.0, 22.0)
		play("bird_chirp")


func play(cue: String) -> void:
	if not _sounds.has(cue):
		return
	var voice := _voices[_voice_index]
	_voice_index = (_voice_index + 1) % _voices.size()
	voice.stream = _sounds[cue]
	# Per-step variation so footsteps never repeat like a metronome sample.
	if cue.begins_with("step_"):
		voice.pitch_scale = _rng.randf_range(0.90, 1.10)
		voice.volume_db = _rng.randf_range(-2.5, 0.5)
	elif cue == "bird_chirp":
		voice.pitch_scale = _rng.randf_range(0.92, 1.18)
		voice.volume_db = _rng.randf_range(-4.0, 0.0)
	else:
		voice.pitch_scale = _rng.randf_range(0.97, 1.03)
		voice.volume_db = 0.0
	voice.play()


func _synthesize(spec: Array, cue: String = "") -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = RATE
	var count := roundi(float(spec[0]) * RATE)
	var pcm := PackedByteArray()
	pcm.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2067
	var phase := 0.0
	var noise := 0.0
	for i in count:
		var t := float(i) / count
		var pitch := lerpf(float(spec[1]), float(spec[2]), t)
		phase += TAU * pitch / RATE
		# Footsteps/ambience: heavily low-passed noise (soft thud/wash),
		# not the hissy 0.32 mix that made steps sound electronic.
		var smooth := 0.32
		if cue.begins_with("step_"):
			smooth = 0.10 if cue != "step_shallow" else 0.22
		elif cue in ["wave_wash", "wind_soft"]:
			smooth = 0.015
		noise = lerpf(noise, rng.randf_range(-1.0, 1.0), smooth)
		var level := minf(t * 45.0, 1.0) * pow(1.0 - t, 2.0) * float(spec[4])
		if cue.begins_with("step_"):
			# Heel strike then toe-off: two soft bumps, fast decay.
			var heel := exp(-pow((t - 0.12) / 0.16, 2.0))
			var toe := 0.55 * exp(-pow((t - 0.55) / 0.20, 2.0))
			level = (heel + toe) * float(spec[4])
		elif cue in ["wave_wash", "wind_soft"]:
			level = (0.55 + 0.45 * sin(t * TAU)) * float(spec[4])
		elif cue == "bird_chirp":
			level = sin(clampf(t, 0.0, 1.0) * PI) * float(spec[4]) * (0.6 + 0.4 * sin(t * TAU * 3.0))
		if cue.begins_with("breath") or cue.begins_with("regulator"):
			# Two-phase breath: inhale swell (0-45%), short hold, exhale fall.
			var env := sin(clampf(t / 0.45, 0.0, 1.0) * PI * 0.5) if t < 0.45 else pow(1.0 - (t - 0.45) / 0.55, 1.4)
			level = env * float(spec[4])
			noise = lerpf(noise, rng.randf_range(-1.0, 1.0), 0.55 if t < 0.45 else 0.30)
		var wave := lerpf(sin(phase) * 0.76 + sin(phase * 2.0) * 0.18, noise, float(spec[3]))
		pcm.encode_s16(i * 2, roundi(wave * level * 32767.0))
	sample.data = pcm
	return sample
