# The cast on the roof

Open the [cast gallery](../tools/motion-notes/gallery.html) in Chrome or Edge. It works from disk. Select a portrait to see the action at a larger size, compare it with the character description, and rate it. [Motion Notes](../tools/motion-notes/README.md#review-the-cast) explains the rating scale and the follow-up prompt.

These are acting studies for the 16 animals alongside Charlie in the [cast table](../charlie-cat-design-brief.md#cast-at-a-glance). Each gets four seconds at 24 fps on the same rooftop. The camera frames each silhouette individually, so the heights in the gallery do not indicate relative size in the neighborhood. The actors live in the portrait study, outside the playable alley.

**Pass 2** uses broad ink lines, smaller eyes with uneven lids and longer muzzles. Tabs wears a loose screen-printed tee with a cassette player clipped to the sleeve. Gino wears a color-block windbreaker and high-tops. TV aerials, fire escapes and water tanks break up the skyline. Switch to **Pass 1** in the gallery to compare the same cast at the same point in a loop.

| [Cass](../studies/cast/cass.mp4) | [Tabs](../studies/cast/tabs.mp4) | [Hugo](../studies/cast/hugo.mp4) | [Esther](../studies/cast/esther.mp4) |
| --- | --- | --- | --- |
| ![Cass waves](../studies/cast/cass.jpg) | ![Tabs hears the beat](../studies/cast/tabs.jpg) | ![Hugo opens one eye](../studies/cast/hugo.jpg) | ![Esther tracks the ball](../studies/cast/esther.jpg) |
| [Gino](../studies/cast/gino.mp4) | [Hector](../studies/cast/hector.mp4) | [Ralph](../studies/cast/ralph.mp4) | [Steve](../studies/cast/steve.mp4) |
| ![Gino rolls in](../studies/cast/gino.jpg) | ![Hector stands guard](../studies/cast/hector.jpg) | ![Ralph shows off a wrench](../studies/cast/ralph.jpg) | ![Steve hops with a shiny](../studies/cast/steve.jpg) |
| [Lina](../studies/cast/lina.mp4) | [Meena](../studies/cast/meena.mp4) | [Tina](../studies/cast/tina.mp4) | [Theophilus](../studies/cast/theophilus.mp4) |
| ![Lina tells a secret](../studies/cast/lina.jpg) | ![Meena and her prize](../studies/cast/meena.jpg) | ![Tina spreads her wings](../studies/cast/tina.jpg) | ![Theophilus keeps time](../studies/cast/theophilus.jpg) |
| [Flops](../studies/cast/flops.mp4) | [Greta](../studies/cast/greta.mp4) | [Cameo](../studies/cast/cameo.mp4) | [Salazar](../studies/cast/salazar.mp4) |
| ![Flops peeks over a book](../studies/cast/flops.jpg) | ![Greta plants her spade](../studies/cast/greta.jpg) | ![Cameo prepares to bow](../studies/cast/cameo.jpg) | ![Salazar flicks his tongue](../studies/cast/salazar.jpg) |

## Revise a portrait

* [Cast.blend](../art/Cast.blend) lays the models out in four rows. [cast.py](../art/cast.py) builds them from Charlie’s brushes and exports [Cast.glb](../game/models/Cast.glb) with a separate root at the origin for each character. Choose one root at a time in Godot. Each actor’s name prefixes its parts.
* [faces.py](../art/cast/faces.py) samples the head surface for the painted mask, eyebrows and curved eye patches. [friends.py](../art/cast/friends.py) builds the cats and dogs, [birds.py](../art/cast/birds.py) builds the crows and owl, and [specialists.py](../art/cast/specialists.py) builds Ralph, Flops, Greta, Cameo and Salazar. [roof.py](../art/cast/roof.py) builds the parapet and skyline.
* In [cast_study.gd](../game/cast_study.gd), `SHOTS` sets the orthographic size, horizontal center, target height and zero-based poster frame. `portrait()` assigns Charlie’s cel paint and ink, sets the time of day and controls the gaze and lids through [cast_eyes.gdshader](../game/shaders/cast_eyes.gdshader). The [broadcast shader](../game/shaders/broadcast.gdshader) softens the final image. `pose(t)` starts from the exported transforms and samples the performance at time `t` in seconds. A clip’s frame 48 corresponds to `t = 2`. Most actions hold each pose for two frames. Esther, Steve and Gino move on every frame so the ball, hops and skateboard travel smoothly.
* For example, Flops’s book travels out toward the camera as he lifts it. Check frame 17 for clearance at the nose, then frame 32 for the peek. For Esther, check the ear and raised paw at frame 38. [check_cast.gd](../game/check_cast.gd) tests framing and loop closure. Inspect contact with other parts by eye.

## Rebuild

Check the blend for hand edits first. The build overwrites the cast blend and GLB. For timing or framing edits, start at the capture command after importing the project.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
& $blender -b --factory-startup --python-exit-code 1 -P art/cast.py
node tools/godot.mjs --headless --path game --import
node tools/godot.mjs --path game --resolution 720x720 --script res://cast_study.gd --
& $blender -b --factory-startup --python-exit-code 1 -P art/cast_reels.py
node tools/check.mjs
```

To capture just Flops and Esther, append `--only Flops Esther` after the capture command’s `--`, then append `-- Flops Esther` to the encoder command. For posters alone, use `--stills` after the capture command’s `--` and omit encoding. The capture writes posters into [studies/cast](../studies/cast) and 96 frames per actor into the ignored `studies/.frames/cast/` folder. The [encoder](../art/cast_reels.py) assembles the frames into silent H.264 loops beside the posters.

[cast.js](../tools/motion-notes/cast.js) holds the display order, descriptions and media paths. Keep IDs stable so local scores follow the right character. The capture writes Pass 2. The [Pass 1 clips and posters](../studies/cast/round-a) stay separate. Export the current review before recapturing.
