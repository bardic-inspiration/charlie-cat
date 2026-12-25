"use strict";

const $ = id => document.getElementById(id);
const video = $("video"), canvas = $("drawing");
const storageKey = "charlie-motion-notes-v1";
const paths = {
  keys:"M2 5h20v14H2z M6 9h.1m3.9 0h.1m3.9 0h.1m3.9 0h.1 M6 12h.1m3.9 0h.1m3.9 0h.1m3.9 0h.1 M8 15h8",
  open:"M2 19V5h7l2 3h9v3M2 19l3-8h17l-3 8z",
  download:"M12 3v12m-5-5 5 5 5-5M4 15v5h16v-5",
  copy:"M9 9h12v12H9z M5 15H3V3h12v2",
  cursor:"M4 3l16 10-7 1-4 7z",
  arrow:"M4 20 20 4M8 4h12v12",
  ellipse:"M21 12a9 8 0 1 1-18 0 9 8 0 1 1 18 0",
  pen:"m4 16 13-13 4 4-13 13-5 1z M14 6l4 4",
  undo:"M9 4 4 9l5 5M4 9h10a6 6 0 0 1 0 12h-3",
  eye:"M2 12Q12-3 22 12Q12 27 2 12M15 12a3 3 0 1 1-6 0 3 3 0 1 1 6 0",
  prev:"M5 5v14M19 5 9 12l10 7z", next:"M19 5v14M5 5l10 7-10 7z",
  play:"M7 4v16l12-8z", pause:"M8 5v14M16 5v14",
  loop:"M4 11V9a3 3 0 0 1 3-3h13m-4-4 4 4-4 4M20 13v2a3 3 0 0 1-3 3H4m4-4-4 4 4 4",
  in:"M9 4H4v16h5M8 12h13m-4-4 4 4-4 4",
  out:"M15 4h5v16h-5M16 12H3m4-4-4 4 4 4",
  plus:"M12 5v14M5 12h14", x:"M6 6l12 12M18 6 6 18",
  new:"M14 3H5v18h14V8zM14 3v5h5M12 11v6m-3-3h6",
  note:"M4 4h16v12l-5 5H4zM15 21v-5h5M8 9h8M8 13h3",
  trash:"M3 6h18M9 6V3h6v3M6 6l1 15h10l1-15M10 10v7m4-7v7"
};
function icon(el, name, label = "") {
  el.innerHTML = `<svg viewBox="0 0 24 24" aria-hidden="true" fill="${name === "play" ? "currentColor" : "none"}" stroke="currentColor" stroke-width="${name === "pause" ? 4 : 1.8}" stroke-linecap="round" stroke-linejoin="round"><path d="${paths[name]}"/></svg>`;
  if (label) el.append(label);
  else if (el.title) {
    el.classList.add("icon");
    el.setAttribute("aria-label", el.title);
  }
}
document.querySelectorAll("[data-icon]").forEach(el => icon(el, el.dataset.icon, el.textContent));
document.querySelectorAll("[data-close]").forEach(el => el.onclick = () => el.closest("dialog").close());
const pressed = (el, value) => el.setAttribute("aria-pressed", value);
const clamp = (value, min, max) => Math.max(min, Math.min(value, max));
const pad = f => String(f).padStart(3, "0");
const label = ([a,b]) => "F" + pad(a) + (a === b ? "" : "–" + pad(b));
const blank = () => ({sources: [...Review.builtins], notes: [], direction: ""});
const clips = new Map();
let review = blank(), source = review.sources[0], frame = 335;
let edit = null, selection = null, marks = [], intent = "Change";
let loop = null, tool = "cursor", stroke = null, visible = true;
let ready = false, toastTimer, filmstrip, playbackId;
const shotAt = f => Review.shotAt(source, f);
const position = f => 100 * f / Math.max(1, source.frames - 1) + "%";

function toast(message) {
  $("toast").textContent = message;
  $("toast").hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => $("toast").hidden = true, 3300);
}

