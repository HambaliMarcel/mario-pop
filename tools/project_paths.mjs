import { existsSync } from "node:fs";

/** Canonical Terravolt Studio game project (Mario Pop). */
export const MARIO_POP_PROJECT = "H:/Terravolt Studio/mario-pop";
export const STUDIO_ROOT = "H:/Terravolt Studio";

/** Legacy paths kept for backward compatibility. */
export const LEGACY_STUDIO_ROOT = "H:/Laminer";
export const LEGACY_PROJECT = "H:/Laminer/laminer";

const CANDIDATES = [
  process.env.TERRAVOLT_PROJECT_PATH,
  process.env.MARIO_POP_PROJECT_PATH,
  MARIO_POP_PROJECT,
  LEGACY_PROJECT,
].filter(Boolean);

function hasProjectGodot(dir) {
  const norm = String(dir).replace(/\\/g, "/");
  const win = norm.replace(/\//g, "\\");
  return existsSync(`${win}\\project.godot`) || existsSync(`${norm}/project.godot`);
}

/** Resolve the Mario Pop Godot project directory (new path first, legacy fallback). */
export function resolveMarioPopProject() {
  for (const candidate of CANDIDATES) {
    if (hasProjectGodot(candidate)) {
      return String(candidate).replace(/\\/g, "/");
    }
  }
  return MARIO_POP_PROJECT;
}

export function marioPopAsset(relPath) {
  return `${resolveMarioPopProject()}/${relPath.replace(/^\/+/, "")}`;
}
