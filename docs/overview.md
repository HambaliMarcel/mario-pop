# Overview

Last updated: 25 December 2026

## What this is

A complete small game: a title, a level select, three levels, settings, saved results and an ending. It started as a single test level and is now something you can finish.

It is also a clean example of a Godot 4 platformer without addons, with levels as text and tests that play them.

## The rules

- You have three hearts. A hit or a fall costs one, and a fall leads back to the last checkpoint.
- Jump on bees and slimes to defeat them. Saws and spikes always hurt.
- A dash is short and protects you. In the air you get one until you land or bounce.
- The star gives eight seconds of power: you run faster and defeat everything you touch.
- The run ends when the hearts or the clock run out.
- A level opens when the one before it is finished.

| | Points |
| --- | --- |
| Coin | 10 |
| Star power | 50 |
| Enemy | 100 |
| Gem | 200 |
| Each second left on the clock | 5 |

| Level | Clock | Fast star | Coins |
| --- | --- | --- | --- |
| Green Hills | 150 s | within 55 s | 26 |
| Hot Sands | 160 s | within 75 s | 34 |
| Cold Peaks | 180 s | within 75 s | 41 |

## How it works

1. `LevelMap` reads a text file from `levels/` and checks it. A mistake is reported with file, line and column.
2. `LevelBuilder` turns the text into one tile layer for ground, water and scenery, and a scene for everything that moves or can be touched.
3. `Level` runs one attempt: hearts, clock, points, and how it ends.
4. Every physics tick the player calls `touch()` on each thing it overlaps. A coin, a spring and a slime each decide what that means.
5. `Save`, `Sound` and `Screens` are always loaded. They keep the results, play music and effects, and change from one screen to the next.

The tests run the same scenes at twenty times the speed. For the level files, `tests/reach.gd` computes jumps with the player's own numbers and finds every cell that can be reached.

## Files

| Path | Purpose |
| --- | --- |
| `levels/` | The levels, played in the order of their names |
| `scenes/` | The screens, the hero and everything in a level |
| `scripts/` | One script per scene, and the parts named above |
| `assets/game/` | Pictures, music and sounds in use |
| `tests/` | The tests and the search through the levels |

## What is saved

The best results and the settings go to `save.json` in Godot's user folder. On Windows that is `%APPDATA%\Godot\app_userdata\Mario Pop`. Delete the file to start over. A damaged file is replaced by a fresh one.

The game does not use the network.

## Limits

- There is no download to play yet. You need Godot to run it.
- An exported game has no levels unless the export preset includes `levels/*.txt` under the filters for non-resource files.
- Gamepad support was tested with simulated input, not with a real one.
- Closing the window while the music plays makes Godot print two harmless lines about resources in use.