function persist() {
  try {
    localStorage.setItem(storageKey, JSON.stringify({
      ...Review.serialize(review),
      // Keep local source metadata for drafts too. Never persist video data.
      sources: review.sources.map(({file, fps, frames, bytes}) => ({file, fps, frames, bytes})),
      current: source.file, frame, selection, draft: draft(), edit: review.notes.indexOf(edit)
    }));
    $("status").textContent = "Saved locally";
    $("status").className = "";
  } catch {
    $("status").textContent = "Storage unavailable · Export to save";
    $("status").className = "warn";
  }
}

function restore() {
  try {
    const saved = JSON.parse(localStorage.getItem(storageKey));
    if (!saved) return;
    const loaded = Review.parse(saved);
    const pending = Review.checkNote(saved.draft, loaded.sources, true);
    const current = loaded.sources.find(s => s.file === saved.current);
    if (current?.file !== pending.file || !Number.isInteger(saved.frame) ||
        !Review.shotAt(current, saved.frame)) throw Error();
    review = loaded;
    source = current;
    frame = saved.frame;
    edit = review.notes[saved.edit] ?? null;
    fill(pending, saved.selection ? pending.frames : null);
    $("status").textContent = "Restored locally";
  } catch {
    toast("Could not restore local data. Import a saved review to resume.");
  }
}

// Transport. Seek inside the frame to avoid landing on the previous sample.
function resize() {
  if (!ready) return;
  const stage = $("stage");
  const scale = Math.min(stage.clientWidth / video.videoWidth, stage.clientHeight / video.videoHeight);
  $("picture").style.width = video.videoWidth * scale + "px";
  $("picture").style.height = video.videoHeight * scale + "px";
  paint();
}
new ResizeObserver(resize).observe($("stage"));

function seek(f) {
  pause();
  frame = clamp(Math.round(f), 0, source.frames - 1);
  if (ready) video.currentTime = (frame + .4) / source.fps;
  renderFrame();
}

function pause() {
  cancelAnimationFrame(playbackId);
  const playing = !video.paused;
  video.pause();
  // Hold the exact frame displayed by the counter even between playback ticks.
  if (playing && ready && !video.ended) video.currentTime = (frame + .4) / source.fps;
  icon($("play"), "play");
}

function tick() {
  if (video.paused) return;
  const f = Math.floor(video.currentTime * source.fps + .00001);
  if (loop && f > loop[1]) {
    video.currentTime = (loop[0] + .05) / source.fps;
    frame = loop[0];
  } else {
    frame = Math.min(f, source.frames - 1);
  }
  renderFrame();
  playbackId = requestAnimationFrame(tick);
}

function play() {
  if (!ready) return;
  if (!video.paused) return pause();
  const [start,end] = loop ?? [0,source.frames - 1];
  if (frame < start || frame >= end) seek(start);
  video.playbackRate = Number($("speed").value);
  video.play().catch(e => {
    if (e.name !== "AbortError") {
      pause();
      toast("Cannot play this clip in this browser.");
    }
  });
  icon($("play"), "pause");
  tick();
}
video.onended = () => {
  pause();
  if (loop) { seek(loop[0]); play(); }
  else seek(source.frames - 1);
};
function setLoop(on) {
  const shot = shotAt(frame);
  loop = on ? (selection && selection[0] < selection[1] ? [...selection] : [shot.start, shot.end]) : null;
  pressed($("loop"), !!loop);
  $("loop").title = loop ? "Looping " + label(loop) + " (L)" : "Loop selection or current shot (L)";
  if (loop && (frame < loop[0] || frame > loop[1])) seek(loop[0]);
}
$("play").onclick = play;
$("prev").onclick = () => seek(frame - 1);
$("next").onclick = () => seek(frame + 1);
$("loop").onclick = () => setLoop(!loop);
$("speed").onchange = () => video.playbackRate = Number($("speed").value);
$("scrub").oninput = e => seek(+e.target.value);
$("frame").onfocus = () => pause();
$("frame").onchange = e => { seek(+e.target.value); e.target.blur(); };
$("frame").onkeydown = e => { if (e.key === "Enter") e.target.blur(); };

