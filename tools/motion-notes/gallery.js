"use strict";

const $ = id => document.getElementById(id);
const passes = CastReview.passes(window.CHARLIE_CAST ?? []);
let pass = passes[2], cast = pass.cast;
const {categories, scale, rated, started, restore, prompt} = CastReview;
const detail = $("detail"), loop = $("loopVideo");
const reduced = matchMedia("(prefers-reduced-motion: reduce)").matches;
let index = 0, toastTimer;

function status(message, warning = false) {
  pass.message = message;
  pass.warning = warning;
  $("status").textContent = $("saved").textContent = message;
  $("status").classList.toggle("warn", warning);
}
function load() {
  try {
    const saved = JSON.parse(localStorage.getItem(pass.key));
    if (saved) status("Restored locally");
    return restore(cast, saved);
  } catch {
    status("Could not restore local review", true);
    return restore(cast);
  }
}
function save() {
  try {
    localStorage.setItem(pass.key, JSON.stringify(reviews));
    status("Saved locally");
  } catch {
    status("Storage unavailable · Export to save", true);
  }
  updateCard(cards[index]);
  updateProgress();
}
let reviews = pass.reviews = load();

function updateProgress() {
  const entries = Object.values(reviews);
  const count = entries.filter(rated).length;
  $("count").max = cast.length;
  $("count").value = count;
  document.querySelector('label[for="count"]').textContent = count + " / " + cast.length + " rated";
  $("export").disabled = $("copy").disabled = !entries.some(started);
}

function updateCard({tile, person}) {
  const entry = reviews[person.id];
  const scores = tile.querySelector(".scores");
  scores.replaceChildren();
  if (!started(entry)) {
    scores.textContent = "Rate →";
    return;
  }
  for (const [key, label, short] of categories) {
    const score = document.createElement("span");
    score.textContent = short + " " + (entry[key] ?? "–");
    score.title = label;
    scores.append(score);
  }
  if (entry.note.trim()) {
    const note = document.createElement("span");
    note.title = "Has direction";
    icon(note, "note");
    scores.append(note);
  }
}

// Keep individual playback choices when a tile goes offscreen or the editor opens.
function sync(card) {
  if (card.playing && card.visible && !detail.open && !document.hidden) {
    card.video.play().catch(error => {
      if (error.name !== "AbortError") {
        card.playing = false;
        controls();
      }
    });
  } else card.video.pause();
}
function controls() {
  const any = cards.some(card => card.playing);
  icon($("toggle"), any ? "pause" : "play", any ? "Pause all" : "Play all");
  for (const {video, button, person, playing} of cards) {
    button.title = video.error ? "Loop unavailable" : (playing ? "Pause " : "Play ") + person.name;
    button.disabled = !!video.error;
    icon(button, video.error ? "x" : playing ? "pause" : "play");
  }
}
function createCard(person, i) {
  const tile = $("tile").content.firstElementChild.cloneNode(true);
  const video = tile.querySelector("video");
  const button = tile.querySelector(".playback");
  const card = {person, tile, video, button, visible: false, playing: !reduced};
  video.poster = person.poster;
  video.src = person.video;
  video.onerror = () => { card.playing = false; controls(); };
  tile.querySelector("strong").textContent = person.name;
  tile.querySelector(".species").textContent = person.species;
  tile.querySelector(".review").onclick = () => show(i);
  button.onclick = () => {
    card.playing = !card.playing;
    sync(card);
    controls();
  };
  updateCard(card);
  return card;
}
const cards = cast.map(createCard);
if (cards.length) $("grid").replaceChildren(...cards.map(card => card.tile));
else $("toggle").disabled = $("compact").disabled = true;
const observer = new IntersectionObserver(changes => {
  for (const change of changes) {
    const card = cards.find(c => c.tile === change.target);
    card.visible = change.isIntersecting;
    sync(card);
  }
});
for (const card of cards) observer.observe(card.tile);
document.onvisibilitychange = () => cards.forEach(sync);
$("toggle").onclick = () => {
  const play = !cards.some(card => card.playing);
  for (const card of cards) {
    card.playing = play && !card.video.error;
    sync(card);
  }
  controls();
};
function setCompact(compact) {
  $("grid").classList.toggle("compact", compact);
  icon($("compact"), compact ? "gallery" : "compact", compact ? "Large cards" : "Compact");
}
setCompact(matchMedia("(min-width: 1181px)").matches);
$("compact").onclick = () => setCompact(!$("grid").classList.contains("compact"));
controls();
updateProgress();

