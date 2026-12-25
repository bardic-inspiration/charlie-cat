# The neighborhood tour

Six places from the [design brief](../charlie-cat-design-brief.md), built as scenery prototypes in the alley's style. Charlie sits in each one. He can't walk around in them.

Double-click **Tour the Neighborhood.cmd**, or run:

```powershell
node tools/godot.mjs --path game res://neighborhood.tscn
```

## Controls

| Action | Pointer or touch | Keyboard |
|---|---|---|
| Previous or next place | ◀ ▶ | ← → |
| Mischief | The yellow button, or anywhere in the scene | Space |
| Next shot | The shot's name | C |
| Dawn, day or dusk | The time of day | E |
| Saturday Cel, Gouache or Blue Hour | | 1–3 |
| Hold the picture | | P |
| Hide or show the strip | | H |
| Zoom | Wheel | |
| Quit | | Esc |

## The places

Each has one piece of mischief that puts itself right again, and one crossing where Charlie could slip through to somewhere else. The camera moves in close for the mischief and goes back afterwards.

| Place | Whose it is | Mischief | Crossing |
|---|---|---|---|
| [Vacant lot](../studies/places/VacantLot-Wide.jpg) | Tabs, and Gino now and then | [Nudge the board](../studies/places/VacantLot-Mischief.jpg): a skateboard drops in, jumps the kicker and rolls home | A hole under the fence to the railroad tracks |
| [The mechanic's shop](../studies/places/MechanicsShop-Wide.jpg) | Ralph's parts, and Greta's pipes | [Tip the tires](../studies/places/MechanicsShop-Mischief.jpg): a tire rolls off its stack and sets off Ralph's machine | A ladder to the garage roof |
| [Backyards](../studies/places/Backyards-Wide.jpg) | Hugo, and Cass on the fence | [Steal the shorts](../studies/places/Backyards-Mischief.jpg): a pair of boxer shorts leaves the clothesline for Hugo's roof | A loose board in the fence |
| [39th Ave station](../studies/places/Subway-Wide.jpg) | Nobody yet | [Wait for the train](../studies/places/Subway-Mischief.jpg): the lamps flicker and a train rushes through | The pump hatch under the stairs |
| [The drainage ditch](../studies/places/Ditch-Wide.jpg) | Greta's public works | [Knock on the pipe](../studies/places/Ditch-Mischief.jpg): it rumbles, then gushes out a rubber duck | The bent bars of the outfall, and a plank over the stream |
| [The woods](../studies/places/Woods-Wide.jpg) | Theophilus, and Flops in the roots | [Request a record](../studies/places/Woods-Mischief.jpg): the shutters open, a record spins and two eyes look out | A mossy log over the gully |

Only the characters' things are there. Theophilus is a pair of eyes in the dark.

## How a place is made

| File | What it holds |
|---|---|
| `art/places/<place>.py` | The model, painted with the brushes in [`common.py`](../art/places/common.py) and [`build_alley.py`](../art/build_alley.py) |
| `game/places/<place>.gd` | Its title, shots, lamps and movement, on top of [`place.gd`](../game/places/place.gd) |
| `game/models/places/<Place>.glb` | The built model |
| `game/models/places/<Place>Footprints.png` | Its contact shadows |

[`neighborhood.gd`](../game/neighborhood.gd) lists the places in `STOPS` and lends each one the alley's shaders, its looks and its Charlie.

**An object's name decides how it is painted.** A name with `Ground` in it lies flat and takes contact shadows. `Leaves` sways. `Glow` lights up at dusk where its color is a warm yellow. Anything that moves starts with `Act`, or hangs from an object that does.

**Movement is a pure function of time.** `idle(time)` runs always and `act(t)` adds the mischief. Every frame starts from the resting pose, so any moment can be captured again.

## Building, capturing and checking

Rebuild one place. This overwrites its GLB and its contact shadows.

```powershell
& 'C:\Program Files\Blender Foundation\Blender 5.3\blender.exe' -b --factory-startup --python-exit-code 1 -P art\places.py -- ditch
```

A new place also needs the import settings the other GLBs have: no generated LODs and no mesh compression. Godot's defaults flatten round shapes. Copy them from `game/models/places/Ditch.glb.import`.

Add `--blend` to save an editable `art/places/Ditch.blend` as well.

Save every shot of a place, with its dawn, dusk, gouache and mischief pictures. Without `--place` it goes through all six. `--raw` reads the models straight from disk, so nothing needs importing first.

```powershell
node tools/godot.mjs --path game --resolution 1600x900 res://neighborhood.tscn -- --raw --place=ditch --shoot=C:\captures
```

[`studies/places/`](../studies/places/) keeps the wide, dusk and mischief pictures of each.

Check one place, or leave out `--place` for all of them and the controls. `node tools/check.mjs` runs this too.

```powershell
node tools/godot.mjs --path game --resolution 844x390 --script res://check_places.gd -- --check --raw --place=ditch
```

It checks that Charlie has room, that the mischief starts and ends at rest without a jump, that labels fit the strip, and that a place stays under 160,000 vertices. That limit is a guess: nobody has measured a phone yet.
