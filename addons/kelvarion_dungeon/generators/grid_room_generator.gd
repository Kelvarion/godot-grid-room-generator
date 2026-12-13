class_name KlvGridRoomGenerator
extends RefCounted
## The simplest useful dungeon: drop rooms on a grid where they fit, then join each
## room to the next with an L-shaped corridor. Always connected.
##
##     var generator := KlvGridRoomGenerator.new()
##     generator.generate(1234)               # same seed, same dungeon
##     if generator.is_floor(Vector2i(10, 8)):
##         pass                               # walkable
##     print(generator.to_text())             # a quick look at it
##
## Needs only KlvSeededRandom. Free to use under the MIT license.

const WALL: int = 0
const FLOOR: int = 1

var width: int = 48
var height: int = 30
## How many rooms to try to place. Crowded maps may end up with fewer.
var room_count: int = 9
var min_room_size: int = 4
var max_room_size: int = 9
## Empty cells kept between two rooms.
var padding: int = 2

## One byte per cell, row by row: WALL or FLOOR. Filled by generate().
var cells: PackedByteArray = PackedByteArray()
var rooms: Array[Rect2i] = []


func generate(p_seed: int) -> PackedByteArray:
	var rng := KlvSeededRandom.new(p_seed)
	var low := clampi(min_room_size, 3, 40)
	var high := maxi(low, max_room_size)
	width = maxi(width, high + 4)
	height = maxi(height, high + 4)
	cells = PackedByteArray()
	cells.resize(width * height)
	rooms = []
	for attempt in room_count * 30:
		if rooms.size() >= room_count:
			break
		var room_size := Vector2i(rng.range_int(low, high), rng.range_int(low, high))
		var corner := Vector2i(
			rng.range_int(1, width - 1 - room_size.x),
			rng.range_int(1, height - 1 - room_size.y),
		)
		var room := Rect2i(corner, room_size)
		var crowded := false
		for other in rooms:
			if room.grow(padding).intersects(other):
				crowded = true
				break
		if not crowded:
			rooms.append(room)
	rooms.sort_custom(_left_to_right)
	for room in rooms:
		for y in range(room.position.y, room.end.y):
			for x in range(room.position.x, room.end.x):
				cells[y * width + x] = FLOOR
	for room_index in range(1, rooms.size()):
		_corridor(rooms[room_index - 1].get_center(), rooms[room_index].get_center(), rng)
	return cells


func is_floor(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height and cells[cell.y * width + cell.x] == FLOOR


func floor_count() -> int:
	var total := 0
	for value in cells:
		total += int(value == FLOOR)
	return total


## True when every floor cell can be walked to from every other.
func is_fully_connected() -> bool:
	var start := -1
	for position in cells.size():
		if cells[position] == FLOOR:
			start = position
			break
	if start < 0:
		return true
	var seen := {}
	var queue: Array[Vector2i] = [Vector2i(start % width, floori(float(start) / float(width)))]
	seen[queue[0]] = true
	var head := 0
	while head < queue.size():
		var current: Vector2i = queue[head]
		head += 1
		for step in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
			var next: Vector2i = current + (step as Vector2i)
			if is_floor(next) and not seen.has(next):
				seen[next] = true
				queue.append(next)
	return seen.size() == floor_count()


## The dungeon as text: # for wall, . for floor.
func to_text() -> String:
	var lines: PackedStringArray = []
	for y in height:
		var line := ""
		for x in width:
			line += "." if cells[y * width + x] == FLOOR else "#"
		lines.append(line)
	return "\n".join(lines)


func _left_to_right(a: Rect2i, b: Rect2i) -> bool:
	if a.position.x != b.position.x:
		return a.position.x < b.position.x
	return a.position.y < b.position.y


func _corridor(from: Vector2i, to: Vector2i, rng: KlvSeededRandom) -> void:
	var corner := Vector2i(to.x, from.y) if rng.chance(0.5) else Vector2i(from.x, to.y)
	_carve(from, corner)
	_carve(corner, to)


func _carve(from: Vector2i, to: Vector2i) -> void:
	var step := Vector2i(signi(to.x - from.x), signi(to.y - from.y))
	var cell := from
	while true:
		cells[cell.y * width + cell.x] = FLOOR
		if cell == to:
			break
		cell += step
