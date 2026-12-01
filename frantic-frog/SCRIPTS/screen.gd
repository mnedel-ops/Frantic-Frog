class_name Screen
extends Control
## Base de toda tela. Telas NAO se conhecem: pedem navegacao por sinal e o
## StateManager decide. Subclasses: defina `state` em _init e use os hooks
## _setup / _on_enter / _on_leave / _on_action (nao sobrescreva _ready).

signal go_to(target: UI.State, data: Dictionary)
signal go_back

var state: UI.State = UI.State.MENU
var session: GameSession  ## injetado pelo StateManager antes de _ready


func _ready() -> void:
	_wire_buttons(self)
	_setup()


func enter(data: Dictionary = {}) -> void:
	show()
	_on_enter(data)


func leave() -> void:
	_on_leave()
	hide()


func _wire_buttons(node: Node) -> void:
	for child in node.get_children():
		if child is UIButton:
			(child as UIButton).activated.connect(_on_button)
		_wire_buttons(child)


func _on_button(btn: UIButton) -> void:
	match btn.action:
		UIButton.Action.GO_TO:
			go_to.emit(btn.target, {})
		UIButton.Action.BACK:
			go_back.emit()
		UIButton.Action.CUSTOM:
			_on_action(btn.action_id)


# --- hooks ---
func _setup() -> void:
	pass

func _on_enter(_data: Dictionary) -> void:
	pass

func _on_leave() -> void:
	pass

func _on_action(_id: StringName) -> void:
	pass
