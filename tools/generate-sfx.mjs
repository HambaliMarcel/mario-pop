import { writeFileSync } from "node:fs";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const outDir = join(dirname(fileURLToPath(import.meta.url)), "..", "assets", "game", "audio");

function writeWav(filePath, frequency, durationSec, volume = 0.35) {
  const sampleRate = 22050;
  const sampleCount = Math.floor(sampleRate * durationSec);
  const dataSize = sampleCount * 2;
  const buffer = Buffer.alloc(44 + dataSize);
  buffer.write("RIFF", 0);
  buffer.writeUInt32LE(36 + dataSize, 4);
  buffer.write("WAVE", 8);
  buffer.write("fmt ", 12);
  buffer.writeUInt32LE(16, 16);
  buffer.writeUInt16LE(1, 20);
  buffer.writeUInt16LE(1, 22);
  buffer.writeUInt32LE(sampleRate, 24);
  buffer.writeUInt32LE(sampleRate * 2, 28);
  buffer.writeUInt16LE(2, 32);
  buffer.writeUInt16LE(16, 34);
  buffer.write("data", 36);
  buffer.writeUInt32LE(dataSize, 40);
  for (let i = 0; i < sampleCount; i++) {
    const t = i / sampleRate;
    const env = Math.min(1, t * 40) * Math.max(0, 1 - (t - durationSec * 0.6) / (durationSec * 0.4));
    const sample = Math.sin(2 * Math.PI * frequency * t) * env * volume;
    buffer.writeInt16LE(Math.max(-32767, Math.min(32767, Math.floor(sample * 32767))), 44 + i * 2);
  }
  writeFileSync(filePath, buffer);
}

function writeFallWav(filePath) {
  const sampleRate = 22050;
  const durationSec = 0.45;
  const sampleCount = Math.floor(sampleRate * durationSec);
  const dataSize = sampleCount * 2;
  const buffer = Buffer.alloc(44 + dataSize);
  buffer.write("RIFF", 0);
  buffer.writeUInt32LE(36 + dataSize, 4);
  buffer.write("WAVE", 8);
  buffer.write("fmt ", 12);
  buffer.writeUInt32LE(16, 16);
  buffer.writeUInt16LE(1, 20);
  buffer.writeUInt16LE(1, 22);
  buffer.writeUInt32LE(sampleRate, 24);
  buffer.writeUInt32LE(sampleRate * 2, 28);
  buffer.writeUInt16LE(2, 32);
  buffer.writeUInt16LE(16, 34);
  buffer.write("data", 36);
  buffer.writeUInt32LE(dataSize, 40);
  for (let i = 0; i < sampleCount; i++) {
    const t = i / sampleRate;
    const freq = 420 - t * 520;
    const env = Math.max(0, 1 - t / durationSec);
    const sample = Math.sin(2 * Math.PI * freq * t) * env * 0.35;
    buffer.writeInt16LE(Math.max(-32767, Math.min(32767, Math.floor(sample * 32767))), 44 + i * 2);
  }
  writeFileSync(filePath, buffer);
}

function writeWalkWav(filePath) {
  const sampleRate = 22050;
  const durationSec = 0.06;
  const sampleCount = Math.floor(sampleRate * durationSec);
  const dataSize = sampleCount * 2;
  const buffer = Buffer.alloc(44 + dataSize);
  buffer.write("RIFF", 0);
  buffer.writeUInt32LE(36 + dataSize, 4);
  buffer.write("WAVE", 8);
  buffer.write("fmt ", 12);
  buffer.writeUInt32LE(16, 16);
  buffer.writeUInt16LE(1, 20);
  buffer.writeUInt16LE(1, 22);
  buffer.writeUInt32LE(sampleRate, 24);
  buffer.writeUInt32LE(sampleRate * 2, 28);
  buffer.writeUInt16LE(2, 32);
  buffer.writeUInt16LE(16, 34);
  buffer.write("data", 36);
  buffer.writeUInt32LE(dataSize, 40);
  for (let i = 0; i < sampleCount; i++) {
    const t = i / sampleRate;
    const env = Math.max(0, 1 - t / durationSec);
    const sample = (Math.sin(2 * Math.PI * 180 * t) + Math.sin(2 * Math.PI * 90 * t) * 0.5) * env * 0.22;
    buffer.writeInt16LE(Math.max(-32767, Math.min(32767, Math.floor(sample * 32767))), 44 + i * 2);
  }
  writeFileSync(filePath, buffer);
}

writeWav(join(outDir, "sfx_jump.wav"), 660, 0.12);
writeWav(join(outDir, "sfx_hurt.wav"), 180, 0.25, 0.45);
writeWav(join(outDir, "sfx_land.wav"), 320, 0.08, 0.25);
writeWav(join(outDir, "sfx_game_over.wav"), 110, 0.6, 0.4);
writeWalkWav(join(outDir, "sfx_walk.wav"));
writeFallWav(join(outDir, "sfx_fall.wav"));
writeWav(join(outDir, "sfx_retry.wav"), 520, 0.18, 0.32);
console.log("Generated WAV SFX in", outDir);
