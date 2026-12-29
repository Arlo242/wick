extends Node
## Makes every sound effect from maths when the game starts, so there are no
## sound files yet. Play one from any script with: Sfx.play("jump")

const RATE := 22050
var sounds := {}
var voices: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # so the map and menus can make sounds
	# name = start pitch, end pitch, seconds, how much hiss (0 to 1), volume
	sounds["jump"] = _make(260, 480, 0.13, 0.05, 0.25)
	sounds["land"] = _make(130, 70, 0.08, 0.5, 0.25)
	sounds["swing"] = _make(700, 220, 0.12, 0.85, 0.25)
	sounds["hit"] = _make(320, 90, 0.14, 0.45, 0.5)
	sounds["splat"] = _make(420, 50, 0.32, 0.5, 0.5)
	sounds["hurt"] = _make(210, 60, 0.35, 0.3, 0.6)
	sounds["splash"] = _make(500, 120, 0.4, 0.8, 0.4)
	sounds["heal"] = _make(440, 880, 0.45, 0.04, 0.4)
	sounds["clink"] = _make(1500, 1100, 0.12, 0.1, 0.3)
	sounds["boing"] = _make(180, 620, 0.22, 0.02, 0.45)
	sounds["flare"] = _make(160, 640, 0.35, 0.6, 0.6)
	sounds["fizzle"] = _make(300, 120, 0.14, 0.8, 0.2)
	sounds["talk"] = _make(520, 610, 0.07, 0.02, 0.25)
	sounds["dash"] = _make(300, 900, 0.16, 0.7, 0.3)
	sounds["thud"] = _make(110, 35, 0.3, 0.45, 0.8)
	sounds["chime0"] = _make(660, 655, 0.9, 0.0, 0.35)
	sounds["chime1"] = _make(880, 875, 0.9, 0.0, 0.32)
	sounds["chime2"] = _make(1109, 1102, 0.9, 0.0, 0.28)
	sounds["flutter"] = _make(380, 820, 0.18, 0.3, 0.3)
	sounds["rope"] = _make(900, 380, 0.13, 0.45, 0.3)
	sounds["paper"] = _make(1300, 700, 0.12, 0.9, 0.18)
	sounds["zap"] = _make(1700, 260, 0.2, 0.25, 0.22)
	sounds["roar"] = _make(95, 48, 1.1, 0.5, 0.9)
	sounds["shriek"] = _make(620, 1500, 0.75, 0.35, 0.55)
	sounds["breath"] = _make(210, 130, 0.3, 0.9, 0.35)
	sounds["lantern"] = _make(330, 990, 1.1, 0.03, 0.45)
	for i in 8:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -8.0
		voice.bus = "Sound"  # music.gd makes this, and sets how loud it is
		add_child(voice)
		voices.append(voice)


func play(sound: String) -> void:
	for voice in voices:
		if not voice.playing:
			voice.stream = sounds[sound]
			voice.pitch_scale = randf_range(0.93, 1.07)
			voice.play()
			return


func _make(from_hz: float, to_hz: float, seconds: float, hiss: float, volume: float) -> AudioStreamWAV:
	var count := int(RATE * seconds)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in count:
		var t := float(i) / count
		phase += TAU * lerpf(from_hz, to_hz, t) / RATE
		var wave := lerpf(sin(phase), randf_range(-1.0, 1.0), hiss)
		var envelope := minf(t * 30.0, 1.0) * pow(1.0 - t, 2.0)
		data.encode_s16(i * 2, int(wave * envelope * volume * 32000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = data
	return stream
