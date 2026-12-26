extends Node2D
## The Lite demo: KlvGridRoomGenerator, its floor cells and its list of rooms.
## N makes the next seed, R draws the same seed again.

const Art := preload("res://demo/art.gd")
const Ground := preload("res://demo/ground.gd")
const TILE := 16
const ORIGIN := Vector2(128, 58)

var seed_value := 7
var generator := KlvGridRoomGenerator.new()
var ground := Ground.new()


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("#1d1018"))
	generator.width = 64
	generator.height = 38
	generator.room_count = 12
	ground.map = generator
	ground.tile = TILE
	ground.position = ORIGIN
	ground.show_behind_parent = true
	add_child(ground)
	rebuild(seed_value)


func rebuild(p_seed: int) -> void:
	seed_value = p_seed
	generator.generate(seed_value)
	ground.look_seed = seed_value
	ground.queue_redraw()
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
	for room in generator.rooms:
		draw_rect(Rect2(ORIGIN + Vector2(room.position) * TILE, Vector2(room.size) * TILE), Color("#ffd27a"), false, 2.0)
	Art.words(self, Vector2(0, 38), "SEED %d    ROOMS %d    FLOOR CELLS %d    N NEXT SEED    R SAME SEED" % [seed_value, generator.rooms.size(), generator.floor_count()], 26, Color("#ffe3bd"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0)
	Art.words(self, Vector2(0, 702), "The full kit adds the BSP dungeon generator, markers, painter, fog of war and tests.", 22, Color("#e9b98f"), HORIZONTAL_ALIGNMENT_CENTER, 1280.0)
