# Levels

Last updated: 25 December 2026

A level is a text file in `levels/`. One character is one tile. The game plays the files in the order of their names, so `4_my_level.txt` comes after Cold Peaks and shows up in the level select by itself.

## An example

```text
name: First Steps
ground: grass
time: 90
fast: 20

..............................
..............................
..............................
..............................
..............................
..................G...........
..............o..===..........
.............===..............
.......o.o................G...
...G................o.o..===..
..===......s................F.
.P..,...######.C.^^...;..#####
##############################
##############################
```

The lines before the empty line describe the level:

| Key | Meaning |
| --- | --- |
| `name` | What the player sees |
| `ground` | `grass`, `sand` or `snow` |
| `time` | Seconds on the clock |
| `fast` | Finish within this many seconds for the third star |

## The tiles

| Ground | |
| --- | --- |
| `#` | Ground |
| `/` `\` | Slope up or down to the right |
| `=` | Thin platform. You can jump through it from below |
| `X` | Crate |
| `~` | Water, or lava on sand |
| `.` | Air |

| Moves or hurts | |
| --- | --- |
| `-` | Path of a platform that goes sideways, 3 tiles or more |
| `\|` | Path of a lift, 2 tiles or more |
| `%` | Logs that fall when you step on them |
| `S` | Spring |
| `^` | Spikes |
| `s` | Slime. It walks and turns at walls and ledges |
| `b` | Bee. It flies and turns at walls |
| `w` | Saw. It rolls like a slime but can not be stomped |

| To collect and to reach | |
| --- | --- |
| `P` | Start, one per level |
| `F` | Flag at the end, one per level |
| `C` | Checkpoint |
| `G` | Gem, three per level |
| `o` | Coin |
| `*` | Star power |

| Hints and scenery | |
| --- | --- |
| `1` to `5` | Hints: run, jump, jump twice, stomp, dash |
| `,` `;` | Small and big plant |
| `:` | Stone or mushroom |
| `f` | Fence |
| `>` `e` | Arrow sign, exit sign |
| `t` `T` | Tall plants |

A level is at least 20 tiles wide and 12 high, which fills the screen. Things that stand need ground, a thin platform or a crate under them. Enemies go up to four tiles to each side.

## Check it

Run the tests:

```bash
godot --headless --path . --script res://tests/run_tests.gd
```

They tell you what is wrong and where, for example `levels/4_my_level.txt:16:15: 'C' needs ground under it`. They also find the flag, gem or coin that nobody can reach, and the pit that nobody gets out of. Enemies are left out of that search, so play the level yourself before you keep it.
