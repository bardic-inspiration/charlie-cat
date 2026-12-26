# How cats move, and how Charlie does

The findings behind the walk, trot, leaps and quieter acting, with the sources and the places where the animation departs from them. [cat_gait.gd](../game/cat_gait.gd) and [cat_leap.gd](../game/cat_leap.gd) refer back to this page. Body proportions are in [Charlie's anatomy](charlie-anatomy.md).

Tags: **Read** means the paper itself, **Abstract** its published abstract, **Snippet** a search extract, **Derived** a figure worked out here. Anything marked **Choice** is animation, not biology.

## Walking

![One stride of the walk in twelve frames](../studies/Walk-sheet.jpg)

| What a cat does | Evidence | In the game |
| --- | --- | --- |
| Paws land hind, front, hind, front, one side at a time. The front paw lands about 25% of a stride after the hind paw on its side | Read. [Gait patterns](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0101758), [speed and coordination](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0003808) | 26% |
| Two or three paws are always down | Snippet. [Support patterns](https://pmc.ncbi.nlm.nih.gov/articles/PMC2853277/) | Same |
| The hind paw lands on or just ahead of the front paw's print, 6.8 ± 7.3% of a stride ahead | Read. [Gálvez-López and colleagues](https://gwern.net/doc/cat/psychology/2011-galvezlopez.pdf) | In the print. [check.gd](../game/check.gd) enforces it on a straight walk |
| Front paws stay down 61–62% of the stride, hind paws 58%, at 0.64 m/s | Read. [Pressure-walkway study](https://www.frontiersin.org/journals/veterinary-science/articles/10.3389/fvets.2026.1816089/full) | 63% and 60% |
| The tracks are narrow, 2.5–3.5 cm wide | Read, same study | Paws step in under him, almost single file |
| Front legs carry more: about 1.3 times the hind peak force | Abstract. [Peak forces](https://doi.org/10.1177/1098612X14551588) | The chest dips and the blades work harder than the hips |

At his size Charlie walks at about 0.28 m/s with a 28 cm stride. The [published fit](https://gwern.net/doc/cat/psychology/2011-galvezlopez.pdf) gives a real cat a 34 cm stride at that speed, so his steps are shorter and quicker. That suits short legs and reads better on screen *(Choice)*.

### What the body does

* **The hips rise and fall 1 to 2 cm** as he vaults over each straight leg *(Read, [Halbertsma 1983](https://repository.tudelft.nl/file/File_ccd28bb0-3eaa-4fed-b37d-98d758c1aa56))*.
* **The shoulder blades glide.** Each turns about a point near its top. It is highest in the middle of a stance and lowest in the middle of a swing *(Abstract, [scapular motion](https://doi.org/10.1111/j.1460-9568.1996.tb01210.x))*. This is the clearest sign of a cat walking and the old Charlie had none of it.
* **The spine stays quiet.** The lower back moves little in a walk or trot and a lot in a gallop *(Abstract, [lumbar movement](https://doi.org/10.1002/jmor.1051650106))*. Sideways, each joint has under 5° to give, measured at rest *(Abstract, [spinal flexibility](https://doi.org/10.1007/s002210050348))*.
* **The head is nearly level.** It bobs about 1.5 cm and pitches about 3° twice a stride, highest late in each front swing, and is held 10–30° nose-down *(Read, [head motion in walking cats](https://pmc.ncbi.nlm.nih.gov/articles/PMC4986613/))*.

### What the legs do

* **Front.** The wrist folds early, about 53° past straight, to clear the ground. The elbow folds from 113° to 78°, then the leg opens and the pads come down softly from just above *(Read, [forelimb kinematics](https://pmc.ncbi.nlm.nih.gov/articles/PMC11275737/))*.
* **Hind.** The knee works between 104° and 144° and the hock between 104° and 133° *(Read, [hindlimb kinematics](https://pmc.ncbi.nlm.nih.gov/articles/PMC6078300/), one representative cat)*. The knee folds first and the hock follows *(Derived)*. The two are linked in the solver because the calf muscle crosses both.
* **Both.** The heel peels up before the toes leave. The toes push last.

## Trotting

![One stride of the trot in twelve frames](../studies/Trot-sheet.jpg)

Diagonal pairs move together. Cats usually change from a walk to a trot near 1 m/s. A slow trot has no moment with all four paws off the ground *(Derived)*, so Charlie's has none. The body now sinks into each pair of legs where the walk rose over them. The tail trails and the front paws leave early, to get out of the way of the hind ones.

He trots at about 0.64 m/s, which a real cat would walk *(Choice)*. The alley is small.

## Leaping

![A leap from a run, from gather to standing](../studies/Leap-sheet.jpg)

| Phase | What a cat does | Evidence |
| --- | --- | --- |
| Gather | Preparation varies from jump to jump | Abstract. [Zajac and colleagues](https://doi.org/10.1242/jeb.91.1.73) |
| Push | About 150 ms and much the same every time. Muscles nearer the hip act first | Abstract, same study |
| Pitch | The trunk rocks back over the haunches. The front paws stay down until just before the heels rise | Abstract. [Jump mechanics](https://doi.org/10.1152/jn.1985.53.4.979) |
| Reach | Triceps switch on about 73 ms before the front paws touch | Abstract. [Landing muscles](https://doi.org/10.1007/bf00238582) |
| Absorb | Front paws land first with the legs at about 52°. The elbow gives 68°, the wrist 50°. Hind paws follow 60 ms later from a 1 m drop | Read. [Wu and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC6721424/) |

| Charlie's timing | Alley, walk | Alley, run | Fish, walk | Fish, run | Butterfly |
| --- | ---: | ---: | ---: | ---: | ---: |
| First dip to lift-off | 460 ms | 330 ms | 560 ms | 360 ms | 400 ms |
| Push | 210 ms | 190 ms | 230 ms | 200 ms | 190 ms |
| Lift-off to first paw down | 420 ms | 500 ms | 560 ms | 520 ms | 460 ms |
| Distance in game units | 2.15 | 3.52 | 2.35 | 2.95 | 2.33 |
| Highest point | 0.49 | 0.72 | 1.18 | 1.19 | 0.55 |

The push is longer than a real one, and the hind paws land 125 ms after the front ones, not 60. Both give the eye time to see the haunches load and the back round *(Choice)*. The run-up, the gather and the braking step are solved together, so he never slides. A paw caught in mid-step when you press **J** finishes that step first.

## Stalking and the wiggle

In a crouched walk the hips drop from 23 to 16 cm, the trunk stays level, the head lines up with the back, and the knees and hocks bend 41–45° more *(Abstract, [crouched walking](https://doi.org/10.1152/jn.1996.76.4.2316))*. The blades stand above the spine because there is nowhere else for them to go. Nobody seems to have [studied the wiggle](https://www.livescience.com/64950-why-cats-wiggle-butts-before-pouncing.html) *(Snippet)*. Charlie's quickens as it builds *(Choice)*.

## Turning

This part is original to the game and has no source. The shoulders and hips each follow the same path, so on a curve the front of him has already turned while the back is still arriving. Prints are placed under the end of the body they belong to. When you send him back the way he came, he looks first and steps round, and his body waits if his feet fall behind.

## Small things

| Behavior | Evidence | In the game |
| --- | --- | --- |
| Lids drop about ten times faster than they rise | Abstract. [Blink dynamics](https://doi.org/10.1152/jn.1995.74.1.226) | Same. He blinks more often than a real cat, so he looks awake *(Choice)* |
| A slow blink is a few half blinks, then closed for over half a second | Read. [Humphrey and colleagues](https://pmc.ncbi.nlm.nih.gov/articles/PMC7536207/) | Two half blinks, then shut for 0.6 s |
| Ears turn against the head to keep their bearing | Abstract. [Ear movement](https://doi.org/10.1152/jn.90977.2008) | Same |
| A sleeping cat takes about 21 breaths a minute, a resting one slightly more | Abstract. [Resting rates](https://doi.org/10.1177/1098612x13508940) | 21 |
| Lapping at 3.5 ± 0.4 a second | Read. [Reis and colleagues 2010](https://pdodds.w3.uvm.edu/files/papers/others/2010/reis2010a.pdf) | 3.5 |
| Licking at 1.4 a second | Read. [Grooming study](https://hu.gatech.edu/wp-content/uploads/2019/02/Hu18-cats.pdf) | 1.6 |
| Tail held straight up with a curled tip is a greeting | Abstract. [Tail signals](https://doi.org/10.1016/j.tvjl.2024.106256) | His standing and strolling tail |
| The tail counters the hips when balance is threatened | Abstract. [Beam walking](https://doi.org/10.1016/s0166-4328%2897%2900101-0) | It swings against the shoulders in a running leap |

## Still unknown

No reliable figures turned up for these, so they are judged by eye: how far the hips and shoulders turn against each other, how much the back bends in a gallop, take-off angle and speed, leg positions in the air, the tail during a stalk, and how a cat sits down or turns on the spot.

## Keeping it honest

[check.gd](../game/check.gd) measures the solved skeleton, not the intended pose. It fails if a planted paw slides, a leg misses its mark, a bone changes length or snaps between frames, the hind paw misses the front print, or a steered walk stutters. Run one part with `--only=`, for example `--only=walk,leaps`. The parts are `desk`, `rounds`, `walk`, `patrol`, `acting` and `leaps`.
