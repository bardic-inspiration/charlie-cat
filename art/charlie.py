"""Sculpt and pivots for Charlie. Loaded by build_alley.py in the mesh builder context."""
fur='29283f'
blue='383751'
inkblack='161326'
satin='464362'
twilight='33324d'
charcoal='232238'

def shade_rows(rows,n,colors):
    return [c for c in colors for _ in range(n)]

def ruffle(points,r,c):
    tube(points,r,c,12,5)

def paw(center,scale=1.,turn=0.,c=twilight):
    """Low, weight-bearing foot with a higher wrist and three toe arcs."""
    M=Euler((0,0,turn)).to_matrix()
    def at(x,y,z): return M@V((x,y,z))*scale+V(center)
    rings=[]
    for z,w,l,y in [(.003,.081,.085,.0),(.013,.125,.16,-.017),
                    (.05,.144,.181,-.019),(.093,.14,.179,-.014),
                    (.13,.127,.143,-.002),(.168,.099,.103,.029),(.187,.057,.068,.042)]:
        ring=[]
        for i in range(36):
            a=i*tau/36
            notch=.017*sin(a)**8*cos(10*a) if sin(a)<0 else 0.
            ring.append(at(w*cos(a),y+l*sin(a)+notch,z))
        rings.append(ring)
    loft(rings,shade_rows(rings,36,[charcoal,charcoal,c,c,c,fur,fur]))
    for s in (-1,1):
        tube([at(.044*s,-.177,.031),at(.047*s,-.173,.078),at(.043*s,-.159,.103),at(.037*s,-.126,.136)],[.002,.008,.007,.001],inkblack,7,3)

def collar(name,p,rot,parent,scale=1.):
    # Muted blue leather, brass studs and a punched crescent around a cat.
    band=group('CatBand'+name,p,rot,parent)
    band.scale=(scale,)*3
    spin(O,[(-.032,.33,.357),(-.024,.346,.366),(.024,.344,.362),(.03,.33,.352)],'354059',48)
    for z in (-.025,.024):
        tube([(.343*cos(tau*i/48),.365*sin(tau*i/48),z) for i in range(49)],.005,'181828' if z<0 else '696686',7)
    for s in (-1,1):
        for i in range(1):
            a=s*.59
            egg((.346*sin(a),-.369*cos(a),0),(.01,.009,.009),'f4c77c',n=9,m=7)
    # The tag has its own pivot so it can lag behind a change of direction.
    charm=group('CatCharm'+name,tuple(V(p)+Euler(rot).to_matrix()@V((-.018,-.381*scale,.038 if name=='Box' else .012))),(-.26,-.115,-.11),parent)
    charm.scale=(scale,)*3
    if name=='Box': charm.scale=(.842,)*3
    def ring(x,y,z,r,w,c):
        tube([(x+r*cos(tau*i/24),y,z+r*sin(tau*i/24)) for i in range(25)],w,c,8)
    tube([(0,.058,.0),(0,.005,-.008),(0,0,-.034)],.012,'e6a33f',9,3)
    ring(0,0,-.029,.035,.011,'db9038')
    ring(0,-.008,-.026,.033,.006,'ffed97')
    # Nested variable-width arcs, with a bevel catching the top light.
    def crescent(y,w,c):
        pts=[]; faces=[]
        for j in range(37):
            a=j/36
            t=.805+a*(tau-1.61)
            r=.111*w
            u=.145*w
            for edge in (0,1):
                x,z=r*cos(t),r*sin(t)
                if edge:
                    x+=.055*w*(sin(a*pi)**.68)
                    z*=1-.31*(sin(a*pi)**.55)
                pts.append((x,y,-.16+z))
            if j>0: faces.append((2*j-2,2*j,2*j+1,2*j-1))
        mesh(pts,faces,c)
    crescent(.008,1.11,'ad5825')
    crescent(-.003,1.03,'f0a431')
    crescent(-.012,.935,'ffdf6a')
    tube([(.111*cos(a),-.014,-.16+.111*sin(a)) for a in [.83,1.22,1.72,2.22,2.66,3.4,4.4,5.46]],[.004,.008,.009,.008,.007,.008,.008,.004],'fff0a0',7,5)
    egg((.022,-.017,-.199),(.027,.014,.04),'ffe88b',n=14,m=9)
    egg((.022,-.018,-.157),(.026,.015,.024),'ffe88b',n=14,m=9)
    for s in (-1,1):
        tube([(.021+s*.014,-.02,-.148),(.022+s*.021,-.022,-.116)],[.012,.001],'ffe88b',8)
    tube([(.025,-.023,-.217),(.036,-.027,-.25),(.059,-.027,-.268),(.081,-.026,-.262)],[.009,.008,.007,.002],'fdc951',8,4)
    for i in range(4):
        a=2.1+i*.63
        egg((-.002+.085*cos(a),-.024,-.16+.086*sin(a)),(.008,.003,.008),'c38130',n=8,m=5)

