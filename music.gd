extends Node
## Plays the music. There are no sound files: this makes a few instruments
## from maths when the game starts, then plays the tunes below, note by note.
## Every room picks the tune with the same name as its theme.
##
## HOW TO WRITE A TUNE
## "step" is how many seconds each note lasts. Every line after that is one
## instrument: [which one, how loud (0 to 1), its notes]. Notes are a letter
## and how high: C4 is the middle of a piano, C5 is higher, F#4 is a bit above
## F4. A dot is a rest, a + plays notes together, and | is only there to make
## it easier to read. For drums, ticks and wind, write x. Lines loop forever,
## and can have different lengths.

const TUNES := {
	# One small candle in the dark
	"moss": {"step": 0.4, "parts": [
		["box", 0.6, "A4 . E5 . C5 . B4 . | A4 . C5 . F5 . E5 . | G4 . E5 . D5 . C5 . | B4 . . . G#4 . . . | A4 . E5 . A5 . G5 . | F5 . E5 . C5 . A4 . | D5 . F5 . E5 . B4 . | A4 . . . . . . ."],
		["pad", 0.4, "A3+C4+E4 . . . . . . . | F3+A3+C4 . . . . . . . | G3+C4+E4 . . . . . . . | E3+G#3+B3 . . . . . . . | A3+C4+E4 . . . . . . . | F3+A3+C4 . . . . . . . | D3+F3+A3 . . . E3+G#3+B3 . . . | A3+C4+E4 . . . . . . ."],
	]},
	# Something big and quiet is sleeping
	"glow": {"step": 0.5, "parts": [
		["bell", 0.42, ". . . . D5 . . . | . . F5 . . . E5 . | . . . . A4 . . . | . . . . . . . . | . . . . D5 . . A5 | . . G5 . . . F5 . | . . . . E5 . C#5 . | . . . . . . . ."],
		["pad", 0.5, "D3+A3+D4 . . . . . . . | D3+A3+F4 . . . . . . . | A#2+F3+D4 . . . . . . . | A2+E3+C#4 . . . . . . . | D3+A3+D4 . . . . . . . | G2+D3+A#3 . . . . . . . | A2+E3+C#4 . . . . . . . | D3+A3 . . . . . . ."],
	]},
	# Floating with the jellies, three beats at a time
	"coral": {"step": 0.32, "parts": [
		["pluck", 0.42, "G3 . D4 . B4 . | E3 . B3 . G4 . | C3 . G3 . E4 . | D3 . A3 . F#4 ."],
		["flute", 0.34, "B4 . . D5 . . | G5 . . F#5 . . | E5 . . . D5 . | A4 . . . . . | B4 . . D5 . . | E5 . . G5 . . | F#5 . E5 . D5 . | . . . . . ."],
		["pad", 0.28, "G3+B3+D4 . . . . . | E3+G3+B3 . . . . . | C3+E3+G3 . . . . . | D3+F#3+A3 . . . . ."],
	]},
	# Bells that echo in the crystals
	"crystal": {"step": 0.24, "parts": [
		["bell", 0.34, "C5 . G5 . B5 . F#5 . | C5 . G5 . D6 . B5 . | A4 . E5 . B5 . G5 . | A4 . E5 . C6 . B5 . | F5 . C6 . E6 . B5 . | F5 . C6 . G5 . E5 . | D5 . A5 . C6 . F#5 . | G5 . . . . . . ."],
		["box", 0.36, ". . . . . . . . | . . . . . . E5 . | . . . . . . . . | . . . . D5 . . . | . . . . . . . . | . . . . . . C5 . | . . . . . . . . | . . B4 . . . . ."],
		["pad", 0.34, "C3+G3+B3 . . . . . . . | . . . . . . . . | A2+E3+C4 . . . . . . . | . . . . . . . . | F3+C4+E4 . . . . . . . | . . . . . . . . | D3+A3+C4 . . . . . . . | G3+B3+D4 . . . . . . ."],
	]},
	# The golem's den, before it wakes
	"stone": {"step": 0.5, "parts": [
		["drum", 0.4, "x . . . . . . . | x x . . . . . ."],
		["pad", 0.45, "D3+A3 . . . . . . . | D#3+A#3 . . . . . . . | D3+A3 . . . . . . . | C3+G3 . . . . . . ."],
	]},
	# Home: warm, and safe
	"village": {"step": 0.27, "parts": [
		["pluck", 0.5, "C3 . E4+G4 . E4+G4 . | G3 . F4+B4 . F4+B4 . | A3 . E4+C5 . E4+C5 . | F3 . F4+A4 . F4+A4 . | C3 . E4+G4 . E4+G4 . | F3 . F4+A4 . F4+A4 . | G3 . F4+B4 . F4+B4 . | C3 . E4+G4 . . ."],
		["flute", 0.4, "G4 . C5 . E5 . | D5 . . . B4 . | C5 . E5 . A5 . | G5 . F5 . . . | E5 . G5 . E5 . | F5 . D5 . A4 . | B4 . C5 . D5 . | C5 . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . ."],
		["box", 0.3, ". . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | E5 . G5 . C6 . | B5 . . . G5 . | A5 . C6 . E6 . | D6 . C6 . . . | G5 . E5 . C5 . | A5 . F5 . D5 . | G5 . A5 . B5 . | C6 . . . . ."],
	]},
	# Snow, ice and cold wind
	"frost": {"step": 0.36, "parts": [
		["wind", 0.3, "x . . . . . . . . . . . . . . ."],
		["bell", 0.36, "F#5 . . D5 . . B4 . | . . . . C#5 . D5 . | E5 . . C#5 . . A4 . | . . . . . . . . | D5 . . B4 . . G4 . | . . . . A4 . B4 . | C#5 . . A#4 . . F#4 . | . . . . . . . ."],
		["pad", 0.36, "B2+F#3+D4 . . . . . . . | . . . . . . . . | A2+E3+C#4 . . . . . . . | . . . . . . . . | G2+D3+B3 . . . . . . . | . . . . . . . . | F#3+A#3+C#4 . . . . . . . | . . . . . . . ."],
	]},
	# The shaman fox
	"spirit": {"step": 0.3, "parts": [
		["drum", 0.3, "x . . x . . x ."],
		["pluck", 0.36, "E3 . B3 . E4 . B3 . | E3 . A3 . D4 . A3 ."],
		["flute", 0.4, "E5 . . D5 . B4 . . | A4 . B4 . D5 . . . | E5 . . G5 . E5 . . | D5 . B4 . . . . . | . . . . . . . . | . . . . . . . ."],
	]},
	# Moths, webs and whispers
	"silk": {"step": 0.3, "parts": [
		["pluck", 0.36, "E4 . F4 . B4 . . . | E4 . F4 . C5 . B4 . | E4 . G4 . B4 . . . | A4 . F4 . D#4 . . ."],
		["box", 0.32, ". . . . . . E5 . | . . . . . . . . | . . . . D5 . C5 . | . . B4 . . . . . | . . . . . . . . | . . . . . . . ."],
		["pad", 0.38, "E3+B3 . . . . . . . | F3+C4 . . . . . . . | E3+B3+G3 . . . . . . . | D#3+A3 . . . . . . ."],
	]},
	# Warm wind, melting wax, and the way to the heart
	"ember": {"step": 0.28, "parts": [
		["bass", 0.5, "C3 . . C3 . . D#3 . | C3 . . C3 . . G2 . | G#2 . . G#2 . . C3 . | A#2 . . A#2 . . B2 ."],
		["drum", 0.32, "x . . . . . x . | . . x . . . . ."],
		["pluck", 0.4, "G4 . D#4 . C4 . D4 . | D#4 . . . . . . . | G#4 . G4 . D#4 . C4 . | D4 . . . . . B3 . | C4 . D#4 . G4 . C5 . | A#4 . G4 . . . . . | G#4 . F4 . D#4 . D4 . | . . . . . . . ."],
		["pad", 0.3, "C3+G3+D#4 . . . . . . . | . . . . . . . . | G#2+D#3+C4 . . . . . . . | A#2+F3+D4 . . . . . . ."],
	]},
	# A lullaby under the leaves
	"garden": {"step": 0.36, "parts": [
		["box", 0.46, "C5 . A4 . F4 . | C5 . . . A4 . | D5 . A#4 . G4 . | D5 . . . . . | E5 . C5 . G4 . | A#4 . . . G4 . | A4 . C5 . F5 . | . . . . . ."],
		["pluck", 0.3, "F3 . C4 . A4 . | F3 . C4 . A4 . | A#2 . F3 . D4 . | A#2 . F3 . D4 . | C3 . G3 . E4 . | C3 . G3 . E4 . | F3 . C4 . A4 . | F3 . C4 . . ."],
		["pad", 0.28, "F3+A3+C4 . . . . . | . . . . . . | A#2+F3+D4 . . . . . | . . . . . . | C3+G3+E4 . . . . . | . . . . . . | F3+A3+C4 . . . . . | . . . . . ."],
	]},
	# Clockwork ticking in the wind
	"mountain": {"step": 0.25, "parts": [
		["tick", 0.4, "x . . . | x . x ."],
		["wind", 0.42, "x . . . . . . . . . . . . . . . . . . . . . . ."],
		["pluck", 0.38, "E3 . B3 . E4 . B3 . | E3 . B3 . F#4 . B3 . | C3 . G3 . E4 . G3 . | D3 . A3 . F#4 . A3 ."],
		["flute", 0.32, "B4 . . . E5 . . . | F#5 . G5 . F#5 . . . | E5 . . . C5 . . . | D5 . . . A4 . . . | B4 . . . G5 . . . | F#5 . E5 . B4 . . . | C5 . . . E5 . D5 . | F#4 . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . ."],
	]},
	# Dusty books that whisper at night
	"library": {"step": 0.3, "parts": [
		["box", 0.44, "D5 . F5 . A5 . | G5 . . . E5 . | F5 . D5 . A#4 . | A4 . . . . . | D5 . F5 . A5 . | C6 . . . A5 . | A#5 . G5 . E5 . | D5 . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . ."],
		["pluck", 0.36, "D3 . A3 . F4 . | C3 . G3 . E4 . | A#2 . F3 . D4 . | A2 . E3 . C#4 ."],
		["flute", 0.26, ". . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | . . . . . . | F5 . . E5 . . | G5 . . E5 . . | F5 . D5 . . . | C#5 . . . . ."],
		["pad", 0.3, "D3+F3+A3 . . . . . | C3+E3+G3 . . . . . | A#2+D3+F3 . . . . . | A2+C#3+E3 . . . . ."],
	]},
	# Deep and hot, with a slow heavy beat
	"volcano": {"step": 0.27, "parts": [
		["bass", 0.52, "D3 . . D3 . . A2 . | D3 . . D3 . F3 . . | A#2 . . A#2 . . D3 . | A2 . . A2 . C#3 . ."],
		["drum", 0.42, "x . . x . . x . | x . . . x . . ."],
		["tick", 0.2, ". . x . . . x ."],
		["flute", 0.3, "D4 . . . F4 . . . | A4 . . G#4 . . A4 . | A#4 . . . A4 . F4 . | E4 . . . . . . . | D4 . . . A4 . . . | D5 . . C#5 . . A4 . | A#4 . . G4 . . E4 . | C#4 . . . . . . ."],
		["pad", 0.3, "D3+A3+F4 . . . . . . . | . . . . . . . . | A#2+F3+D4 . . . . . . . | A2+E3+C#4 . . . . . . ."],
	]},
	# A busy, friendly tune for the village in the volcano
	"embertown": {"step": 0.21, "parts": [
		["pluck", 0.46, "D3 . F3+A3 . A2 . F3+A3 . | D3 . F3+A3 . A2 . F3+A3 . | G3 . A#3+D4 . D3 . A#3+D4 . | A2 . E3+G3 . A2 . C#4 . | F3 . A3+C4 . C3 . A3+C4 . | G3 . A#3+D4 . D3 . A#3+D4 . | A2 . E3+A3 . A2 . E3+G3 . | D3 . F3+A3 . D3 . . ."],
		["flute", 0.34, "D5 . . F5 E5 . D5 . | A4 . . . F4 . A4 . | A#4 . . D5 C5 . A#4 . | A4 . . . . . . . | C5 . . F5 E5 . C5 . | D5 . A#4 . G4 . A#4 . | A4 . C#5 . E5 . C#5 . | D5 . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . . | . . . . . . . ."],
		["tick", 0.24, "x . x . x . x x | x . x . x . . ."],
		["drum", 0.2, "x . . . x . . ."],
	]},
	# Bells from a city under the water
	"drowned": {"step": 0.42, "parts": [
		["bell", 0.36, "E5 . . . B4 . . . | G5 . . F#5 . . . . | E5 . . . C5 . . . | B4 . . . . . . . | A4 . . . E5 . . . | D5 . . C5 . . . . | B4 . . . D#5 . . . | . . . . . . . ."],
		["pluck", 0.26, "E3 . B3 . G4 . B3 . | C3 . G3 . E4 . G3 . | A2 . E3 . C4 . E3 . | B2 . F#3 . D#4 . F#3 ."],
		["pad", 0.4, "E3+G3+B3 . . . . . . . | C3+E3+G3 . . . . . . . | A2+C3+E3 . . . . . . . | B2+D#3+F#3 . . . . . . ."],
		["wind", 0.14, "x . . . . . . . . . . . . . . ."],
	]},
	# A big fight!
	"boss": {"step": 0.18, "parts": [
		["drum", 0.75, "x . . x . . x . | x . . x . x x ."],
		["snare", 0.32, ". . . . x . . . | . . . . x . . x"],
		["bass", 0.62, "D3 D3 . D3 D3 . F3 . | D3 D3 . D3 C3 . D3 . | A#2 A#2 . A#2 A#2 . D3 . | C3 C3 . C3 C#3 . C#3 ."],
		["pluck", 0.46, "D4+A4 . . . . . F4 E4 | D4 . . . A3 . C4 . | A#3+F4 . . . . . A4 G4 | G4 . E4 . C#4 . E4 . | D4+D5 . . . . . F5 E5 | D5 . . . A4 . C5 . | A#4 . . A4 . . G4 . | A4 . C#5 . E5 . C#5 ."],
		["pad", 0.32, "D3+A3+F4 . . . . . . . . . . . . . . . | A#2+F3+D4 . . . . . . . | A2+E3+C#4 . . . . . . ."],
	]},
	# The last lantern: the first tune again, but happy
	"ending": {"step": 0.4, "parts": [
		["box", 0.6, "A4 . E5 . C#5 . B4 . | A4 . C#5 . F#5 . E5 . | A4 . E5 . D5 . C#5 . | B4 . . . G#4 . . . | A4 . E5 . A5 . G#5 . | F#5 . E5 . C#5 . A4 . | D5 . F#5 . E5 . B4 . | A4 . . . . . . ."],
		["pluck", 0.32, "A3 . E4 . A4 . E4 . | F#3 . C#4 . A4 . C#4 . | D3 . A3 . F#4 . A3 . | E3 . B3 . G#4 . B3 ."],
		["pad", 0.4, "A3+C#4+E4 . . . . . . . | F#3+A3+C#4 . . . . . . . | D3+F#3+A3 . . . . . . . | E3+G#3+B3 . . . . . . ."],
	]},
}

