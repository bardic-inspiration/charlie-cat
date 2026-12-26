"""Charlie's landmarks and muscle masses. See docs/charlie-anatomy.md.

One table of joints feeds the sculpt, the armature and the game. Everything is
(x, f, h): sideways, forward from the middle of the body, height. One unit is
about 18.5 cm, which puts his withers at 25 cm.
"""
import numpy as np
from sculpt import Clay, Frame, rot

# --- skeleton ------------------------------------------------------------
# Left side joints. The right side is mirrored.
FORE = dict(blade=(.120, .415, 1.310), shoulder=(.215, .655, 1.015), elbow=(.232, .352, .715),
            carpus=(.196, .452, .262), knuckle=(.196, .492, .085), toe=(.196, .640, .035))
HIND = dict(hip=(.165, -.610, 1.105), stifle=(.225, -.375, .735), hock=(.205, -.745, .425),
            knuckle=(.205, -.618, .085), toe=(.205, -.470, .035))
# Pelvis to skull. The lumbar spine has the most joints because it bends most.
SPINE = [('Pelvis', (-.66, 1.195)), ('Lumbar1', (-.42, 1.215)), ('Lumbar2', (-.17, 1.210)),
         ('Thorax1', (.08, 1.190)), ('Chest', (.33, 1.165)), ('Neck1', (.58, 1.165)),
         ('Neck2', (.70, 1.255)), ('Head', (.80, 1.365))]
TAIL = [(-.84 - .163 * i, 1.165 - .012 * i) for i in range(10)]
HEAD = Frame((0., .985, 1.455), rot(-.02))
EAR = (.262, -.035, .235)          # in head space
EAR_FRAME = Frame(HEAD.p(EAR), HEAD.b @ rot(-.08, .38, .30))
EYE = (.188, .297, .042)           # center of the visible eye, in head space
EYE_SIZE = (.140, .127)
NOSE = (0., .468, -.058)
MOUTH = (0., .405, -.150)
JAW = (0., .10, -.150)


def flesh(clay, part=''):
    """Lay the muscles on in the order a dissection would take them off."""
    torso(clay)
    forelimb(clay)
    hindlimb(clay)
    tail(clay)
    skull(clay)
    return clay


def torso(c):
    # f, half width, back line, belly line, height of the widest rib. The
    # brisket hangs between the elbows. The belly tucks up into the flank.
    c.barrel([(-.925, .055, 1.175, 1.050, 1.11), (-.870, .135, 1.235, .950, 1.10),
              (-.760, .212, 1.300, .850, 1.08), (-.620, .250, 1.338, .775, 1.06),
              (-.460, .270, 1.348, .715, 1.03), (-.290, .290, 1.334, .660, .985),
              (-.110, .318, 1.314, .622, .950), (.080, .338, 1.304, .598, .935),
              (.260, .335, 1.312, .588, .935), (.420, .310, 1.326, .604, .945),
              (.560, .272, 1.322, .650, .955), (.680, .222, 1.290, .730, .970),
              (.780, .140, 1.210, .835, .995), (.825, .060, 1.12, .925, 1.01)], k=0., upper=2.2, lower=2.3)
    # Long back muscles either side of the spine, leaving a shallow furrow.
    c.muscle([(.075, -.60, 1.262, .085, .060), (.085, -.35, 1.268, .092, .062), (.080, .0, 1.246, .085, .055),
              (.070, .30, 1.258, .075, .050)], k=.07, flat=(.35, 0, 1))
    # Pectorals and the breastbone keel, the front of a heavy tom.
    c.muscle([(.030, .800, 1.00, .085), (.052, .755, .850, .108), (.066, .610, .725, .100), (.060, .40, .680, .080)], k=.09)
    c.mass((0, .745, .915), (.185, .120, .215), k=.10, basis=rot(-.32))
    # Primordial pouch. It sits behind the last rib and swings on its own bone.
    c.muscle([(.0, .06, .690, .110, .075), (.0, -.130, .652, .165, .090), (.0, -.310, .672, .160, .090),
              (.0, -.450, .755, .120, .080)], k=.13, flat=(0, 0, 1))
    # Fold of skin from the flank to the front of the thigh.
    c.muscle([(.225, -.190, .840, .075, .034), (.232, -.290, .785, .090, .036), (.232, -.375, .745, .075, .036)], k=.10, flat=(1, 0, 0))
    # Neck: nape crest, side straps and throat. A tom's neck is as wide as
    # his skull, so the head sits into it and not on top of it.
    c.muscle([(0., .40, 1.190, .190, .150), (0., .56, 1.215, .215, .185), (0., .690, 1.290, .232, .205),
              (0., .800, 1.385, .245, .215), (0., .880, 1.445, .240, .215)], k=.09, flat=(0, .55, -.8))
    c.muscle([(.110, .690, 1.010, .105), (.125, .755, 1.130, .112), (.135, .830, 1.260, .118), (.140, .895, 1.350, .110)], k=.08)
    c.muscle([(0., .780, 1.020, .130), (0., .855, 1.150, .135), (0., .930, 1.260, .130)], k=.08)


