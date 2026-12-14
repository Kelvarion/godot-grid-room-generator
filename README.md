# Grid Room Generator for Godot 4

Seeded rooms-and-corridors dungeons in pure GDScript. Rooms are dropped where they fit and joined in a row,
so every dungeon is connected. The same seed gives the same dungeon on every tested Godot version.

Tested on Godot 4.3, 4.7.2 and 4.8 (standard build, Windows). Web, mobile and C# projects have not been tested.

## Try it

Open `project.godot` and press F5. `N` draws the next seed, `R` draws the same seed again.

## Add it to your game

Copy `addons/kelvarion_dungeon/` into your project.

```gdscript
var generator := KlvGridRoomGenerator.new()
generator.room_count = 12
generator.generate(1234)        # same seed, same dungeon
print(generator.to_text())      # # wall, . floor

generator.is_floor(Vector2i(10, 8))   # walkable?
generator.rooms                        # Array of Rect2i
generator.cells                        # one byte per cell
```

Limits: 2D grid, rectangular rooms, no doors, keys or tile art.

## How it was made

Made with AI tools: the code is written by AI and checked by automated tests.

## License

[MIT](LICENSE).

## More

- Tutorial for the full kit: <https://kelvarionworks.com/assets/docs/dungeon-gen/tutorial/>
- Documentation: <https://kelvarionworks.com/assets/docs/dungeon-gen/>
- This sample on itch.io: <https://kelvarion.itch.io/godot-grid-room-generator>