## How fast all the music goes. 1.0 is the speed written above, smaller is
## slower.
const SPEED := 0.85

const RATE := 22050
const LETTERS := {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
const SETTINGS_FILE := "user://settings.cfg"
const FADE := 1.4        # seconds to change from one tune to the next
const SILENT := -60.0    # in decibels

## How loud things are, from 0 to 10. The pause screen changes these.
var music_volume := 7
var sound_volume := 8

var instruments := {}    # name: {"sound": the recording, "hz": its own note}
var ready_to_play := false
var tune := ""           # what is playing now
var players: Array[AudioStreamPlayer] = []
var now := 0             # which of the two players has the tune
var parts: Array = []    # [instrument, loudness, list of steps]
var step := 0
var until_next := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # also plays while paused
	for bus in ["Music", "Sound"]:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	var echo := AudioEffectReverb.new()
	echo.room_size = 0.75
	echo.damping = 0.6
	echo.wet = 0.22
	echo.dry = 0.85
	echo.hipass = 0.1  # no echo on the lowest rumbles
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), echo)
	# Stops many notes at once from crackling
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = -1.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), limiter)
	_load_settings()
	# Two players, so one tune can fade out while the next fades in
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.stream = AudioStreamPolyphonic.new()
		player.stream.polyphony = 32
		player.bus = "Music"
		player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		player.volume_db = SILENT
		add_child(player)
		players.append(player)
	await _make_instruments()
	ready_to_play = true


