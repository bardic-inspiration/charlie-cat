# Modeling and animating Charlie

At phone size, Charlie reads as a big round head, two tufts on each cheek, a soft dark body and a hooked tail. His eyes and the little gold moon give you two bright points to follow. Watch the moon swing in a walk. The chest underneath it shifts from paw to paw while the eyes stay nearly level.

| [Seated](../studies/Charlie.png) | [Walking](../studies/Stride.png) | [Pouncing](../studies/Spring.png) |
| --- | --- | --- |
| ![Charlie’s cheeks, eyes and collar](../studies/Charlie.png) | ![Charlie carrying his weight over a paw](../studies/Stride.png) | ![Charlie reaching for the butterfly](../studies/Spring.png) |
| Check the two tips on each cheek. | Follow the shoulder over the planted pad. | Look for space between the front paws. |

## Where to make a change

Blender Python builds the shapes, pivots and rest positions. Godot composes the pose each frame. Neither game GLB contains animation clips or a skinned skeleton.

| Change | Edit | Inspect |
| --- | --- | --- |
| Face, ears, paws, collar or resting poses | [charlie.py](../art/charlie.py), run inside [build_alley.py](../art/build_alley.py) | [Charlie.blend](../art/Charlie.blend) for close work, [Giovannis.blend](../art/Giovannis.blend) for staging |
| Standing silhouette and joint centers | [rounds.py](../art/rounds.py) | [Rounds.blend](../art/Rounds.blend), collection 01 |
| A blink, ear flick, wash or stretch | [alley.gd](../game/alley.gd) and [eyes.gdshader](../game/shaders/eyes.gdshader) | [Portrait reel](../studies/Charlie.mp4) |
| Stride, jump, head aim or contact with a prop | [rounds.gd](../game/rounds.gd), [limb_rig.gd](../game/limb_rig.gd) and [cat_leap.gd](../game/cat_leap.gd) | [Rounds reel](../studies/Rounds.mp4) |
| How the surface bends | [acting.gdshaderinc](../game/shaders/acting.gdshaderinc) | The painted edge and its outline at full bend |

## Build a face that carries across poses

Start with the silhouette. In `build_alley.py`, `group()` finishes the preceding mesh and starts a named object. Use `empty=True` for a pivot. Within a group, `spin()` stacks elliptical rings defined by height, two radii and an optional pair of center offsets. `loft()` joins matching rings and caps the ends. `egg()` makes a rounded volume and `tube()` sweeps a changing radius along a path. `finish()` writes the faces, smoothing and a point color layer called `Paint`.

In `charlie.py`, follow `model_head()` from the broad forms to the small ones.

1. **Shape the mask.** Each `skull` row gives height, half-width, half-depth and the center along Blender Y. Widen the lower rings for full cheeks. Two tapering `ruffle()` strokes per side break the contour. The cowlick belongs to the same `CatMask` mesh.
2. **Fit the eyes.** `shell(x,z)` estimates the face surface between rings. `glass()` uses it to fit the convex eye patches, centered at X ±0.21 and Z 0.079. The vertex colors give Blender a readable expression. In Godot the eye shader draws the pupils, lids and highlights. If you resize the patches, match the shader’s local radii `(0.174, 0.163)` and lid arch to the geometry. Check a half-blink from the side.
3. **Choose what moves together.** The whisker pads, nose, smile and fang travel together on `CatFace`. Each ear pivots at its base. The tongue can disappear, and the charm can swing beneath the band. These parts need their own transforms.