function renderFrame() {
  const shot = shotAt(frame);
  const t = frame / source.fps;
  $("frame").value = frame;
  $("time").textContent = String(Math.floor(t/60)).padStart(2,"0") + ":" + (t%60).toFixed(3).padStart(6,"0");
  $("scrub").value = frame;
  $("head").style.left = position(frame);
  $("anchor").textContent = label(selection ?? [frame,frame]);
  $("shot").textContent = shot.name + "  /  " + (shot.offset + (frame - shot.start) * shot.rate / source.fps).toFixed(3) + " s";
  source.shots.forEach((s,i) => pressed($("chapters").children[i], s === shot));
  paint();
}

// Sample thumbnails from a separate decoder so the main playhead never moves.
function thumbnails(url) {
  const strip = $("strip"), ctx = strip.getContext("2d");
  const sampler = filmstrip = document.createElement("video");
  const count = clamp(Math.round(strip.clientWidth / 82), 5, 20);
  const w = strip.width / count, h = strip.height;
  let i = 0;
  sampler.muted = true;
  const sample = () => {
    if (sampler !== filmstrip || i === count) return;
    sampler.currentTime = sampler.duration * (i + .5) / count;
  };
  sampler.onloadedmetadata = sample;
  sampler.onseeked = () => {
    if (sampler !== filmstrip) return;
    const scale = Math.max(w/sampler.videoWidth, h/sampler.videoHeight);
    ctx.drawImage(sampler, (sampler.videoWidth - w/scale)/2, (sampler.videoHeight - h/scale)/2,
      w/scale, h/scale, i*w, 0, w-2, h);
    i++;
    sample();
  };
  sampler.src = url;
}

function unavailable(message) {
  ready = false;
  $("reason").textContent = message;
  $("offline").hidden = false;
  $("picture").hidden = true;
  $("relink").hidden = !source.bytes;
  $("play").disabled = true;
}

function loadSource(next, f) {
  pause();
  setLoop(false);
  source = next;
  ready = false;
  video.onerror = null;
  video.removeAttribute("src");
  video.load();
  if (filmstrip) {
    filmstrip.removeAttribute("src");
    filmstrip.load();
    filmstrip = null;
  }
  $("strip").width = 1920;
  $("reel").replaceChildren(...review.sources.map(s => new Option(s.title, s.file)));
  $("reel").value = source.file;
  $("fps").textContent = source.fps + " FPS";
  $("total").textContent = "/ " + pad(source.frames - 1);
  $("scrub").max = $("frame").max = source.frames - 1;
  $("chapters").replaceChildren(...source.shots.map(s => {
    const b = document.createElement("button");
    b.textContent = s.name;
    b.style.width = ((s.end-s.start+1)/source.frames*100) + "%";
    b.title = s.name + " · " + label([s.start,s.end]);
    b.onclick = () => { seek(s.start); if (loop) setLoop(true); };
    return b;
  }));
  seek(f);
  renderNotes();
  renderDraft();
  const url = source.bytes ? clips.get(source.file) : "../../" + source.file;
  if (!url) return unavailable("Reopen " + source.file + " to see this local clip.");
  $("offline").hidden = true;
  $("picture").hidden = false;
  $("play").disabled = true;
  video.onerror = () => unavailable("Cannot open " + source.file + ". Check the file and browser codec support.");
  video.onloadedmetadata = () => {
    if (Math.round(video.duration * source.fps) !== source.frames) {
      return unavailable("Reel length changed. Open the new render as a local clip with +.");
    }
    ready = true;
    $("play").disabled = false;
    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;
    resize();
    seek(frame);
    thumbnails(url);
  };
  video.src = url;
}

$("reel").onchange = e => {
  const next = review.sources.find(s => s.file === e.target.value);
  if (!discardable()) { e.target.value = source.file; return; }
  resetDraft();
  loadSource(next, 0);
  persist();
};