## Changes to another tune. Asking for the one that is playing does nothing.
func play(new_tune: String) -> void:
	if new_tune == tune or not TUNES.has(new_tune):
		return
	tune = new_tune
	now = 1 - now
	players[now].play()
	parts.clear()
	for part in TUNES[tune].parts:
		parts.append([part[0], part[1], _read_notes(part[2])])
	step = 0
	until_next = 0.5


func _process(delta: float) -> void:
	for i in 2:
		var target := 0.0 if i == now and tune != "" else SILENT
		# Louder quickly, quieter slowly, so there is never a hole between tunes
		var speed := 60.0 / FADE if i != now else 160.0 / FADE
		players[i].volume_db = move_toward(players[i].volume_db, target, speed * delta)
		if i != now and players[i].playing and players[i].volume_db <= SILENT:
			players[i].stop()
	if not ready_to_play or tune == "":
		return
	until_next -= minf(delta, 0.1)
	while until_next <= 0.0:
		until_next += TUNES[tune].step / SPEED
		for part in parts:
			var steps: Array = part[2]
			for hz in steps[step % steps.size()]:
				_play_note(part[0], part[1], hz)
		step += 1


func _play_note(instrument: String, loudness: float, hz: float) -> void:
	var playback: AudioStreamPlaybackPolyphonic = players[now].get_stream_playback()
	if playback == null:
		return
	var made: Dictionary = instruments[instrument]
	# A tiny bit louder or softer each time, like a person playing
	var volume := linear_to_db(loudness * randf_range(0.88, 1.0))
	playback.play_stream(made.sound, 0.0, volume, hz / made.hz if hz > 0.0 else 1.0)


