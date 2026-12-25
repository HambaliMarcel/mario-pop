# Mario Pop

A small 2D platformer. Run, jump twice, dash across lava and land on slimes, through three levels that take a minute or two each. Made with Godot.

![The title screen with the menu, the hero and a slime](docs/images/title.png)

- **Three levels.** Green Hills, Hot Sands and Cold Peaks. Each brings something new: springs, moving platforms, falling logs, saws.
- **Three stars per level.** One for the finish, one for all three gems, one for being fast. You can earn them in different runs.
- **Forgiving jumps.** A jump still counts just after a ledge and just before the ground, and a short press gives a low one.
- **Keyboard or gamepad.** The hints in the levels show the buttons of the one you used last.
- **Levels are text files.** Draw one with characters, put it in `levels/`, and it is in the game.

| Green Hills | Hot Sands | Cold Peaks |
| --- | --- | --- |
| ![The hero jumps on a slime](docs/images/green-hills.png) | ![A platform carries the hero over lava](docs/images/hot-sands.png) | ![Falling logs, a bee and a lift](docs/images/cold-peaks.png) |

## Quick start

1. Install [Godot](https://godotengine.org/download) 4.7 or later. The standard build is enough.
2. Get the game:

   ```bash
   git clone https://github.com/HambaliMarcel/mario-pop.git
   ```

3. Open the folder in Godot and press F5.

## Controls

| | Keyboard | Gamepad |
| --- | --- | --- |
| Run | A and D, or the arrow keys | Left stick or D-pad |
| Jump, and once more in the air | Space, W or Up | A |
| Dash | Shift or X | X or right shoulder |
| Pause | Esc | Start |
| Menus | Arrow keys and Enter, or the mouse | D-pad, A and B |

## Development

Import the project once after cloning, then run the 37 tests. They take about 15 seconds.

```bash
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

The tests also search every level for coins nobody can reach and places nobody gets out of. The project is tested with Godot 4.7.2 and 4.8.

## Documentation

- [Overview](docs/overview.md): the rules, how the game is built, what it saves
- [Levels](docs/levels.md): how to draw one
- [Roadmap](docs/roadmap.md)
- [Changelog](CHANGELOG.md)

## Credits

- Art: [Platformer Pack Redux](https://opengameart.org/content/platformer-pack-redux-360-assets) by [Kenney](https://kenney.nl), CC0
- Music: [Overworld Theme](https://opengameart.org/content/overworld-theme-0) by Louswan, CC0
- Mountains, pines, letters and sound effects were made for this game

Mario Pop is a hobby project. It is not connected with Nintendo and uses none of its art, music or sound.

## Licence

[MIT](LICENSE)
