"""Rounded painted masks. Sample the same surface for coat patterns, eye patches and brows."""


def mask(p, size, paint, rot=(-.14, 0, 0), cheek=.13, eyes=(.206, .057, .153, .153),
         brow=INK, slant=.0, ear=None):
    pivot = part('Head', p, rot=rot, empty=True)
    w, d, h = size
    n = 132 if callable(paint) else 60
    rings, colors = [], []

    def section(z):
        v = max(-.9999, min(.9999, z/h))
        radius = (1-v*v)**.46
        return w*radius*(1-cheek*v), d*radius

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
            arch = []
            for t, offset in [(-.67, 0), (-.16, .023), (.38, .02), (.78, 0)]:
                x = (cx+t*rx)*s
                z = cz+rz+.035+offset+slant*t+.01*s
                arch.append((x, skin(x, z)-.017, z))
            tube(arch, [.004, .022, .017, .002], brow, 9, 4)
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


def muzzle(head, cream=CREAM, nose=INK, reach=.0, width=1., smile=.01, whiskers=False, laugh=False):
    part('Face', (0, -.412, -.115), head)
    y = -.09-reach
    egg((0,-.018,-.132),(.156,.075+reach,.081),cream)
    if laugh:
        egg((0,y+.013,-.127),(.145,.033,.093),'572235')
        egg((0,y-.012,-.167),(.095,.015,.043),'f7847a')
    for s in sides:
        egg((s*.104*width, .005, -.046),(.148*width,.1+reach,.099),cream,(0,.085*s,s*.2))
        for x,z in ((.139,-.036),(.188,-.052),(.144,-.071)):
            dot((s*x*width, y+.013+(x-.139)*.53, z), .009,'9f6258')
        if whiskers:
            for j in range(3):
                tube([(s*.184,y+.037,-.042-j*.02),(s*.383,y+.01,-.012-j*.062),
                      (s*(.713-.061*j),y+.05,.035-j*.123)], [.005,.006,.001], INK, 7, 4)
        tube([(0,y-.009,-.079),(s*.078,y-.01,-.109),(s*.151,y+.004,-.099),
              (s*.211,y+.034,-.082-smile*s)], [.012,.013,.011,.002], INK, 8, 4)
    line((0,y-.019,-.017),(0,y-.01,-.081),.01,INK)
    spin((0,y-.008,.006),[(-.047,.008,.012),(-.022,.047,.034),(.018,.082,.044),
                          (.04,.068,.033),(.046,.034,.021)],nose,24)
    egg((-.016,y-.049,.027),(.028,.006,.009),'ffcbc1',n=12,m=6)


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


def seated(coat, chest, socks, height=1., width=1., lifted=(), feet=True):
    # The hindquarters take the weight. Lifted forelegs are authored with their props.
    trunk = part('Coat')
    trunk.scale = (width,1,height)
    spin(O,[(.052,.211,.18,0,.27),(.102,.328,.303,0,.31),(.245,.393,.419,0,.269),
            (.49,.402,.444,0,.193),(.742,.369,.44,0,.047),(.914,.344,.386,0,-.053),
            (1.086,.288,.306,0,-.098),(1.21,.21,.216,0,-.102)],coat,32)
    for s in sides:
        egg((s*.335,.211,.315),(.218,.305,.29),coat,(.5,0,0))
    if chest:
        egg((0,-.243,.691),(.244,.186,.41),chest,(-.244,0,0))
        tuft((0,-.367,.767),.055,-.26,.126,chest)
    for s in sides:
        if feet:
            part('Hind'+side(s))
            mitt((s*.384*width,-.095,0),.88*width,socks,s*.24)
        if s in lifted:
            continue
        part('Leg'+side(s))
        x = s*.183*width
        r = .105*width
        tube([(x*1.19,-.161,.854*height),(x*1.25,-.261,.621*height),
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
