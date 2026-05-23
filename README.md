# Mario Pop

A 2D platformer built with **Godot 4.6** (GL Compatibility). Run the main scene `res://scenes/mario_level.tscn`.

## Requirements

- [Godot 4.6+](https://godotengine.org/download) (mono build used in development)
- Optional: [Graphify](https://github.com/safishamsi/graphify) and [GitNexus](https://github.com/anthropics/gitnexus) for AI-assisted development

## Quick start

1. Open this folder in Godot 4.6.
2. Press **F5** or click **Play** to run `mario_level.tscn`.
3. Controls: **A/D** or arrow keys to move, **Space** or **Up** to jump.

## Project layout

| Path | Purpose |
|------|---------|
| `scenes/` | Main level, player, enemies, platforms |
| `scripts/` | Gameplay, level builder, UI, autoloads |
| `assets/game/` | Tiles, sprites, audio |
| `assets/kenney_platformer/` | Kenney platformer asset pack |
| `tools/` | Node scripts for MCP / asset helpers |

## AI dev tooling

This repo is set up for **Graphify** (knowledge graph) and **GitNexus** (code intelligence graph).

### Graphify

```bash
graphify update .
graphify query "how does the player jump work?"
graphify path "player.gd" "game_manager.gd"
```

After code changes: `graphify update .` (AST-only, no API cost).

### GitNexus

```bash
npx gitnexus analyze
npx gitnexus status
```

Use the GitNexus MCP tools in Cursor for impact analysis, refactoring, and codebase exploration.

## License

Game code: MIT (see `LICENSE`). Third-party assets may have separate licenses — check `assets/` folders.
