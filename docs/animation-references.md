# Charlie’s movement references

For the modeling workflow and worked examples of a paw wash and a pounce, see [Modeling and animating Charlie](charlie.md).

Open [Leap study](../studies/Leap-study.mp4) in [Motion Notes](../tools/motion-notes/index.html). Charlie walks into the leap on the left and runs into it on the right. Step through the slow replay with the arrow keys to see which paw touches down first.

![The same instant in the walking and running approaches to the fish counter](../studies/Leap-study.png)

## Leg proportions

[Katarzyna Gospodarek’s 2019 study of domestic cat limb proportions](https://ph.pollub.pl/index.php/acs/article/view/3196) reports each segment as a percentage of total limb length. The reference ratios below divide the two means from the skeleton images in [Table 1, printed page 95](https://bibliotekanauki.pl/articles/118241.pdf#page=7). Charlie’s ratios use the distances between adjacent joint centers in the neutral pose.

| Comparison | Skeleton images | Charlie’s rig in model units |
| --- | --- | --- |
| Forearm to upper arm | Ulna 40.84% ÷ humerus 35.75% ≈ 1.14 | 0.479 ÷ 0.425 ≈ 1.13 |
| Shin to thigh | Tibia 36.43% ÷ femur 32.90% ≈ 1.11 | 0.485 ÷ 0.437 ≈ 1.11 |

The proportions guide the long bones. Charlie keeps his large head and rounded paws. The rear paw-to-hock link is longer than the front paw-to-wrist link, which gives his hind legs room to fold under the pelvis.

The joint centers in [rounds.py](../art/rounds.py) define both the **Charlie limbs** armature in [Rounds.blend](../art/Rounds.blend) and the markers in [Rounds.glb](../game/models/Rounds.glb). Change `fore_chain` or `hind_chain` and [rebuild the model](../README.md#rebuilding-from-the-procedural-source) to update both. In Godot, [limb_rig.gd](../game/limb_rig.gd) keeps the three links in each leg at their rest lengths. The [coat shader](../game/shaders/acting.gdshaderinc) blends rotations at the joints so the wrist and hock keep their width as they bend.

## Moving under the coat

The [stride study](../studies/Stride-study.mp4) uses the same Charlie mesh on both sides. Look at the right half as the near forepaw takes his weight. The shoulder slides forward with the reaching leg and rises over the planted paw. The chest and hips turn at different points in the stride. The coat follows the curve between them, including in the ink pass. Charlie’s head, ears and cheek tufts move independently of that curve.

In [Rounds](../game/rounds.gd), each front paw stays down for 61% of a walk cycle and each hind paw for 59%. At a trot the diagonal pairs share the load for half a cycle each. The wrist folds early in the swing and the pad levels out before touchdown. The hind leg solver finds the foot angle that lets the knee and hock open together. These timings and the amount of shoulder movement are animation choices for Charlie’s proportions.

On patrol, each step has a known place along the loop. When steering, the game keeps the planted paw in alley coordinates and predicts a landing from Charlie’s speed and turn rate. The moving paw can swing wide of its partner. The walks to the saucer and garden have fixed endpoints, so Charlie can finish the last step with each paw in turn.

## Takeoff and landing

[CatLeap](../game/cat_leap.gd) measures time from hind-paw release. [CatTrack](../game/cat_track.gd) interpolates the chest, hips, wrists and paws between poses. The alley leap picks up each paw where it is when you press **J**. The butterfly pounce has a long two-paw reach. In all three jumps the chest rises first, the hind legs extend, then the paws gather under him. The front paws stop on their landing marks while the body continues forward. The hind paws arrive 121 and 145 ms after the first forepaw.

* **Gather and push.** [Zajac, Zomlefer and Levine (1981)](https://pubmed.ncbi.nlm.nih.gov/7241037/) studied maximum-height jumps. They found a variable preparation followed by a brief launch, with muscles closer to the hip activating before those farther down the leg. In Charlie’s leap, watch the front paws lift while the hind paws are still loaded.
* **Absorb the landing.** [Wu and colleagues (2019)](https://pubmed.ncbi.nlm.nih.gov/31531125/) identified the elbow and hip as major contributors to energy absorption in drop landings. Charlie’s elbows fold as the forepaws take his weight, then his pelvis settles as the hind paws come down.
* **Compare silhouettes.** [Nat Geo Animals’ slow-motion footage](https://www.youtube.com/watch?v=wX-Ny86m5qU) shows domestic cats jumping after a toy. [John Lund’s landing footage](https://www.youtube.com/watch?v=FA2Y1bYkqiM) gives a closer view of how a cat settles after contact. Compare the space between the paws and the chest at takeoff, full reach and recovery.

The studies cover different jumps from Charlie’s alley and counter leaps. The timings below are choices for the character, as are the faster version’s shoulder twist, counterbalancing tail and staggered forepaw contact. [Rounds](../game/rounds.gd) blends between these settings using the speed at the start of the leap.

| Animation setting | Walking approach | Running approach |
| --- | ---: | ---: |
| Approach speed in game units per second | 1.516 | 3.470 |
| Alley preparation | 346 ms | 170 ms |
| Alley flight | 546 ms | 618 ms |
| Unobstructed alley travel including braking | 1.376 units | 3.106 units |
| Fresh fish preparation | 570 ms | 195 ms |
| Fresh fish flight | 801 ms | 672 ms |

## Frames to review

The [capture script](../game/leap_study.gd) synchronizes the two takeoffs. Frame numbers start at zero and run at 48 fps. The slow replay advances the animation clock at 40% speed.

| Leap study frames | What to watch |
| --- | --- |
| 0–119 · Alley | Around F62 the hind paws release. Compare the walking landing near F88 with the longer running leap near F92. |
| 120–287 · Fresh fish | Both versions launch near F203. The running Charlie reaches the counter first, near F235. The walking Charlie follows near F242. |
| 288–503 · Fresh fish at 0.4× | Inspect the hocks around F373 and the two landings around F453 and F469. Look for a steady paw shape and continuous knee and elbow bends. |

## Walk and expression

* In [Care Animal Clinic’s walk at 0:20](https://www.youtube.com/watch?v=K0rJoGVY2rQ&t=20s), follow one side of the cat and compare the departing front paw with the arriving rear paw. In [SloMo Ref’s outdoor footage at 4:14](https://www.youtube.com/watch?v=HZB8OlmaNcc&t=254s), watch diagonal footfalls and the delay between the pelvis and tail changing direction.
* [Humphrey and colleagues (2020)](https://www.nature.com/articles/s41598-020-73426-0) studied eye narrowing and half-blinks during cat–human interactions. Compare the gradual eyelid closure in Milk run and Fresh fish at F233 and F576 of the [24 fps Rounds reel](../studies/Rounds.mp4).
