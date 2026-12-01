class_name MenuScreen
extends Screen
## Menu principal. Botoes ja navegam sozinhos (acao GO_TO no UIButton).


func _init() -> void:
	state = UI.State.MENU
