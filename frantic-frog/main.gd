class_name StateManager
extends Control
## Maquina de estados dos menus. No raiz fica um Control (sem Containers);
## cada filho que seja `Screen` vira uma tela. Fluxo: ver UI.FLOW.
## Telas pedem mudanca por sinal (go_to / go_back); aqui valida, mantem
## historico do Voltar, faz fade e bloqueia clique durante a transicao.

signal state_changed(old_state: UI.State, new_state: UI.State)

@export var start_state := UI.State.START_LOADING
@export_range(0.0, 1.0, 0.01) var fade_time := 0.18

var state: UI.State
var session := GameSession.new()

var _screens := {}  # UI.State -> Screen
var _history: Array[UI.State] = []
var _busy := false
var _blocker: Control


## _enter_tree roda no pai ANTES do _ready dos filhos: a sessao ja esta
## injetada quando cada tela roda seu _setup.
func _enter_tree() -> void:
	for child in get_children():
		if child is Screen:
			var screen := child as Screen
			screen.session = session
			screen.go_to.connect(change_state)
			screen.go_back.connect(back)


func _ready() -> void:
	SettingsStore.ensure_loaded()
	# _ready dos filhos ja rodou (state de cada tela definido em _init).
	for child in get_children():
		if child is Screen:
			var screen := child as Screen
			if _screens.has(screen.state):
				push_error("StateManager: duas telas com o estado %s" % UI.State.keys()[screen.state])
			_screens[screen.state] = screen
			screen.hide()
			screen.modulate.a = 1.0
	_blocker = Control.new()
	_blocker.name = "InputBlocker"
	_blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	_blocker.hide()
	add_child(_blocker)
	_blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	_show_now(start_state)


## Vai para `target` se o fluxo permitir. `data` chega no _on_enter da tela destino.
func change_state(target: UI.State, data: Dictionary = {}) -> void:
	if _busy or target == state:
		return
	if not UI.can_go(state, target):
		push_warning("Fluxo nao permite %s -> %s" % [UI.State.keys()[state], UI.State.keys()[target]])
		return
	if not _screens.has(target):
		push_error("Sem tela para o estado %s" % UI.State.keys()[target])
		return
	if UI.ROOTS.has(target):
		_history.clear()
	elif not UI.TRANSIENT.has(state):
		_history.append(state)
	await _switch(target, data)


## Volta ao estado anterior do historico (MENU se estiver vazio).
func back() -> void:
	if _busy or UI.TRANSIENT.has(state):
		return
	var target: UI.State = UI.State.MENU
	if not _history.is_empty():
		target = _history.pop_back()
	if target == state:
		return
	await _switch(target, {})


func _show_now(target: UI.State) -> void:
	state = target
	for s in _screens:
		var screen: Screen = _screens[s]
		screen.hide()
	for s in UI.visible_set(target):
		(_screens[s] as Screen).enter({})


func _switch(target: UI.State, data: Dictionary) -> void:
	_busy = true
	_blocker.show()
	var old := state
	var wanted := UI.visible_set(target)
	var to_hide: Array[Screen] = []
	var to_show: Array[Screen] = []
	for s in _screens:
		var screen: Screen = _screens[s]
		if screen.visible and not wanted.has(s):
			to_hide.append(screen)
		elif not screen.visible and wanted.has(s):
			to_show.append(screen)
	await _fade(to_hide, 0.0)
	for screen in to_hide:
		screen.leave()
		screen.modulate.a = 1.0
	state = target
	for screen in to_show:
		screen.modulate.a = 0.0
		screen.enter(data if screen.state == target else {})
	await _fade(to_show, 1.0)
	_blocker.hide()
	_busy = false
	state_changed.emit(old, target)


func _fade(list: Array[Screen], to: float) -> void:
	if list.is_empty():
		return
	if fade_time <= 0.0:
		for screen in list:
			screen.modulate.a = to
		return
	var tw := create_tween().set_parallel(true)
	for screen in list:
		tw.tween_property(screen, "modulate:a", to, fade_time)
	await tw.finished


# --- botao fisico Voltar / Esc ---
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		_on_cancel()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_on_cancel()


func _on_cancel() -> void:
	match state:
		UI.State.HUD:
			change_state(UI.State.PAUSE)
		UI.State.MENU, UI.State.START_LOADING, UI.State.LOADING:
			pass
		_:
			back()
