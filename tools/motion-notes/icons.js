"use strict";

const paths = {
  gallery:"M3 3h7v7H3z M14 3h7v7h-7z M3 14h7v7H3z M14 14h7v7h-7z",
  compact:"M3 3h18v18H3z M9 3v18 M15 3v18 M3 9h18 M3 15h18",
  back:"M20 12H4m7-7-7 7 7 7",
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