$("relink").onclick = $("openClip").onclick = () => { pause(); $("videoFile").click(); };
$("videoFile").onchange = async e => {
  const file = e.target.files[0];
  e.target.value = "";
  if (!file) return;
  const url = URL.createObjectURL(file);
  try {
    const probe = document.createElement("video");
    probe.preload = "metadata";
    await new Promise((resolve, reject) => {
      probe.onloadedmetadata = resolve;
      probe.onerror = () => reject(Error("Choose a browser-compatible video."));
      probe.src = url;
    });
    let next = review.sources.find(s => s.file === file.name);
    const fps = next?.fps ?? Number(prompt("Constant frame rate of this clip (fps)", "24"));
    if (!fps) return;
    const length = Math.round(probe.duration * fps);
    if (fps <= 0 || fps > 240 || !Number.isSafeInteger(length) || length < 1) throw Error("Invalid frame rate or duration.");
    if (next && (next.bytes !== file.size || next.frames !== length)) throw Error("Different render with this name. Rename the new clip first.");
    const same = next === source;
    if (!same && !discardable()) return;
    if (!next) {
      next = Review.reel(file.name, file.name, fps, [["Local clip", length]], file.size);
      review.sources.push(next);
    }
    if (clips.has(file.name)) URL.revokeObjectURL(clips.get(file.name));
    clips.set(file.name, url);
    if (!same) resetDraft();
    loadSource(next, same ? frame : 0);
    persist();
  } catch (err) { toast(err.message); }
  finally { if (clips.get(file.name) !== url) URL.revokeObjectURL(url); }
};

// Drafts stay anchored when scrubbing. A mark is specific to one video frame.
function draft() {
  return {file: source.file, frames: selection ?? [frame, frame], intent,
    target: $("target").value, text: $("text").value, marks};
}
function dirty() {
  if (edit) return JSON.stringify(draft()) !== JSON.stringify(edit);
  return !!($("target").value || $("text").value || marks.length);
}
function discardable() {
  return !dirty() || confirm("Discard the unfinished note?");
}
function fill(note, range) {
  selection = range;
  marks = [...note.marks];
  intent = note.intent;
  $("target").value = note.target;
  $("text").value = note.text;
}
function resetDraft() {
  edit = null;
  stroke = null;
  setLoop(false);
  fill({marks: [], intent: "Change", text: "", target: ""}, null);
}
function renderDraft() {
  $("noteTitle").textContent = edit ? "Edit note" : "New note";
  $("cancel").hidden = !edit && !selection;
  $("save").disabled = !($("text").value.trim() || marks.length);
  icon($("save"), edit ? "note" : "plus", edit ? "Save changes" : "Add note");
  $("undo").disabled = !marks.length;
  $("text").placeholder = {
    Change: "Describe the change or draw on the frame…",
    Keep: "What should stay the same in the next pass?",
    Question: "What would you like to check?"
  }[intent];
  $("clearRange").disabled = !selection || marks.length > 0;
  $("range").hidden = !selection;
  if (selection) {
    $("range").style.left = position(selection[0]);
    $("range").style.width = "max(3px, " + position(selection[1]-selection[0]) + ")";
  }
  [...$("intents").children].forEach(b => pressed(b, b.textContent === intent));
  renderFrame();
}
function selectFrames(lo, hi) {
  pause();
  if (lo > hi || shotAt(lo) !== shotAt(hi)) {
    toast("Choose an end at or after the start within the same shot.");
    return false;
  }
  if (marks.some(m => m.frame < lo || m.frame > hi)) {
    toast("Keep all drawn frames in the range, or undo their marks.");
    return false;
  }
  selection = [lo, hi];
  if (loop) setLoop(true);
  renderDraft();
  persist();
  return true;
}
$("markIn").onclick = () => selectFrames(frame, selection?.[1] >= frame && shotAt(frame) === shotAt(selection[1]) ? selection[1] : frame);
$("markOut").onclick = () => selectFrames(selection?.[0] ?? frame, frame);
$("clearRange").onclick = () => {
  pause();
  selection = dirty() || edit ? [frame,frame] : null;
  setLoop(false);
  renderDraft();
  persist();
};
$("anchor").onclick = () => seek(selection?.[0] ?? frame);
for (const value of Review.intents) {
  const b = document.createElement("button");
  b.type = "button";
  b.textContent = value;
  b.onclick = () => { intent = value; renderDraft(); persist(); };
  $("intents").append(b);
}
$("direction").oninput = () => { review.direction = $("direction").value; persist(); };
for (const field of [$("text"), $("target")]) {
  field.onfocus = pause;
  field.oninput = () => {
    selection ??= [frame, frame];
    renderDraft();
    persist();
  };
}
function finishDraft() {
  resetDraft();
  chooseTool("cursor");
  renderNotes();
  renderDraft();
  persist();
}
$("cancel").onclick = () => { if (discardable()) finishDraft(); };
$("composer").onsubmit = e => {
  e.preventDefault();
  if ($("save").disabled) return;
  const note = Review.checkNote(draft(), review.sources);
  if (edit) review.notes[review.notes.indexOf(edit)] = note;
  else review.notes.push(note);
  toast((edit ? "Updated " : "Added ") + label(note.frames));
  finishDraft();
  document.activeElement.blur();
};

