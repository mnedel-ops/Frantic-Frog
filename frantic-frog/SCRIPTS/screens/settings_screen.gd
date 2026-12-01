class_name SettingsScreen
extends Screen
## Configuracoes. Toggles de audio persistem; os 4 botoes de baixo abrem links
## (defina as URLs no inspetor). Dica: coloque um "portao parental" antes de
## abrir link externo, o publico e infantil.

@export var documents_url := ""
@export var terms_url := ""
@export var social_url := ""

signal controls_requested

@onready var _sfx: UIButton = %SfxToggle
@onready var _music: UIButton = %MusicToggle
@onready var _sfx_switch: CheckButton = %SfxSwitch
@onready var _music_switch: CheckButton = %MusicSwitch


func _init() -> void:
	state = UI.State.SETTINGS


func _setup() -> void:
	_sfx.toggled.connect(func(on: bool) -> void:
		_sfx_switch.button_pressed = on
		SettingsStore.set_sfx(on))
	_music.toggled.connect(func(on: bool) -> void:
		_music_switch.button_pressed = on
		SettingsStore.set_music(on))


func _on_enter(_data: Dictionary) -> void:
	SettingsStore.ensure_loaded()
	_sfx.set_pressed_no_signal(SettingsStore.sfx_on)
	_music.set_pressed_no_signal(SettingsStore.music_on)
	_sfx_switch.set_pressed_no_signal(SettingsStore.sfx_on)
	_music_switch.set_pressed_no_signal(SettingsStore.music_on)


func _on_action(id: StringName) -> void:
	match id:
		&"controles": controls_requested.emit()
		&"documentos": _open(documents_url)
		&"termos": _open(terms_url)
		&"redes": _open(social_url)


func _open(url: String) -> void:
	if url != "":
		OS.shell_open(url)
