class_name SaveScreen
extends Screen
## Escolher save. Slot vazio = novo jogo; slot com dados = continuar.
## Nodes: Slot0, Slot1, Slot2 (SaveSlot).

@onready var _slots: Array[SaveSlot] = [%Slot0, %Slot1, %Slot2]


func _init() -> void:
	state = UI.State.SAVE


func _setup() -> void:
	for s in _slots:
		s.pressed.connect(_choose.bind(s.slot_index))


func _on_enter(_data: Dictionary) -> void:
	for s in _slots:
		s.refresh()
		s.selected = s.slot_index == session.slot and s.has_data


func _choose(i: int) -> void:
	for s in _slots:
		s.selected = s.slot_index == i
	await get_tree().create_timer(0.25).timeout  # deixa ver o retrato "selecionado"
	session.slot = i
	var d := SaveManager.read_slot(i)
	if d.is_empty():
		session.bosses = 0
		session.insects_total = GameSession.INSECTS_PER_LEVEL
		session.bosses_total = GameSession.BOSSES_PER_SAVE
		SaveManager.write_slot(i, session.to_dict())
	else:
		session.from_dict(d)
	go_to.emit(UI.State.LOADING, {})
