class_name AlbumEntry
extends Resource
## Um card do album. Crie .tres no inspetor e arraste no array `entries` do album.

@export var display_name := ""
@export_multiline var description := ""
@export var portrait: Texture2D
@export var color := Color.WHITE
@export var locked := false
