class_name AlbumScreen
extends Screen
## Album com carrossel por arrasto. Preencha `entries` no inspetor (AlbumEntry);
## se vazio usa `_default_entries()` das subclasses.

@export var entries: Array[AlbumEntry] = []
@export var card_scene: PackedScene

@onready var _carousel: SwipeCarousel = %Carousel
@onready var _dots: PageDots = %Dots


func _setup() -> void:
	for e in (entries if not entries.is_empty() else _default_entries()):
		var card := card_scene.instantiate() as AlbumCard
		_carousel.add_child(card)
		card.setup(e)
	_carousel.refresh()
	_dots.bind(_carousel)


func _on_enter(_data: Dictionary) -> void:
	_carousel.go_to_page(0, false)


func _default_entries() -> Array[AlbumEntry]:
	return []


static func make_entry(n: String, d: String, c: Color, locked := false) -> AlbumEntry:
	var e := AlbumEntry.new()
	e.display_name = n
	e.description = d
	e.color = c
	e.locked = locked
	return e
