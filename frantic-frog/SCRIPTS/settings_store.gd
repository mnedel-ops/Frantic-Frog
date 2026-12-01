class_name SettingsStore
extends RefCounted
## Opcoes do jogador em user://settings.cfg. Mute usa os buses "SFX" e "Music"
## (crie em Project > Audio). Se o bus nao existir, so guarda o valor.

const PATH := "user://settings.cfg"

static var sfx_on := true
static var music_on := true
static var _loaded := false


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		sfx_on = cfg.get_value("audio", "sfx_on", true)
		music_on = cfg.get_value("audio", "music_on", true)
	apply()


static func set_sfx(on: bool) -> void:
	sfx_on = on
	apply()
	_save()


static func set_music(on: bool) -> void:
	music_on = on
	apply()
	_save()


static func apply() -> void:
	_mute(&"SFX", not sfx_on)
	_mute(&"Music", not music_on)


static func _mute(bus_name: StringName, mute: bool) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx >= 0:
		AudioServer.set_bus_mute(idx, mute)


static func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "sfx_on", sfx_on)
	cfg.set_value("audio", "music_on", music_on)
	cfg.save(PATH)
