class_name LoadingScreen
extends Screen
## Tela de carregamento entre Save/Reiniciar e a fase. Barra de progresso real
## se `scene_to_preload` estiver preenchido (carrega em thread); senao barra
## fake de `min_time` segundos. Ao terminar vai para o HUD e zera a partida.

@export_file("*.tscn") var scene_to_preload := ""
@export var min_time := 1.6
@export var tips: Array[String] = ["Quem pensa no amanhã começa hoje,\nreciclando o que sobra e repensando\no que consome!"]

@onready var _bar: ProgressBar = %Bar
@onready var _tip: Label = %Tip
var _elapsed := 0.0
var _running := false


func _init() -> void:
	state = UI.State.LOADING


func _on_enter(_data: Dictionary) -> void:
	session.new_run()
	_bar.value = 0.0
	_elapsed = 0.0
	_running = true
	if not tips.is_empty():
		_tip.text = tips.pick_random()
	if scene_to_preload != "":
		ResourceLoader.load_threaded_request(scene_to_preload)


func _on_leave() -> void:
	_running = false


func _process(delta: float) -> void:
	if not _running:
		return
	_elapsed += delta
	var p := clampf(_elapsed / maxf(min_time, 0.01), 0.0, 1.0)
	if scene_to_preload != "":
		var prog: Array = []
		var status := ResourceLoader.load_threaded_get_status(scene_to_preload, prog)
		if status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("LoadingScreen: falhou ao carregar " + scene_to_preload)
			_running = false
			go_to.emit(UI.State.HUD, {})
			return
		p = minf(p, float(prog[0]) if not prog.is_empty() else 0.0)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			p = clampf(_elapsed / maxf(min_time, 0.01), 0.0, 1.0)
	_bar.value = lerpf(_bar.value, p * _bar.max_value, minf(1.0, delta * 12.0))
	if p >= 1.0 and _bar.value >= _bar.max_value - 0.5:
		_bar.value = _bar.max_value
		_running = false
		go_to.emit(UI.State.HUD, {})
