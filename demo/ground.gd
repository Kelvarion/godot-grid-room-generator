extends Node2D
## Draws a dungeon with Kenney's tiles, to show how to dress a map in your own art. In the
## full demo the TileMapLayer of the kit stays in place for the collisions.
## [member map] is anything with width, height and is_floor(cell).

const Art := preload("res://demo/art.gd")
const ROCK := Color("#73372f")
const LINE := Color("#3f2631")
const TRIM := Color("#c0cbdc")

var map: RefCounted
var look_seed := 0
var tile := 16


func _draw() -> void:
	if map == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = look_seed
	for y in map.height:
		for x in map.width:
			var cell := Vector2i(x, y)
			var at := (Vector2(cell) + Vector2(0.5, 0.5)) * tile
			var roll := rng.randf()
			if map.is_floor(cell):
				var index := 48
				if not map.is_floor(cell + Vector2i.UP):
					index = 51 if roll < 0.2 else 50
				elif roll < 0.10:
					index = 49
				elif roll < 0.14:
					index = 42
				Art.tile(self, Art.DUNGEON, index, at)
			elif _face(cell):
				var wall := 40
				if map.is_floor(cell + Vector2i.LEFT + Vector2i.DOWN) and map.is_floor(cell + Vector2i.RIGHT + Vector2i.DOWN):
					if roll < 0.10:
						wall = 29
					elif roll < 0.16:
						wall = 28
					elif roll < 0.20:
						wall = 19
				Art.tile(self, Art.DUNGEON, wall, at)
			elif _near(cell):
				_rock(cell)


## A wall cell whose lower neighbour is floor shows its bricks.
func _face(cell: Vector2i) -> bool:
	return not map.is_floor(cell) and map.is_floor(cell + Vector2i.DOWN)


func _open(cell: Vector2i) -> bool:
	return map.is_floor(cell) or _face(cell)


func _near(cell: Vector2i) -> bool:
	for dy in range(-1, 3):
		for dx in range(-1, 2):
			if map.is_floor(cell + Vector2i(dx, dy)):
				return true
	return false


## The top of the rock, with a light edge towards every open side.
func _rock(cell: Vector2i) -> void:
	var corner := Vector2(cell) * tile
	draw_rect(Rect2(corner, Vector2(tile, tile)), ROCK)
	var up := _open(cell + Vector2i.UP)
	var down := _open(cell + Vector2i.DOWN)
	var left := _open(cell + Vector2i.LEFT)
	var right := _open(cell + Vector2i.RIGHT)
	for pass_index in 2:
		var color := LINE if pass_index == 0 else TRIM
		var from := 0.0 if pass_index == 0 else 1.0
		var width := 5.0 if pass_index == 0 else 3.0
		if up:
			draw_rect(Rect2(corner + Vector2(0, from), Vector2(tile, width)), color)
		if down:
			draw_rect(Rect2(corner + Vector2(0, tile - from - width), Vector2(tile, width)), color)
		if left:
			draw_rect(Rect2(corner + Vector2(from, 0), Vector2(width, tile)), color)
		if right:
			draw_rect(Rect2(corner + Vector2(tile - from - width, 0), Vector2(width, tile)), color)
		for diagonal: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
			if _open(cell + diagonal) and not _open(cell + Vector2i(diagonal.x, 0)) and not _open(cell + Vector2i(0, diagonal.y)):
				var x := from if diagonal.x < 0 else tile - from - width
				var y := from if diagonal.y < 0 else tile - from - width
				draw_rect(Rect2(corner + Vector2(x, y), Vector2(width, width)), color)
