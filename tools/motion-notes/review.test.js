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

const castReview = require("./cast-review.js");
const roster = require("./cast.js");
const cast = ["cass","tabs"].map(id => roster.find(character => character.id === id));

test("each cast entry has a unique ID and its own local poster and loop", () => {
  const {statSync} = require("node:fs");
  const {resolve} = require("node:path");
  assert.ok(roster.length);
  assert.equal(new Set(roster.map(entry => entry.id)).size, roster.length);
  for (const {id, video, poster} of roster) {
    assert.equal(video, "../../studies/cast/" + id + ".mp4");
    assert.equal(poster, "../../studies/cast/" + id + ".jpg");
    for (const file of [video, poster]) assert.ok(statSync(resolve(__dirname, file)).size > 0);
  }
});

test("the two passes keep separate ratings and link to the reviewed footage", () => {
  const {statSync} = require("node:fs");
  const {resolve} = require("node:path");
  const passes = castReview.passes(roster);
  assert.equal(passes[1].key, "charlie-cast-review-v1");
  assert.notEqual(passes[1].key, passes[2].key);
  assert.deepEqual(passes[2].cast, roster);
  assert.deepEqual(passes[1].cast.map(p => p.id), roster.map(p => p.id));
  for (const {id, video, poster} of passes[1].cast) {
    assert.equal(video, "../../studies/cast/round-a/" + id + ".mp4");
    assert.equal(poster, "../../studies/cast/round-a/" + id + ".jpg");
    for (const file of [video, poster]) assert.ok(statSync(resolve(__dirname, file)).size > 0);
  }
  const saved = {[passes[1].key]: {cass: {style: 2}}};
  const render = ({cast, key}) => castReview.prompt(cast, castReview.restore(cast, saved[key]));
  assert.equal(render(passes[2]), "");
  saved[passes[2].key] = {cass: {style: 5}};
  assert.match(render(passes[1]), /round-a\/cass\.mp4[\s\S]*style 2\/5/);
  assert.match(render(passes[2]), /cast\/cass\.mp4[\s\S]*style 5\/5/);
});

test("cast scores follow IDs, survive reordering and ignore invalid local values", () => {
  const saved = {
    cass: {style: 1, fit: 5, motion: 3, note: "Hold the wave."},
    tabs: {style: 0, fit: 6, motion: 2.5, note: false},
    unknown: {note: "Unused"}
  };
  const entries = castReview.restore([...cast].reverse(), saved);
  assert.deepEqual(entries, {cass: saved.cass, tabs: {note: ""}});
  assert.ok(castReview.rated(entries.cass));
  assert.ok(!castReview.started(entries.tabs));
  assert.deepEqual(castReview.restore(cast, JSON.parse(JSON.stringify(entries))), entries);
});

test("a cast prompt identifies each reviewed clip and preserves direction and scores", () => {
  const entries = castReview.restore(cast, {
    cass: {style: 1, fit: 4, motion: 5, note: "Keep the grin.\nSoften the ears."},
    tabs: {note: "Delay the head turn."}
  });
  const text = castReview.prompt(cast, entries);
  assert.ok(text.includes("1 = Rethink") && text.includes("5 = Keep"));
  assert.ok(text.includes("Cass (Tortoiseshell cat) · studies/cast/cass.mp4"));
  assert.ok(text.includes("Aesthetic style 1/5 · Character / personality fit 4/5 · Animation 5/5"));
  assert.ok(text.includes(entries.cass.note));
  assert.ok(text.includes("Tabs (Tabby cat) · studies/cast/tabs.mp4"));
  assert.ok(text.endsWith(entries.tabs.note));
});

test("partial cast prompts omit untouched characters and missing scores", () => {
  const entries = castReview.restore(cast, {cass: {note: "  "}});
  assert.equal(castReview.prompt(cast, entries), "");
  entries.tabs.fit = 2;
  assert.ok(castReview.started(entries.tabs));
  assert.ok(!castReview.rated(entries.tabs));
  const text = castReview.prompt(cast, entries);
  assert.ok(text.includes("Character / personality fit 2/5"));
  assert.doesNotMatch(text, /Cass|Aesthetic style|Animation|undefined/);
});
