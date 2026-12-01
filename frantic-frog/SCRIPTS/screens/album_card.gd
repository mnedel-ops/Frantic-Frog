class_name AlbumCard
extends Control
## Card do album. Visual: Theme (CardFrame, CardName, CardText). Cor: AlbumEntry.color.

@onready var _frame: Control = %Frame
@onready var _portrait: TextureRect = %Portrait
@onready var _name: Label = %CardName
@onready var _text: Label = %CardText


func setup(entry: AlbumEntry) -> void:
	_frame.self_modulate = entry.color
	_portrait.texture = entry.portrait
	_portrait.modulate = Color(0.15, 0.15, 0.15) if entry.locked else Color.WHITE
	_name.text = "???" if entry.locked else entry.display_name
	_fit_name()
	_text.text = "Em breve" if entry.locked else entry.description


## Encolhe o titulo ate caber na faixa (nomes longos).
func _fit_name() -> void:
	var font := _name.get_theme_font(&"font")
	var sz := _name.get_theme_font_size(&"font_size")
	while sz > 10 and font.get_string_size(_name.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > _name.size.x - 16.0:
		sz -= 1
	_name.add_theme_font_size_override(&"font_size", sz)
