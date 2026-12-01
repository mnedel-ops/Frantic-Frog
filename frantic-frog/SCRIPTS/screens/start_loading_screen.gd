class_name StartLoadingScreen
extends Screen
## Primeira tela: barra enche, depois "Toque para comecar". Toque/clique avanca.

@export var load_time := 2.0
@export var ready_text := "Toque para começar"

@onready var _bar: ProgressBar = %Bar
@onready var _label: Label = %Hint
var _ready_to_start := false
var _tween: Tween


func _init() -> void:
	state = UI.State.START_LOADING


func _on_enter(_data: Dictionary) -> void:
	_ready_to_start = false
	_bar.value = 0.0
	_bar.show()
	_label.modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_property(_bar, "value", _bar.max_value, load_time)
	_tween.tween_callback(_finish)


func _on_leave() -> void:
	if _tween:
		_tween.kill()


func _finish() -> void:
	_ready_to_start = true
	_bar.hide()
	_label.text = ready_text
	_tween = create_tween().set_loops()
	_tween.tween_property(_label, "modulate:a", 0.35, 0.7)
	_tween.tween_property(_label, "modulate:a", 1.0, 0.7)


func _gui_input(event: InputEvent) -> void:
	if _ready_to_start and event is InputEventMouseButton and event.pressed:
		_ready_to_start = false
		go_to.emit(UI.State.MENU, {})