def seated():
    global cat,head
    col('01   Charlie   /   on his rounds')
    cat=group('Charlie',(-.463,-.712,.0),(0,0,.147),empty=True)
    # Pelvis resting back, breastbone forward, legs under the shoulders.
    group('CatCoat',parent=cat)
    trunk=[(.055,.176,.19,0,.317),(.102,.298,.304,0,.323),(.218,.387,.401,0,.291),
           (.41,.396,.468,0,.244),(.615,.368,.48,0,.146),(.775,.362,.45,0,.036),
           (.898,.356,.398,0,-.056),(1.034,.317,.343,0,-.097),
           (1.172,.288,.264,0,-.128),(1.266,.184,.183,0,-.143)]
    spin(O,trunk,shade_rows(trunk,36,[charcoal]*3+[fur]*4+[twilight]*3),36)
    for s in (-1,1):
        # Visible folded haunch with a high stifle and the heel drawn under it.
        thigh=[(.052,.083,.149,s*.356,.176),(.111,.141,.235,s*.373,.175),
               (.202,.19,.294,s*.371,.197),(.333,.211,.342,s*.343,.265),
               (.428,.193,.333,s*.318,.319),(.549,.169,.269,s*.283,.381),
               (.647,.116,.186,s*.239,.393),(.69,.055,.099,s*.196,.354)]
        spin(O,thigh,shade_rows(thigh,28,[charcoal,fur,fur,fur,fur,twilight,twilight,blue]),28)
        paw((s*.386,-.076,.001),.887,s*.217)
    # Forelimbs have continuous shoulder, elbow, carpus and paw contours.
    for s in (-1,1):
        group('CatReach' if s>0 else 'CatBrace',parent=cat)
        d=.051 if s<0 else -.024
        rows=[(.12,.087,.087,s*.16,-.406+d),(.172,.089,.089,s*.162,-.391+d),
              (.224,.082,.083,s*.17,-.358+d),(.3,.083,.084,s*.184,-.341+d),
              (.399,.089,.093,s*.196,-.315+d),(.532,.093,.105,s*.213,-.271+d),
              (.637,.107,.119,s*.226,-.235+d),(.748,.129,.148,s*.221,-.206+d),
              (.845,.132,.144,s*.207,-.17+d),(.922,.12,.121,s*.188,-.14+d),
              (.996,.066,.069,s*.152,-.14+d)]
        spin(O,rows,shade_rows(rows,24,[fur,fur,twilight,twilight,twilight,twilight,fur,fur,fur,fur,fur]),24)
        paw((s*.16,-.449+d,.0),1.,s*.044)
    group("CatBib",parent=cat)
    for s in (-1,1):
        ruffle([(s*.206,-.283,.917),(s*.262,-.298,.859),(s*.319,-.283,.791)],[.092,.06,.003],twilight)
    ruffle([(-.053,-.366,.903),(-.066,-.399,.788),(-.062,-.364,.692)],[.116,.086,.002],twilight)
    collar('Sit',(0,-.107,1.006),(.052,0,-.176),cat)
    group('CatTail',(-.262,.48,.189),parent=cat)
    # Rounded end with a little hook, like the approach on the porch.
    tube([(0,0,0),(-.379, .113,-.059),(-.689,.137,-.071),(-1.001,.067,.026),
          (-1.18,-.042,.249),(-1.199,-.135,.51),(-1.124,-.149,.743),
          (-1.17,-.15,.894),(-1.288,-.166,.944),(-1.391,-.178,.9),
          (-1.426,-.185,.854),(-1.438,-.185,.823)],
         [.116,.119,.116, .113,.109,.107,.103,.103,.101,.088,.067,.008],fur,20,5)
    head=group('CatHead',(0,-.19,1.483),(radians(-24.5),radians(-3.4),-.348),cat,True)
    model_head(head)

