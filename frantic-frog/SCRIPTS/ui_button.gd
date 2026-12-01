@tool
class_name UIButton
extends Button
## Botao = caixa (Button, desenhado pelo Theme) + TextureRect "Icon" + Label "Text".
## Visual todo vem do Theme (tipo Button). Cor individual: `tint`.

enum Action { NONE, GO_TO, BACK, CUSTOM }

signal activated(button: UIButton)

@export var label_text := "":
	set(v):
		label_text = v
		_refresh()
@export var icon_texture: Texture2D:
	set(v):
		icon_texture = v
		_refresh()
## Fatia da largura reservada ao icone (0 a 1).
@export_range(0.0, 0.6, 0.01) var icon_ratio := 0.3:
	set(v):
		icon_ratio = v
		_refresh()
## 0 = usa o tamanho do Theme.
@export var font_size := 0:
	set(v):
		font_size = v
		_refresh()
## Multiplica a cor do desenho do botao (self_modulate). Branco = cor do Theme.
@export var tint := Color.WHITE:
	set(v):
		tint = v
		self_modulate = v

@export_group("Acao")
@export var action := Action.NONE
@export var target := UI.State.MENU
@export var action_id: StringName = &""

var _tween: Tween


func _ready() -> void:
	_refresh()
	self_modulate = tint
	if Engine.is_editor_hint():
		return
	pivot_offset = size / 2.0
	resized.connect(func() -> void: pivot_offset = size / 2.0)
	button_down.connect(_squash.bind(0.94))
	button_up.connect(_squash.bind(1.0))
	pressed.connect(func() -> void: activated.emit(self))


func _squash(to: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "scale", Vector2.ONE * to, 0.08)


func _refresh() -> void:
	var icon_node := get_node_or_null("Icon") as TextureRect
	var text_node := get_node_or_null("Text") as Label
	if icon_node == null or text_node == null:
		return
	var has_icon := icon_texture != null
	var has_text := label_text != ""
	icon_node.visible = has_icon
	icon_node.texture = icon_texture
	icon_node.anchor_right = icon_ratio if has_text else 1.0
	text_node.visible = has_text
	text_node.text = label_text
	text_node.anchor_left = icon_ratio if has_icon else 0.0
	if font_size > 0:
		text_node.add_theme_font_size_override(&"font_size", font_size)
	else:
		text_node.remove_theme_font_size_override(&"font_size")
