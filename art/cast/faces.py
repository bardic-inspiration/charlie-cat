"""Rounded painted masks. Sample the same surface for coat patterns, eye patches and brows."""


def mask(p, size, paint, rot=(-.14, 0, 0), cheek=.13, eyes=(.206, .057, .153, .153),
         brow=INK, slant=.0, ear=None, scale=(1,1,1), curve=.4, jaw=0., arch=.022):
    pivot = part('Head', p, rot=rot, empty=True)
    pivot.scale = scale
    w, d, h = size
    n = 132 if callable(paint) else 60
    rings, colors = [], []

    def section(z):
        v = max(-.9999, min(.9999, z/h))
        # A shallow exponent squares off the crown. Recess the temples
        # separately from the jaw so profiles also differ in three-quarter view.
        radius = (1-v*v)**curve
        plane = np.interp(v, [-1,-.52,-.24,.11,.53,1],[-.29,.35,.52,-.46,.05,.0])
        return w*radius*(1-cheek*v+jaw*plane), d*radius

    def skin(x, z):
        width, depth = section(z)
        return -depth*sqrt(max(.001, 1-(x/width)**2))

    part('Mask', parent=pivot)
    steps = 86 if callable(paint) else 36
    for i in range(steps+1):
        z = h*sin(3.13*(i/steps-.5))
        width, depth = section(z)
        row = [(width*cos(j*tau/n), depth*sin(j*tau/n), z) for j in range(n)]
        rings.append(row)
        colors.extend(paint(x/w, z/h) if callable(paint) else paint for x, y, z in row)
    loft(rings, colors)

    # Model the sclera on a curved grid in Charlie's eye shader coordinates.
    # Scaling the pivot changes the proportions without changing the lid sweep.
    cx, cz, rx, rz = eyes
    for s in sides:
        y0 = skin(cx, cz)
        glass = part('Eye'+side(s), (s*cx, y0, cz), pivot)
        glass.scale = (rx/.174, 1, rz/.163)
        points, faces, iris = [], [], []
        for i in range(37):
            u = i/18-1
            for j in range(25):
                v = (j/12-1)*max(.0001, 1-u*u)**.548
                z = v+.067*u*s
                y = skin(s*cx+rx*u, cz+rz*z)-y0-.009-.034*max(0, 1-u*u-v*v)
                points.append((u*.174, y, z*.163))
                iris.append(INK if ((u+.14*s)/.5)**2+(v/.85)**2 < 1 else CREAM)
                if i and j:
                    k = len(points)-1
                    faces.append((k-26, k-1, k, k-25))
        mesh(points, faces, iris, True)
        if brow:
            part('Brow'+side(s), parent=pivot)
            path = []
            for t, offset in [(-.92, 0), (-.21, .76), (.37, 1.), (1.03, -.11)]:
                x = (cx+t*rx)*s
                z = cz+rz*.75+.026+offset*arch+slant*t+.015*s
                path.append((x, skin(x, z)-.017, z))
            tube(path, [.009, .026, .019, .002], brow, 9, 4)
        if ear:
            ear(pivot, s)
    return pivot


def pinna(head, s, fur, height=.44, spread=.16, pink='f69a88'):
    ear = part('Ear'+side(s), (s*.33, .018, .19), head, (.03, s*.06, .09*s))
    ear.scale.z = height/.44
    spin(O, [(-.13,.18,.14), (.02,.204,.165), (.15,.17,.123,s*spread*.36,.03),
             (.3,.101,.092,s*spread*.74,.042), (.405,.045,.054,s*spread,.05),
             (.44,.009,.012,s*spread,.06)], fur, 24)
    spin(O, [(-.012,.11,.024,s*.01,-.136), (.08,.132,.046,s*spread*.23,-.117),
             (.19,.089,.034,s*spread*.52,-.067), (.33,.026,.018,s*spread*.89,-.019),
             (.355,.008,.008,s*spread*.91,-.012)], shade_rows([],20,['a54759','d36768',pink,pink,CREAM]))
    tuft((s*.015,-.159,.02),s*.116,.087,.038,fur)


