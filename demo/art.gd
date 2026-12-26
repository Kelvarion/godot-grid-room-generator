extends RefCounted
## The demo's pictures: 16 pixel tiles by Kenney (kenney.nl, CC0).

const DUNGEON := preload("res://demo/art/tiny_dungeon.png")
const FONT := preload("res://demo/art/jersey15.ttf")
const COLUMNS := 12


## Draw one tile with its centre at [param where]. [param zoom] is the size of one pixel.
static func tile(canvas: CanvasItem, sheet: Texture2D, index: int, where: Vector2, zoom := 1.0, tint := Color.WHITE, flip := false, turn := 0.0) -> void:
	canvas.draw_set_transform(where, turn, Vector2(-zoom if flip else zoom, zoom))
	var cell := Vector2(index % COLUMNS, int(index / float(COLUMNS))) * 16.0
	canvas.draw_texture_rect_region(sheet, Rect2(-8, -8, 16, 16), Rect2(cell, Vector2(16, 16)), tint)
	canvas.draw_set_transform(Vector2.ZERO)


static func words(canvas: CanvasItem, where: Vector2, text: String, size := 26, tint := Color("#fff1dc"), align := HORIZONTAL_ALIGNMENT_LEFT, width := -1.0) -> void:
	canvas.draw_string_outline(FONT, where, text, align, width, size, 8, Color("#3f2631"))
	canvas.draw_string(FONT, where, text, align, width, size, tint)
