#!/usr/bin/env node
/**
 * Enhance Mario Pop platformer via Terravolt MCP (coin SFX, checkpoints, win summary, popups).
 */
import { writeFileSync } from "node:fs";
import { join } from "node:path";
import { Client } from "@modelcontextprotocol/sdk/client/index.js";
import { StdioClientTransport } from "@modelcontextprotocol/sdk/client/stdio.js";
import { marioPopAsset, resolveMarioPopProject } from "./project_paths.mjs";

const projectRoot = resolveMarioPopProject();
const routerEntry = "H:/Godot MCP Marcel/packages/mcp-server/dist/index.js";

const env = {
  ...process.env,
  TERRAVOLT_GODOT_BINARY:
    "C:/Users/marce/AppData/Local/Programs/Godot/Godot_v4.6.3-stable_mono_win64/Godot_v4.6.3-stable_mono_win64_console.exe",
  TERRAVOLT_PROJECT_PATH: projectRoot,
  TERRAVOLT_CONNECT_TIMEOUT_MS: "15000",
  TERRAVOLT_REQUEST_TIMEOUT_MS: "120000",
  TERRAVOLT_LOG_LEVEL: "warn",
};

function unwrap(res) {
  if (res.isError) throw new Error(JSON.stringify(res));
  return res.structuredContent ?? JSON.parse(res.content?.[0]?.text ?? "{}");
}

async function call(client, name, args = {}) {
  const res = await client.callTool({ name, arguments: args });
  const body = unwrap(res);
  if (body.ok === false) throw new Error(`${name}: ${body.message ?? JSON.stringify(body)}`);
  return body;
}

function readText(body) {
  return body.result?.content ?? body.result?.text ?? "";
}

function writeCoinSfx() {
  const out = join(projectRoot, "assets", "game", "audio", "sfx_coin.wav");
  const sr = 22050;
  const d = 0.12;
  const n = Math.floor(sr * d);
  const buf = Buffer.alloc(44 + n * 2);
  buf.write("RIFF", 0);
  buf.writeUInt32LE(36 + n * 2, 4);
  buf.write("WAVE", 8);
  buf.write("fmt ", 12);
  buf.writeUInt32LE(16, 16);
  buf.writeUInt16LE(1, 20);
  buf.writeUInt16LE(1, 22);
  buf.writeUInt32LE(sr, 24);
  buf.writeUInt32LE(sr * 2, 28);
  buf.writeUInt16LE(2, 32);
  buf.writeUInt16LE(16, 34);
  buf.write("data", 36);
  buf.writeUInt32LE(n * 2, 40);
  for (let i = 0; i < n; i++) {
    const t = i / sr;
    const e = Math.max(0, 1 - t / d);
    const s = (Math.sin(2 * Math.PI * 988 * t) + Math.sin(2 * Math.PI * 1482 * t) * 0.45) * e * 0.32;
    buf.writeInt16LE(Math.max(-32767, Math.min(32767, Math.floor(s * 32767))), 44 + i * 2);
  }
  writeFileSync(out, buf);
  console.log("wrote", out);
}

const CHECKPOINT_SCRIPT = `extends Area2D

## Mid-level respawn marker. Touching it saves progress for pit falls.

@export var flag_color := Color(0.35, 0.75, 1.0, 1.0)

var _activated := false

@onready var _pole: ColorRect = $Pole
@onready var _flag: ColorRect = $Flag


func _ready() -> void:
\tmonitoring = true
\tbody_entered.connect(_on_body_entered)
\t_pole.color = flag_color.darkened(0.25)
\t_flag.color = flag_color


func _on_body_entered(body: Node2D) -> void:
\tif not body.is_in_group("player"):
\t\treturn
\tif GameManager.state != "playing":
\t\treturn
\tGameManager.set_checkpoint(global_position + Vector2(0.0, -40.0))
\tif _activated:
\t\treturn
\t_activated = true
\t_flag.color = Color(0.3, 1.0, 0.45)
\tGameManager.play_sfx("coin")
\tvar tween := create_tween()
\ttween.tween_property(_flag, "scale", Vector2(1.25, 1.0), 0.08)
\ttween.tween_property(_flag, "scale", Vector2(1.0, 1.0), 0.12)
`;

