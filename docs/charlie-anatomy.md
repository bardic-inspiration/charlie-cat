# Charlie's anatomy

How the model is built, what it was measured against, and where it departs from a real cat on purpose. The landmarks live in [anatomy.py](../art/anatomy.py). Change them there and the sculpt, the armature and the game all follow.

![Charlie from every side](../studies/Turnaround.jpg)

## Reading the evidence

Each figure below carries a tag so you can tell a measurement from a guess.

| Tag | Meaning |
| --- | --- |
| **Read** | Taken from the paper itself |
| **Summary** | Taken from a page or tool that summarizes the source |
| **Snippet** | Seen only in search results or an abstract listing |
| **Derived** | Worked out here from other figures |
| **Photo** | Observed in Charlie's reference photos and videos |

## What the photos show

Charlie is a heavy, muscular black tom. The photos stay outside the project. This is what was taken from them.

* **Head.** Broad and round with full jowls that run straight into a thick neck. The bridge of the nose is wide and flat, and the nose is dark. The eyes are pale yellow-green almonds, often half closed. The ears are wide-set with rounded tips, and dusky mauve-brown inside, not pink.
* **Whiskers.** Long and white, with a few over the eyes. There is a grey bloom on the cheeks and muzzle.
* **Body.** About 1.5 times as long as he is tall at the shoulder. The chest is deep, the legs look short for his bulk, and a pouch hangs in front of the hind legs.
* **Legs.** The forelegs are thick straight columns ending in big mitts. The haunches are strong and the hock shows as a clear angle.
* **Tail.** Medium length. It stands up with a hooked tip when he walks toward the camera and trails when he stands around.
* **Coat.** Black with a brown sheen in direct sun.
* **Habits used in the scenes.** One foreleg stretched out of the box. Rolling on his back with a foreleg over his eyes. A gold charm shaped like a crescent moon with a cat in it.

## Proportions

One model unit is about 18.5 cm, which puts his withers near 25 cm. The ratios matter more than the size.

