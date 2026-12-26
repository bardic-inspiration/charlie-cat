"use strict";

// Scores are keyed by the cast ID so changing display order cannot move notes.
const CastReview = (() => {
  const categories = [
    ["style", "Aesthetic style", "Style"],
    ["fit", "Character / personality fit", "Fit"],
    ["motion", "Animation", "Motion"]
  ];
  const scale = ["Rethink", "Revise", "Refine", "Nearly there", "Keep"];
  const rated = entry => categories.every(([key]) => entry[key]);
  const started = entry => categories.some(([key]) => entry[key]) || !!entry.note.trim();

  function passes(roster) {
    const archived = file => file.replace("/cast/", "/cast/round-a/");
    return {
      1: {
        key: "charlie-cast-review-v1",
        cast: roster.map(person => ({
          ...person, video: archived(person.video), poster: archived(person.poster)
        }))
      },
      2: {key: "charlie-cast-review-v1-b", cast: roster}
    };
  }

  function restore(cast, data) {
    return Object.fromEntries(cast.map(({id}) => {
      const saved = data?.[id];
      const entry = {note: typeof saved?.note === "string" ? saved.note : ""};
      for (const [key] of categories) {
        const score = saved?.[key];
        if (Number.isInteger(score) && score >= 1 && score <= scale.length) entry[key] = score;
      }
      return [id, entry];
    }));
  }

  function prompt(cast, reviews) {
    const sections = [];
    for (const {id, name, species, video, bio, action} of cast) {
      const entry = reviews[id];
      if (!started(entry)) continue;
      const scores = categories.filter(([key]) => entry[key])
        .map(([key, label]) => label + " " + entry[key] + "/5");
      const lines = [
        name + " (" + species + ") · " + video.replace(/^\.\.\/\.\.\//, ""),
        bio, "Loop — " + action
      ];
      if (scores.length) lines.push(scores.join(" · "));
      if (entry.note.trim()) lines.push("Direction — " + entry.note.trim());
      sections.push(lines.join("\n"));
    }
    if (!sections.length) return "";
    return [
      "Revise the following Charlie Cat character studies. Keep the neighborhood relaxed and nostalgic.",
      scale.map((label, i) => (i + 1) + " = " + label).join(" · "),
      "Follow my written direction first. Prioritize lower scores, preserve strengths and leave unreviewed areas alone. Render the revised loops from the same angles for comparison.",
      "", sections.join("\n\n")
    ].join("\n");
  }

  return {categories, scale, rated, started, passes, restore, prompt};
})();
if (typeof module !== "undefined") module.exports = CastReview;