## Turns "A4 . C4+E4" into a list of steps, each with the notes to play.
func _read_notes(text: String) -> Array:
	var steps := []
	for word in text.replace("|", " ").split(" ", false):
		var notes := []
		if word == "x":
			notes.append(0.0)
		elif word != ".":
			for note in word.split("+"):
				notes.append(_note_hz(note))
		steps.append(notes)
	return steps


func _note_hz(note: String) -> float:
	var key: int = LETTERS[note[0]] + (1 if "#" in note else 0)
	var octave := int(note[-1])
	return 440.0 * pow(2.0, (key - 9) / 12.0 + octave - 4)


# --- Volume ---

func change_music_volume(by: int) -> void:
	music_volume = clampi(music_volume + by, 0, 10)
	_use_settings()


func change_sound_volume(by: int) -> void:
	sound_volume = clampi(sound_volume + by, 0, 10)
	_use_settings()


func _use_settings() -> void:
	for setting in [["Music", music_volume], ["Sound", sound_volume]]:
		var bus := AudioServer.get_bus_index(setting[0])
		AudioServer.set_bus_mute(bus, setting[1] == 0)
		AudioServer.set_bus_volume_db(bus, linear_to_db(pow(maxi(setting[1], 1) / 8.0, 1.6)))
	var file := ConfigFile.new()
	file.set_value("volume", "music", music_volume)
	file.set_value("volume", "sound", sound_volume)
	file.save(SETTINGS_FILE)


