"""The feathered cast share jointed wings, with the beak hinged below the eyes."""


def wings(width, z, length, dark, plumage, edge):
    for s in sides:
        wing = part('Wing'+side(s),(s*width,.006,z))
        wing.scale.z = length
        egg((s*.045,.028,-.2),(.156,.221,.304),plumage, (.355,s*.048,0))
        for i in range(3):
            x = s*(.029+i*.026)
            y = .176-.112*i
            tube([(x,y,-.18),(x+s*.042,y+.064,-.346),(x+s*.077,y+.184,-.553+i*.035),
                  (x+s*.085,y+.24,-.671+i*.045)], [.101,.107,.08,.007],dark,12,5)
            tuft((x+s*.067,y-.053,-.191),.055*s,-.198,.079,edge)


def talons(x, color):
    for s in sides:
        part('Foot'+side(s))
        tube([(s*x,0,.34),(s*x,.052,.191),(s*x,-.043,.063)],[.045,.034,.028],color)
        for n in [-1,0,1]:
            tube([(s*x,-.034,.064),(s*x+n*.046,-.106,.05),(s*x+n*.083,-.212+.034*abs(n),.034),
                  (s*x+n*.104,-.255+.034*abs(n),.012)],[.036,.031,.021,.005],color,10,5)


def beak(head, color, lower, length=.36, width=.167):
    for sign, name in [(1,'Bill'),(-1,'Chin')]:
        part(name,(0,-.389,-.093),head)
        rings = []
        for v,r,rise in [(0,.705,.022),(.246,1,.011),(.614,.77,-.013),(.864,.417,-.028),(1,.022,-.064)]:
            row=[]
            for a in np.linspace(0,tau,24,endpoint=False):
                arc = max(0.,sin(a)*sign)
                row.append((cos(a)*r*width,-v*length,rise+sign*(.012+arc*r*(.119 if sign>0 else .069))))
            rings.append(row)
        loft(rings,color if sign>0 else lower)
        if sign>0:
            for s in sides:
                egg((s*.068,-length*.31,.121),(.017,.033,.008),lower,(.36,s*.31,0),12,6)


def crow(name, angle, size, plumage, accent, turn, tilt, radius):
    actor(name,angle)
    dark, feather = '222338','414669'
    w,h = size
    part('Breast')
    spin(O,[(.217,.111,.119),(.263,w*.71,w*.817),(.448*h,w,w*1.1),
            (.624*h,w*1.03,w*1.17),(.863*h,w*.862,w*.923),(.994*h,w*.65,w*.66)],plumage,32)
    for s in [-1,0,1]:
        tuft((s*.123,-w*.854,.766*h),s*.046,-.26+.038*abs(s),.107,feather)
    part('Tail',(0,.237,.414))
    for i in range(-1,2):
        tube([O,(i*.15,.298,.018),(i*.191,.515,.108),(i*.24,.624,.146)],
             [.118,.099,.069,.008],dark,12,4)
    talons(w*.489,'65434a')
    wings(w*.932,.844*h,h,dark,plumage,feather)
    head = mask((0,-.039,1.107*h),(.452,.409,.412),plumage,(-.146,tilt,turn),
                eyes=(.179,.065,radius,radius*1.067),brow='9c90ac',slant=.015 if name!='Steve' else -.043)
    beak(head,'4e4760',INK,.391 if name!='Steve' else .332)
    part('Crest',parent=head)
    for i in range(3):
        x = -.09+i*.083
        tuft((x,.01,.346),(.074+.057*i)*(-1 if name in ['Steve','Lina'] else 1),
             [.24,.159,.125][i] if name=='Steve' else [.155,.116,.086][i],.081,plumage)
    if name=='Steve':
        part('Treasure',(0,-.733,-.164),head)
        ring((0,-.004,-.069),.066,.087,.015,GOLD)
        spin((0,-.005,-.205),[(-.104,.001,.003),(.019,.097,.081),(.068,.069,.06)],
             '43c6cc',7,soft=False)
        dot((-.036,-.068,-.171),.021,CREAM)
    elif name=='Lina':
        part('Flower',parent=head)
        flower((-.312,-.237,.314),.141,accent)
        for s in sides:
            ring((s*.421,-.09,-.141),.06,.081,.013,GOLD)
    elif name=='Meena':
        part('Specs',parent=head)
        for s in sides:
            ring((s*.196,-.446,.04),.177,.163,.014,accent)
            line((s*.367,-.448,.054),(s*.458,-.031,.063),.014,accent)
        line((-.029,-.445,.052),(.029,-.445,.052),.013,accent)
        part('Treasure',(.393,-.405,.07))
        spin(O,[(-.073,.001,.002),(.019,.112,.095),(.071,.075,.064)],'3ec4cc',7,soft=False)
        dot((-.043,-.076,.033),.018,CREAM)
    else:
        part('Bow',(.166,-.184,.368),head,(0,.14,-.21))
        for s in sides:
            egg((s*.131,0,.024),(.116,.062,.096),accent,(0,-s*.426,0))
            dot((s*.148,-.06,.04),.021,CREAM)
        dot((0,-.026,0),.065,'b12e59')
        part('Pearls')
        for i in range(11):
            a = (i-5)*.222
            dot((.342*sin(a),-.367*cos(a),.714*h-.11*cos(a)),.035,CREAM)


