// Finds Godot 4.8 and passes it the arguments: node tools/godot.mjs --path game
// Set GODOT to use a copy that isn't in one of the usual places.
import { spawn, spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const VERSION = '4.8';

export function engine() {
  if (process.env.GODOT) return process.env.GODOT;
  const installed = 'G:\\apps\\godot\\Godot_v4.8-stable_win64_console.exe';
  if (existsSync(installed)) return installed;
  for (const name of ['godot4', 'godot']) {
    const found = spawnSync(name, ['--version'], { encoding: 'utf8' });
    if (found.status === 0 && found.stdout.startsWith(VERSION)) return name;
  }
  console.error(`Godot ${VERSION} not found. Install it, or set GODOT to its path.`);
  process.exit(1);
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  spawn(engine(), process.argv.slice(2), { stdio: 'inherit' })
    .on('error', (error) => {
      console.error(error.message);
      process.exitCode = 1;
    })
    .on('exit', (code) => {
      process.exitCode = code ?? 1;
    });
}
