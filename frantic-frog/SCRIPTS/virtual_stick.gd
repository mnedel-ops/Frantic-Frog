class_name VirtualStick
extends Control
## Joystick de toque sem Containers. Filhos Control: "Base" e "Knob" (arte no
## editor). `value` vai de -1 a 1 em cada eixo. Funciona com mouse e toque.

signal value_changed(value: Vector2)

@export var radius := 60.0

var value := Vector2.ZERO
var _active := false
@onready var _base: Control = get_node_or_null("Base")
@onready var _knob: Control = get_node_or_null("Knob")


func _ready() -> void:
	_center_knob()
	resized.connect(_center_knob)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_active = (event as InputEventMouseButton).pressed
		if _active:
			_drive((event as InputEventMouseButton).position)
		else:
			_set_value(Vector2.ZERO)
		accept_event()
	elif event is InputEventMouseMotion and _active:
		_drive((event as InputEventMouseMotion).position)
		accept_event()


func _drive(local: Vector2) -> void:
	_set_value(((local - size * 0.5) / radius).limit_length(1.0))


func _set_value(v: Vector2) -> void:
	value = v
	_center_knob()
	value_changed.emit(value)


func _center_knob() -> void:
	if _knob:
		_knob.position = size * 0.5 - _knob.size * 0.5 + value * radius