// Both sets have the same running time. Keep the playhead when comparing poses.
detail.querySelector(".actions").prepend(document.querySelector(".passes").cloneNode(true));
const selectors = document.querySelectorAll("[data-pass]");
for (const button of selectors) {
  button.onclick = () => {
    const selected = passes[button.dataset.pass];
    if (selected === pass) return;
    pass = selected;
    cast = pass.cast;
    reviews = pass.reviews ??= load();
    status(pass.message || "Local review", pass.warning);
    for (const b of selectors) b.setAttribute("aria-pressed", passes[b.dataset.pass] === pass);
    cards.forEach((card, i) => {
      const time = card.video.currentTime;
      card.person = cast[i];
      card.video.poster = card.person.poster;
      card.video.src = card.person.video;
      if (time) card.video.currentTime = time;
      updateCard(card);
      sync(card);
    });
    controls();
    updateProgress();
    if (detail.open) show(index, loop.currentTime, !loop.paused);
  };
}

function show(i, time = 0, playing = !reduced) {
  index = i;
  const person = cast[i], entry = reviews[person.id];
  $("position").textContent = (i + 1) + " / " + cast.length + "  ·  " + person.species;
  $("name").textContent = person.name;
  $("bio").textContent = person.bio;
  $("action").textContent = person.action;
  $("note").value = entry.note;
  $("note").oninput = () => { entry.note = $("note").value; save(); };
  $("ratings").replaceChildren();
  for (const [key, label] of categories) {
    const group = document.createElement("fieldset");
    const legend = document.createElement("legend");
    legend.textContent = label;
    group.append(legend);
    scale.forEach((meaning, j) => {
      const value = j + 1;
      const button = document.createElement("button");
      button.textContent = value;
      button.title = value + " · " + meaning + " · Select again to clear";
      button.setAttribute("aria-label", value + " · " + meaning);
      button.setAttribute("aria-pressed", entry[key] === value);
      button.onclick = () => {
        if (entry[key] === value) delete entry[key];
        else entry[key] = value;
        for (const b of group.querySelectorAll("button")) {
          b.setAttribute("aria-pressed", Number(b.textContent) === entry[key]);
        }
        save();
      };
      group.append(button);
    });
    $("ratings").append(group);
  }
  $("previous").disabled = !i;
  $("advance").textContent = i === cast.length - 1 ? "Done" : "Next →";
  if (!detail.open) {
    detail.showModal();
    cards.forEach(sync);
  }
  detail.scrollTop = 0;
  $("missing").hidden = true;
  loop.poster = person.poster;
  loop.src = person.video;
  loop.setAttribute("aria-label", person.name + " · " + person.action);
  if (time) loop.currentTime = time;
  if (playing) loop.play().catch(() => {}); // Native controls remain available.
}
loop.onerror = () => { $("missing").hidden = false; };
$("previous").onclick = () => show(index - 1);
$("advance").onclick = () => index === cast.length - 1 ? detail.close() : show(index + 1);
detail.onclose = () => {
  loop.pause();
  cards.forEach(sync);
  cards[index].tile.querySelector(".review").focus();
};

$("copy").onclick = async () => {
  const text = prompt(cast, reviews);
  try {
    await navigator.clipboard.writeText(text);
    $("toast").hidden = false;
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => $("toast").hidden = true, 2400);
  } catch {
    $("fallback").value = text;
    $("copyDialog").showModal();
    $("fallback").select();
  }
};
$("export").onclick = () => {
  const link = document.createElement("a");
  link.href = URL.createObjectURL(new Blob([prompt(cast, reviews)], {
    type: "text/plain;charset=utf-8", endings: "native"
  }));
  link.download = "charlie-cast-direction.txt";
  link.click();
  setTimeout(() => URL.revokeObjectURL(link.href), 30000);
};
