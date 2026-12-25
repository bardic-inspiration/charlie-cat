// The gate, the same here and in CI: node tools/check.mjs
// Needs a display, because the game's checks click on the running scene.
import { spawn } from 'node:child_process';
import { resolve } from 'node:path';
import { engine } from './godot.mjs';

const root = resolve(import.meta.dirname, '..');
const LIMIT = 5 * 60_000;

function run(command, args) {
  return new Promise((done) => {
    const child = spawn(command, args, { cwd: root });
    let output = '';
    const keep = (chunk) => {
      output += chunk;
    };
    child.stdout.on('data', keep);
    child.stderr.on('data', keep);
    // A script error inside a coroutine leaves Godot running with nothing to do.
    const timer = setTimeout(() => {
      output += `\nStopped after ${LIMIT / 1000} seconds.`;
      child.kill();
    }, LIMIT);
    child.on('error', (error) => {
      clearTimeout(timer);
      done({ code: 1, output: `${output}\n${error.message}` });
    });
    child.on('close', (code) => {
      clearTimeout(timer);
      done({ code, output });
    });
  });
}

/** Godot can exit with 0 after a script error, so its output has to pass too. */
async function godot(args, proof) {
  const { code, output } = await run(engine(), args);
  const clean = !/SCRIPT ERROR|SHADER ERROR|Parse Error/.test(output);
  return { ok: code === 0 && clean && (!proof || proof.test(output)), output };
}

const checks = [
  ['Motion Notes', async () => {
    const { code, output } = await run(process.execPath, ['--test', 'tools/motion-notes/review.test.js']);
    return { ok: code === 0, output };
  }],
  ['Alley', async () => {
    const imported = await godot(['--headless', '--path', 'game', '--import']);
    if (!imported.ok) return imported;
    return godot(['--path', 'game', '--resolution', '844x390', '--script', 'res://check.gd', '--', '--check'], /^Checks failed 0\s*$/m);
  }],
];

const results = await Promise.all(checks.map(async ([name, check]) => ({ name, ...(await check()) })));
for (const { name, ok, output } of results) {
  if (!ok) console.log(`${output.trimEnd()}\n`);
  const passed = output.match(/^(ok   |✔ )/gm)?.length ?? 0;
  console.log(`${ok ? 'pass' : 'FAIL'}  ${name} (${passed} passed)`);
}
process.exitCode = results.every(({ ok }) => ok) ? 0 : 1;
