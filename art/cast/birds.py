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


def talons(x, color, ankle=.191, hip=.34):
    for s in sides:
        part('Foot'+side(s))
        tube([(s*x,0,hip),(s*x,.079,ankle),(s*x,-.043,.063)],[.037,.027,.025],color)
        for n in [-1,0,1]:
            tube([(s*x,-.034,.064),(s*x+n*.046,-.106,.05),(s*x+n*.083,-.212+.034*abs(n),.034),
                  (s*x+n*.104,-.255+.034*abs(n),.012)],[.036,.031,.021,.005],color,10,5)


def beak(head, color, lower, length=.36, width=.148):
    for sign, name in [(1,'Bill'),(-1,'Chin')]:
        part(name,(0,-.389,-.093),head)
        rings = []
        for v,r,rise in [(0,.821,.033),(.154,1,.018),(.59,.699,.001),(.864,.297,-.032),(1,.014,-.081)]:
            row=[]
            for a in np.linspace(0,tau,24,endpoint=False):
                arc = max(0.,sin(a)*sign)
                row.append((cos(a)*r*width,-v*length,rise+sign*(.012+arc*r*(.132 if sign>0 else .067))))
            rings.append(row)
        loft(rings,color if sign>0 else lower)
        if sign>0:
            for s in sides:
                egg((s*.049,-length*.3,.121),(.014,.032,.01),lower,(.28,s*.29,0),12,6)
                tube([(s*width*.94,-length*.167,.054),(s*width*.79,-length*.44,.037),
                      (s*width*.265,-length*.852,-.021)],[.002,.008,.001],'8e8793',7,3)


def crow(name, angle, size, plumage, accent, turn, tilt, radius, bill, scale):
    actor(name,angle)
    dark, feather = '212335','444963'
    w,h = size
    # Long shanks, a narrow breastbone and a forward-set neck. The sisters
    # have distinct profiles even without jewelry.
    keel = h*.318
    part('Breast')
    spin(O,[(keel,.082,.091,0,.091),(keel+.09,w*.748,w*.978,0,.105),
            (.56*h,w,w*1.38,0,.08),(.739*h,w*.969,w*1.29,0,-.011),
            (.821*h,w*.754,w*.967,0,-.079),(.949*h,w*.643,w*.902,0,-.113),
            (1.057*h,w*.584,w*.67,0,-.13)],plumage,32)
    for s in [-1,0,1]:
        tuft((s*w*.27,-w*1.008,.818*h),s*.043,-.191+.041*abs(s),.074,feather)
    part('Tail',(0,.202,.483*h))
    for i in range(-1,2):
        tube([O,(i*.135,.332,.012),(i*.183,.659,.021),(i*.214,.814,.071)],
             [.089,.081,.063,.006],dark,12,4)
    talons(w*.512,'53404a',keel*.6,keel+.154)
    wings(w*.909,.839*h,h*.839,dark,plumage,feather)
    head = mask((0,-.171,1.092*h),(.438,.41,.408),plumage,(-.073,tilt,turn),
                eyes=(.182,.084,radius,radius*.883),brow='8a8091',slant=.023 if name!='Steve' else -.019,
                curve=.384,scale=scale,cheek=-.06)
    beak(head,'49445a',INK,bill)
    part('Crest',parent=head)
    for i in range(3):
        x = -.09+i*.083
        rake = .21 if name in ['Steve','Lina'] else .33
        tube([(x,.017,.306),(x+.028,rake*.53,.392),(x+.09*i,rake+.102,.369+.089*i)],
             [.087,.067,.002],plumage,12,4)
    if name=='Steve':
        part('Treasure',(0,-.373-bill,-.164),head)
        ring((0,-.004,-.069),.066,.087,.015,GOLD)
        spin((0,-.005,-.205),[(-.104,.001,.003),(.019,.097,.081),(.068,.069,.06)],
             '43c6cc',7,soft=False)
        dot((-.036,-.068,-.171),.021,CREAM)
    elif name=='Lina':
        part('Flower',parent=head)
        # An enamel brooch with a dark center.
        flower((-.304,-.24,.251),.112,accent,INK)
        for s in sides:
            ring((s*.408,-.108,-.158),.087,.117,.016,GOLD)
    elif name=='Meena':
        part('Specs',parent=head)
        for s in sides:
            ring((s*.196,-.446,.05),.167,.135,.016,accent)
            line((s*.367,-.448,.054),(s*.458,-.031,.063),.014,accent)
        line((-.029,-.445,.052),(.029,-.445,.052),.013,accent)
        part('Treasure',(.393,-.405,.07))
        spin(O,[(-.073,.001,.002),(.019,.112,.095),(.071,.075,.064)],'3ec4cc',7,soft=False)
        dot((-.043,-.076,.033),.018,CREAM)
    else:
        part('Bow',(.011,.023,.259),head,(.19,-.107,0))
        # A knotted bandanna with a bias stripe.
        spin(O,[(-.069,.419,.389),(-.033,.421,.387),(.037,.381,.347),(.053,.357,.326)],accent,34)
        tube([(.416*cos(a),.387*sin(a),-.029) for a in np.linspace(0,tau,36)],.012,CREAM)
        for i in range(2):
            tuft((.283,-.017,.079),.25-.107*i,.07+.157*i,.089,accent)
        dot((.294,-.088,.063),.094,'993634')
        part('Pearls')
        for i in range(11):
            a = (i-5)*.222
            dot((.322*sin(a),-.421*cos(a),.764*h-.128*cos(a)),.027,'d5ac63')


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
           (-.083,.018,.24),eyes=(.225,.062,.14,.147),brow='462738',slant=.061,
           curve=.307,scale=(.93,1,.931),cheek=-.065,arch=.008)
    part('Horns',parent=h)
    for s in sides:
        tuft((s*.382,.004,.238),s*.248,.296,.133,bark)
        tuft((s*.377,-.107,.228),s*.217,.173,.119,toast)
    beak(h,gold,'ae5131',.341,.111)
    part('Specs',(0,.011,-.037),h)
    for s in sides:
        ring((s*.231,-.471,.037),.214,.228,.018,bark)
        ring((s*.231,-.482,.037),.21,.222,.009,GOLD)
        line((s*.44,-.47,.054),(s*.568,0,.08),.016,bark)
    line((-.033,-.47,.049),(.033,-.47,.049),.022,bark)
    part('Record',(-.362,-.429,.489),rot=(0,.177,-.373))
    drum(O,.348,.039,INK,56,(pi/2,0,0))
    for r in [.201,.238,.277,.289,.326]:
        ring((0,-.022,0),r,r,.004,'554769')
    drum((0,-.027,0),.132,.015,'f35b42',32,(pi/2,0,0))
    dot((0,-.039,0),.023,CREAM)
    ink([(-.256,.109),(-.139,.262)],-.028,.008,'9c8291')
    ink([(-.209,.104),(-.11,.236)],-.028,.004,'9c8291')


crow('Steve', .501, (.291,.983), '353950', GOLD, .163, -.154, .124, .447, (.826,.963,.824))
crow('Lina', -.716, (.249,1.155), '403044', 'd56145', -.061, .043, .111, .559, (.774,1.03,.777))
crow('Meena', .478, (.341,1.064), '263646', 'dfa04f', -.146, -.016, .114, .471, (.919,1.,.871))
crow('Tina', .657, (.262,1.038), '36344e', 'ce4947', .136, -.053, .116, .516, (.811,1.,.881))
theophilus()
