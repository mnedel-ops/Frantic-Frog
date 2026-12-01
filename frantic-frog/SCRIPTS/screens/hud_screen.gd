class_name HudScreen
extends Screen
## HUD: vidas (filhos de "Lives"), contador de insetos, engrenagem (Pause),
## botoes de acao e joystick. O gameplay chama session.collect_insect() /
## session.lose_life(); o HUD cuida de Vitoria/Derrota.

signal jump_pressed
signal tongue_pressed

@onready var _lives: Control = %Lives
@onready var _counter: Label = %Counter
@onready var _debug: Control = get_node_or_null("%Debug")
var _ended := false


func _init() -> void:
	state = UI.State.HUD


func _setup() -> void:
	if _debug:
		_debug.visible = OS.is_debug_build()
	session.changed.connect(_on_session_changed)


func _on_enter(_data: Dictionary) -> void:
	_ended = false
	_refresh()


func _on_session_changed() -> void:
	_refresh()
	if not visible or _ended:
		return
	if session.is_won():
		_ended = true
		go_to.emit(UI.State.VITORIA, {})
	elif session.is_lost():
		_ended = true
		go_to.emit(UI.State.DERROTA, {})


func _refresh() -> void:
	var i := 0
	for life in _lives.get_children():
		(life as CanvasItem).visible = i < session.lives
		i += 1
	_counter.text = "%d/%d" % [session.insects, session.insects_total]


func _on_action(id: StringName) -> void:
	match id:
		&"jump": jump_pressed.emit()
		&"tongue": tongue_pressed.emit()
		&"debug_insect": session.collect_insect()
		&"debug_life": session.lose_life()
