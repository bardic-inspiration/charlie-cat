# Motion Notes

Open [index.html](index.html) in Chrome or Edge, or double-click [Review Charlie Cat.cmd](../../Review%20Charlie%20Cat.cmd). No server, installation, Godot session or account is needed. Reviews travel between collaborators as JSON files or pasted text. The page never uploads your clips or changes game files.

## Review the cast

Choose **Cast gallery** on the desk to open [gallery.html](gallery.html) in a new tab. On wide displays the gallery opens in **Compact** so you can see the cast together. Choose **Large cards** for more detail. Visible loops play silently unless your system requests reduced motion. Pause or play the whole grid or use the button on a single portrait.

1. The gallery opens on **Pass 2**. Switch between **Pass 1** and **Pass 2** on the grid or in a portrait. Pause and scrub the enlarged loop to compare a particular moment. Switching passes keeps the playhead in place.
2. Score aesthetic style, character / personality fit and animation independently. The scale runs from **1** (rethink) through **2** (revise), **3** (refine) and **4** (nearly there) to **5** (keep). Choose an active score again to clear it. Add specific direction like “Keep the grin. Let the paw settle before the laugh.”
3. Use **Previous** and **Next** to move through the cast. Close with **Esc** or the × to compare scores on the grid. The progress bar counts characters with all three ratings.
4. **Copy prompt** and **Export .txt** give you the same follow-up request, including clip paths, descriptions, ratings and direction. Partial ratings and notes alone count for export. Untouched characters and empty scores stay out. Paste the text into the next conversation with access to the repo or attach the referenced clips.

The gallery saves scores and notes separately for each pass in this browser profile. Progress and exports cover the selected pass only. Use one gallery tab at a time. Browser storage can be cleared or unavailable, so export before leaving. The text is for handoff. The desk's JSON import and export apply only to frame notes.

## Try a frame review

1. Choose **Import** and open [example.json](example.json) to inspect a sample pounce note. Import replaces the current review, so export any work you want to keep first. Choose **New review** for a clean pass.
2. Choose a reel and click a shot under the filmstrip. Use **Space** to play or pause, **←** and **→** to step, or type a zero-based frame number next to **F**. Hold **Shift** to step ten frames. The green clock below the filmstrip shows animation time in Godot for the bundled shots.
3. For a single pose, pause and start writing or drawing. For a range, press **I** on the first frame and **O** on the last frame of the same shot. **L** toggles looping the range or current shot. Use the speed selector to slow playback without changing the exported timing.
4. Select **Change**, **Keep** or **Question**. Name the focus and describe what you want. Draw an arrow (**A**), ellipse (**C**) or path (**D**) on any frame inside the selected range. **Ctrl+Z** undoes a mark outside text fields. **H** toggles marks and **V** returns to the pointer.
5. Click **Add note** or press **Ctrl+Enter**. A diamond marks the start of the note. Click the diamond or the note to revisit and edit it. Gold drawings belong to the open note and mint drawings to other saved notes.
6. Write an overall direction, then select **Copy prompt**. Paste the JSON after a request like this one.

> Update Charlie’s pounce using the attached review. Apply the Change notes, preserve the Keep notes and flag any open questions. Render the revised shot from the same camera for comparison.

**Export JSON** downloads the same review with indentation. Use it for handoff or backup. Browser storage is local to this page and profile, may be cleared, and can be unavailable for local files. Work in one tab at a time. The tool keeps unfinished edits locally when possible and asks you to finish them before export.

### New renders

Use **+** beside the reel selector to open a browser-supported constant-frame-rate clip. Enter the source fps. On reload or import, choose the same file again when prompted. The review includes the filename, byte count, frame count and fps. It doesn't contain the video or its absolute path. Send custom footage separately and use distinct filenames for revisions. Name, size and duration checks cannot identify every change to a render.

## Reading the JSON

The document format is `charlie-cat/motion-notes@1`. [example.json](example.json) is a complete importable document. `direction` applies to the pass. `sources` describes the referenced reels and `notes` preserves entry order.

| Field per note | Meaning |
| --- | --- |
| `file`, `shot` | Repository-relative reel and shot, or local filename and “Local clip” |
| `frames`, `shot_frames` | Inclusive zero-based start and end in the reel and shot. A single pose repeats its frame number. |
| `video_seconds` | Start time of each endpoint frame in the file |
| `godot` | Script, relevant functions, clock, rate and animation seconds for bundled shots. The can gag also has a separate clock. |
| `intent`, `target`, `text` | Requested action, free-text focus and direction |
| `marks` | Each mark belongs to a specific reel frame. Points are normalized to the whole video, including both halves of the stride comparison. The origin is top left, with x rightward and y downward. |

For an arrow, the two points are its tail and tip. For an ellipse, they define opposite corners of the bounding box. A pen stroke is a simplified polyline. Include a short text explanation when the desired motion could be ambiguous.

Animation seconds equal the shot offset plus the shot frame divided by fps and multiplied by the capture rate. For example, **Rounds F335** is Butterfly shot frame 84 at 24 fps, or **3.500 s** in `_hunt`. **Stride study F528** starts the same action at **2.612 s** and advances at **0.709×**. Play speed in the viewer never changes those values. On import the tool derives shot and timing fields again from the source and frame numbers.

### Maintenance

[cast.js](cast.js) lists the gallery in display order. Keep each ID stable across reordering and use a distinct ID for a separate review. Each entry points to a square MP4 loop and a matching JPEG poster, relative to the gallery page. The Motion Notes test command also checks gallery restoration and prompt generation.

The [Leap study frame guide](../../docs/animation-references.md#frames-to-review) covers the split-screen walk and run. Keep its three cuts in sync with [leap_study.gd](../../game/leap_study.gd). The left half shows the walking approach and the right half shows the running approach.

Keep the cut tables in [review.js](review.js) aligned with `_record_rounds` and `_record` in [alley.gd](../../game/alley.gd), [stride_study.gd](../../game/stride_study.gd) and [reel.py](../../art/reel.py). The player checks reel duration against the expected frame count. A new edit with the same duration may still have different cuts. Archive the reviewed render when changing the capture sequence. Run `node --test tools/motion-notes/review.test.js` from the repository root to check conversions and import validation.

### Open-source precedents

* [Clapshot](https://github.com/elonen/clapshot) demonstrates frame stepping, in/out loops and timeline comment pins. This desk uses those interactions for one local reviewer at a time.
* [sm-annotate](https://github.com/lifeart/sm-annotate) illustrates resolution-independent drawing coordinates. Normalized marks here can be read directly in a prompt.
* [anim-toolkit’s framereview](https://github.com/BestRoiMedia/anim-toolkit/tree/main/framereview) pairs frame feedback with machine-readable review data. Charlie’s export adds shot-local frames and Godot clocks.

The implementation uses native browser APIs and bundles no third-party application code.
