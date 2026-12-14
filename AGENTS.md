# AGENTS.md: Kelvarion Grid Room Generator (free Lite of the 2D Procedural Dungeon & Room Generator Kit) for Godot 4

For coding assistants. Everything below is taken from the kit's own source files in `addons/kelvarion_dungeon/`. If this file and the source disagree, the source is right.

Tested on: Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Not tested: .NET, web, mobile, Godot 3.
2D, square grid cells, one floor per map. Plain GDScript: no plugin to enable, no autoloads, no dependencies. Every class name starts with `Klv`.

This Lite has only `KlvGridRoomGenerator` and `KlvSeededRandom`.

## Rules that cause most mistakes
- Both classes are plain data (`RefCounted`), not nodes. `KlvGridRoomGenerator.new()`, set properties, call `generate(seed)`; nothing is added to the scene.
- Cells are `Vector2i`; `cells` is one byte per cell, row by row (`cells[y * width + x]`), WALL = 0, FLOOR = 1.
- The same seed gives the same dungeon only while the settings are the same. Crowded maps may place fewer rooms than `room_count`.
- Use `KlvSeededRandom` (not `randi()`) for anything you want to reproduce from a seed.
- The Lite has no markers, no painter, no map class and no save helpers. Those are in the full kit; do not write code that uses `KlvDungeonGenerator`, `KlvDungeonMap`, `KlvSpawnMarker` or `KlvDungeonPainter` in a project that has the Lite alone.

## Two wiring recipes (complete, each was run headless)

### 1. Generate and look at a dungeon
```gdscript
extends Node


func quick_look(seed_value: int) -> String:
	var generator := KlvGridRoomGenerator.new()
	generator.room_count = 12
	generator.generate(seed_value)                       # same seed, same dungeon
	return generator.to_text()                           # # wall, . floor
```

### 2. Place a hero in the first room and draw the floor
```gdscript
extends Node2D

const TILE := 16


func _ready() -> void:
	var generator := KlvGridRoomGenerator.new()
	generator.generate(1234)
	var first: Rect2i = generator.rooms[0]
	var hero := Node2D.new()
	hero.position = (Vector2(first.get_center()) + Vector2(0.5, 0.5)) * TILE
	add_child(hero)
	for y in generator.height:
		for x in generator.width:
			if generator.is_floor(Vector2i(x, y)):
				var tile := ColorRect.new()
				tile.color = Color("3a4468")
				tile.position = Vector2(x, y) * TILE
				tile.size = Vector2(TILE, TILE)
				add_child(tile)
```

## Behaviour details, read from the source
- `generate(seed)` fills `cells` (one byte per cell) and `rooms` (an `Array[Rect2i]`) and also returns the cells. `is_fully_connected()` checks that every floor cell can reach every other.
- `padding` keeps empty cells between rooms; with a high `room_count` on a small map fewer rooms fit.

## Godot 3 idioms: do not use them
This is Godot 4 GDScript 2.0. Write the Godot 4 form:
- `@export var x: float = 1.0`, not `export var x = 1.0`; `@onready var n = $Child`, not `onready var`.
- `signal.connect(callable)` and `signal.emit(args)`, not `connect("signal", self, "method")` or `emit_signal(...)`.
- `TileMapLayer` (Godot 4.3+), not the old multi-layer `TileMap` calls like `set_cell(layer, ...)` on a TileMap, and not `TileMap.set_cellv`. `TileMapLayer.set_cell(coords, source_id, atlas_coords)`.
- `Vector2i` for cells, not `Vector2`; `Rect2i` for rooms; `PackedByteArray`, not `PoolByteArray`.
- `await get_tree().process_frame`, not `yield(...)`. `PackedScene.instantiate()`, not `instance()`.
- `StringName` literals such as `&"enemy"`. `Callable`, not `FuncRef`.
- `class_name` classes are global: do not `preload` the addon scripts to get the class. Use `KlvDungeonGenerator.new()` directly. If the editor reports an unknown `Klv` class, let it finish importing or reopen the project once.
- Do not use `randi()` or `RandomNumberGenerator` for the dungeon: the kit's `KlvSeededRandom` is what makes a seed give the same dungeon on every Godot version.

## Run it
The Lite has no test suite. Open `project.godot` and press F5 for the demo, or run headless: `godot --headless --path . --import` once, then your own scene.

## API (from the source)

### KlvSeededRandom  (extends RefCounted, `kelvarion_dungeon/core/seeded_random.gd`)
A small random generator that gives the same numbers for the same seed on every Godot version and platform. The dungeon generators use it so a saved seed always rebuilds the same dungeon.
```gdscript
var rng := KlvSeededRandom.new(1234)
rng.range_int(1, 6)        # a die roll, both ends included
rng.chance(0.25)           # true about one time in four
```

Public variables:
```gdscript
## A small random generator that gives the same numbers for the same seed on every Godot version and platform. The dungeon generators use it so a saved seed always rebuilds the same dungeon.  var rng := KlvSeededRandom.new(1234) rng.range_int(1, 6)        # a die roll, both ends included rng.chance(0.25)           # true about one time in four
var state: int = 0
```
Methods (`_init` is the constructor):
```gdscript
func _init(p_seed: int = 0) -> void
func seed_with(p_seed: int) -> void
## A whole number from 0 to 2147483647.
func next_int() -> int
## A number from 0.0 up to, but not including, 1.0.
func next_float() -> float
## A whole number from low to high, both included.
func range_int(low: int, high: int) -> int
func chance(probability: float) -> bool
```

### KlvGridRoomGenerator  (extends RefCounted, `kelvarion_dungeon/generators/grid_room_generator.gd`)
The simplest useful dungeon: drop rooms on a grid where they fit, then join each room to the next with an L-shaped corridor. Always connected. Needs only KlvSeededRandom. Free to use under the MIT license.
```gdscript
var generator := KlvGridRoomGenerator.new()
generator.generate(1234)               # same seed, same dungeon
if generator.is_floor(Vector2i(10, 8)):
pass                               # walkable
print(generator.to_text())             # a quick look at it
```

Constants:
```gdscript
## The simplest useful dungeon: drop rooms on a grid where they fit, then join each room to the next with an L-shaped corridor. Always connected.  var generator := KlvGridRoomGenerator.new() generator.generate(1234)               # same seed, same dungeon if generator.is_floor(Vector2i(10, 8)): pass                               # walkable print(generator.to_text())             # a quick look at it  Needs only KlvSeededRandom. Free to use under the MIT license.
const WALL: int = 0
const FLOOR: int = 1
```
Public variables:
```gdscript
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
```
Methods (`_init` is the constructor):
```gdscript
func generate(p_seed: int) -> PackedByteArray
func is_floor(cell: Vector2i) -> bool
func floor_count() -> int
## True when every floor cell can be walked to from every other.
func is_fully_connected() -> bool
## The dungeon as text: # for wall, . for floor.
func to_text() -> String
```

License: MIT, see LICENSE.txt in this folder.
