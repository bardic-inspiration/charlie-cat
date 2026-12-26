# Charlie’s movement references

This page is a guide to the study reels and footage. The research is in [How cats move, and how Charlie does](feline-motion.md) and [Charlie's anatomy](charlie-anatomy.md). The [character review](character-review.md) lists what changed.

Open [Leap study](../studies/Leap-study.mp4) in [Motion Notes](../tools/motion-notes/index.html). Charlie walks into the leap on the left and runs into it on the right. Step through the slow replay with the arrow keys to see which paw touches down first.

![The same instant in the walking and running approaches to the fish counter](../studies/Leap-study.png)

## Takeoff and landing

* **Gather and push.** [Zajac, Zomlefer and Levine (1981)](https://pubmed.ncbi.nlm.nih.gov/7241037/) studied maximum-height jumps. They found a variable preparation followed by a brief launch, with muscles closer to the hip activating before those farther down the leg. In Charlie’s leap, watch the front paws lift while the hind paws are still loaded.
* **Absorb the landing.** [Wu and colleagues (2019)](https://pubmed.ncbi.nlm.nih.gov/31531125/) identified the elbow and hip as major contributors to energy absorption in drop landings. Charlie’s elbows fold as the forepaws take his weight, then his pelvis settles as the hind paws come down.
* **Compare silhouettes.** [Nat Geo Animals’ slow-motion footage](https://www.youtube.com/watch?v=wX-Ny86m5qU) shows domestic cats jumping after a toy. [John Lund’s landing footage](https://www.youtube.com/watch?v=FA2Y1bYkqiM) gives a closer view of how a cat settles after contact. Compare the space between the paws and the chest at takeoff, full reach and recovery.

The studies cover different jumps from Charlie’s alley and counter leaps. His [timings](feline-motion.md#leaping) are choices for the character, as are the faster version’s shoulder twist, counterbalancing tail and staggered forepaw contact. [cat_leap.gd](../game/cat_leap.gd) blends between a hop and a bound using his speed at the start of the leap.

## Frames to review

The [capture script](../game/leap_study.gd) synchronizes the two takeoffs. Frame numbers start at zero and run at 48 fps. The slow replay advances the animation clock at 40% speed.

| Leap study frames | What to watch |
| --- | --- |
| 0–119 · Alley | Around F62 the hind paws release. The front paws land near F82 from a walk and F86 from a run. The hind paws follow six frames later. |
| 120–287 · Fresh fish | Both versions launch near F203. The running Charlie’s front paws reach the counter near F228, the walking one’s near F230. |
| 288–503 · Fresh fish at 0.4× | Inspect the straight hind legs around F373 and the two landings around F435 and F440. Look for the haunches loading, the back rounding in the air and the chest dropping between the shoulder blades. |

## Walk and expression

* In [Care Animal Clinic’s walk at 0:20](https://www.youtube.com/watch?v=K0rJoGVY2rQ&t=20s), follow one side of the cat and compare the departing front paw with the arriving rear paw. In [SloMo Ref’s outdoor footage at 4:14](https://www.youtube.com/watch?v=HZB8OlmaNcc&t=254s), watch diagonal footfalls and the delay between the pelvis and tail changing direction.
* [Humphrey and colleagues (2020)](https://www.nature.com/articles/s41598-020-73426-0) studied eye narrowing and half-blinks during cat–human interactions. Compare the gradual eyelid closure in Milk run and Fresh fish at F233 and F576 of the [24 fps Rounds reel](../studies/Rounds.mp4).