| Measure | Real cats | Charlie | Evidence |
| --- | --- | --- | --- |
| Radius ÷ humerus | 0.97 | 1.09 | Read. [Male long bones, n = 33](https://www.medycynawet.edu.pl/images/stories/pdf/pdf2026/022026/2026027104.pdf): humerus 111.2 mm, radius 107.7 mm |
| Femur ÷ humerus | 1.07 | 1.04 | Read, same table: femur 118.5 mm |
| Tibia ÷ femur | 1.06 | 1.09 | Read, same table: tibia 125.1 mm |
| Shoulder blade ÷ humerus | 0.72 | 0.92 | Derived from [this limb data set](https://par.nsf.gov/servlets/purl/10656748) |
| Wrist to knuckle ÷ humerus | 0.33 | 0.43 | Derived, same source |
| Withers height | 27.1 ± 2.2 cm in males | About 25 cm | Summary. [Body measurements](https://www.mdpi.com/2306-7381/11/11/522) |
| Front paws to hind paws | About the withers height | 0.85 of it | Read. [Macpherson and Ye 1998](https://gwern.net/doc/cat/biology/1998-macpherson.pdf) |
| Tail ÷ body | About 0.65 | 0.62 | Summary |

**Where he departs from the numbers.** The shoulder blade and the front paw are longer than they should be. The blade is oversized so that its glide is visible through the coat at game distance. The paws are oversized because he has big mitts in the photos, and because small paws vanish under a heavy outline. The head is well over life size, as a cartoon lead's should be. The forearm runs slightly long to keep him from looking squat.

### Standing angles

| Joint | Real cats | Charlie | Evidence |
| --- | --- | --- | --- |
| Hip | About 90° | 88° | Snippet. [Laboratory posture](https://pmc.ncbi.nlm.nih.gov/articles/PMC2043500/), with the cat held in a frame |
| Stifle | About 100° | 97° | Snippet, same source |
| Hock | About 110° | 109° | Snippet, same source |
| Shoulder | Not found | 96° | Judged from photos |
| Elbow | Not found | 122° | Judged from photos |

## What makes a cat and not a tube

The previous Charlie had a trunk of nearly constant width with four hoses attached. These are the forms that fix it, in the order they matter.

1. **The shoulder girdle floats.** A cat's collarbone is [vestigial](https://gwern.net/doc/cat/biology/2019-souza.pdf), so muscle alone holds the forelegs on. The blades lie flat against a narrow rib cage and their tops stand proud of the spine. In a standing cat [about 23% of the blade's length](https://gwern.net/doc/cat/biology/1998-macpherson.pdf) rises above the tips of the spine *(Read)*. In the model each blade is its own mass on its own bone, free to slide.
2. **The trunk changes shape along its length.** A deep brisket hangs between the elbows, the ribs are widest behind them, the belly tucks up into the flank, and the haunches widen again.
3. **The hind leg is a zigzag.** Thigh forward, shin back, long foot forward. The heel stands clear behind the joint. Below it there is only tendon and bone, so the leg gets narrow from the front but stays deep from the side.
4. **The elbow is a corner.** The triceps fills the angle behind the upper arm and ends at a hard point of bone. Without that point the foreleg reads as a pipe.
5. **The neck belongs to the body.** Tomcats average [36% heavier with heads 8.9% longer](https://www.mdpi.com/2076-2615/10/4/707/htm) *(Summary)* and grow [jowls](https://cats.com/what-are-tomcat-jowls-cheeks-in-male-cats). His neck is nearly as wide as his skull, so the head sits into it.
6. **The paws are mitts.** Four short toes with raised knuckles over one broad pad. The [front paw is wider and rounder](https://www.bear-tracker.com/caninevsfeline.html) than the hind one. The front one also has a dewclaw on the inside of the wrist.
7. **Loose skin.** The [pouch](https://www.petmd.com/cat/general-health/cat-primordial-pouch) sits behind the last rib on its own bone and arrives late. A fold of skin runs from the flank to the front of the thigh.
8. **The ears are cupped.** A folded cone, open forward and slightly outward, with the small double fold on the outer edge known as Henry's pocket.

## From bones to one skin

1. [anatomy.py](../art/anatomy.py) lists every joint and lays about fifty muscle masses over them, as an anatomist's écorché would.
2. [sculpt.py](../art/sculpt.py) blends them as signed distances. Each mass has its own softness, so the belly melts into the flank but the elbow stays sharp.
3. [charlie.py](../art/charlie.py) extracts one continuous skin of about 21,600 vertices and 43,000 triangles. It paints the coat, then adds the eyes, whiskers, collar and charm.
4. The skin is bound to 45 bones. A tail of nine, four in the back, two in the neck, five in each foreleg counting the blade, and four in each hind leg do the work. The rest are for the jaw, tongue, ears, whiskers, pouch, collar and charm.

### Joint limits

The published [passive ranges](https://academy.royalcanin.com/en/veterinary/early-diagnosis-of-feline-osteoarthritis) *(Summary)* set the outer bounds for poses.

| Joint | Folded | Straight |
| --- | ---: | ---: |
| Shoulder | 32° | 165° |
| Elbow | 22° | 164° |
| Wrist | 22° | 198° |
| Hip | 33° | 165° |
| Stifle | 24° | 164° |
| Hock | 21.5° | 167.5° |

[check.gd](../game/check.gd) plays every scene and fails if an elbow or stifle folds past these limits, opens beyond 176°, or if a leg bone changes length. The other joints have no automatic limit.

## Drawing black fur

Black fur has no color of its own to shade, so the old coat swallowed every form under it. [coat.gdshaderinc](../game/shaders/coat.gdshaderinc) draws three flat values: ink violet in shadow, the coat, and a blue sheen on top. Brushed edges follow the lie of the fur. Low sun adds the rust from the photos along the rim. The eyelids use the same function, so a closed eye disappears into the face.

## Still unknown

These could not be sourced and were judged by eye: standing angles of the foreleg, how many degrees the blade swings, the spacing and slant of the eyes, the angle of the stop, and how the tail tapers.