def theophilus():
    actor('Theophilus',-.166)
    bark, gold, toast = '6f3e3c','f2ab50','b15c34'
    part('Mantle')
    egg((0,.025,.696),(.49,.427,.59),bark)
    egg((0,-.194,.645),(.362,.302,.475),'f0b875')
    for i in range(3):
        z=.38+.133*i
        for j in range(3):
            x=(j-1)*.139
            y=-.19-.307*sqrt(1-(x/.362)**2-((z-.645)/.475)**2)
            tube([(x-.047,y,z+.043),(x,y-.012,z),(x+.046,y,z+.043)],
                 [.004,.023,.004],toast,8,4)
    talons(.206,gold)
    wings(.403,1.025,1.08,bark,toast,'d48747')
    h=mask((0,-.056,1.413),(.615,.461,.497),
           lambda x,z: CREAM if ((abs(x)-.376)/.457)**2+((z-.018)/.78)**2<1. else toast,
           (-.168,.054,.221),eyes=(.236,.049,.184,.201),brow=bark,slant=.056)
    part('Horns',parent=h)
    for s in sides:
        tuft((s*.382,.004,.238),s*.248,.296,.133,bark)
        tuft((s*.377,-.107,.228),s*.217,.173,.119,toast)
    beak(h,gold,'ae5131',.243,.098)
    part('Specs',parent=h)
    for s in sides:
        ring((s*.231,-.471,.037),.214,.228,.018,bark)
        ring((s*.231,-.482,.037),.21,.222,.009,GOLD)
        line((s*.44,-.47,.054),(s*.568,0,.08),.016,bark)
    line((-.033,-.47,.049),(.033,-.47,.049),.022,bark)
    part('Record',(-.361,-.386,.479),rot=(0,.177,-.46))
    drum(O,.348,.039,INK,56,(pi/2,0,0))
    for r in [.201,.238,.277,.289,.326]:
        ring((0,-.022,0),r,r,.004,'554769')
    drum((0,-.027,0),.132,.015,'f35b42',32,(pi/2,0,0))
    dot((0,-.039,0),.023,CREAM)
    ink([(-.256,.109),(-.139,.262)],-.028,.008,'9c8291')
    ink([(-.209,.104),(-.11,.236)],-.028,.004,'9c8291')


crow('Steve', .294, (.325,.898), '333a60', GOLD, .113, -.169, .161)
crow('Lina', -.425, (.332,1.059), '3c3051', 'ff735e', -.099, .065, .143)
crow('Meena', .264, (.39,.958), '24364b', 'f2a64b', -.144, -.006, .136)
crow('Tina', .413, (.301,.995), '393356', 'f35d87', .152, -.091, .15)
theophilus()