def forelimb(body):
    c = body.like()
    f = {k: np.array(v) for k, v in FORE.items()}
    # Shoulder blade: a slab lying on the ribs with a spine down the middle.
    out = (1, .10, .28)
    c.muscle([(.095, .395, 1.300, .080, .040), (.170, .440, 1.215, .125, .058), (.232, .530, 1.085, .125, .072),
              (.255, .610, .985, .100, .080)], k=0., flat=out)
    c.muscle([(.150, .392, 1.288, .030), (.232, .468, 1.170, .032), (.278, .580, 1.030, .044)], k=.07)
    # Point of the shoulder and the deltoid cap.
    c.muscle([(.240, .660, 1.010, .095, .080), (.272, .612, .930, .100, .076), (.282, .520, .840, .086, .066)], k=.06, flat=(1, .3, 0))
    # Triceps: the big wedge filling the angle behind the humerus.
    c.muscle([(.215, .330, 1.110, .108, .056), (.258, .345, .990, .128, .076), (.276, .340, .870, .114, .078),
              (.262, .302, .765, .072, .062), (.248, .284, .725, .044, .044)], k=.06, flat=(1, 0, .12))
    c.muscle([(.260, .520, .880, .095, .078), (.264, .440, .790, .090, .076), (.248, .392, .715, .086, .078)], k=.06, flat=(1, 0, 0))
    # Olecranon. A hard point behind the joint keeps the elbow readable.
    c.muscle([(.242, .272, .765, .032), (.242, .286, .705, .044), (.238, .330, .655, .060)], k=.035)
    # Forearm: extensor belly high and outside, then a straight tapering shaft.
    c.muscle([(.240, .372, .720, .100, .096), (.236, .388, .630, .108, .098), (.222, .412, .500, .094, .088),
              (.208, .436, .370, .080, .080), (.200, .450, .270, .078, .082), (.196, .462, .190, .080, .088)], k=.040, flat=(1, 0, 0))
    c.muscle([(.262, .402, .690, .048), (.262, .430, .600, .060), (.240, .446, .480, .044), (.214, .466, .340, .026)], k=.06)
    c.muscle([(.230, .312, .660, .052), (.220, .336, .560, .050), (.206, .370, .420, .034), (.198, .394, .310, .026)], k=.06)
    # Carpus with the stopper pad behind the wrist.
    c.mass((.197, .452, .250), (.079, .080, .070), k=.045, power=2.4)
    c.mass((.200, .366, .282), (.028, .028, .036), k=.045)
    paw(c, f['knuckle'], front=True)
    # A narrow seam keeps the arm from melting into the brisket.
    body.join(c, .070)


def paw(c, at, front):
    """A mitt: high instep, four short toes with raised knuckles, a broad pad."""
    x, y, _ = at
    clay = c.like()
    w = 1. if front else .88
    L = 1. if front else 1.06
    top = (.196, .455, .200) if front else (.205, -.668, .200)
    # Instep. Its top line runs from the wrist straight into the knuckles.
    clay.muscle([(top[0], top[1], top[2], .082 * w, .080), (x, y + .005, .128, .108 * w, .074), (x, y + .070, .092, .112 * w, .060)],
                k=0., flat=(0, .55, .83))
    for dx, reach, up in [(-.086, .078, .0), (-.031, .116, .006), (.031, .118, .006), (.086, .082, .0)]:
        dx *= w
        reach *= L
        splay = dx * .16
        clay.muscle([(x + dx * .80, y + .000, .104, .050), (x + dx, y + reach * .50, .101 + up, .056),
                     (x + dx + splay, y + reach * .95, .070 + up, .0555), (x + dx + splay, y + reach * 1.10, .052, .049)], k=.020, steps=4)
    clay.mass((x, y - .002, .062), (.104 * w, .074, .058), k=.040, power=2.3)
    clay.muscle([(top[0], top[1] - .010, top[2] - .02, .070 * w, .062), (x, y - .030, .105, .078 * w, .058), (x, y - .014, .055, .080 * w, .050)], k=.045, flat=(0, 1, 0))
    if front:
        # Dewclaw: inside of the wrist, clear of the ground.
        clay.muscle([(x - .078, y - .020, .186, .028), (x - .100, y + .010, .154, .029), (x - .100, y + .030, .132, .022)], k=.020)
    clay.floor(0.004, .018)
    c.join(clay, .035)


