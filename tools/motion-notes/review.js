// Shared by the offline page and node --test. Match the cut tables in
// alley.gd (_record_rounds, _record), stride_study.gd and leap_study.gd (run).
const Review = (() => {
  const format = "charlie-cat/motion-notes@1";
  const intents = ["Change", "Keep", "Question"];
  const tools = ["arrow", "ellipse", "pen"];

  function reel(file, title, fps, cuts, bytes) {
    let frames = 0;
    const shots = cuts.map(([name, length, method, offset = 0, rate = 1, prop]) => {
      const start = frames;
      frames += length;
      return {name, start, end: frames - 1, method, offset, rate, prop};
    });
    return {file, title, fps, frames, shots, bytes};
  }

  const builtins = [
    reel("studies/Rounds.mp4", "On his rounds", 24, [
      ["Walk", 94, "_stroll"], ["Milk run", 157, "_breakfast", 0, 1, "_milk_props"],
      ["Butterfly", 176, "_hunt", 0, 1, "_butterfly"], ["Fresh fish", 168, "_heist", 0, 1, "_sardine"]
    ]),
    reel("studies/Stride-study.mp4", "Stride study", 48, [
      ["Walk", 192, "_stroll"], ["Turn", 168, "_stroll", 0, .675],
      ["Trot", 168, "_stroll", 0, .575], ["Pounce", 168, "_hunt", 2.612, .709, "_butterfly"]
    ]),
    reel("studies/Charlie.mp4", "Portrait reel", 24, [
      ["Dawn", 81, "_acting", .24], ["Day", 78, "_acting", 6.332],
      ["Can", 74, "_acting", .15], ["Box", 54, "_acting", .448],
      ["Stretch", 114, "_acting", .13], ["Dusk", 68, "_acting", 4.041],
      ["Alley", 49, "_acting", .3]
    ]),
    reel("studies/Leap-study.mp4", "Leap study", 48, [
      ["Alley leap", 120, "_bound", 0, 1, "_launch"],
      ["Fresh fish", 168, "_heist", 0, 1, "_launch"],
      ["Fish slow motion", 216, "_heist", 1.027, .4, "_launch"]
    ])
  ];
  const shotAt = (source, frame) => source.shots.find(s => s.start <= frame && frame <= s.end);
  const round = x => Number(x.toFixed(6));

  function describe(note, source) {
    const shot = shotAt(source, note.frames[0]);
    const times = note.frames.map(f => (f - shot.start) / source.fps);
    const result = {
      file: note.file, shot: shot.name, frames: note.frames,
      video_seconds: note.frames.map(f => round(f / source.fps)),
      shot_frames: note.frames.map(f => f - shot.start)
    };
    if (shot.method) {
      const portrait = source === builtins[2];
      const actor = portrait ? "game/alley.gd" : "game/rounds.gd";
      result.godot = {
        script: actor, functions: [shot.method, shot.prop].filter(Boolean),
        clock: portrait ? "phase" : "rounds.time",
        seconds: times.map(t => round(shot.offset + t * shot.rate)),
        rate: shot.rate
      };
      if (shot.name === "Can") result.godot.gag_seconds = times.map(round);
      if (source === builtins[1]) {
        result.godot.capture = "game/stride_study.gd";
        result.comparison = "left = previous (1764f0e), right = revised";
      }
      if (source === builtins[3]) {
        result.godot.capture = "game/leap_study.gd";
        result.comparison = "left = walk, right = run";
      }
    }
    return {...result, intent: note.intent, target: note.target, text: note.text, marks: note.marks};
  }

  function serialize({direction, notes, sources}, current = sources[0]) {
    const used = sources.filter(s => notes.some(n => n.file === s.file));
    if (!used.length) used.push(current);
    return {
      format, project: "Charlie Cat", direction,
      timing: "Zero-based, inclusive [first,last] frames. Times refer to frame starts.",
      coordinates: "Marks use full video [x,y] in 0..1 from top left. Arrow runs tail to tip. Ellipse uses opposite bounding corners.",
      sources: used.map(({file, fps, frames, bytes}) => bytes ? {file, fps, frames, bytes} : {file, fps, frames}),
      notes: notes.map(note => describe(note, used.find(s => s.file === note.file)))
    };
  }

  function check(ok, message = "Invalid review data") {
    if (!ok) throw new Error(message);
  }
  function checkNote(note, sources, draft = false) {
    const {file, frames, intent, target, text, marks} = note;
    const source = sources.find(s => s.file === file);
    check(source && Array.isArray(frames) && frames.length === 2 && frames.every(Number.isInteger));
    const [lo, hi] = frames;
    check(lo >= 0 && lo <= hi && hi < source.frames && shotAt(source, lo) === shotAt(source, hi),
      "Frame range must fit inside one shot");
    check(intents.includes(intent) && typeof target === "string" && typeof text === "string");
    check(Array.isArray(marks) && (draft || text.trim() || marks.length), "Empty note");
    const clean = marks.map(({frame, tool, points}) => {
      check(Number.isInteger(frame) && lo <= frame && frame <= hi && tools.includes(tool));
      check(Array.isArray(points) && (tool === "pen" ? points.length >= 2 : points.length === 2));
      check(points.every(p => Array.isArray(p) && p.length === 2 &&
        p.every(x => Number.isFinite(x) && x >= 0 && x <= 1)), "Invalid drawing");
      return {frame, tool, points};
    });
    return {file, frames, intent, target, text, marks: clean};
  }

  // Recompute all derived fields from trusted cut tables on re-export.
  function parse(data) {
    check(data?.format === format, "Expected a Motion Notes v1 JSON file");
    check(typeof data.direction === "string" && Array.isArray(data.notes) && Array.isArray(data.sources));
    const sources = [...builtins];
    const listed = new Set();
    for (const {file, fps, frames, bytes} of data.sources) {
      check(!listed.has(file));
      listed.add(file);
      const known = builtins.find(s => s.file === file);
      if (known) {
        check(known.frames === frames && known.fps === fps, "Reel timing mismatch");
      } else {
        check(typeof file === "string" && file.length && !/[\\/]/.test(file), "Invalid local filename");
        check(Number.isSafeInteger(bytes) && bytes > 0 && Number.isFinite(fps) && fps > 0 && fps <= 240
          && Number.isSafeInteger(frames) && frames > 0);
        sources.push(reel(file, file, fps, [["Local clip", frames]], bytes));
      }
    }
    const notes = data.notes.map(n => {
      check(listed.has(n.file), "Missing reel information");
      return checkNote(n, sources);
    });
    return {direction: data.direction, notes, sources};
  }
  return {reel, builtins, intents, shotAt, serialize, parse, checkNote};
})();
if (typeof module !== "undefined") module.exports = Review;