Charlie’s black coat uses several close colors. On the mask, `shade_rows()` assigns `charcoal` (#232238) low down, `fur` (#29283f) in the middle and `twilight` (#33324d) on top. Godot lights these vertex colors and draws an outline around the silhouette. Check a dark coat against both sunlit paving and deep shade before adding detail to the mesh.

| Pose | Root → head pivot | How the face gets there |
| --- | --- | --- |
| Seated | `Charlie` → `CatHead` | `seated()` builds the head |
| In the box | `Loaf` → `BoxHead` | `off_duty()` copies the head’s children |
| In the sun | `Sunbath` → `NapHead` | The same children sit on a reclining body |
| On his feet | `Walker` → `WalkHead` | `linked_head()` in `rounds.py` gives the copies a `Walk` suffix |

The copies share mesh data during the build and have independent transforms. The exports are separate files. A face edit needs both game exports. The [neighborhood](../game/neighborhood.gd) also takes `Charlie` from the alley and supplies its own acting in `_act_charlie()`.

## Put the skeleton inside the coat

In `rounds.py`, `body` describes sections from chest to rump as **Y, half-width, half-height, center Z**. `smooth_sections()` interpolates between them. The throat, rounded legs, paws and curved tail overlap the body. `continuous_coat()` joins these volumes, remeshes at a voxel size of 0.016, smooths six times, levels the soles and paints the resulting `CatRibs` surface. This gives the light a continuous shape to travel across. The head, band and charm stay separate.

The visible leg profiles and joint centers are authored separately. `fore_chain` and `hind_chain` give **height and forward offset** from each leg marker. Blender uses +Z up and Charlie faces −Y. A local Blender point `(x, y, z)` becomes `(x, z, -y)` in Godot, with +Y up and Charlie facing +Z.

| Marker index, starting at the floor | Front | Rear |
| --- | --- | --- |
| 0 | Pad | Pad |
| 1 | Wrist | Hock |
| 2 | Elbow | Knee |
| 3 | Shoulder | Hip |

For example, `FrontLJoint0` through `FrontLJoint3` are children of `CatFrontL`. Godot adds each child’s position to the leg marker’s position and measures the three distances between neighbors. The **Charlie limbs** armature in Blender uses the same centers. The script creates it *after* exporting [Rounds.glb](../game/models/Rounds.glb), so posing the armature is useful for inspection. Change the Python chains to move the game joints.

## Animate a small gesture

In `alley.gd`, `_acting()` starts from the resting transforms, selects the visible body and layers timed gestures onto it. `beat(t, a, b, c, d)` eases from zero to one between `a` and `b`, holds through `c`, then returns to zero by `d`. Times are in seconds.

| [Lick](../studies/Lick.png) | [Wash](../studies/Rub.png) |
| --- | --- |
| ![Charlie dips his head toward his raised paw](../studies/Lick.png) | ![Charlie closes his eyes and rubs his cheek](../studies/Rub.png) |

The paw wash uses one long lift with shorter actions inside it.

```gdscript
lift = beat(bath, .201, .627, 2.274, 2.721)
var rub := beat(bath, 1.352, 1.774, 1.886, 2.242)
```

The paw is up by 0.627 seconds. Charlie dips his head for two licks, then the wrist travels to the cheek. The same `rub` value tilts the head, closes the eyes and turns an ear. To linger on the cheek, extend the hold at 1.886 and leave time for the wrist to return before the lift fades. Scrub the overlap between the paw and the cheek.

`BENDS` in `alley.gd` maps names to shader motions. For `CatReach`, the shoulder, elbow, knuckle and wrist guide a curve along the raised leg. `_dress_block()` pairs [pigment](../game/shaders/pigment.gdshader) with [ink](../game/shaders/ink.gdshader) in `posing`. Send the same controls to both passes so the outline follows the paint. Both call `gesture()` in the shared shader include.

## Animate a moving character

Follow one forepaw through a frame in `rounds.gd`.

1. **Choose a mark.** `sample()` places the walker for the current performance. `_pose()` uses distance traveled to advance the stride. On a patrol the mark is a point on the path. While steering, a planted paw keeps its alley position as Charlie turns above it.
2. **Swing and plant.** `_step()` supplies a pad offset, wrist fold and toe roll. The wrist folds early and the pad opens before contact. At a walk the front paw bears weight for 61% of the cycle. At a trot opposite front and rear paws move in pairs.
3. **Solve the leg.** `limb_rig.gd` works from the pad and moving shoulder toward the elbow. A long reach uses limited shoulder glide, then limits the pad’s reach to preserve the three link lengths. On the hind legs, `_hock()` couples the heel and knee as they fold.
4. **Bend the coat.** The solver sends joint offsets and rotations in front-left, front-right, rear-left, rear-right order. `leg_offset()` blends rotations about the measured pivots. `spine_offset()` curves the torso between chest and hips. `coat()` blends those motions into the throat and tail. The head, ears and moon follow their own timing.

### Example — separate the paws in a pounce

In [Motion Notes](../tools/motion-notes/README.md), open **On his rounds** at frame **335**. This is the [reach shown above](../studies/Spring.png), near the middle of the butterfly flight. In `cat_leap.gd`, time zero is hind-paw release. `travel()` and `rise()` move the whole character. `_back()` keys chest height, hip height, gather and bow. Each `_paw()` row gives pad height, forward reach, wrist or hock fold, toe roll and sideways reach.

```gdscript
t.key(.51*flight, [.544+.072*side, 1.07+.014*side, -.24, -.15, .032*side])
```

Here `side` is −1 or +1. The first field puts the front paws 0.144 units apart vertically before the leg solve. Adjust the 0.072 to change that gap while keeping their average height. [CatTrack](../game/cat_track.gd) interpolates each field with a cubic curve that avoids overshoot. At touchdown, `step()` subtracts root travel from the landing mark so the pad stays put while the chest sinks. Check the reach in profile and the landing at full speed.

## Carry the method to another character

Block out a recognizable resting silhouette at game size. Pick one expression and one action that show the character’s temperament. Set the contact points first, then the weight shift, then the ears, gaze and accessories. These quantities depend on the model.

| If you change… | Recheck… |
| --- | --- |
| Cheek length or head width | `_brush_cheek()` tests a tip at head-local X ±0.567 against the shoulder. The shader fades in the bend from absolute X 0.412 to 0.600. Check a tight turn. |
| Muzzle length | The head-local nose and mouth points in `_butterfly()` and `_sardine()`. Watch for a hovering fish or a butterfly inside the nose. |
| Leg length or body span | Match the leg profiles to the markers. Both `REAR_LEAD` and `spine_offset()` use the resting fore-to-hind spacing of 1.05. Review the stride, shoulder travel and shader regions at the armpits, collar and tail. |
| Two actors visible together | `_dress_block()` shares one eye material per side across Charlie’s poses. Give independent actors their own gaze and bend parameters. |

## Rebuild and review

Check the Blender files for hand edits first. The [rebuild commands](../README.md#rebuilding-from-the-procedural-source) overwrite generated files.

* **Shared geometry** — run [export_scene.py](../art/export_scene.py) for `Giovannis.blend` and [Alley.glb](../game/models/Alley.glb), [character_file.py](../art/character_file.py) on that blend for the standalone [Charlie.glb](../art/Charlie.glb) and `Charlie.blend`, then `rounds.py` for the standing assets. The standalone GLB shows only the seated pose.
* **Standing geometry only** — run `rounds.py`.
* **Timing or shaders only** — go straight to `node tools/godot.mjs --path game`.

For both game exports, preserve object names, +Y up and active vertex colors. Include hidden objects, omit lights and cameras, and keep all three resting poses in the alley export. Reimport with `node tools/godot.mjs --headless --path game --import`.

Review at 844 × 390 as well as close up. Use the [movement references](animation-references.md) to find the takeoff and landing frames. Refresh the affected stills and reels with the README capture commands.

Run `node tools/check.mjs` with a display. [Alley checks](../game/check.gd) measure support, paw drift, joint lengths and jump contacts. [Place checks](../game/check_places.gd) exercise the neighborhood. Watch the result at normal speed too. A paw can hit every mark while the eyes give away the surprise too early.
