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

/** Runs one of the game's check scripts in a window. */
const game = (script, ...options) =>
  godot(['--path', 'game', ...options, '--script', `res://${script}`, '--', '--check'], /^Checks failed 0\s*$/m);

/** Godot can exit with 0 after a script error, so its output has to pass too. */
async function godot(args, proof) {
  const { code, output } = await run(engine(), args);
  const clean = !/SCRIPT ERROR|SHADER ERROR|Parse Error/.test(output);
  return { ok: code === 0 && clean && (!proof || proof.test(output)), output };
}

const imported = godot(['--headless', '--path', 'game', '--import']);
const afterImport = (check) => async () => {
  const result = await imported;
  return result.ok ? check() : result;
};

const checks = [
  ['Motion Notes', async () => {
    const { code, output } = await run(process.execPath, ['--test', 'tools/motion-notes/review.test.js']);
    return { ok: code === 0, output };
  }],
  ['Alley', afterImport(() => game('check.gd', '--resolution', '844x390'))],
  ['Places', afterImport(() => game('check_places.gd', '--resolution', '844x390'))],
  ['Cast', afterImport(() => game('check_cast.gd', '--headless'))],
];

const results = await Promise.all(checks.map(async ([name, check]) => ({ name, ...(await check()) })));
for (const { name, ok, output } of results) {
  if (!ok) console.log(`${output.trimEnd()}\n`);
  const passed = output.match(/^(ok   |✔ )/gm)?.length ?? 0;
  console.log(`${ok ? 'pass' : 'FAIL'}  ${name} (${passed} passed)`);
}
process.exitCode = results.every(({ ok }) => ok) ? 0 : 1;