# Skull cross sections. Cheeks are full below the eye, the jaw tapers into a small chin.
skull=[(-.416,.047,.074,-.112),(-.39,.162,.151,-.101),(-.335,.336,.275,-.048),
       (-.269,.454,.36,-.019),(-.183,.526,.407,0),(-.112,.551,.43,.009),
       (.009,.52,.445,.012),(.111,.501,.438,.019),(.196,.468,.417,.024),
       (.284,.413,.375,.036),(.357,.326,.301,.039),(.413,.206,.196,.047),
       (.436,.114,.124,.052),(.447,.032,.033,.052)]

def shell(x,z):
    for (a,w,l,y),(b,W,L,Y) in zip(skull,skull[1:]):
        if a<=z<=b:
            k=(z-a)/(b-a)
            radius=w+(W-w)*k
            return y+(Y-y)*k-(l+(L-l)*k)*sqrt(max(.0,1-(x/radius)**2))
    return -.085

def glass(s,pivot):
    # A convex, swept ocular surface with a painted iris in Blender. The
    # Godot material animates lids and pupils on the same surface.
    cx=s*.21; z0=.079; y0=shell(cx,z0)
    group('CatEye'+('L' if s<0 else 'R'),(cx,y0,z0),parent=pivot)
    nv=44; nu=60; pts=[]; colors=[]; faces=[]
    for i in range(nu+1):
        u=i*2/nu-1
        arch=max(.0001,1-u*u)**.548
        for j in range(nv+1):
            v=(j/nv*2-1)*arch
            x=.174*u
            z=.163*v+.011*u*s
            y=shell(x+cx,z+z0)-y0-.009-.036*max(0.,1.-u*u-v*v)
            pts.append((x,y,z))
            colr='92ba79' if v>.25 else 'dfe885' if v>-.48 else 'ffdf82'
            if ((x-.017+s*.021)/.072)**2+((z-.009)/.141)**2<1: colr='170f24'
            if ((x+.009+s*.021)/.024)**2+((z-.076)/.025)**2<1: colr='fff8db'
            colors.append(colr)
            if i and j:
                k=len(pts)-1
                faces.append((k-nv-2,k-1,k,k-nv-1))
    mesh(pts,faces,colors,True)