function revisit(note) {
  if (note !== edit && !discardable()) return;
  if (note !== edit) {
    edit = note;
    fill(note, [...note.frames]);
  }
  const next = review.sources.find(s => s.file === note.file);
  showMarks(true);
  const f = marks[0]?.frame ?? selection[0];
  if (source !== next) loadSource(next, f);
  else {
    setLoop(false);
    seek(f);
    renderDraft();
    renderNotes();
  }
  persist();
  $("composer").scrollIntoView({block: "nearest"});
}

function renderNotes() {
  $("list").replaceChildren();
  $("pins").replaceChildren();
  $("count").textContent = review.notes.length;
  $("empty").hidden = !!review.notes.length;
  for (const note of [...review.notes].reverse()) {
    const src = review.sources.find(s => s.file === note.file);
    const shot = Review.shotAt(src, note.frames[0]);
    const entry = document.createElement("div");
    entry.className = "entry";
    const button = document.createElement("button");
    pressed(button, edit === note);
    button.textContent = src.title + "  /  " + shot.name;
    const caption = document.createElement("strong");
    caption.textContent = [label(note.frames), note.intent, note.target].filter(Boolean).join(" · ");
    const body = document.createElement("span");
    body.textContent = note.text;
    button.append(caption,body);
    if (note.marks.length) button.append(note.marks.length + " drawn mark" + (note.marks.length > 1 ? "s" : ""));
    button.onclick = () => revisit(note);
    const remove = document.createElement("button");
    remove.title = "Delete note";
    icon(remove, "trash");
    remove.onclick = () => {
      if (!confirm("Delete " + label(note.frames) + " from " + src.title + "?")) return;
      review.notes.splice(review.notes.indexOf(note), 1);
      if (edit === note) resetDraft();
      renderNotes();
      renderDraft();
      persist();
    };
    entry.append(button,remove);
    $("list").append(entry);
    if (src !== source) continue;
    const pin = document.createElement("button");
    pin.title = caption.textContent + " · " + note.text;
    pin.style.left = position(note.frames[0]);
    pin.onclick = button.onclick;
    $("pins").append(pin);
  }
}

