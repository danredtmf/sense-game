extends Node

const SAVE_PATH = "user://save.data"
const SETTINGS_PATH = "user://settings.data"

const NOTES_TOTAL = 5
const NOTES_TOTAL_GOOD = 8
const INSIGHTS_TOTAL = 6

var is_ending = false
var is_good_ending = false
var is_main_menu_jampscare_done = false
var is_game_passed = false
var saved_pos_player = Vector3.ZERO
var saved_notes = []
var saved_insights = []

var is_picked_lie_insight = false
var is_created_smile = false

enum LANG {ENGLISH = 0, RUSSIAN = 1}

var saved_mouse_sensitivity = 0.2
var saved_fullscreen_mode = true
var saved_language = LANG.ENGLISH
var saved_performance_monitor = false
var saved_vsync = true
var saved_music_volume : float
var saved_sound_volume : float

var data

func packing(action_id, id = 0):
	if action_id == 'note' && id != 0:
		saved_notes.append(id)
	elif action_id == 'insight' && id != 0:
		saved_insights.append(id)

func open_note(id):
	return [tr('note_'+str(id)), tr('note_'+str(id)+'_text')]

func apply_language():
	if saved_language == LANG.RUSSIAN:
		TranslationServer.set_locale('ru')
	else:
		TranslationServer.set_locale('en')

func reset_game():
	is_ending = false
	is_good_ending = false
	is_main_menu_jampscare_done = false
	is_game_passed = false
	saved_pos_player = Vector3.ZERO
	saved_notes = []
	saved_insights = []
	saving()

func reset_settings():
	saved_mouse_sensitivity = 0.2
	saved_fullscreen_mode = true
	saved_language = LANG.ENGLISH
	saved_performance_monitor = false
	saved_vsync = true
	AudioServer.set_bus_volume_db(Core.music_idx, 0)
	AudioServer.set_bus_volume_db(Core.sound_idx, 0)
	saved_music_volume = AudioServer.get_bus_volume_db(Core.music_idx)
	saved_sound_volume = AudioServer.get_bus_volume_db(Core.sound_idx)
	OS.window_fullscreen = saved_fullscreen_mode
	saving_settings()

func saving_settings():
	_write_json(SETTINGS_PATH, {
		'fullscreen': saved_fullscreen_mode,
		'sensitivity': saved_mouse_sensitivity,
		'lang': saved_language,
		'performance_monitor': saved_performance_monitor,
		'vsync': saved_vsync,
		'saved_music_volume': saved_music_volume,
		'saved_sound_volume': saved_sound_volume,
	})

func loading_settings():
	data = _read_json(SETTINGS_PATH)
	if data:
		saved_fullscreen_mode = data.get('fullscreen', saved_fullscreen_mode)
		saved_mouse_sensitivity = data.get('sensitivity', saved_mouse_sensitivity)
		saved_language = data.get('lang', saved_language)
		saved_performance_monitor = data.get('performance_monitor', saved_performance_monitor)
		saved_vsync = data.get('vsync', saved_vsync)
		saved_music_volume = data.get('saved_music_volume', AudioServer.get_bus_volume_db(Core.music_idx))
		saved_sound_volume = data.get('saved_sound_volume', AudioServer.get_bus_volume_db(Core.sound_idx))

func saving():
	_write_json(SAVE_PATH, {
		'is_ending': is_ending,
		'is_good_ending': is_good_ending,
		'is_main_menu_jampscare_done': is_main_menu_jampscare_done,
		'is_game_passed': is_game_passed,
		'saved_pos_player': [saved_pos_player.x, saved_pos_player.y, saved_pos_player.z],
		'saved_notes': saved_notes,
		'saved_insights': saved_insights,
	})

func loading():
	data = _read_json(SAVE_PATH)
	if data:
		is_ending = data.get('is_ending', is_ending)
		is_good_ending = data.get('is_good_ending', is_good_ending)
		is_main_menu_jampscare_done = data.get('is_main_menu_jampscare_done', is_main_menu_jampscare_done)
		is_game_passed = data.get('is_game_passed', is_game_passed)
		if data.has('saved_pos_player'):
			saved_pos_player = Vector3(data.saved_pos_player[0], data.saved_pos_player[1], data.saved_pos_player[2])
		saved_notes = data.get('saved_notes', saved_notes)
		saved_insights = data.get('saved_insights', saved_insights)

func _write_json(path, value):
	var file = File.new()
	if file.open(path, File.WRITE) != OK:
		printerr('Не удалось открыть на запись: ', path)
		return
	file.store_line(to_json(value))
	file.close()

func _read_json(path):
	var file = File.new()
	if file.open(path, File.READ) != OK:
		return null
	var value = parse_json(file.get_as_text())
	file.close()
	return value
