# Character review, December 2026

What was wrong with Charlie's first game model and animation, what changed, and what is still open. The research behind it is in [Charlie's anatomy](charlie-anatomy.md) and [How cats move](feline-motion.md).

![The previous Charlie above, the new one below](../studies/Before-After.jpg)

[Watch both walks, turns, trots and pounces side by side](../studies/Stride-study.mp4)

## What already worked

The alley, the palette and the Saturday-morning look. The moon collar and the single fang. Paws locked to their prints, and hind paws landing in the front ones. Any moment of a scene could be sampled on its own, which makes review easy. All of that stays.

## The model

| Before | Now |
| --- | --- |
| A trunk of nearly constant width | A deep brisket, wide ribs, a tucked flank and broad haunches |
| No shoulders. The forelegs were attached to a tube | Shoulder blades that slide under the coat and rise past the spine |
| Smooth hose legs. The joints bent, but nothing marked an elbow or a heel | A hard elbow, a folded stifle, and a heel that stands clear of the tendon |
| Shoes for paws | Mitts with four toes, raised knuckles and a dewclaw |
| A head wider than the body, sitting on top of it | A tomcat's neck running into broad jowls |
| Bright pink ears | Dusky mauve, as in the photos |
| A coat so dark it hid the form | Ink violet, coat and a blue sheen, brushed along the fur |
| Four separate Charlies, for walking, sitting, the box and the sun | One Charlie, one skin and one skeleton everywhere |

The walking model was built from swept tubes and ovals. The new one is sculpted as an écorché, muscle by muscle, and skinned in one piece.

## The animation

| Before | Now |
| --- | --- |
| The torso traveled like a box on wheels | Hips and chest rise, roll and turn against each other, and the blades glide |
| Front paws knotted up in the swing, then stubbed forward | The wrist folds early, opens, and sets the pads down |
| The leap was a flying sausage with dangling hind legs | Gather, push through straight hind legs, reach, tuck, then absorb with the elbows |
| Barely any windup and no weight on landing | The haunches load first. On landing the chest drops between the blades, then the hips arrive |
| The body stayed nearly straight through a turn | He looks, the shoulders follow the path, and the hips come round last |
| Seated, box and sunbathing Charlies were fixed poses with moving parts | The same acting body as the walk. He sits, washes, swats and rolls over |

## Found and fixed along the way

* **The first turn-around looked fine but slid.** Paws drifted up to 0.18 units on tight patrol turns. The body now waits for its feet.
* **Jumps snapped if a paw was in the air when you pressed J.** The jump now takes over the angle of each wrist and hock.
* **A dark nick opened behind the elbow in a deep crouch.** The skin changed bones too abruptly there, and a back that could not compress folded the belly in two. The weights now fade out and the trunk gives a little.
* **The first swat hid behind his own head.** He now uses the near foreleg and holds his head back, so you see it land.
* **Closed eyes turned solid black.** The brow's own shadow fell on the lids.

Each of the motion faults now has a check in [check.gd](../game/check.gd).

## Still open

* **The run is a trot.** There is no gallop. The spine has the range for one, but the alley is short for it.
* **He cuts between standing, sitting and lying.** There are no transitions yet for sitting down, getting up or climbing into the box. No good reference turned up for how a cat sits.
* **Deep gathers still crease a little** behind the elbow for a frame or two.
* **The charm swings on a sine wave,** not on physics, so it cannot react to a sudden stop.
* **Handset speed has not been measured.** The new model has about 43,000 triangles.