def hindlimb(body):
    c = body.like()
    # Gluteals from the hip crest over the great trochanter.
    c.muscle([(.110, -.430, 1.262, .095, .066), (.176, -.520, 1.225, .128, .086), (.234, -.625, 1.120, .135, .090),
              (.256, -.650, 1.020, .125, .092)], k=0., flat=(1, 0, .55))
    # Quadriceps: the front edge of the thigh, down to the kneecap.
    c.muscle([(.220, -.530, 1.080, .115, .088), (.256, -.462, .960, .122, .100), (.262, -.405, .845, .104, .094),
              (.250, -.362, .755, .070, .072), (.242, -.360, .705, .052, .060)], k=.07, flat=(1, 0, 0))
    # Biceps femoris: a broad fan that makes the flat side of the ham.
    c.muscle([(.200, -.800, 1.120, .108, .080), (.258, -.735, .995, .152, .092), (.278, -.625, .880, .155, .088),
              (.272, -.520, .770, .115, .076), (.254, -.478, .690, .080, .060)], k=.07, flat=(1, 0, .1))
    # Hamstring edge from the seat bone to the back of the shin.
    c.muscle([(.140, -.872, 1.095, .080, .078), (.182, -.865, .985, .092, .088), (.212, -.795, .840, .090, .082),
              (.222, -.702, .705, .072, .066), (.216, -.672, .610, .050, .050)], k=.07, flat=(1, 0, 0))
    c.muscle([(.090, -.640, .960, .130, .070), (.130, -.560, .840, .115, .064), (.170, -.480, .730, .075, .055)], k=.08, flat=(1, 0, 0))
    # Shin: a blade of bone in front, calf behind, then only tendon.
    c.muscle([(.238, -.400, .720, .074), (.232, -.470, .640, .074), (.220, -.580, .545, .063), (.209, -.690, .455, .058),
              (.205, -.730, .415, .062)], k=.055)
    c.muscle([(.236, -.500, .735, .072, .068), (.230, -.580, .655, .072, .064), (.218, -.675, .575, .050, .048),
              (.208, -.752, .515, .036, .036), (.205, -.796, .468, .036, .038)], k=.055, flat=(1, 0, 0))
    # Heel. The bone stands clear behind the joint and catches the light.
    c.muscle([(.205, -.812, .482, .036), (.205, -.788, .420, .052), (.205, -.748, .372, .060)], k=.035)
    # Metatarsus: long, deep front to back and narrow from the front.
    c.muscle([(.205, -.738, .410, .070, .064), (.205, -.722, .310, .069, .062), (.205, -.692, .210, .074, .070),
              (.205, -.655, .150, .078, .076)], k=.038, flat=(1, 0, 0))
    paw(c, np.array(HIND['knuckle']), front=False)
    body.join(c, .080)


def tail(c):
    # Broad where it leaves the croup, then nearly even, with a blunt brush.
    rows = [(0., -.70, 1.215, .118), (0., -.79, 1.185, .114)]
    width = [.108, .099, .094, .092, .090, .087, .083, .077, .067]
    for (f, h), w in zip(TAIL, width):
        rows.append((0., f - .02, h, w))
    rows.append((0., TAIL[-1][0] + .02, TAIL[-1][1], .040))
    c.muscle(rows, k=.10)


