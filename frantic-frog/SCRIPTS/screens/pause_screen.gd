class_name PauseScreen
extends Screen
## Pause (overlay do HUD). "Progresso": grade de insetos criada por script
## dentro do Control "Grid" (sem Containers): coletados claros, faltantes escuros.

@export var insect_icon: Texture2D
@export var columns := 5
@export var cell := Vector2(64, 64)

@onready var _grid: Control = %Grid


func _init() -> void:
	state = UI.State.PAUSE


func _on_enter(_data: Dictionary) -> void:
	for c in _grid.get_children():
		c.queue_free()
	for i in session.insects_total:
		var t := TextureRect.new()
		t.texture = insect_icon
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.size = cell
		t.position = Vector2(i % columns, floori(i / float(columns))) * cell
		t.modulate = Color.WHITE if i < session.insects else Color(0.2, 0.2, 0.2, 0.8)
		_grid.add_child(t)
