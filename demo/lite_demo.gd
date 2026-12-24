extends Node2D
## The Lite demo: KlvGridRoomGenerator drawn with plain rectangles.
## N makes the next seed, R draws the same seed again.

const TILE := 18

var seed_value := 7
var generator := KlvGridRoomGenerator.new()


func _ready() -> void:
	generator.width = 64
	generator.height = 38
	generator.room_count = 12
	generator.generate(seed_value)


func rebuild(p_seed: int) -> void:
	seed_value = p_seed
	generator.generate(seed_value)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_N:
		rebuild(seed_value + 1)
	elif key.keycode == KEY_R:
		rebuild(seed_value)


func _draw() -> void:
	var origin := Vector2(60.0, 20.0)
	draw_rect(Rect2(origin, Vector2(generator.width, generator.height) * float(TILE)), Color("141a2e"))
	for y in generator.height:
		for x in generator.width:
			if generator.is_floor(Vector2i(x, y)):
				var shade := Color("3a4468") if (x + y) % 2 == 0 else Color("424d75")
				draw_rect(Rect2(origin + Vector2(x, y) * float(TILE), Vector2.ONE * float(TILE)), shade)
	for room in generator.rooms:
		draw_rect(Rect2(origin + Vector2(room.position) * float(TILE), Vector2(room.size) * float(TILE)), Color("5ad1ff"), false, 1.5)
	var text := "Seed %d    Rooms %d    Floor cells %d    N: next seed    R: same seed" % [seed_value, generator.rooms.size(), generator.floor_count()]
	draw_string(ThemeDB.fallback_font, Vector2(60.0, 14.0), text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, Color("c3cde8"))
	draw_string(ThemeDB.fallback_font, Vector2(60.0, 700.0), "The full kit adds the BSP dungeon generator, markers, painter, fog of war and tests.", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("8c9bc2"))