def skull(body):
    c = body.like()
    H = HEAD
    # Braincase: a low, broad dome that flattens between the ears.
    c.mass((0, -.070, .040), (.340, .320, .270), k=0., frame=H, power=2.3)
    c.muscle([(0, -.30, -.04, .180), (0, -.20, .10, .180), (0, -.02, .165, .170), (0, .13, .160, .140), (0, .240, .100, .112)], k=.09, frame=H)
    # Stud cheeks. The widest part of the head is low and behind the eye.
    c.mass((.210, .020, -.070), (.236, .258, .210), k=.10, basis=rot(0, -.22, .04), frame=H, power=2.05)
    # Cheekbone arch under the eye.
    c.muscle([(.110, .325, -.060, .050), (.215, .288, -.082, .056), (.310, .190, -.060, .066), (.360, .050, -.030, .070)], k=.075, frame=H)
    # Brow. A firm shelf over the eye gives him the half-lidded look.
    c.muscle([(.030, .255, .138, .082), (.110, .255, .152, .078), (.205, .212, .132, .078), (.290, .110, .080, .085)], k=.085, frame=H)
    c.muscle([(.080, .305, .156, .030), (.140, .305, .168, .032), (.215, .268, .150, .030), (.280, .205, .112, .018)], k=.060, frame=H)
    # Nose bridge: broad and flat on top with a shallow stop.
    c.muscle([(0, .230, .105, .096, .075), (0, .325, .055, .086, .062), (0, .408, -.002, .078, .054), (0, .450, -.040, .070, .048)],
             k=.050, flat=(0, .62, .78), frame=H)
    # Muzzle: two square whisker pads meeting under the nose.
    c.mass((.082, .352, -.126), (.122, .114, .086), k=.050, basis=rot(-.10, .32, 0.), frame=H, power=2.4)
    c.muscle([(.048, .448, -.098, .054), (.100, .424, -.122, .066), (.166, .350, -.122, .064)], k=.035, frame=H)
    # Jaw and a small firm chin.
    c.muscle([(0, .388, -.214, .060), (.030, .340, -.222, .076), (.110, .220, -.225, .092), (.200, .070, -.210, .110)], k=.055, frame=H)
    # Eye sockets, just deep enough to seat the lids.
    c.mass(EYE + np.array((.004, .052, .0)), (EYE_SIZE[0] * 1.05, .066, EYE_SIZE[1] * 1.05), k=.045, basis=rot(0, .52, .02), frame=H, mode='cut')
    # Jowl: a full, low cheek that ends in two short points of loose fur.
    for a, b, w, t in [((.250, .00, -.110), (.384, -.080, -.222), .150, .125), ((.170, .00, -.200), (.215, -.080, -.320), .140, .110)]:
        a, b = np.array(a), np.array(b)
        rows = [(*(a + (b - a) * u + np.array((.030, 0, .020)) * u * (1 - u) * 4), w * (1 - u) ** .8 + .003, t * (1 - u) ** .8 + .003) for u in (0, .3, .55, .8, 1.)]
        c.muscle(rows, k=.050, flat=(.10, 1, .10), frame=H)
    ear(c)
    body.join(c, .100)


def ear(c):
    """A folded cone on a broad base, open forward and a little outward."""
    clay = c.like()
    B = EAR_FRAME
    clay.muscle([(0, .0, -.090, .195, .135), (.0, .0, .020, .188, .100), (.004, -.010, .125, .150, .068),
                 (.012, -.022, .215, .100, .046), (.018, -.030, .285, .050, .027)], k=0., flat=(0, 1, 0), frame=B, steps=7)
    ear_cup(clay, 'cut')
    # Folded skin pouch on the outer edge.
    clay.muscle([(.150, -.006, -.030, .034), (.166, -.004, .030, .024), (.154, -.008, .080, .012)], k=.018, frame=B)
    c.join(clay, .060)


def ear_cup(clay, mode='add'):
    """The hollow of the pinna. Also used on its own to find the bare skin."""
    clay.muscle([(0, .100, -.030, .140, .092), (.0, .084, .045, .148, .078), (.004, .062, .130, .114, .062),
                 (.012, .034, .205, .066, .046), (.017, .010, .258, .022, .020)], k=.018 if mode == 'cut' else 0.,
                flat=(0, 1, 0), frame=EAR_FRAME, mode=mode, steps=7)


def coat(c, voxel):
    """Short fur: fill the hollows, keep the bones that show through it.

    A blurred copy of the volume rounds everything. The mix keeps the crisp
    sculpt on the face, ears and paws where the hair is only millimetres long.
    """
    soft = c.like()
    soft.a = c.a.copy()
    soft.soften(int(round(9 * (.012 / voxel) ** 2)) + 1)
    x, f, h = np.meshgrid(*c.axes, indexing='ij', sparse=True)
    ramp = lambda lo, hi, t: (lambda u: u * u * (3 - 2 * u))(np.clip((t - lo) / (hi - lo), 0, 1))
    keep = 1 - ramp(.17, .30, h)                                 # paws
    keep = np.maximum(keep, ramp(1.00, 1.16, f) * ramp(1.10, 1.20, h))   # face
    keep = np.maximum(keep, ramp(1.62, 1.72, h) * ramp(.70, .80, f))     # ears
    keep = np.maximum(keep, .45 * (1 - ramp(.45, .62, h)))         # lower legs
    c.a = (soft.a - .006) * (1 - keep) + c.a * keep
    return c


def build(voxel=.012):
    c = Clay((0., -2.48, -.03), (.62, 1.58, 2.02), voxel)
    return coat(flesh(c), voxel)