def model_head(pivot):
    group('CatMask',parent=pivot)
    spin(O,[(z,w,l,0,y) for z,w,l,y in skull],shade_rows(skull,48,[charcoal]*4+[fur]*6+[twilight]*4),48)
    # At the temples, loose cheek fur turns down. The crown has a single cowlick.
    for s in (-1,1):
        ruffle([(s*.353,.029,-.094),(s*.504,.024,-.131),(s*.618,.011,-.094)],[.168,.081,.0015],fur)
        ruffle([(s*.337,.014,-.183),(s*.438,-.008,-.215),(s*.563,-.018,-.233)],[.117,.067,.002],fur)
    ruffle([(.025,.014,.391),(-.077,-.022,.439),(-.164,-.014,.509),(-.215,.008,.51)],[.07,.061,.026,.002],twilight)
    ruffle([(.111,-.007,.388),(.039,-.031,.433),(-.019,-.038,.498)],[.059,.044,.002],twilight)
    for s in (-1,1):
        # Flared pinnae with a recessed, warm inner cup. Local pivot at the base.
        ear=group('CatEar'+('L' if s<0 else 'R'),(s*.324,.022,.207),(.021,s*(.037 if s<0 else .076),s*.087),pivot)
        profile=[(-.149,.163,.145),(-.031,.203,.175),(.072,.196,.156,s*.027,.007),
                 (.181,.158,.127,s*.068,.026),(.312,.096,.087,s*.123,.044),
                 (.411,.047,.046,s*.149,.061),(.459,.021,.023,s*.154,.064),(.467,.005,.007,s*.158,.069)]
        spin(O,profile,shade_rows(profile,28,[fur,fur,fur,fur,twilight,twilight,twilight,twilight]),28)
        spin(O,[(-.013,.094,.036,s*.033,-.136),(.063,.124,.046,s*.04,-.135),
                (.144,.103,.039,s*.076,-.1),(.263,.061,.028,s*.117,-.044),
                (.367,.021,.016,s*.154,.011),(.381,.005,.006,s*.161,.018)],
                shade_rows([],20,['874457','ac5563','c96d70','e69083','f7a685','efac86']),20)
        ruffle([(-s*.039,-.158,.017),(s*.046,-.169,.039),(s*.131,-.181,.112)],[.038,.038,.002],twilight)
    group('CatFace',parent=pivot)
    # Paired whisker pads, a narrow bridge and a chin visible below the smile.
    egg((0,-.365,-.271),(.145,.086,.072),'403d54',n=24)
    for s in (-1,1):
        egg((s*.104,-.403,-.167),(.151,.089,.09),'44435b',(0,.08*s,.264*s),n=28)
        for x,z in ((.16,-.142),(.202,-.156),(.166,-.183)):
            egg((s*x,-.49+(x-.15)*.62,z),(.011,.007,.011),'242035',n=8,m=5)
        for j in range(3):
            pts=[(s*.205,-.452,-.144-j*.027),(s*.347,-.48,-.121-j*.048),
                 (s*.565,-.477,-.083-j*.087),(s*(.758-.064*j),-.463,-.08-j*.126)]
            tube(pts,[.005,.007,.005,.001],'2a2439' if j!=1 else '635a70',7,4)
        # Short, tapered expression marks instead of outlined sockets.
        path=[]
        for x,z in [(.116,.267),(.169,.293+s*.012),(.235,.298+s*.01),(.279,.279+s*.009)]:
            path.append((s*x,shell(x,z)-.013,z))
        tube(path,[.002,.012,.011,.002],'635e76',8,4)
    tube([(-.181,-.464,-.214),(-.15,-.48,-.231),(-.079,-.486,-.238),
          (0,-.493,-.203),(.069,-.491,-.232),(.153,-.48,-.213),(.216,-.456,-.174)],
          [.003,.011,.014,.012,.012,.014,.002],inkblack,10,5)
    tube([(.127,-.473,-.221),(.139,-.476,-.255),(.144,-.475,-.257)],[.023,.009,.002],'fff4cb',10)
    tube([(0,-.509,-.127),(0,-.496,-.171),(0,-.493,-.205)],[.011,.009,.01],inkblack)
    spin((0,-.496,-.12),[(-.04,.008,.011),(-.022,.036,.034),(.013,.078,.045),(.034,.074,.036),(.043,.047,.026)],'170f24',24)
    egg((-.014,-.537,-.099),(.034,.007,.01),'96849a',n=14,m=6)
    group('CatTongue',(0,-.484,-.229),parent=pivot)
    egg((0,-.036,-.028),(.056,.033,.063),'ed8a90',(-.508,0,0),n=20)
    line((0,-.066,-.026),(0,-.078,-.061),.004,'bf5063')
    for s in (-1,1): glass(s,pivot)
    finish()

seated()