// All drawing coordinates are normalized to video bounds, excluding letterboxing.
function chooseTool(name) {
  tool = name;
  if (tool !== "cursor") { pause(); showMarks(true); }
  canvas.classList.toggle("draw", tool !== "cursor");
  document.querySelectorAll("[data-tool]").forEach(b => pressed(b, b.dataset.tool === name));
}
document.querySelectorAll("[data-tool]").forEach(b => b.onclick = () => chooseTool(b.dataset.tool));
function showMarks(on) {
  visible = on;
  pressed($("visibility"), !on);
  $("visibility").title = on ? "Hide drawings (H)" : "Show drawings (H)";
  paint();
}
$("visibility").onclick = () => showMarks(!visible);
$("undo").onclick = () => {
  if (!marks.length) return;
  const m = marks.pop();
  seek(m.frame);
  renderDraft();
  persist();
};
function drawMark(ctx, mark, color) {
  const w = canvas.width, h = canvas.height;
  const [[x,y],[a,b]] = mark.points.slice(0,2).map(([u,v]) => [u*w,v*h]);
  const size = Math.max(3,h*.006);
  ctx.beginPath();
  if (mark.tool === "ellipse") {
    ctx.ellipse((x+a)/2,(y+b)/2, Math.abs(x-a)/2, Math.abs(y-b)/2, 0, 0, 2*Math.PI);
  } else {
    ctx.moveTo(x,y);
    if (mark.tool === "arrow") {
      ctx.lineTo(a,b);
      const angle = Math.atan2(b-y,a-x);
      const r = Math.min(size*5, Math.hypot(b-y,a-x)*.5);
      for (const delta of [-.54,.54]) {
        ctx.moveTo(a,b);
        ctx.lineTo(a-r*Math.cos(angle+delta), b-r*Math.sin(angle+delta));
      }
    } else {
      for (const p of mark.points) ctx.lineTo(p[0]*w,p[1]*h);
    }
  }
  ctx.lineCap = ctx.lineJoin = "round";
  ctx.strokeStyle = "#18132ac9";
  ctx.lineWidth = size * 1.65;
  ctx.stroke();
  ctx.strokeStyle = color;
  ctx.lineWidth = size;
  ctx.stroke();
}
function paint() {
  const ctx = canvas.getContext("2d");
  ctx.clearRect(0,0,canvas.width,canvas.height);
  if (!visible) return;
  for (const note of review.notes) {
    if (note.file === source.file && note !== edit) {
      for (const m of note.marks) if (m.frame === frame) drawMark(ctx, m, "#78ffdc");
    }
  }
  for (const m of marks) if (m.frame === frame) drawMark(ctx,m,"#ffda65");
  if (stroke) drawMark(ctx, stroke, "#ffda65");
}
function point(e) {
  const box = canvas.getBoundingClientRect();
  return [(e.clientX - box.left)/box.width, (e.clientY - box.top)/box.height]
    .map(n => +clamp(n,0,1).toFixed(4));
}
// Simplify a freehand path for the prompt, retaining bends over 1.5 video pixels.
function simplify(points) {
  const last = points.length - 1;
  const keep = new Set([0,last]), spans = [[0,last]];
  while (spans.length) {
    const [lo,hi] = spans.pop();
    const a = points[lo], c = points[hi];
    const dx = (c[0]-a[0])*canvas.width, dy = (c[1]-a[1])*canvas.height;
    let max = 1.5, index = -1;
    for (let i = lo+1; i < hi; i++) {
      const x = (points[i][0]-a[0])*canvas.width, y = (points[i][1]-a[1])*canvas.height;
      const t = clamp((x*dx + y*dy) / (dx*dx + dy*dy || 1), 0, 1);
      const d = Math.hypot(x-t*dx,y-t*dy);
      if (d > max) { max = d; index = i; }
    }
    if (index !== -1) {
      keep.add(index);
      spans.push([lo,index],[index,hi]);
    }
  }
  return points.filter((p,i) => keep.has(i));
}
canvas.onpointerdown = e => {
  if (!ready || !e.isPrimary || e.button !== 0) return;
  if (tool === "cursor") return play();
  pause();
  if (selection && (frame < selection[0] || frame > selection[1])) {
    return toast("Extend the range or save this note before drawing on another frame.");
  }
  showMarks(true);
  canvas.setPointerCapture(e.pointerId);
  stroke = {tool, frame, points: [point(e), point(e)]};
};
canvas.onpointermove = e => {
  if (!stroke || !e.isPrimary) return;
  const p = point(e), points = stroke.points;
  if (stroke.tool === "pen") {
    const [x,y] = points.at(-1);
    if (Math.hypot(x-p[0],y-p[1]) > .004) points.push(p);
  } else points[1] = p;
  paint();
};
canvas.onpointerup = e => {
  if (!stroke || !e.isPrimary) return;
  canvas.onpointermove(e);
  const mark = stroke;
  stroke = null;
  if (mark.tool === "pen") mark.points = simplify(mark.points.slice(1));
  if (mark.points.length > 1 && (mark.points.length > 2 || mark.points[0].some((v,i) => v !== mark.points[1][i]))) {
    selection ??= [mark.frame, mark.frame];
    marks.push(mark);
    renderDraft();
    persist();
  }
  paint();
};
canvas.onpointercancel = () => { stroke = null; paint(); };

