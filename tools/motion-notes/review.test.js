// Run with node --test tools/motion-notes/review.test.js
const test = require("node:test");
const assert = require("node:assert/strict");
const {builtins, shotAt, parse, serialize, reel} = require("./review.js");
const [rounds, stride, portrait, leaps] = builtins;

function note(source, first, last = first) {
  return {file: source.file, frames: [first,last], intent: "Change",
    target: "Front paws", text: "Delay contact", marks: []};
}
const make = (...notes) => serialize({sources: builtins, direction: "Lighter landing", notes});

test("example stays in sync with the exported prompt format", () => {
  const example = require("./example.json");
  assert.deepEqual(serialize(parse(example)),example);
});

test("cuts cover all captured frames, including first and last frames", () => {
  for (const [source, fps, ends] of [
    [rounds, 24, [93,250,426,594]],
    [stride, 48, [191,359,527,695]],
    [portrait, 24, [80,158,232,286,400,468,517]],
    [leaps, 48, [119,287,503]]
  ]) {
    assert.equal(source.fps, fps);
    assert.equal(source.frames, ends.at(-1)+1);
    ends.forEach((end,i) => {
      assert.equal(shotAt(source,end), source.shots[i]);
      assert.equal(shotAt(source,end+1), source.shots[i+1]);
    });
  }
});

test("rounds pounce maps to _hunt at 3.5 seconds", () => {
  const n = make(note(rounds,335)).notes[0];
  assert.equal(n.shot,"Butterfly");
  assert.deepEqual(n.shot_frames,[84,84]);
  assert.deepEqual(n.godot.functions,["_hunt","_butterfly"]);
  assert.deepEqual(n.godot.seconds,[3.5,3.5]);
});

test("comparison speed and offset are independent of playback speed", () => {
  const result = make(note(stride,192,240), note(stride,360,408), note(stride,528,576));
  assert.deepEqual(result.notes.map(n => n.godot.seconds), [[0,.675],[0,.575],[2.612,3.321]]);
  assert.deepEqual(result.notes[2].video_seconds,[11,12]);
});

test("leaps identify both approaches and map slow motion to the fish clock", () => {
  const data = make(note(leaps,62),note(leaps,120),note(leaps,288,408));
  const [alley,fish,replay] = data.notes;
  assert.deepEqual(alley.godot.functions,["_bound","_launch"]);
  assert.deepEqual(fish.godot.seconds,[0,0]);
  assert.deepEqual(replay.godot.seconds,[1.027,2.027]);
  assert.equal(replay.comparison,"left = walk, right = run");
  assert.deepEqual(serialize(parse(data)),data);
});

test("portrait phase and can gag use separate clocks", () => {
  const n = make(note(portrait,159,183)).notes[0];
  assert.deepEqual(n.godot.seconds,[.15,1.15]);
  assert.deepEqual(n.godot.gag_seconds,[0,1]);
});

test("round trip keeps multiple reels and marks, recomputes derived metadata", () => {
  const n = note(rounds,251,335);
  n.marks.push({frame: 321, tool: "arrow", points: [[.2,.3],[.4,.5]]});
  const data = make(n,note(stride,695));
  const imported = JSON.parse(JSON.stringify(data));
  imported.notes[0].godot.seconds = [20,40];
  assert.deepEqual(serialize(parse(imported)),data);
});

test("local clip metadata survives without inventing Godot timing", () => {
  const clip = reel("test.mp4","test.mp4",30,[["Local clip",100]],123456);
  const data = serialize({direction:"",sources:[clip],notes:[note(clip,99)]});
  assert.equal(data.notes[0].godot,undefined);
  assert.deepEqual(serialize(parse(data)),data);
});

test("invalid imports and ranges crossing a cut are rejected", () => {
  for (const frames of [[-1,0],[93,94],[250,251],[594,595],[22,21],[2.2,4]]) {
    assert.throws(() => parse(make(note(rounds,...frames))));
  }
  const data = make(note(rounds,335));
  for (const [frame,x] of [[334,.5],[335,1.1],[335,null]]) {
    data.notes[0].marks = [{frame, tool:"pen", points:[[0,0],[x,0]]}];
    assert.throws(() => parse(data));
  }
  assert.throws(() => parse({...data,format:"other"}));
  assert.throws(() => parse({...data,sources:[]}));
});