def off_duty():
    col("10   Charlie   /   alternative poses")
    def pose_face(name,p,rot,rig):
        pivot=group(name,p,rot,rig,True)
        for old in head.children:
            copy=old.copy()
            copy.name=old.name+name
            copy.parent=pivot
            collection.objects.link(copy)
        return pivot

    loaf=group("Loaf",(-3.614,.689,.009),(0,0,-.336),empty=True)
    group('CatTucked',parent=loaf)
    egg((-.041,-.044,.451),(.722,.655,.404),fur)
    tube([(-.408,-.279,.41),(-.546,-.521,.319),(-.408,-.747,.245),(-.211,-.849,.217),(.012,-.824,.22)],[.15,.165,.136,.119,.097],twilight,20,5)
    egg((.062,-.841,.222),(.148,.118,.112),blue)
    group("CatKnead",(.323,-.308,.446),parent=loaf)
    tube([(0,0,0),(.049,-.264,-.074),(.111,-.492,-.163),(.142,-.807,-.205),(.181,-.96,-.229)],[.171,.147,.108,.093,.086],fur,20,5)
    paw((.192,-.994,-.369),.99,.127)
    collar("Box",(-.093,-.594,.486),(.267,0,-.21),loaf,1.03)
    pose_face('BoxHead',(-.12,-.671,.738),(-.252,.084,-.056),loaf).scale=(.92,)*3
    box.scale=loaf.scale=(.915,)*3
    snooze=group('Sunbath',(-.668,-1.134,.466),(.0,.0,-.27),empty=True)
    group('CatBelly',parent=snooze)
    egg((.071,0,.011),(.811,.45,.442),fur,(0,-.024,0),32,20)
    egg((.083,-.167,.197),(.596,.286,.274),'35344b',n=32)
    for j in range(3):
        x=.173+j*.091
        ruffle([(x,-.427,.281),(x+.013,-.357,.366),(x-.043,-.298,.409)],[.002,.018,.002],'46435a')
    for s in (-1,1):
        # Stifle folds towards the ribcage, hock folds back out, paw turns under.
        group('CatKick' if s>0 else 'CatHind',(.413,.187*s,.0),parent=snooze)
        egg((.1,s*.092,.064),(.338,.229,.24),fur,(0,.055,-s*.28))
        tube([(.008,.137*s,.139),(.14,.262*s,.145),(.401,.276*s,.04),
              (.624,.245*s,-.13),(.751,.328*s,-.201),(.901,.447*s,-.223)],
             [.174,.161,.133,.102,.082,.09],fur,18,5)
        egg((.946,.479*s,-.222),(.176,.128,.111),twilight,(0,.06,s*.607),n=22)
        for j in (-1,1):
            tube([(1.056,(.531+j*.041)*s,-.161),(1.012,(.542+j*.039)*s,-.139),(.979,(.53+j*.037)*s,-.124)],[.003,.007,.002],inkblack,8,3)
    collar('Sun',(-.549,.013,.07),(.016,-1.253,.08),snooze,1.037)
    group('CatSwitch',(.604,.112,-.193),parent=snooze)
    tube([(0,0,0),(.346,.145,-.138),(.812,.111,-.151),(1.136,.046,-.119),
          (1.293,-.078,-.111),(1.347,-.215,-.085),(1.307,-.266,-.077)],
         [.12,.117,.109,.096,.095,.084,.012],fur,18,5)
    sleephead=pose_face('NapHead',(-.94,.023,.126),(0,0,0),snooze)
    sleephead.rotation_euler=(Matrix.Rotation(-.641,3,'X')@Matrix.Rotation(-1.037,3,'Y')).to_euler()
    for s in (-1,1):
        group('CatStretch' if s>0 else 'CatShade',(-.349,.263*s,.106),parent=snooze)
        end=V((-.559,.671,.413) if s>0 else (-.642,-.235,.611))
        tube([(0,0,0),(-.114,s*.163,.102),(-.213,s*.231,.196),
              end*.79,end*.966,end],[.141,.125,.101,.086,.082,.088],fur,20,5)
        egg(end,(.149,.139,.121),twilight,(0,.41,.279*s))
        if s>0:
            egg(end+V((.024,-.079,.068)),(.053,.049,.058),'a2757f',n=16,m=9)
            for i in (-1,0,1):
                egg(end+V((-.066+i*.036,-.066-.038*i,.07+.003*i)),(.026,.022,.025),'d0938a',n=12,m=7)