const SCORE_POPUP_SCRIPT = `extends Label

## Brief floating score text (+10, +100, etc.).

static func spawn(parent: Node, world_pos: Vector2, text: String, color: Color = Color(1.0, 0.95, 0.35)) -> void:
\tvar popup := Label.new()
\tpopup.set_script(preload("res://scripts/score_popup.gd"))
\tpopup.text = text
\tpopup.add_theme_color_override("font_color", color)
\tpopup.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
\tpopup.add_theme_constant_override("outline_size", 3)
\tpopup.add_theme_font_size_override("font_size", 20)
\tpopup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
\tpopup.position = world_pos + Vector2(-24.0, -48.0)
\tparent.add_child(popup)


func _ready() -> void:
\tvar tween := create_tween()
\ttween.tween_property(self, "position:y", position.y - 42.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
\ttween.parallel().tween_property(self, "modulate:a", 0.0, 0.55).set_delay(0.15)
\ttween.tween_callback(queue_free)
`;

async function main() {
  writeCoinSfx();

  const transport = new StdioClientTransport({
    command: process.execPath,
    args: [routerEntry],
    env,
    stderr: "pipe",
  });
  const client = new Client({ name: "mario-pop-enhancer", version: "1.0.0" }, { capabilities: { tools: {} } });
  await client.connect(transport);

  try {
    const ping = await call(client, "ping");
    console.log("connected", ping.method, ping.latencyMs + "ms");

    await call(client, "asset_add", {
      path: "res://assets/game/items/coinGold.png",
      source_url: marioPopAsset("assets/kenney_platformer/PNG/Items/coinGold.png"),
      overwrite: true,
    });

    await call(client, "script_write", { path: "res://scripts/checkpoint_area.gd", content: CHECKPOINT_SCRIPT });
    await call(client, "script_write", { path: "res://scripts/score_popup.gd", content: SCORE_POPUP_SCRIPT });

    let gm = readText(await call(client, "script_read", { path: "res://scripts/game_manager.gd" }));
    if (!gm.includes('"coin"')) {
      gm = gm.replace(
        '\t"win": preload("res://assets/game/audio/sfx_win.ogg"),\n}',
        '\t"coin": preload("res://assets/game/audio/sfx_coin.wav"),\n\t"win": preload("res://assets/game/audio/sfx_win.ogg"),\n}',
      );
    }
    if (!gm.includes("has_checkpoint")) {
      gm = gm.replace("var coins: int = 0\n", "var coins: int = 0\nvar checkpoint: Vector2 = Vector2.ZERO\nvar has_checkpoint: bool = false\n");
      gm = gm.replace(
        "\tcoins = 0\n\t_restart_pending = false",
        "\tcoins = 0\n\tcheckpoint = Vector2.ZERO\n\thas_checkpoint = false\n\t_restart_pending = false",
      );
      gm = gm.replace(
        "\tscore += COIN_VALUE\n\tscore_changed.emit(score, coins)\n",
        "\tscore += COIN_VALUE\n\tscore_changed.emit(score, coins)\n\tplay_sfx(\"coin\")\n",
      );
      if (!gm.includes("func set_checkpoint")) {
        gm = gm.replace(
          "func win() -> void:",
          `func set_checkpoint(pos: Vector2) -> void:
\tcheckpoint = pos
\thas_checkpoint = true


func win() -> void:`,
        );
      }
      if (!gm.includes("TIME_BONUS")) {
        gm = gm.replace(
          "func win() -> void:\n\tif state != \"playing\":\n\t\treturn\n\tstate = \"won\"\n\tplay_sfx(\"win\")\n\tgame_won.emit()",
          `func win() -> void:
\tif state != "playing":
\t\treturn
\tvar bonus := ceili(time_left) * 5
\tif bonus > 0:
\t\tadd_score(bonus)
\tstate = "won"
\tplay_sfx("win")
\tgame_won.emit()`,
        );
      }
      await call(client, "script_write", { path: "res://scripts/game_manager.gd", content: gm });
    }

    let coin = readText(await call(client, "script_read", { path: "res://scripts/coin_pickup.gd" }));
    if (!coin.includes("coinGold.png")) {
      coin = coin.replace(
        `\tif _sprite and _sprite.texture == null:
\t\t# Fall back to whatever first /assets/game/items/* texture exists; if
\t\t# nothing's there we still render as a colored placeholder.
\t\tvar fallback := preload("res://icon.svg")
\t\t_sprite.texture = fallback
\t\t_sprite.modulate = Color(1.0, 0.85, 0.2, 1.0)
\t\t_sprite.scale = Vector2(0.55, 0.55)`,
        `\tif _sprite:
\t\t_sprite.texture = preload("res://assets/game/items/coinGold.png")
\t\t_sprite.centered = true
\t\t_sprite.position = Vector2(0.0, -12.0)`,
      );
      coin = coin.replace('GameManager.play_sfx("land")', 'GameManager.play_sfx("coin")');
      if (!coin.includes("ScorePopup.spawn")) {
        coin = `const ScorePopup := preload("res://scripts/score_popup.gd")

` + coin;
        coin = coin.replace(
          "\tGameManager.play_sfx(\"coin\")\n\tvar tween",
          `\tGameManager.play_sfx("coin")
\tvar root := get_tree().current_scene
\tif root:
\t\tScorePopup.spawn(root, global_position, "+%d" % GameManager.COIN_VALUE)
\tvar tween`,
        );
      }
      await call(client, "script_write", { path: "res://scripts/coin_pickup.gd", content: coin });
    }

    let player = readText(await call(client, "script_read", { path: "res://scripts/player.gd" }));
    if (!player.includes("respawn_at_checkpoint")) {
      player = player.replace(
        "func _trigger_pit_death() -> void:\n\t_pit_triggered = true\n\tvelocity = Vector2.ZERO\n\tset_physics_process(false)\n\tGameManager.play_sfx(\"fall\")\n\tGameManager.lose_pit(\"Fell into a pit!\")",
        `func respawn_at_checkpoint() -> void:
\t_pit_triggered = false
\t_left_ground = false
\tvelocity = Vector2.ZERO
\tglobal_position = GameManager.checkpoint
\t_invincible_left = INVINCIBLE_TIME * 1.5
\t_sprite.modulate = Color(0.7, 1.0, 1.0)
\tset_physics_process(true)
\tGameManager.play_sfx("retry")
\t_snap_camera()


func _trigger_pit_death() -> void:
\t_pit_triggered = true
\tvelocity = Vector2.ZERO
\tGameManager.play_sfx("fall")
\tif GameManager.has_checkpoint:
\t\tawait get_tree().create_timer(0.45).timeout
\t\trespawn_at_checkpoint()
\t\treturn
\tset_physics_process(false)
\tGameManager.lose_pit("Fell into a pit!")`,
      );
      await call(client, "script_write", { path: "res://scripts/player.gd", content: player });
    }

    let lb = readText(await call(client, "script_read", { path: "res://scripts/level_builder.gd" }));
    if (!lb.includes("CHECKPOINTS")) {
      lb = lb.replace(
        "const COIN_SCRIPT := preload(\"res://scripts/coin_pickup.gd\")",
        "const COIN_SCRIPT := preload(\"res://scripts/coin_pickup.gd\")\nconst CHECKPOINT_SCRIPT := preload(\"res://scripts/checkpoint_area.gd\")",
      );
      lb = lb.replace(
        "# Coin pickups:",
        `# Checkpoint flags: [x, y]
const CHECKPOINTS: Array = [
\t[1380, GROUND_Y - 70],
\t[2580, GROUND_Y - 70],
]

# Coin pickups:`,
      );
      lb = lb.replace(
        "\tfor spec in COINS:\n\t\t_spawn_coin(parent, spec[0], spec[1])\n\tgoal.global_position",
        "\tfor spec in COINS:\n\t\t_spawn_coin(parent, spec[0], spec[1])\n\tfor spec in CHECKPOINTS:\n\t\t_spawn_checkpoint(parent, spec[0], spec[1])\n\tgoal.global_position",
      );
      if (!lb.includes("_spawn_checkpoint")) {
        lb += `

static func _spawn_checkpoint(parent: Node2D, x: int, y: int) -> void:
\tvar cp := Area2D.new()
\tcp.position = Vector2(x, y)
\tcp.set_script(CHECKPOINT_SCRIPT)
\tvar pole := ColorRect.new()
\tpole.name = "Pole"
\tpole.custom_minimum_size = Vector2(6, 52)
\tpole.position = Vector2(-3, -52)
\tcp.add_child(pole)
\tvar flag := ColorRect.new()
\tflag.name = "Flag"
\tflag.custom_minimum_size = Vector2(22, 14)
\tflag.position = Vector2(3, -50)
\tcp.add_child(flag)
\tvar col := CollisionShape2D.new()
\tvar shape := RectangleShape2D.new()
\tshape.size = Vector2(28, 56)
\tcol.shape = shape
\tcol.position = Vector2(0, -28)
\tcp.add_child(col)
\tparent.add_child(cp)
`;
      }
      await call(client, "script_write", { path: "res://scripts/level_builder.gd", content: lb });
    }

    let ml = readText(await call(client, "script_read", { path: "res://scripts/mario_level.gd" }));
    if (!ml.includes("_checkpoint_label")) {
      ml = ml.replace("var _score_label: Label = null\n", "var _score_label: Label = null\nvar _checkpoint_label: Label = null\n");
      ml = ml.replace(
        "\t_ensure_score_label()\n",
        "\t_ensure_score_label()\n\t_ensure_checkpoint_label()\n",
      );
      ml = ml.replace(
        "func _on_game_won() -> void:\n\t_win_label.visible = true",
        `func _on_game_won() -> void:
\tvar bonus := ceili(GameManager.time_left) * 5
\t_win_label.text = "YOU WIN!\\nCoins: %d  Score: %d\\nTime bonus: +%d\\nPress R to restart." % [
\t\tGameManager.coins, GameManager.score, bonus
\t]
\t_win_label.visible = true`,
      );
      if (!ml.includes("_ensure_checkpoint_label")) {
        ml += `

func _ensure_checkpoint_label() -> void:
\tvar hud := get_node_or_null("HUD")
\tif hud == null:
\t\treturn
\t_checkpoint_label = hud.get_node_or_null("CheckpointLabel") as Label
\tif _checkpoint_label != null:
\t\treturn
\t_checkpoint_label = Label.new()
\t_checkpoint_label.name = "CheckpointLabel"
\t_checkpoint_label.text = "Checkpoint: —"
\t_checkpoint_label.position = Vector2(ViewConfig.WIDTH - 280.0, 44.0)
\t_checkpoint_label.add_theme_color_override("font_color", Color(0.65, 0.85, 1.0))
\t_checkpoint_label.add_theme_font_size_override("font_size", 16)
\thud.add_child(_checkpoint_label)


func _process(_delta: float) -> void:
\tif _checkpoint_label == null:
\t\treturn
\t_checkpoint_label.text = "Checkpoint: %s" % ("saved" if GameManager.has_checkpoint else "—")
`;
      }
      await call(client, "script_write", { path: "res://scripts/mario_level.gd", content: ml });
    }

    let enemy = readText(await call(client, "script_read", { path: "res://scripts/patrol_enemy.gd" }));
    if (!enemy.includes("ScorePopup")) {
      enemy = `extends Node2D

const ScorePopup := preload("res://scripts/score_popup.gd")

` + enemy.replace(/^extends Node2D\n\n/, "");
      enemy = enemy.replace(
        "\tGameManager.play_sfx(\"land\")\n\tif GameManager.has_method(\"add_score\"):\n\t\tGameManager.add_score(stomp_score)",
        `\tGameManager.play_sfx("land")
\tif GameManager.has_method("add_score"):
\t\tGameManager.add_score(stomp_score)
\t\tvar root := get_tree().current_scene
\t\tif root:
\t\t\tScorePopup.spawn(root, global_position, "+%d" % stomp_score, Color(1.0, 0.55, 0.35))`,
      );
      await call(client, "script_write", { path: "res://scripts/patrol_enemy.gd", content: enemy });
    }

    for (const p of [
      "res://scripts/checkpoint_area.gd",
      "res://scripts/score_popup.gd",
      "res://scripts/game_manager.gd",
      "res://scripts/coin_pickup.gd",
      "res://scripts/player.gd",
      "res://scripts/level_builder.gd",
      "res://scripts/mario_level.gd",
      "res://scripts/patrol_enemy.gd",
    ]) {
      const v = await call(client, "script_validate", { path: p });
      console.log("validate", p, v.result?.ok ?? v.ok ?? "ok");
    }

    console.log("OK: Mario Pop enhanced via Terravolt MCP");
  } finally {
    await client.close().catch(() => {});
  }
}

main().catch((err) => {
  console.error("FAILED:", err.message ?? err);
  process.exit(1);
});
