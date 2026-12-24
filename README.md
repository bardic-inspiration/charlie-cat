# Charlie Cat · Behind Giovanni’s

Double-click **Play Charlie Cat.cmd** on this PC. The launcher uses Godot 4.8 in `G:\apps\godot`. You can also import [game/project.godot](game/project.godot) in Godot 4.8 and press **F5**. The playable scene is [alley.tscn](game/alley.tscn).

[Watch Charlie’s 22-second reel](studies/Charlie.mp4) · [See the tuning panel](studies/Tuning.png) · [Check the small window](studies/Phone.png)

## Saturday Cel · Charlie’s second pass

Press **V** for a portrait and **T** for the picture controls. Move **Dawn to dusk** from the morning light on the left through daylight in the middle to the glow from Giovanni’s kitchen on the right. Hold a pose with **P** to inspect the lighting across the same expression.

| [Dawn](studies/Dawn.png) | [Day](studies/Charlie.png) | [Dusk](studies/Dusk.png) |
| --- | --- | --- |
| ![Morning portrait](studies/Dawn.png) | ![Daylight portrait](studies/Charlie.png) | ![Charlie at dusk](studies/Dusk.png) |

Watch for the [sideways glance](studies/Glance.png) before he moves his head, the [slow blink](studies/Blink.png) and the [little swat](studies/Tap.png) that topples the can. Tap his moon to see him [lick his paw](studies/Lick.png) and [wash his cheek](studies/Rub.png).

Charlie’s dark nose, hooked tail, one paw out of the box and foreleg over his eyes came from the personal references. The gold charm has a tiny cat sitting in the crescent. The slim midnight-blue collar and single peeking fang are stylized details. The photos and videos stay outside the Godot project.

## Things to try

| Action | Pointer or touch | Keyboard |
| --- | --- | --- |
| Jump to portrait or return to the alley | Cycle to Portrait or Alley | V |
| Wash face | Gold moon on Charlie’s collar | G |
| Stretch in the sun | Charlie or Lounge | S |
| Peek into Charlie’s cardboard clubhouse | Box | B |
| Watch Ralph | Ralph | C to cycle |
| Knock over the trash can | Can or Mischief | Space |
| Change camera | Camera button | C |
| Change look | Arrows or colored label | 1–3 or left/right |
| Adjust picture | Tune | T |
| Hold the current animation pose | Hold frame | P |
| Bypass the tape pass and lower antialiasing | Reduced effects | F |
| Restore this look’s sliders | Reset look | R |
| Hide or show controls | Open pavement | H or Tab |

The wheel adjusts zoom. Escape closes the panel, restores hidden controls or exits. Hold frame keeps the characters, shade and flecks still while you compare styles and angles. The can resets after about four seconds. The box and lounging poses are staged cuts.

[Bird’s-eye](studies/Shot1.png) · [Charlie](studies/Shot2.png) · [Ralph](studies/Shot3.png) · [Cats Only](studies/Cats-Only.png) · [One paw up](studies/Sunbath.png) · [Stretch](studies/Stretch.png) · [Pizza](studies/Raid.png)

## Comparing the alley lighting

| [1 · Saturday Cel](studies/Saturday.png) | [2 · Gouache](studies/Gouache.png) | [3 · Blue Hour](studies/Blue-Hour.png) |
| --- | --- | --- |
| ![Golden afternoon](studies/Saturday.png) | ![Painted afternoon](studies/Gouache.png) | ![Kitchen light](studies/Blue-Hour.png) |
| Warm fill, stepped shadows, colored outlines and soft tape | Side light, continuous shading, thin lines and dry brush | Cool rim light, stronger ink, a warm kitchen window and drifting fireflies |

Saturday Cel is the default. The [first pass](pass-one/README.md) preserves the original character and alley.

## Editing

* [Charlie.blend](art/Charlie.blend) isolates Charlie for modeling. [Charlie.glb](art/Charlie.glb) is the static seated pose with vertex colors. Changes to these standalone copies do not automatically propagate to the alley. Edit [charlie.py](art/charlie.py) to regenerate both files and the game model together.
* [Giovannis.blend](art/Giovannis.blend) contains the editable meshes. Collection 10 holds the alternate poses in both Blender files. Reveal them in the Outliner and hide the seated Charlie while working on them. The three poses share face mesh data.
* [Alley.glb](game/models/Alley.glb) uses named pivots and point colors. Keep object names and export with +Y up, active vertex colors, hidden objects included, lights and cameras off. Keep all three poses in the export. Godot supplies the final lighting and shaders. Moving large props also needs a refresh of the ground contact texture.
* [alley.gd](game/alley.gd) times the poses, gaze, ears and pendant. [Eyes](game/shaders/eyes.gdshader) handles the pupil, glints and eyelids. [Acting](game/shaders/acting.gdshaderinc) bends the paws and tail in both the ink and color passes.
* [Preset resources](game/looks/) set the default values. Slider edits are saved separately to `user://picture.cfg` per look. Reset a look to pick up changes to its defaults. Dawn to dusk uses the resource field `evening` from −1 to 1. Outline and Brush texture display 0 to 200. The remaining dials display 0 to 100.
* [Pigment](game/shaders/pigment.gdshader) controls the color ramps, world-space brush marks, contact shadows, leaf shade and kitchen light. [Ink](game/shaders/ink.gdshader) draws colored inverted hulls. [Broadcast](game/shaders/broadcast.gdshader) handles the tape effects. Reduced effects skips the broadcast shader and both history updates.
* This silent art and motion prototype uses fixed camera compositions, scripted action and poses. There is no traversal or RPG simulation. Tested using Godot’s Mobile renderer on desktop Vulkan, including an 844 × 390 window. Handset performance still needs measurement.

## Rebuilding from the procedural source

Run the following PowerShell commands from this folder only if you want to regenerate the model. **Regeneration overwrites the Blender files, GLBs and maps.** Save any manual changes separately first.

```powershell
$blender = 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe'
$godot = 'G:\apps\godot\Godot_v4.8-stable_win64_console.exe'
& $blender -b --factory-startup --python-exit-code 1 -P art\export_scene.py
& $blender -b --factory-startup art\Giovannis.blend --python-exit-code 1 -P art\character_file.py
& $godot --headless --path game --import
```

To refresh the review materials independently, run the following commands with the same paths. Study and check mode ignore personal slider settings. The reel uses 518 frames in `studies/.frames/`.

```powershell
& $godot --path game --resolution 1600x900 -- --study
& $godot --path game --resolution 1280x720 -- --study --motion
& $godot --path game --resolution 844x390 --script res://check.gd -- --check
& $godot --path game --resolution 1280x720 -- --reel
& $blender -b --factory-startup --python-exit-code 1 -P art\reel.py
```
