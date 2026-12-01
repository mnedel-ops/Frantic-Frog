@tool
class_name PageDots
extends Control
## Bolinhas de pagina. Cores/tamanho vem do Theme, tipo "PageDots":
##   colors: active, inactive   constants: radius, spacing

@export var count := 5:
	set(v):
		count = v
		queue_redraw()
@export var current := 0:
	set(v):
		current = v
		queue_redraw()


func _draw() -> void:
	if count <= 0:
		return
	var r := float(get_theme_constant(&"radius", &"PageDots")) if has_theme_constant(&"radius", &"PageDots") else 9.0
	var sp := float(get_theme_constant(&"spacing", &"PageDots")) if has_theme_constant(&"spacing", &"PageDots") else 14.0
	var on := get_theme_color(&"active", &"PageDots") if has_theme_color(&"active", &"PageDots") else Color(0.45, 0.85, 0.2)
	var off := get_theme_color(&"inactive", &"PageDots") if has_theme_color(&"inactive", &"PageDots") else Color(0.35, 0.4, 0.3)
	var total := count * r * 2.0 + (count - 1) * sp
	var x := (size.x - total) * 0.5 + r
	var y := size.y * 0.5
	for i in count:
		draw_circle(Vector2(x, y), r, on if i == current else off)
		x += r * 2.0 + sp


func bind(carousel: SwipeCarousel) -> void:
	count = carousel.card_count()
	current = carousel.page
	carousel.page_changed.connect(func(i: int, n: int) -> void:
		count = n
		current = i)