def muzzle(head, cream=CREAM, nose=INK, reach=0., width=1., curl=.03, whiskers=False, laugh=False):
    """One crooked mouth seam across the pads. A longer bridge gives the fox a profile."""
    face = part('Face', (0,-.401,-.106), head)
    y = -.115-reach
    egg((.015,-.029,-.143),(.174*width,.091+reach,.083),cream)
    for s in sides:
        egg((s*.105*width,-.01,-.04),(.166*width,.112+reach,.102),cream,(0,.11*s,s*.179))
        for x,z in [(.153,-.036),(.194,-.063),(.139,-.077)]:
            dot((x*width*s,y+.002+(x-.153)*.44,z), .009,'99594a')
        if whiskers:
            for j in range(3):
                tube([(s*.189,y+.018,-.041-j*.031),(s*.37,y+.027,-.004-j*.066),
                      (s*(.692-.069*j),y+.103,.071-j*.144)], [.005,.008,.001], INK, 7, 4)
    if laugh:
        # Pin the upper lip to the muzzle so the lower jaw can drop on the laugh.
        part('Laugh',(.018,y-.022,-.094),face)
        for a,b,c,depth in [(0,1,'421e2c',0),(.075,.322,CREAM,-.005),(.696,.947,'cb6856',-.007)]:
            points, faces = [], []
            for i in range(25):
                u = i/12-1
                for t in (a,b):
                    points.append((.211*u,depth+.044*u*u,.032*u+.011*u*u-.143*t*(1-u*u)))
                if i: faces.append((2*i-2,2*i-1,2*i+1,2*i))
            mesh(points,faces,c)
        part('Bridge',parent=face)
    else:
        # Wrap the ends of the line around the cheeks on longer snouts.
        edge = y+.041+reach*.49
        tube([(-.156*width,y+.018,-.116),(-.029,y-.013,-.098),
              (.076*width,y-.018,-.118),(.156*width,y+.009,-.119+curl*.57),
              (.211*width,edge,-.105+curl)], [.003,.013,.015,.014,.004],INK,9,4)
        if curl>.015:
            tube([(.157*width,y+.022,-.132+curl),(.201*width,edge-.014,-.103+curl),
                  (.236*width,edge+.036,-.112+curl)], [.001,.012,.002],INK,8,3)
    line((0,y-.026,-.022),(-.012,y-.019,-.098),.009,INK)
    spin((0,y-.012,.007),[(-.051,.012,.019),(-.026,.055,.035),(.016,.096,.047),
                          (.045,.081,.029),(.048,.052,.016)],nose,24)
    egg((-.018,y-.052,.028),(.032,.006,.006),'b07873',n=12,m=6)


def cheeks(head, coat, size=.16, dx=.232):
    part('Cheeks', parent=head)
    for s in sides:
        shade = coat if isinstance(coat, str) else coat[int(s>0)]
        tuft((s*.366,0,-.088),s*dx,-.022,size,shade)
        tuft((s*.338,.005,-.181),s*dx*.86,-.089,size*.75,shade)


def bib(z, w, color, trim):
    part('Band', (0,-.085,z))
    spin(O,[(-.071,w*.96,w*.97),(-.056,w,w),(.026,w*.97,w*.977),(.044,w*.94,w*.97)],color,32)
    loop(0,0,-.048,w,.009,trim,32)


def seated(coat, chest, socks, height=1., width=1., lifted=(), feet=True, shoulder=1., stance=.183):
    # The hindquarters take the weight. Lifted forelegs are authored with their props.
    trunk = part('Coat')
    trunk.scale = (width,1,height)
    spin(O,[(.052,.211,.18,0,.27),(.102,.328,.303,0,.31),(.245,.393,.419,0,.269),
            (.49,.402,.444,0,.193),(.742,.369*shoulder,.44,0,.047),(.914,.344*shoulder,.386,0,-.053),
            (1.086,.288,.306,0,-.098),(1.21,.21,.216,0,-.102)],coat,32)
    for s in sides:
        egg((s*.335,.211,.315),(.218,.305,.29),coat,(.5,0,0))
    if chest:
        spin(O,[(.318,.036,.044,0,-.23),(.45,.148,.101,0,-.239),
                (.712,.237,.161,0,-.262),(.847,.221,.18,0,-.285),
                (.945,.178,.151,0,-.314),(1.024,.128,.117,0,-.285),
                (1.076,.051,.05,0,-.259)],chest,28)
    for s in sides:
        if feet:
            part('Hind'+side(s))
            mitt((s*.384*width,-.095,0),.88*width,socks,s*.24)
        if s in lifted:
            continue
        part('Leg'+side(s))
        x = s*stance*width
        r = .105*width
        tube([(s*.217*width*shoulder,-.161,.854*height),(s*.232*width*shoulder,-.261,.621*height),
              (x*1.14,-.336,.345*height),(x,-.425,.118)],
             [r*1.34,r*1.15,r*.851,r*.95],coat,20,4)
        mitt((x,-.46,0),width,socks,s*.065)


def mitt(p, size, color, turn=0):
    # Keep Charlie's toe arcs, recoloring the wrist and sole for each coat.
    start = len(cs)
    paw(p, size, turn, color)
    for i in range(start, len(cs)):
        if cs[i] in (linear(fur), linear(charcoal)):
            cs[i] = linear(color)


def tail(coat, tip, tabby=False):
    part('Tail', (-.255,.413,.18))
    pts = [(0,0,0),(-.426,.086,-.051),(-.732,.076,.028),(-.877,.011,.236),
           (-.87,-.089,.464),(-.805,-.114,.653),(-.854,-.147,.762),
           (-.959,-.158,.798),(-1.048,-.156,.732),(-1.073,-.158,.68)]
    stripe(pts,[.12,.12,.114,.109,.104,.104,.1,.093,.067,.008],
           [coat,coat,coat,tip if tabby else coat,coat,tip if tabby else coat,coat,tip,tip,tip])
