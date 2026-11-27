extends Node

const MUTE_VOLUME_DB = -24

var ambients = {
	'corridor': preload("res://sources/audio/music/bs_corridor.ogg"),
	'silence': preload("res://sources/audio/music/bs_silence.ogg"),
}

var music_tracks = {
	'smile': preload("res://sources/audio/music/bs_smile.ogg"),
	'smile_full': preload("res://sources/audio/music/bs_smile_full.ogg"),
}

var sounds = {
	'smile_jump': [preload("res://sources/audio/sounds/smile_jump.wav")],
	'jump': [
		preload("res://sources/audio/sounds/jump_1.wav"),
		preload("res://sources/audio/sounds/jump_2.wav"),
	],
}

onready var sound = $sound
onready var sound_extra = $sound_extra
onready var music = $music
onready var ambient = $ambient

func _ready():
	AudioServer.set_bus_mute(Core.music_idx, AudioServer.get_bus_volume_db(Core.music_idx) <= MUTE_VOLUME_DB)
	AudioServer.set_bus_mute(Core.sound_idx, AudioServer.get_bus_volume_db(Core.sound_idx) <= MUTE_VOLUME_DB)

func play_ambient(ambient_name):
	if ambient.stream != null:
		ambient.stop()
	if ambients.has(ambient_name):
		ambient.stream = ambients[ambient_name]
		ambient.play()

func stop_ambient():
	ambient.stop()

func play_music(music_name):
	if music.stream != null:
		music.stop()
	if music_tracks.has(music_name):
		music.stream = music_tracks[music_name]
		music.play()

func pause_music(value):
	music.stream_paused = value

func stop_music():
	music.stop()

func play_sound(sound_name):
	if sound.stream != null:
		sound.stop()
	if sound_extra != null:
		sound_extra.stop()
	if !sounds.has(sound_name):
		return
	var tracks = sounds[sound_name]
	sound.stream = tracks[0]
	sound.play()
	if tracks.size() > 1:
		sound_extra.stream = tracks[1]
		sound_extra.play()

func stop_sound(sound_track = 1):
	if sound_track == 1:
		sound.stop()
	elif sound_track == 2:
		sound_extra.stop()
	elif sound_track == 0:
		sound.stop()
		sound_extra.stop()

func start_fade(duration):
	$tween.interpolate_property(music, 'volume_db', -6, -24, duration,
		Tween.TRANS_CUBIC, Tween.EASE_IN_OUT)
	$tween.start()

func stop_anim():
	$tween.stop_all()
	music.volume_db = -6

func stop_all_audio():
	stop_sound(0)
	stop_music()
	stop_ambient()
	stop_anim()

func _on_tween_tween_all_completed():
	music.volume_db = -6
