# Charlie Cat · Behind Giovanni’s

Double-click **Play Charlie Cat.cmd** on this PC. The launcher uses Godot 4.8 in `G:\apps\godot`. You can also import [game/project.godot](game/project.godot) in Godot 4.8 and press **F5**. The playable scene is [alley.tscn](game/alley.tscn).

[Watch the 16-second silent reel](studies/Lunch-break.mp4) · [See the tuning panel](studies/Tuning.png) · [Check the small window](studies/Phone.png)

## Three looks, one camera

| [1 · Saturday cel](studies/Saturday.png) | [2 · Gouache](studies/Gouache.png) | [3 · Blue hour](studies/Blue-Hour.png) |
| --- | --- | --- |
| ![Golden afternoon](studies/Saturday.png) | ![Painted afternoon](studies/Gouache.png) | ![Kitchen light](studies/Blue-Hour.png) |
| Warm fill, stepped shadows, colored outlines and soft tape | Side light, continuous shading, thin lines and dry brush | Cool rim light, stronger ink, a warm kitchen window and drifting fireflies |

**My starting point is Saturday cel.** Charlie’s yellow-green eyes and red knot stay clear against the lavender shadows. Try holding a frame as the lid comes off and switching between 1 and 2. Watch the separation between the can, the pizza and the paving. In Blue hour, check how often your eye goes to the kitchen before Charlie.

## Things to try

| Action | Pointer or touch | Keyboard |
| --- | --- | --- |
| Change look | Arrows or colored label | 1–3 or left/right |
| Change camera | Camera button | C |
| Stretch in the sun | Charlie or Lounge | S |
| See Charlie in his cardboard clubhouse | Box | B |
| Watch Ralph | Ralph | C to cycle |
| Knock over the trash can | Can or Mischief | Space |
| Adjust picture | Tune | T |
| Hold the current animation pose | Hold frame | P |
| Bypass the tape pass and lower antialiasing | Reduced effects | F |
| Restore this look’s sliders | Reset look | R |
| Hide or show controls | Open pavement | H or Tab |

The wheel adjusts zoom. Escape closes the panel, restores hidden controls or exits. Hold frame keeps the characters, shade and flecks still while you compare styles and angles. The can resets after about four seconds. The box and lounging poses are staged cuts.

[Bird’s-eye](studies/Shot1.png) · [Charlie](studies/Shot2.png) · [Ralph](studies/Shot3.png) · [Cats Only](studies/Cats-Only.png) · [One paw up](studies/Sunbath.png) · [Stretch](studies/Stretch.png) · [Pizza](studies/Raid.png)

Charlie’s dark nose, hooked tail, one paw out of the box and foreleg over his eyes came from the personal references. The red neckerchief and little fang are design choices. Everything in the game is modeled or drawn procedurally. The reference photos and videos are outside the Godot project.

## Editing

* [Giovannis.blend](art/Giovannis.blend) contains the editable meshes. The camera opens in vertex-color view. Collection 10 holds the alternate cat poses, hidden for the opening view. Reveal them in the Outliner and hide the seated Charlie while working on them. The three poses share face mesh data.
* The [GLB](game/models/Alley.glb) uses named pivots and point colors. Keep object names and export with +Y up, active vertex colors, hidden objects included, lights and cameras off. Keep all three poses in the export. Godot supplies the final lighting and shaders. Moving large props also needs a refresh of the ground contact texture.
* [Preset resources](game/looks/) set the default values. Slider edits are saved separately to `user://picture.cfg` per look. Reset a look to pick up changes to its defaults. Outline and Brush texture run from 0 to 200. The other dials run from 0 to 100.
* [Pigment](game/shaders/pigment.gdshader) controls the color ramps, world-space brush marks, contact shadows, leaf shade and kitchen light. [Ink](game/shaders/ink.gdshader) draws colored inverted hulls. [Broadcast](game/shaders/broadcast.gdshader) handles the soft horizontal filter, red bleed, glow, lift, vignette, scanlines, noise and previous-frame blend. Reduced effects skips the broadcast shader and both history updates.
* This is a silent art and motion prototype. It uses fixed camera compositions, scripted action and poses. There is no traversal or RPG simulation. Tested using Godot’s Mobile renderer on desktop Vulkan, including an 844 × 390 window. Handset performance still needs measurement.

## Rebuilding from the procedural source

Run the following PowerShell commands from this folder only if you want to regenerate the model. **Regeneration overwrites the Blender file, GLB and maps.** Save any manual changes separately first.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$godot = 'G:\apps\godot\Godot_v4.8-stable_win64_console.exe'
& $blender -b --factory-startup --python-exit-code 1 -P art\export_scene.py
& $godot --headless --path game --import
```

To refresh the review materials independently, run the following commands with the same paths. Study and check mode ignore personal slider settings. The reel uses 388 frames in `studies/.frames/`.

```powershell
& $godot --path game --resolution 1600x900 -- --study
& $godot --path game --resolution 844x390 --script res://check.gd -- --check
& $godot --path game --resolution 1280x720 -- --reel
& $blender -b --factory-startup --python-exit-code 1 -P art\reel.py
```