func _load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(SETTINGS_FILE) == OK:
		music_volume = clampi(int(file.get_value("volume", "music", music_volume)), 0, 10)
		sound_volume = clampi(int(file.get_value("volume", "sound", sound_volume)), 0, 10)
	_use_settings()


# --- Instruments ---

## Each one is a short recording of one note. Playing it faster or slower
## gives all the other notes.
func _make_instruments() -> void:
	# name: its note, seconds
	for made in [["box", 523.25, 2.0], ["pad", 261.63, 5.0], ["bell", 523.25, 2.6], ["pluck", 264.1, 1.6],
			["bass", 130.81, 1.1], ["flute", 523.25, 1.1], ["drum", 0.0, 0.45], ["snare", 0.0, 0.2],
			["tick", 0.0, 0.06], ["wind", 0.0, 6.0]]:
		var data := PackedByteArray()
		var count := int(RATE * made[2])
		data.resize(count * 2)
		var from := 0
		var memory := {"low": 0.0, "lower": 0.0, "phase": 0.0, "string": _new_string(int(RATE / 262.5))}
		while from < count:
			var to := mini(from + 2500, count)
			call("_make_" + made[0], data, from, to, count, made[1], memory)
			from = to
			await get_tree().process_frame  # a little each frame, so the game never stutters
		var sound := AudioStreamWAV.new()
		sound.format = AudioStreamWAV.FORMAT_16_BITS
		sound.mix_rate = RATE
		sound.data = data
		instruments[made[0]] = {"sound": sound, "hz": made[1]}


