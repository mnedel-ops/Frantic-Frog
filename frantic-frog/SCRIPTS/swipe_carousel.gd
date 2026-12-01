class_name SwipeCarousel
extends Control
## Carrossel por arrasto (mouse ou toque): segura e puxa para o lado, solta e ele
## encaixa no card mais proximo (com inercia). Sem Containers: os cards sao
## filhos Control diretos, posicionados por script lado a lado.

signal page_changed(index: int, count: int)

@export var side_padding := 24.0
@export var gap := 22.0
## Pixels de arrasto antes de contar como "puxar" (evita falso arrasto no toque).
@export var drag_threshold := 8.0
## Quanto da velocidade do dedo entra na escolha do card (segundos de projecao).
@export_range(0.0, 0.5, 0.01) var fling_projection := 0.15
@export var snap_time := 0.28
## Resistencia ao puxar alem das pontas (0 = trava, 1 = livre).
@export_range(0.0, 1.0, 0.05) var overscroll := 0.35

var page := 0
var _scroll := 0.0
var _base_x: Array[float] = []
var _snaps: Array[float] = []
var _max_scroll := 0.0
var _pressed := false
var _dragging := false
var _press_x := 0.0
var _last_ms := 0
var _velocity := 0.0
var _tween: Tween


func _ready() -> void:
	clip_contents = true
	resized.connect(refresh)
	refresh()


func card_count() -> int:
	return _base_x.size()


## Chame depois de adicionar/remover cards.
func refresh() -> void:
	_base_x.clear()
	var x := side_padding
	for child in get_children():
		var card := child as Control
		if card == null or not card.visible:
			continue
		_ignore_mouse(card)
		card.position = Vector2(x, (size.y - card.size.y) * 0.5)
		_base_x.append(x)
		x += card.size.x + gap
	_max_scroll = maxf(0.0, x - gap + side_padding - size.x)
	_snaps.clear()
	for bx in _base_x:
		_snaps.append(clampf(bx - side_padding, 0.0, _max_scroll))
	_scroll = clampf(_scroll, 0.0, _max_scroll)
	_apply()
	_update_page(true)


func go_to_page(index: int, animate := true) -> void:
	if _snaps.is_empty():
		return
	_tween_to(_snaps[clampi(index, 0, _snaps.size() - 1)], animate)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_kill_tween()
				_pressed = true
				_dragging = false
				_press_x = mb.position.x
				_velocity = 0.0
				_last_ms = Time.get_ticks_msec()
			elif _pressed:
				_pressed = false
				if _dragging:
					_release()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			go_to_page(page + 1)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			go_to_page(page - 1)
	elif event is InputEventMouseMotion and _pressed:
		var mm := event as InputEventMouseMotion
		if not _dragging and absf(mm.position.x - _press_x) > drag_threshold:
			_dragging = true
		if _dragging:
			var now := Time.get_ticks_msec()
			var dt := maxf(0.001, (now - _last_ms) / 1000.0)
			_last_ms = now
			_velocity = lerpf(_velocity, -mm.relative.x / dt, 0.4)
			var next := _scroll - mm.relative.x
			if next < 0.0 or next > _max_scroll:
				next = _scroll - mm.relative.x * overscroll
			_set_scroll(next)
			accept_event()


func _release() -> void:
	var projected := clampf(_scroll + _velocity * fling_projection, 0.0, _max_scroll)
	_tween_to(_snaps[_nearest(projected)] if not _snaps.is_empty() else 0.0, true)


func _tween_to(target: float, animate: bool) -> void:
	_kill_tween()
	if not animate or snap_time <= 0.0:
		_set_scroll(target)
		return
	_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_method(_set_scroll, _scroll, target, snap_time)


func _kill_tween() -> void:
	if _tween:
		_tween.kill()
		_tween = null


func _set_scroll(v: float) -> void:
	_scroll = v
	_apply()
	_update_page(false)


func _apply() -> void:
	var i := 0
	for child in get_children():
		var card := child as Control
		if card == null or not card.visible:
			continue
		if i < _base_x.size():
			card.position.x = _base_x[i] - _scroll
		i += 1


func _nearest(at: float) -> int:
	var best := 0
	var best_d := INF
	for i in _snaps.size():
		var d := absf(_snaps[i] - at)
		if d <= best_d:
			best_d = d
			best = i
	return best


func _update_page(force: bool) -> void:
	if _snaps.is_empty():
		return
	var p := _nearest(_scroll)
	if p != page or force:
		page = p
		page_changed.emit(page, _snaps.size())


## Cards nao podem roubar o mouse, senao o arrasto nao chega no carrossel.
func _ignore_mouse(node: Node) -> void:
	if node is Control and not node is BaseButton:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in node.get_children():
		_ignore_mouse(c)