// Prompt supplement and portable review use the same reversible document.
function output() {
  if (dirty()) {
    toast("Save or cancel the open note before exporting.");
    $("text").focus();
    return;
  }
  if (!review.direction.trim() && !review.notes.length) {
    toast("Write a direction or add a frame note first.");
    $("direction").focus();
    return;
  }
  return Review.serialize(review, source);
}
$("copy").onclick = async () => {
  const data = output();
  if (!data) return;
  const json = JSON.stringify(data);
  try {
    await navigator.clipboard.writeText(json);
    toast("Copied review JSON · Paste after your prompt");
  } catch {
    $("fallback").value = json;
    $("copyDialog").showModal();
    $("fallback").select();
  }
};
$("export").onclick = () => {
  const data = output();
  if (!data) return;
  const url = URL.createObjectURL(new Blob([JSON.stringify(data, null, 2)], {type:"application/json"}));
  const link = document.createElement("a");
  link.href = url;
  link.download = "charlie-motion-notes.json";
  link.click();
  setTimeout(() => URL.revokeObjectURL(url), 30000);
};
function replaceReview(next, initialFile) {
  if ((dirty() || review.notes.length || review.direction) &&
      !confirm("Replace the current review, including unfinished notes? Export first to keep a copy.")) return;
  for (const url of clips.values()) URL.revokeObjectURL(url);
  clips.clear();
  review = next;
  resetDraft();
  chooseTool("cursor");
  showMarks(true);
  $("direction").value = review.direction;
  const first = review.notes[0];
  const initial = review.sources.find(s => s.file === (first?.file ?? initialFile)) ?? review.sources[0];
  loadSource(initial, first?.frames[0] ?? (initial === review.sources[0] ? 335 : 0));
  persist();
}
$("reset").onclick = () => replaceReview(blank());
$("import").onclick = () => { pause(); $("jsonFile").click(); };
$("jsonFile").onchange = async e => {
  const file = e.target.files[0];
  e.target.value = "";
  if (!file) return;
  try {
    const data = JSON.parse(await file.text());
    replaceReview(Review.parse(data), data.sources[0]?.file);
  }
  catch (err) { toast("Import failed. " + err.message); }
};
$("help").onclick = () => { pause(); $("helpDialog").showModal(); };
document.addEventListener("keydown", e => {
  if (document.querySelector("dialog[open]") || stroke) return;
  if ((e.ctrlKey || e.metaKey) && e.key === "Enter") {
    e.preventDefault();
    $("save").click();
    return;
  }
  if (e.target.matches("textarea,input:not([type=range]),select")) return;
  if (e.ctrlKey || e.metaKey) {
    if (e.key.toLowerCase() === "z") { e.preventDefault(); $("undo").click(); }
    return;
  }
  if (e.altKey) return;
  const step = e.shiftKey ? 10 : 1;
  const shortcuts = {
    " ": play, arrowleft: () => seek(frame-step), arrowright: () => seek(frame+step),
    i: () => $("markIn").click(), o: () => $("markOut").click(), l: () => setLoop(!loop),
    n: () => $("text").focus(), h: () => showMarks(!visible), v: () => chooseTool("cursor"),
    a: () => chooseTool("arrow"), c: () => chooseTool("ellipse"), d: () => chooseTool("pen")
  };
  const act = shortcuts[e.key.toLowerCase()];
  if (act) { e.preventDefault(); act(); }
});

restore();
$("direction").value = review.direction;
loadSource(source, frame);