func _new_string(length: int) -> PackedFloat32Array:
	var string := PackedFloat32Array()
	for i in length:
		string.append(randf_range(-1.0, 1.0))
	# Smoother noise makes a softer pluck
	for again in 2:
		for i in length:
			string[i] = (string[i] + string[i - 1]) * 0.5
	# Centre it around zero, and make it the same loudness every time. Off
	# centre, the echo would build it up into a horrible loud buzz.
	var middle := 0.0
	for value in string:
		middle += value / length
	var biggest := 0.001
	for i in length:
		string[i] -= middle
		biggest = maxf(biggest, absf(string[i]))
	for i in length:
		string[i] *= 0.7 / biggest
	return string


func _put(data: PackedByteArray, i: int, value: float) -> void:
	data.encode_s16(i * 2, int(clampf(value, -1.0, 1.0) * 32000.0))


func _make_box(data: PackedByteArray, from: int, to: int, count: int, hz: float, _memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / RATE
		var a := TAU * hz * t
		var end := minf((count - i) / 900.0, 1.0)
		_put(data, i, end * (0.5 * sin(a) * exp(-t * 2.6) + 0.17 * sin(a * 3.0) * exp(-t * 6.0) + 0.09 * sin(a * 6.27) * exp(-t * 16.0)))


func _make_bell(data: PackedByteArray, from: int, to: int, count: int, hz: float, _memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / RATE
		var a := TAU * hz * t
		var end := minf((count - i) / 900.0, 1.0)
		_put(data, i, end * (0.42 * sin(a) * exp(-t * 1.7) + 0.16 * sin(a * 2.0) * exp(-t * 2.6) + 0.12 * sin(a * 2.99) * exp(-t * 4.0) + 0.07 * sin(a * 5.4) * exp(-t * 9.0)))


func _make_pad(data: PackedByteArray, from: int, to: int, count: int, hz: float, _memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / RATE
		var a := TAU * hz * t
		var swell := minf(t / 0.9, 1.0) * minf(float(count - i) / RATE / 1.8, 1.0)
		_put(data, i, swell * 0.17 * (sin(a * 0.997) + sin(a * 1.003) + 0.4 * sin(a * 2.0) + 0.12 * sin(a * 3.0)))


func _make_bass(data: PackedByteArray, from: int, to: int, count: int, hz: float, _memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / RATE
		var a := TAU * hz * t
		var swell := minf(t / 0.008, 1.0) * exp(-t * 3.0) * minf((count - i) / 900.0, 1.0)
		_put(data, i, swell * (0.55 * sin(a) + 0.25 * sin(a * 2.0) + 0.12 * sin(a * 3.0)))


func _make_flute(data: PackedByteArray, from: int, to: int, count: int, hz: float, memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / RATE
		var a := TAU * hz * t + 0.12 * minf(t * 2.0, 1.0) * sin(TAU * 5.2 * t) * 2.0
		var swell := minf(t / 0.07, 1.0) * minf(float(count - i) / RATE / 0.55, 1.0)
		memory.low = lerpf(memory.low, randf_range(-1.0, 1.0), 0.25)
		_put(data, i, swell * (0.4 * sin(a) + 0.07 * sin(a * 2.0) + 0.03 * sin(a * 3.0) + 0.035 * memory.low))


## A plucked string: a bit of noise that goes round and round, getting smoother.
func _make_pluck(data: PackedByteArray, from: int, to: int, count: int, _hz: float, memory: Dictionary) -> void:
	var string: PackedFloat32Array = memory.string
	var length := string.size()
	for i in range(from, to):
		var at := i % length
		var value := string[at]
		string[at] = (value + string[(at + 1) % length]) * 0.4985
		_put(data, i, value * 1.1 * minf((count - i) / 900.0, 1.0))
	memory.string = string


func _make_drum(data: PackedByteArray, from: int, to: int, count: int, _hz: float, memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / count
		memory.phase += TAU * lerpf(48.0, 130.0, exp(-t * 9.0)) / RATE
		_put(data, i, 0.85 * sin(memory.phase) * pow(1.0 - t, 2.5) + 0.12 * randf_range(-1.0, 1.0) * exp(-t * 50.0))


func _make_snare(data: PackedByteArray, from: int, to: int, count: int, _hz: float, _memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / count
		_put(data, i, (0.5 * randf_range(-1.0, 1.0) + 0.25 * sin(TAU * 190.0 * i / RATE)) * pow(1.0 - t, 3.0))


func _make_tick(data: PackedByteArray, from: int, to: int, count: int, _hz: float, _memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / count
		_put(data, i, (0.3 * sin(TAU * 2100.0 * i / RATE) + 0.15 * randf_range(-1.0, 1.0)) * pow(1.0 - t, 5.0))


func _make_wind(data: PackedByteArray, from: int, to: int, count: int, _hz: float, memory: Dictionary) -> void:
	for i in range(from, to):
		var t := float(i) / count
		var howl := 0.03 + 0.035 * sin(t * PI) + 0.012 * sin(t * 19.0)
		memory.low = lerpf(memory.low, randf_range(-1.0, 1.0), howl)
		memory.lower = lerpf(memory.lower, memory.low, 0.12)
		_put(data, i, (memory.low - memory.lower * 0.5) * 2.4 * pow(sin(t * PI), 1.5))
