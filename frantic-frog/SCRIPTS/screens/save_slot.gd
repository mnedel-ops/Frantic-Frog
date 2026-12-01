class_name SaveSlot
extends Button
## Slot de save. Caixa = Theme (SlotButton/normal = CaixaSalvamento.png).
## Retrato: Theme icons SlotButton/content (SaveNeutro) e /selected (SaveSelecionado).
## Vazio = so a silhueta da propria caixa. Cor da caixa: `tint`.

@export var slot_index := 0
@export var empty_text := "Vazio"
@export var tint := Color.WHITE:
	set(v):
		tint = v
		self_modulate = v

var selected := false:
	set(v):
		selected = v
		_update_portrait()
var has_data := false

@onready var _portrait: TextureRect = $Portrait
@onready var _title: Label = $Title
@onready var _stats: Label = $Stats


func _ready() -> void:
	self_modulate = tint


func refresh() -> void:
	var d := SaveManager.read_slot(slot_index)
	has_data = not d.is_empty()
	_title.text = "Arquivo %d" % (slot_index + 1)
	if has_data:
		_stats.text = "%d/%d    %d/%d" % [d.get("insects", 0), d.get("insects_total", 10), d.get("bosses", 0), d.get("bosses_total", 3)]
	else:
		_stats.text = empty_text
	_update_portrait()


func _update_portrait() -> void:
	var key := &"selected" if selected else &"content"
	var show_it := has_data or selected
	_portrait.visible = show_it
	if show_it and has_theme_icon(key, &"SlotButton"):
		_portrait.texture = get_theme_icon(key, &"SlotButton")
