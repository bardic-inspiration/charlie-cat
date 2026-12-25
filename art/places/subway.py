"""39th Ave station: the quiet end of an island platform, cut away on the camera's side.

The near track runs behind Charlie, in a pit from EDGE to WALL. The tunnel mouth is at MOUTH
on the right. The other track is in front, below the frame.
"""
EDGE=1.95; WALL=4.35; MOUTH=4.9; BED=-.9; FRONT=-5.2
CREAM=['f0d9a9','e8cf9e','f4e0b5','e2c795','ecd2a8','ddc29a']
MAROON=['8d4a48','834346','97534c','7b4044']
GREEN='3f6a5c'; LEAF=['5d8672','52796a','6b9079','486c60']
MUSTARD='d3a04a'
def tile(x,z,w,h,y,c): panel([(x-w/2,z-h/2),(x+w/2,z-h/2),(x+w/2,z+h/2),(x-w/2,z+h/2)],y,c)

def chip(x,y,z,s,c):
    """A flake of paint gone from a wall facing the camera."""
    a=R(0,tau); panel([(x+s*k*cos(a-tau*i/7)*.7,z+s*k*sin(a-tau*i/7)) for i,k in enumerate([R(.45,1.1) for _ in range(7)])],y,c)

# Water finds its way down the tiles: x, spread, top, length and strength of each stain.
STAINS=[(-3.3,.34,3.3,3.4,.6),(-2.8,.13,3.3,2.2,.5),(1.4,.28,3.3,4.3,.72),(1.77,.12,2.4,2.5,.55),(4.35,.4,3.3,3.6,.6),(-5.6,.5,3.3,2.7,.5),(7.35,.24,3.1,2.8,.5),(5.25,.2,3.1,1.8,.45),(9.2,.4,3.1,3,.5)]
def grime(x,z,c):
    for at,w,top,l,k in STAINS:
        if z<top: c=mix(c,'86664f',k*2.72**(-((x-at)/w)**2)*max(0,1-(top-z)/l))
    return c
def tiles(x0,x1,z0,z1,y,tones,size=(.4,.2),gone=()):
    """Glazed tile in running bond. Each spot in gone is (x, z, r), where tiles have dropped off."""
    w,h=size
    for j in range(round((z1-z0)/h)):
        z=z0+(j+.5)*h; x=x0-(w/2 if j%2 else 0)
        while x<x1-.02:
            a=max(x,x0); b=min(x+w,x1); x+=w; m=(a+b)/2
            if any((m-u)**2+(z-v)**2<r*r for u,v,r in gone): continue
            tile(m,z,b-a-.022,h-.022,y+R(-.004,.004),grime(m,z,pick(tones)))
def border(x0,x1,z,y,s=.085):
    """Five courses of mosaic: maroon edges around a run of green and cream diamonds."""
    for i in range(int((x1-x0)/s)):
        x=x0+(i+.5)*s
        for j in range(5):
            k=abs(i%8-4)+abs(j-2)
            c=pick(MAROON) if j in (0,4) else 'e0c894' if k<1 else pick(LEAF) if k<3 else pick(['cdb384','c3a676'])
            tile(x,z+(j+.5)*s,s-.013,s-.013,y+R(-.003,.003),grime(x,z,tint(c,R(.93,1.07))))
def near(p,a,b):
    p,a,b=(V((*q,0)) for q in (p,a,b)); d=b-a
    return (p-a-d*max(0,min(1,(p-a).dot(d)/max(d.length_squared,1e-6)))).length
def tablet(text,x,z,y,n,m,s=.06,h=.66):
    """A name set in mosaic, n by m stones, in cream on green. text has each letter and its place."""
    rect((x,y+.02,z),(n*s+.12,.09,m*s+.12),'6b4240',b=.02); rect((x,y-.024,z),(n*s-.1,.012,m*s-.1),'3b4a43')
    lines=[[(at+(u-.33)*h,(v-.5)*h) for u,v in path] for a,at in text for path in STROKES[a]]
    for i in range(n):
        for j in range(m):
            u=(i-(n-1)/2)*s; v=(j-(m-1)/2)*s
            e=min(i,j,n-1-i,m-1-j)
            c=pick(MAROON) if e<2 else pick(['d9bd84','cfb07a']) if e==2 else pick([GREEN,'46705f','3a6256','4c7867'])
            if e>2 and min(near((u,v),a,b) for path in lines for a,b in zip(path,path[1:]))<.066: c=pick(['f3e4c2','eedcb6','f7ead0'])
            tile(x+u,z+v,s-.007,s-.007,y-.037+R(-.004,.004),tint(c,R(.94,1.06)))

col('01   Far wall')
group('FarWall')
rect((-4,WALL+.2,7.5),(18,.36,17),'a98b74') # Tall enough to keep the evening sun out
tiles(-10,MOUTH,BED,-.3,WALL-.01,MAROON,(.4,.2))
tiles(-10,MOUTH,-.3,2.2,WALL-.01,CREAM,gone=[(1.45,.62,.33),(1.75,.36,.22),(-2.75,.5,.2),(3.95,-.1,.24),(-4.3,1.7,.3),(2.3,1.9,.16)])
border(-10,MOUTH,2.2,WALL-.012)
tiles(-10,MOUTH,2.63,3.3,WALL-.01,CREAM,gone=[(-3.4,3,.3)])
rect((-2.6,WALL-.06,3.36),(15,.16,.14),'7d4f4a',b=.02)
tiles(-10,3,3.44,10.2,WALL-.005,['7d5a5c','86605e','74535a','8f6a64','7a5257'],(.74,.32))
tablet([('3',-.94),('9',-.31),('A',.38),('V',.95)],-.1,1.38,WALL-.05,49,20)
# An old advertisement painted straight on the brick, swimming the way the EXIT sign points
FISH=[(-1.42,-.06),(-1.18,.2),(-.72,.42),(-.1,.5),(.42,.36),(.82,.12),(1.02,.1),(1.5,.5),(1.4,.06),(1.52,-.4),(1.04,-.12),(.8,-.14),(.36,-.36),(-.1,-.46),(-.74,-.4),(-1.2,-.26)]
def within(pts,x0,x1,z0,z1):
    """The part of a shape that lies inside a box."""
    for i,s,e in ((0,1,x0),(0,-1,-x1),(1,1,z0),(1,-1,-z1)):
        out=[]
        for a,b in zip(pts,pts[1:]+pts[:1]):
            u=s*a[i]-e; v=s*b[i]-e
            if u>=0: out.append(a)
            if u*v<0: k=u/(u-v); out.append((a[0]+(b[0]-a[0])*k,a[1]+(b[1]-a[1])*k))
        pts=out
    return pts
at=[(x-4.95,z+4.95) for x,z in FISH]
for j in range(3,7):
    for i in range(4,10):
        x=-10+.74*i-(.37 if j%2 else 0); z=3.44+.32*j
        bit=within(at,x+.02,x+.72,z+.02,z+.3)
        if len(bit)>2: panel(bit,WALL-.012,mix('dcb892','7d5a5c',R(.2,.5)))
mark_face(-5.98,WALL-.014,5.06,.07,.07,'6b4a52'); ink([(-5.68,5.27),(-5.6,5.05),(-5.7,4.8)],WALL-.012,.02,'7d5a5c')
# Pipes and conduit under the ceiling line, with a valve that weeps
for z,r,c in ((2.98,.1,'8a5b4e'),(3.72,.16,'6a5560'),(4.12,.07,'8a5b4e')):
    line((-10,WALL-.2,z),(MOUTH,WALL-.2,z),r,c,10)
    for x in (-7.2,-5.4,-3.1,-1.5,.7,2.9):
        drum((x,WALL-.2,z),r*1.32,.1,tint(c,1.2),10,(0,pi/2,0)); rect((x+.2,WALL-.09,z),(.09,.2,r*2.6),SHADE)
tube([(1.4,WALL-.2,2.98),(1.4,WALL-.24,2.7),(1.4,WALL-.3,2.5)],[.07,.06,.055],'8a5b4e',9)
drum((1.4,WALL-.36,2.62),.13,.045,'a8483d',9,(pi/2,0,0))
# A sardine poster in a tin frame, with a corner torn away
group('SardinePoster',(3.2,WALL-.06,.92))
rect(O,(1.5,.09,1.62),'5c5963',b=.03)
panel([(-.68,-.74),(.68,-.74),(.68,.42),(.52,.5),(.44,.68),(.2,.74),(-.68,.74)],-.05,'d8b266')
panel([(.68,.42),(.52,.5),(.44,.68),(.2,.74),(.68,.74)],-.049,'bfae98')
mark_face(0,-.053,.12,.55,.38,'c96f48',22)
rect((0,-.07,.02),(1.02,.03,.4),'4e7f80',(0,.06,0),.05)
rect((0,-.09,.02),(.86,.012,.27),'2f4d56',(0,.06,0))
for i in range(4):
    x=-.3+.2*i
    panel([(x-.012,-.05),(x+.05,0),(x+.055,.07),(x,.135),(x-.055,.07),(x-.05,0)],-.1,'e9dcc0'); panel([(x-.05,-.1),(x+.05,-.1),(x,-.03)],-.101,'e9dcc0')
    mark_face(x+.015,-.103,.085,.012,.012,'2f4d56',7)
tube([(.3,-.1,.16),(.46,-.12,.3),(.36,-.16,.38),(.24,-.14,.32)],.028,'8fa9a4',7,3)
sign('SARDINES',0,-.056,-.6,.16,'7b3a36',.14,gap=.86)
sign('MMM',-.1,-.056,.5,.12,'7b3a36',.12,gap=1.15)

col('02   Tracks')
group('BedGround')
for y0,y1 in ((EDGE,WALL),(-15,FRONT)):
    rect((0,(y0+y1)/2,BED-.1),(27,y1-y0,.2),'6d5960')
    for _ in range(420):
        mark(R(-10,10),R(max(y0,-11)+.1,y1-.1),BED+.002,R(.03,.13),R(.02,.06),pick(['7f6a69','5b4954','8c7773','514250']),6,R(0,3),.3)
group('Rails')
for ys in ((2.92,3.92),(-6.2,-7.3)):
    for i in range(-17,18):
        if ys[0]>0 and i>13: continue
        x=i*.62; beam((x+R(-.03,.03),min(ys)-.42,BED+.05),(x+R(-.03,.03),max(ys)+.36,BED+.05),.25,pick(['5a4348','644b4b','4f3c46','6d5250']),.1)
    for y in ys:
        rect((0,y,BED+.12),(27,.19,.05),'4b3f4d'); rect((0,y,BED+.18),(27,.06,.1),'6d5a5f'); rect((0,y,BED+.245),(27,.12,.05),'b0a8a2')
# Seepage along the wall, a lost sneaker, and the mouse's front door
group('Puddles')
for x,y,l in ((1.35,4.12,.5),(-1.6,3.42,.42),(-3.4,4.14,.36),(3.6,3.45,.34)): puddle(x,y,l,BED+.105 if y<3.9 else BED,('4d404c','71858c','a9bfba'),0)
group('ActDrip',(1.4,WALL-.3,2.47))
spin(O,[(-.05,.012,.012),(-.035,.03,.03),(0,.034,.034),(.05,.012,.012),(.075,.003,.003)],'d5e6de',8)
group('MouseHole',(2.95,WALL-.03,BED))
panel([(-.2,0),(.2,0),(.2,.2)]+[(.2*cos(pi*i/8),.2+.17*sin(pi*i/8)) for i in range(1,8)]+[(-.2,.2)],-.012,'2a2237')
tube([(-.23,0,0),(-.23,0,.2)]+[(-.23*cos(pi*i/8),0,.2+.2*sin(pi*i/8)) for i in range(1,8)]+[(.23,0,.2),(.23,0,0)],.032,'d9b978',7)
rect((0,-.02,.52),(.26,.03,.15),PAPER,b=.01); sign('39',0,-.04,.475,.09,'7b3a36',.16)
rect((0,-.17,.012),(.34,.2,.024),'a8583f'); egg((.31,-.12,.07),(.07,.07,.07),'c9584a',n=9,m=6)
group('LostSneaker',(-2.55,4.1,BED+.02),(0,0,.5))
rect((0,0,.04),(.42,.17,.07),'f0dfc0',b=.02); egg((.09,0,.1),(.14,.085,.08),'4e7d86',n=10,m=6); egg((-.1,0,.15),(.11,.08,.12),'4e7d86',n=10,m=6); drum((-.11,0,.25),.06,.02,D,8)

col('03   Tunnel')
group('TunnelMouth')
rect((9,EDGE+.18,7.5),(2*(9-MOUTH),.34,17),'b39a83')
rect((9,3.3,9),(2*(9-MOUTH),2.2,13.9),'6b5a60')
rect((9,WALL+.1,.5),(2*(9-MOUTH),.3,3),'3a3047')
for i in range(9): rect((MOUTH+.3+i*.5,WALL-.07,.2),(.3,.05,2.1),tint('66545f',1-.07*i))
arch=[(3.3-1.02*cos(pi*i/12),1.35+.68*sin(pi*i/12)) for i in range(13)]
for (y,z),(v,w) in zip(arch,arch[1:]):
    poly([(MOUTH-.01,y,z),(MOUTH-.01,v,w),(MOUTH-.01,v,3.5),(MOUTH-.01,y,3.5)],'7a6468')
    beam((MOUTH-.03,y,z),(MOUTH-.03,v,w),.1,pick(MAROON),.24,.02)
rect((MOUTH-.01,2.21,.2),(.04,.16,2.4),'7a6468')
rect((MOUTH+.08,EDGE+.02,1.5),(.24,.2,4.8),'8d4a48',b=.05)
tiles(MOUTH+.2,12,.2,2.1,EDGE+.005,CREAM,gone=[(5.35,1.72,.22),(7.35,1.1,.2),(8.8,.7,.3)])
tiles(MOUTH+.2,12,0,.2,EDGE+.004,MAROON)
border(MOUTH+.2,12,2.1,EDGE-.004)
tiles(MOUTH+.2,12,2.53,3.13,EDGE+.005,CREAM)

col('04   Platform')
group('PlatformGround')
ground(-13,13,FRONT,1.38,CONCRETE,(2.3,2.1))
rect((0,1.62,-.13),(26,.7,.26),'c9ae95')
rect((0,FRONT-.05,-.5),(26,.12,.96),'8f766c')
for x,y,w,h,a,c in ((-1.5,-.2,1.5,.9,.04,'cbab92'),(4.6,-3.9,1.7,1.1,-.05,'b08f7f'),(6.3,-.4,1.2,1.7,.02,'b59684'),(-5.6,-3.9,2.1,1.2,.03,'b39282'),(1.5,-4.4,1.1,.7,.1,'cdae94')):
    q=[(x+u*w/2*cos(a)-v*h/2*sin(a)+R(-.05,.05),y+u*w/2*sin(a)+v*h/2*cos(a)+R(-.05,.05),.0008) for u,v in ((-1,-1),(.1,-1.05),(1,-1),(1,.2),(1,1),(-.2,1.04),(-1,1))]
    poly(q,c); tube([(u,v,.001) for u,v,_ in q+q[:1]],.008,'8d6d64',4)
for x,y,l,k in ((-5.4,-1.2,1.1,.2),(-3.6,-2.8,1.2,.14),(5.4,.9,.9,.2),(7,-2,1.2,.16),(4.3,-4.6,1.3,.16),(-7.5,-3.6,1.5,.2),(-2.8,.6,.8,.14),(3.3,1.1,.6,.2)):
    for f in (1,.7): mark(x,y,.0009+.0003*(1-f),l*f,l*.45*f,mix('bd9b86','8a6a66',k*(2-f)),17,R(-.4,.4),.2)
for _ in range(70): mark(R(-7,7.5),R(-4.6,1.2),.0016,R(.03,.07),R(.025,.05),pick(['8a6c66','a58573','7b6262']),8,0,.2)
for x,y,l in ((-5.8,-2.2,.9),(-1.1,-2.1,.7),(.9,-1.6,-.8),(2.7,.2,.6),(4.1,1.1,-.7),(3.1,-4.2,.9),(6.1,-2.3,-.9),(-3.9,-4.3,.8)): crack(x,y,l,z=.0014)
def bumps(y0,x0,x1):
    """The yellow strip along an edge. Its worn squares are paler."""
    n=round((x1-x0)/.6)
    for i in range(n):
        x=x0+(i+.5)*(x1-x0)/n; c=mix(pick([MUSTARD,'cb9743','dba953','c79a55']),'b59c86',R(0,.35))
        cut((x,y0+.26,.008),((x1-x0)/n-.02,.5,.05),c)
        for j in range(3):
            for k in range(3):
                u=x+(k-1)*.19; v=y0+.26+(j-1)*.16
                rings=[(u+r*cos(tau*q/6),v+r*sin(tau*q/6),z) for r,z in ((.062,.033),(.04,.058)) for q in range(6)]
                mesh(rings,[(q,(q+1)%6,(q+1)%6+6,q+6) for q in range(6)]+[range(6,12)],tint(c,1.12),True)
group('EdgeStrip')
bumps(1.39,-9,MOUTH); bumps(FRONT,-3,10)

col('05   Stair to the street')
FOOT=-4.15; RUN=.3; RISE=.27; STEPS=19
group('StairSide')
hatch=(-5.15,.33)
for i in range(STEPS):
    x=FOOT-(i+.5)*RUN; top=(i+1)*RISE
    rect((x,.76,top/2-.03),(RUN,1.4,top),'8a6f66')
    n=max(1,round((top-.04)/.2))
    for j in range(n):
        z=(j+.5)*(top-.04)/n
        for k in (-.25,.25):
            if abs(x+k*RUN-hatch[0])<.37 and z<.62: continue
            tile(x+k*RUN,z,RUN/2-.015,(top-.04)/n-.02,.05,grime(x,z,pick(MAROON if j<1 else CREAM)))
group('StairSteps')
for i in range(STEPS):
    x=FOOT-(i+.5)*RUN; top=(i+1)*RISE
    rect((x+.02,.76,top-.03),(RUN+.05,1.46,.07),pick(['b99c88','ad907e','c4a793']),b=.015)
    rect((x+RUN/2+.02,.76,top-.02),(.05,1.47,.075),pick([MUSTARD,'c2954f']))
    for _ in range(3): mark(x+R(-.08,.06),R(.2,1.4),top+.007,R(.02,.08),.012,pick(['8f7568','d2b69e']),6)
def slope(x): return (FOOT-x)/RUN*RISE
for y in (.02,1.5):
    beam((FOOT+.1,y,slope(FOOT)+.12),(-9.8,y,slope(-9.8)+.12),.1,GREEN,.34,.02)
    beam((FOOT+.1,y-.055,slope(FOOT)+.26),(-9.8,y-.055,slope(-9.8)+.26),.03,'6b9079',.03)
    for i in range(14):
        x=FOOT-.12-i*.41
        beam((x,y-.06,slope(x)+.1),(x-.03,y-.06,slope(x)+.16),.05,'7c9c80',.05)
group('StairRail')
for y in (.02,1.5):
    for x in (-4.95,-5.95,-6.95,-7.95):
        line((x,y,slope(x)+.2),(x,y,slope(x)+1.18),.036,GREEN,8); drum((x,y,slope(x)+.3),.07,.06,'5d8672',8)
    tube([(FOOT+.02,y,.62),(FOOT-.02,y,1.02),(FOOT-.22,y,1.36),(-5,y,slope(-5)+1.2),(-9.6,y,slope(-9.6)+1.2)],.052,'b0703f',9)
    tube([(FOOT-.1,y,slope(FOOT)+.72),(-9.6,y,slope(-9.6)+.66)],.028,GREEN,7)
# Newel posts, and a milk-glass globe on the near one
for y in (.02,1.5):
    rect((FOOT+.06,y,.52),(.2,.2,1.04),GREEN,b=.03); rect((FOOT+.06,y,.06),(.28,.28,.12),'335549',b=.02); rect((FOOT+.06,y,1.06),(.27,.27,.08),'5d8672',b=.02)
spin((FOOT+.06,.02,1.1),[(0,.07,.07),(.06,.06,.06),(.1,.13,.13),(.15,.14,.14)],'5d8672',12)
group('NewelGlow',(FOOT+.06,.02,1.41))
egg(O,(.2,.2,.2),'ffd98f',n=16,m=10)
# Daylight falling down the steps
group('DaylightGlow')
for i in range(2,STEPS):
    x=FOOT-(i+.5)*RUN; top=(i+1)*RISE; k=min(1,(i-1)/7); m=.42+.045*i; w=.26+.17*k
    for f,c,z in ((1,'d9ac7e',.019),(.7,'ecc591',.021)):
        if i<3 and f<1: continue
        a=max(.1,m-w*f)+R(-.02,.02); b=min(1.44,m+w*f)+R(-.02,.02); c=mix('bd9880',c,.3+.7*k)
        for u,v,q in ((-.105,.145,c),(.145,.197,mix(c,'ffe9bd',.45*k))): poly([(x+u,a+.03,top+z),(x+v,a,top+z),(x+v,b-.03,top+z),(x+u,b,top+z)],q)

# The way through: a service hatch under the stair, propped open for whoever needs it
group('ServiceHatch',(hatch[0],.03,hatch[1]))
rect((0,.05,0),(.66,.06,.6),'2a2237')
for z,r,c in ((.2,.045,'7f4f4a'),(-.14,.03,'566a68')): line((-.33,-.01,z),(.33,-.01,z),r,c,8)
for s in (-1,1):
    rect((s*.35,-.03,0),(.08,.13,.68),'6b9079',b=.015)
    for z in (-.3,.3): egg((s*.35,-.1,z),(.024,.014,.024),'c2b892',n=7,m=4)
for z in (-.3,.31): rect((0,-.03,z),(.78,.13,.07),'6b9079',b=.015)
rect((0,-.06,.45),(.56,.03,.17),PAPER,b=.01); sign('PUMPS',0,-.082,.4,.1,'7b3a36',.14)
mark_face(-.12,.012,.02,.21,.19,'5a3c40',14); mark_face(-.12,.01,.03,.13,.12,'8a5a44',12)
group('HatchGlow',(hatch[0],.03,hatch[1]))
egg((-.12,-.01,.06),(.05,.03,.055),'ffd68a',n=9,m=6)
group('HatchDoor',(hatch[0]-.35,-.08,hatch[1]),(0,0,-2.1))
rect((.32,0,0),(.62,.04,.6),'547d6b',b=.012)
for i in range(4):
    for t in (-1,1): rect((.32,t*.026,-.17+.1*i),(.42,.03,.045),'3a5d53',(t*.5,0,0))
egg((.57,.04,0),(.03,.03,.03),'d3a04a',n=8,m=5)
# Three notices pasted up at a cat's height
group('Flyers',(0,.035,0))
for x,z,a,c in ((-5.98,.98,.06,'d8b266'),(-6.47,1.22,-.07,'e6d3ae'),(-6.5,.52,.04,'c7755a')):
    rect((x,0,z),(.42,.012,.57),c,(0,a,0),.004)
    for j in range(3): rect((x,-.01,z+.19-.06*j),(.31-.07*(j%2),.008,.026),SHADE,(0,a,0))
    egg((x,-.008,z-.1),(.115,.008,.105),SHADE,n=12,m=5)
    for s in (-1,1): panel([(x+s*.105,z-.07),(x+s*.02,z),(x+s*.095,z+.06)],-.016,SHADE)
group('Saucer',(-4.52,-.27,0))
spin(O,[(0,.09,.09),(.045,.17,.17),(.06,.17,.17),(.03,.1,.1)],'e6d6b8',16,soft=False); mark(0,0,.034,.1,.1,'f6ecd2',14)

col('06   Steel')
def column(name,x,y,h=9.2):
    """Riveted steel, painted green too many times. Flanges face the camera and the track."""
    group(name,(x,y,0))
    rect((0,0,.05),(.72,.66,.1),'8a7568',b=.03); rect((0,0,.13),(.56,.5,.08),'2f4f46',b=.02)
    rect((0,0,h/2),(.09,.36,h),'335549')
    for s in (-1,1):
        rect((0,s*.19,h/2),(.46,.055,h),GREEN,b=.015)
        rect((0,s*.19,.62),(.475,.07,1.05),'34584d',b=.015)
        rect((0,s*.19,1.17),(.475,.072,.05),'c9a35a')
    for i in range(int(h/.3)):
        for s in (-1,1): egg((s*.165,-.222,.3+i*.3),(.026,.016,.026),'6b9079',n=6,m=4)
    for i in range(20): z=R(.15,6); chip(R(-.17,.17),-.2195-(z<1.14)*.008,z,R(.025,.07),pick(['8d5a48','6b9079','2f4f46','5d8672']))
column('ColumnLeft',-3.7,1.62); column('ColumnRight',3.28,1.62)
group('ColumnPlate',(3.28,1.38,2.02))
rect(O,(.74,.05,.34),PAPER,b=.02); rect((0,-.03,0),(.68,.02,.28),'8d4a48',b=.01); sign('39 AV',0,-.05,-.065,.13,PAPER,.13,gap=.9)
col('07   Waiting')
# A bench, with somebody's umbrella hooked over the arm
group('Bench',(-2.5,.98,0),(0,0,.05))
for x in (-.7,.7):
    for y in (-.22,.24): rect((x,y,.22),(.1,.1,.44),'4d4458',b=.015)
    beam((x,.24,.4),(x,.42,1.12),.09,'4d4458',.09); rect((x,0,.42),(.1,.62,.07),'5b5166',b=.015)
    tube([(x,-.26,.42),(x,-.27,.68),(x,-.16,.74),(x,.3,.74)],.035,'5b5166',8)
for i in range(4): rect((0,-.24+.155*i,.48),(1.66,.135,.06),pick(['b57a4a','c48a58','a86d43','bd8350']),b=.015)
for i in range(3): rect((0,.33+.055*i,.7+.17*i),(1.66,.05,.14),pick(['b57a4a','c48a58','a86d43']),(-.3,0,0),.015)
for _ in range(12): x=R(-.76,.68); mark(x,pick([-.24,-.085,.07,.225])+R(-.03,.03),.512,R(.03,.12),.008,'8c5638',6)
group('Umbrella',(-1.83,.36,.01),V((0,.34,.78)).to_track_quat('Z','Y').to_euler())
spin(O,[(.06,.01,.01),(.1,.025,.025),(.32,.085,.085),(.54,.1,.1),(.59,.045,.045)],'7f4a5e',9,soft=False)
drum((0,0,.04),.012,.11,'5c5963',6); rect((0,0,.49),(.2,.2,.045),'5f3548',(0,0,.4))
tube([(0,0,.57),(0,0,.77),(-.02,0,.85),(-.08,0,.88),(-.14,0,.84),(-.15,0,.76)],.027,'b0703f',8,3)
group('LunchBag',(-2.03,1.05,.51),(0,0,.3))
rect((0,0,.15),(.24,.16,.3),'bd8d5c',b=.012); rect((0,0,.32),(.25,.05,.09),'a97b4e',(.2,0,0)); mark_face(0,-.083,.15,.06,.06,'8f5f40')

# Payphone on the column
group('Payphone',(-3.7,1.36,1.68))
rect((0,-.1,0),(.66,.26,.98),'4e7480',b=.04)
rect((0,-.17,.62),(.78,.42,.24),'8d4a48',b=.04); sign('PHONE',0,-.39,.55,.13,PAPER,.13)
for s in (-1,1): rect((s*.37,-.17,.08),(.05,.4,.95),'5f8790',b=.015)
rect((.1,-.24,.02),(.38,.03,.78),'a9b4b0',b=.012)
for i in range(3):
    for j in range(4): rect((.1*i,-.262,.16-.1*j),(.07,.02,.07),'ece0c4')
rect((.1,-.26,.3),(.3,.02,.1),'d8b266'); rect((.2,-.26,-.3),(.12,.02,.08),D)
tube([(-.2,-.3,.3),(-.2,-.33,.2),(-.2,-.33,-.08),(-.2,-.3,-.18)],[.075,.045,.045,.075],D,9,3)
tube([(-.2,-.3,-.2),(-.21,-.32,-.44),(-.08,-.34,-.57),(.1,-.32,-.53),(.18,-.26,-.42)],.018,'8a8790',6,4)
rect((-.22,-.24,.4),(.12,.02,.1),'c9584a',(0,.2,0))

# Snack machine, with one bag that never quite dropped
group('SnackMachine',(5.95,1.42,0),(0,0,-.03))
rect((0,0,.05),(1.2,.78,.1),'4b3440')
rect((0,0,1.14),(1.26,.84,2.1),'ab4a3d',b=.05)
rect((0,-.4,2),(1.14,.08,.32),PAPER,b=.02); rect((0,-.44,2),(1.07,.03,.26),'8c3730',b=.01); sign('SNACKS',0,-.465,1.93,.15,PAPER,.13)
rect((-.16,-.415,1.2),(.88,.05,1.18),'4b3440',b=.02)
rect((.46,-.42,1.2),(.24,.04,1.14),'8c3730',b=.015)
for i in range(3): rect((.46,-.445,1.62-.1*i),(.15,.02,.06),pick(['e6d3ae','d8b266']))
rect((.46,-.445,1.18),(.05,.02,.14),D); rect((.46,-.445,.9),(.14,.02,.12),'8a8790',b=.01)
rect((-.16,-.42,.4),(.86,.04,.28),'2f2235',b=.02)
for x,c in ((-.4,'d8b266'),(.42,'4e7d86')): rect((x,-.425,.2 if x>0 else .19),(.17,.01,.12),c,(0,.2*x,0))
for z in (.16,.19): rect((0,-.425,z),(1.1,.02,.012),'7d332c')
for _ in range(9): x=R(-.55,.5); z=pick([R(.1,.25),R(.55,.6),R(1.82,1.84)]); panel([(x-.04,z),(x+.04,z-.01),(x+.05,z+.015)],-.4215,'d07c62')
group('SnackGlow',(5.95,1.42,0),(0,0,-.03))
rect((-.16,-.441,1.2),(.78,.01,1.08),'ffd48a')
group('Snacks',(5.95,1.42,0),(0,0,-.03))
def packet(x,z,c,y=-.47):
    k=.1
    panel([(x-k,z),(x+k,z),(x+k*.86,z+.05),(x+k*.86,z+.22),(x+k,z+.27),(x-k,z+.27),(x-k*.86,z+.22),(x-k*.86,z+.05)],y,c)
    mark_face(x,y-.004,z+.135,k*.6,.062,pick([PAPER,'f0d890'])); panel([(x-k*.8,z+.215),(x+k*.8,z+.215),(x+k*.8,z+.235),(x-k*.8,z+.235)],y-.004,tint(c,1.25))
tones=['4e7d86','c06a43','7c8a4c','8d4a48','b98a3e','7f5a78','5d8672']
for j in range(3):
    z=.72+.35*j
    rect((-.16,-.45,z-.02),(.78,.05,.035),'8a6a5c')
    for i in range(3):
        if (i,j)!=(1,1): packet(-.41+.25*i,z,tones[(i*3+j*2)%7])
group('ActSnack',(5.95-.16,.95,1.07))
packet(0,0,'c9584a',0)
group('ActFlap',(5.95-.16,.975,.53),(0,0,-.03))
rect((0,0,-.1),(.76,.025,.2),'8a6a68',b=.008); rect((0,-.018,-.16),(.24,.012,.03),'c9b9a0')

# Gumballs
group('Gumballs',(6.95,1.18,0))
drum((0,0,.03),.24,.06,'4b3440',14); drum((0,0,.36),.055,.62,'8a8790',10)
rect((0,0,.8),(.38,.34,.36),'c08a3c',b=.05); rect((0,-.18,.8),(.18,.03,.2),'e6d3ae',b=.01); drum((0,-.2,.84),.045,.03,'8a8790',10,(pi/2,0,0)); rect((0,-.21,.7),(.12,.04,.07),D)
spin((0,0,.98),[(0,.2,.2),(.05,.22,.22)],'8a5b2c',14)
egg((0,0,1.27),(.29,.29,.29),'c2d0c6',n=16,m=10)
for i in range(60):
    a=pi*(.95+1.09*(i*.618%1)); e=-1.1+.025*i+R(-.04,.04); k=.255
    egg((k*cos(a)*cos(e),k*sin(a)*cos(e),1.27+k*sin(e)),(.055,.055,.055),pick(['c9584a','d8b266','5d8672','4e7d86','e9dcc0','b0703f','8d5a78']),n=7,m=5)
spin((0,0,1.5),[(0,.16,.16),(.05,.17,.17),(.1,.06,.06),(.15,.04,.04)],'c08a3c',12)

col('08   Left lying around')
# The busker has stepped away: case, stool, cap and a promise
# Half the case's width on the player's side and on the hinge side, which is nearly straight
GUITAR=[(-1,0,0),(-.97,.2,.24),(-.86,.36,.39),(-.66,.42,.42),(-.44,.36,.42),(-.27,.28,.42),(-.12,.32,.42),(.02,.33,.42),(.15,.24,.37),(.24,.13,.2),(.6,.11,.11),(.7,.16,.16),(.92,.15,.15),(.97,.05,.05)]
def outline(z,g=0):
    return [(x*(1-g*.6),w-g if w>.05 else w,z) for x,_,w in GUITAR]+[(x*(1-g*.6),-w+g if w>.05 else -w,z) for x,w,_ in GUITAR[::-1]]
case=group('GuitarCase',(3.7,-2.15,0),(0,0,.16),empty=True)
group('CaseTray',parent=case)
loft([outline(0,.03),outline(.03),outline(.2),outline(.2,.035),outline(.09,.05)],'5b3f45',False)
poly(outline(.095,.05),'97474a')
tube(outline(.2,.015)+outline(.2,.015)[:1],.018,'c9a35a',6)
for x,y,c in [(R(-.85,-.2),R(-.22,.22),c) for c in ['e5b04c','d8b266','c9d0c4','e5b04c','c0703f','c9d0c4','e5b04c','d8b266','e5b04c']]: drum((x,y,.107),.042,.018,c,9)
for x,y,a in ((-.5,.05,.5),(-.3,-.1,-.4)): rect((x,y,.11),(.24,.11,.008),'a3b48a',(0,.05,a)); mark(x,y,.116,.03,.03,'6f8560',8)
# A handle and catches in front, and a strap that keeps the lid from falling back
tube([(-.42,-.36,.1),(-.4,-.45,.1),(-.14,-.45,.1),(-.12,-.33,.1)],.026,'8a5b2c',7,3)
for x,y in ((-.68,-.425),(.02,-.335)): rect((x,y,.13),(.09,.03,.11),'d3a04a',b=.008)
tube([(-.96,.02,.2),(-.97,.24,.31),(-.96,.53,.52)],.018,'8a5b2c',6,3)
group('ActCaseLid',(0,.41,.2),(-1.95,0,0),case)
lid=lambda z,g=0:[(x,y-.41,q) for x,y,q in outline(z,g)]
loft([lid(.13,.04),lid(.1),lid(0),lid(0,.035),lid(.07,.05)],'5b3f45',False)
poly(lid(.066,.05),'a8504f')
tube(lid(0,.015)+lid(0,.015)[:1],.018,'c9a35a',6)
for x in (-.62,-.05): rect((x,-.02,0),(.15,.1,.05),'d3a04a',b=.01)
rect((-.52,-.43,.05),(.5,.34,.012),'f3e4c2',(0,0,.08))
for x0,y0,x1,y1 in ((-.7,-.36,-.4,-.38),(-.68,-.44,-.36,-.46),(-.66,-.52,-.5,-.53)): line((x0,y0,.042),(x1,y1,.042),.012,'7b3a36',5)
group('BuskerNote',(2.38,-2.68,0),(-.32,0,.2))
rect((0,0,.2),(.62,.025,.38),'e8cfa0',b=.008); sign('BACK',0,-.02,.22,.12,'5b3f45',.13); sign('IN 5',0,-.02,.06,.12,'a8483d',.13)
group('Stool',(5.2,-1.35,0),(0,0,.4))
for s in (-1,1):
    for t in (-1,1): line((s*.24,t*.24,0),(s*.13,t*.13,.6),.035,'995c3f',7)
    line((s*.2,-.2,.24),(s*.2,.2,.24),.022,'b57a4a',6); line((-.18,s*.18,.32),(.18,s*.18,.32),.022,'b57a4a',6)
spin((0,0,.6),[(0,.26,.26),(.03,.29,.29),(.08,.29,.29),(.1,.26,.26)],'c48a58',18)
egg((.02,.02,.72),(.22,.2,.1),'5f7f86',n=14,m=8); spin((0,-.04,.7),[(0,.25,.27),(.03,.24,.26)],'4c686f',14); egg((.02,.02,.82),(.03,.03,.025),'d8b266',n=7,m=5)

# Mopping up: bucket, wringer, mop and a warning cat
group('MopBucket',(-4.2,-1.7,0),(0,0,.35))
for x in (-.24,.24):
    for y in (-.17,.17): drum((x,y,.05),.05,.05,D,9,(pi/2,0,0))
loft([[(sx*(.24+k),sy*(.17+k),z) for sx,sy in ((-1,-1),(1,-1),(1,1),(-1,1))] for z,k in ((.1,0),(.52,.07),(.52,.03),(.4,.02))],'cf9f3f',False)
rect((0,0,.41),(.52,.38,.02),'7d8a88'); rect((0,0,.53),(.68,.5,.05),'dfb557',b=.015)
rect((-.16,0,.62),(.3,.42,.2),'b98a35',b=.03); beam((-.28,.02,.68),(-.36,.2,1.06),.05,'5c5963')
tube([(.08,-.02,.46),(.5,-.5,1.72)],.03,'c48a58',8)
for i in range(11): a=tau*i/11; tube([(.12,-.05,.62),(.1+.09*cos(a),.09*sin(a),.55),(.09+.15*cos(a),.14*sin(a),.42)],.035,pick(['d9c8ac','c8b59a','e4d6bc']),6,2)
group('WetFloor',(-3.05,-2.5,0),(0,0,.12))
for s in (-1,1): beam((0,s*.24,0),(0,s*.03,.86),.5,'dba63f',.04,.01)
rect((0,-.015,.86),(.3,.1,.07),'dba63f',b=.02)
group('WetFloorCat',(-3.05,-2.5,0),(0,0,.12))
def slant(pts,w,c): tube([(x,-.27+.244*z,z) for x,z in pts],w,c,6,2)
slant([(-.1,.3),(.02,.38),(.1,.5)],[.05,.07,.055],D); slant([(-.12,.3),(-.2,.42),(-.15,.52)],.018,D)
slant([(.02,.38),(.14,.36),(.2,.42)],.02,D); slant([(-.06,.32),(.06,.24),(.16,.27)],.02,D)
egg((.12,-.27+.244*.55,.55),(.075,.03,.065),D,n=10,m=6)
for s in (-1,1): panel([(.12+s*.07,.56),(.12+s*.01,.6),(.12+s*.06,.67)],-.14,D)
group('Spill')
for x,y,l in ((-3.75,-2.8,.62),(-2.9,-3.2,.42),(-4.5,-2.25,.3),(-2.2,-3.4,.16)): puddle(x,y,l,.002,turn=-.3)
group('FloorDrain',(-2.75,-3.45,0),(0,0,.1))
drum((0,0,.008),.36,.02,'845f59',22); drum((0,0,.016),.31,.02,IRON,22)
for i in range(-3,4): rect((i*.085,0,.03),(.04,2*sqrt(.3**2-(i*.085)**2)-.04,.014),'866966')

# Newspaper box and the evening bundles
group('NewsBox',(-5.55,-2.6,0),(0,0,.14))
for x in (-.24,.24):
    for y in (-.18,.18): rect((x,y,.14),(.06,.06,.28),'4d4458')
rect((0,0,.72),(.68,.54,.92),'50707a',b=.04); rect((0,.02,1.2),(.72,.5,.1),'5f8790',b=.03)
rect((0,-.27,.63),(.54,.03,.42),'39505a',b=.012); rect((0,-.29,.63),(.44,.02,.33),'e6d3ae'); rect((-.07,-.302,.61),(.24,.01,.2),SHADE)
for i in range(4): rect((.14,-.302,.71-.05*i),(.1,.01,.016),SHADE)
rect((0,-.302,.76),(.38,.01,.045),SHADE); sign('NEWS',0,-.285,.97,.14,PAPER,.13); beam((-.2,-.32,.89),(.2,-.32,.89),.04,'b9b4a8')
def stack(name,p,a,n):
    group(name,p,(0,0,a))
    for i in range(n): cut((R(-.015,.015),R(-.015,.015),.03+.055*i),(.62,.44,.05),pick(['e6c89a','cfad83','f0d5a6','dcbb8e']),R(-.05,.05),.012)
    t=.055*n
    rect((-.1,.03,t+.006),(.26,.18,.006),SHADE); rect((0,.17,t+.006),(.52,.04,.006),'754d4e')
    for i in range(4): rect((.17,.09-.05*i,t+.006),(.18,.016,.006),'88615b')
    rect((0,0,t/2+.008),(.03,.47,t+.014),'b0703f')
    rect((0,0,t/2+.008),(.65,.03,t+.014),'b0703f')
stack('BundleOne',(4.95,-3.75,0),.3,6); stack('BundleTwo',(5,-3.71,.33),-.12,4); stack('BundleThree',(5.55,-3.15,0),-.35,4)

# Litter basket
group('LitterBasket',(5.72,-2.05,0))
drum((0,0,.44),.3,.84,'3d3448',16,r2=.37)
for i in range(20):
    a=tau*i/20; beam((.33*cos(a),.33*sin(a),.03),(.41*cos(a+.1),.41*sin(a+.1),.92),.045,'52796a',.02)
for z,r in ((.05,.34),(.34,.365),(.64,.39),(.92,.42)): loop(0,0,z,r,.028,'6b9079',22)
for i,c in enumerate(['e6d3ae','b9624a','d9c29a','8fa5a0','c79a55','f0e0bd','a98a76']): a=tau*i/7; egg((.2*cos(a),.2*sin(a),.87+R(0,.07)),(R(.1,.14),R(.1,.13),R(.09,.12)),c,n=7,m=5)
egg((0,0,.96),(.12,.11,.09),'efe0c0',n=7,m=5)

# Loose sheets and a cup, light enough to ride the draft
def sheet(name,p,a,s=1.):
    group(name,p,(0,0,a))
    for q in (-1,1):
        z=lambda x:.012+.05*abs(sin(x*2.2))+.02*(x*q>.3)
        xs=[q*.42*s*i/4 for i in range(5)]
        for u,v in zip(xs,xs[1:]): poly([(u,-.29*s,z(u)),(v,-.28*s,z(v)),(v,.28*s,z(v)),(u,.29*s,z(u))],'f3e1ba' if q<0 else 'ead3a6')
        for f in (.006,-.006):
            poly([(q*.07*s,.17*s,z(.07)+f),(q*.37*s,.17*s,z(.37)+f),(q*.37*s,.23*s,z(.37)+f),(q*.07*s,.23*s,z(.07)+f)],SHADE)
            if q<0: poly([(-.36*s,-.1*s,z(.36)+f),(-.2*s,-.1*s,z(.2)+f),(-.2*s,.12*s,z(.2)+f),(-.36*s,.12*s,z(.36)+f)],'7b6470')
            for i in range(6): y=(.12-.06*i)*s; a0=.17 if q<0 and i<4 else .36; poly([(q*.07*s,y,z(.07)+f),(q*a0*s,y,z(a0)+f),(q*a0*s,y+.018*s,z(a0)+f),(q*.07*s,y+.018*s,z(.07)+f)],'947069')
sheet('ActPaper0',(2.25,.72,.005),.5); sheet('ActPaper1',(-1.6,-2.1,.005),-.75,.85); sheet('ActPaper2',(-2.62,.92,.515),.12,.8); sheet('ActPaper3',(4.45,-.1,.005),-1.1,.9)
group('ActPaperBall',(1.3,-2.75,.15))
loft([[(.16*R(.68,1.14)*cos(e)*cos(tau*i/9),.16*R(.68,1.14)*cos(e)*sin(tau*i/9),.16*R(.8,1.05)*sin(e)) for i in range(9)] for e in (-1.4,-.8,-.2,.35,.9,1.4)],
    [pick(['f3e1ba','ead3a6','f0dcb2','dcc59a','c9ae88']) for _ in range(54)],False)
cup=group('ActCup',(1.75,-1.1,.005),(0,0,.7),empty=True)
group('ActCupRoll',(0,0,0),(0,pi/2-.133,0),cup)
spin(O,[(.6375,.08,.08),(.6375,.085,.085),(.9375,.125,.125),(.9375,.115,.115),(.68,.078,.078)],'efe0c0',16,soft=False)
spin(O,[(.74,.1,.1),(.86,.116,.116)],'4e7d86',16,soft=False)
for i in range(8): a=tau*i/8; egg((.112*cos(a),.112*sin(a),.8),(.018,.018,.03),PAPER,n=6,m=4)
# Chalk noughts and crosses, and grubby prints from the hatch
group('Chalk',(-.35,-3.35,.003),(0,0,-.3))
for t in (-.2,.2): line((t,-.62,0),(t+R(-.03,.03),.6,0),.014,'f9d5a6',5); line((-.6,t,0),(.61,t+R(-.03,.03),0),.014,'f8d6aa',5)
for x,y in ((-.4,.4),(.02,0),(.4,.38)): line((x-.11,y-.11,0),(x+.11,y+.1,0),.015,'efb29e',5); line((x-.1,y+.11,0),(x+.1,y-.12,0),.015,'efb29e',5)
for x,y in ((-.4,-.4),(-.39,.02),(.4,-.41)): loop(x,y,0,.115,.014,'d8dcc0',14)
group('PawPrints')
for i in range(9):
    k=i/8; x=-4.95+3.2*k; y=-.55-.85*sin(k*2.3)+(.1 if i%2 else -.1); a=-.75+1.3*k
    c=mix('6e5052','a5836f',k)
    mark(x,y,.0018,.085,.07,c,9,a)
    for j in (-1.2,-.4,.4,1.2): mark(x+.125*cos(a+j*.62),y+.125*sin(a+j*.62),.0018,.03,.024,c,7,a)
group('ExitSign',(-3.7,1.38,2.98))
rect(O,(.98,.05,.36),PAPER,b=.02); rect((0,-.03,0),(.92,.02,.3),GREEN,b=.01); sign('EXIT',.14,-.05,-.075,.15,PAPER,.13)
ink([(-.2,0),(-.4,0)],-.05,.02,PAPER,1); ink([(-.31,.09),(-.41,0),(-.31,-.09)],-.05,.02,PAPER,1)

col('09   Lamps')
LAMPS=[(.47,.8,3.35),(-4.85,1.05,3.55),(4.55,.55,3.25)]
TOP=5.6
group('LampRods')
for x,y,z in LAMPS: line((x,y,TOP),(x,y,9.3),.03,'4b3f4d',6); drum((x,y,TOP),.06,.12,'6a5560',8)
for i,(x,y,z) in enumerate(LAMPS):
    swing=group('ActLamp%d'%i,(x,y,TOP),empty=True)
    k=z-TOP; r=.36
    group('LampShade%d'%i,parent=swing)
    line(O,(0,0,k+.25),.022,D,6)
    spin((0,0,k),[(.3,.05,.05),(.26,.09,.09),(.14,.12,.12),(.07,r*.6,r*.6),(-.04,r*.94,r*.94),(-.09,r,r),(-.12,r,r),(-.09,r*.94,r*.94),(.03,r*.4,r*.4)],'4a7a66',22)
    loop(0,0,k-.105,r,.017,'e8d6b3',24)
    drum((0,0,k-.1),.12,.1,'8a5b2c',12)
    egg((0,0,k-.32),(.19,.19,.2),'c9b08c',n=12,m=8)
    group('LampGlow%d'%i,parent=swing)
    egg((0,0,k-.32),(.205,.205,.215),'ffdc96',n=16,m=10)
# Brass lamps lean out over the name and the poster
WALL_LAMPS=[(-.9,2.72),(.7,2.72),(3.2,2.02)]
group('BrassLamps')
for x,z in WALL_LAMPS:
    drum((x,WALL-.05,z),.07,.06,'8a5b2c',10,(pi/2,0,0))
    tube([(x,WALL-.06,z),(x,WALL-.18,z+.14),(x,WALL-.34,z+.18),(x,WALL-.42,z+.1)],.022,'b98a45',7,3)
    spin((x,WALL-.44,z-.04),[(.16,.04,.04),(.1,.07,.07),(0,.17,.17),(-.02,.17,.17),(.06,.06,.06)],'b98238',14,(.35,0,0))
group('BrassGlow')
for x,z in WALL_LAMPS: egg((x,WALL-.46,z-.1),(.095,.095,.1),'ffdc96',n=10,m=6)

# Glass set in the sidewalk overhead. It is never seen: it only shapes the daylight on the platform.
group('Skylight',(.38,-1.1,9),(0,0,.1))
A=4.2; B=2.4
for x0,x1,y0,y1 in ((-14,-A,-9,8),(A,14,-9,8),(-A,A,B,8),(-A,A,-9,-B)): rect(((x0+x1)/2,(y0+y1)/2,0),(x1-x0,y1-y0,.1),SHADE)
for x in (-2.1,0,2.1): rect((x,0,0),(.15,2*B,.1),SHADE)
rect((0,-.4,0),(2*A,.15,.1),SHADE)
for _ in range(34):
    x=pick([R(-A,A),R(-A,-2),R(2.2,A)]); y=pick([-B,B,B,-.4])+R(-.5,.5)*pick([1,.4]); a=R(0,tau); d=R(.2,.42)
    leaf((x,y,0),(x+d*cos(a),y+d*sin(a),.02),d*.3,SHADE)

col('10   The train')
# Two cars, nose at the origin, running toward -X with the lit side to the platform
CAR=8.6; W=.97
train=group('ActTrain',(7,3.2,0),empty=True)
SKIN='a9b0aa'
def ring(x,k=1.):
    half=[(-.86,-.55),(-.96,-.4),(-.99,.3),(-.97,1.1),(-.88,1.42),(-.66,1.62),(-.34,1.72)]
    return [(x,y*k,.55+(z-.55)*(1-(1-k)*.6)) for y,z in half+[(-y,z) for y,z in half[::-1]]]
group('TrainShell',parent=train)
for x0 in (0,CAR+.3):
    nose=x0==0
    loft([ring(x0+a,k) for a,k in (((0,.78),(.05,.86),(.16,.93),(.36,.98),(.6,1)) if nose else ((0,.95),(.06,1)))]+[ring(x0+CAR-.06),ring(x0+CAR,.95)],SKIN)
    rect((x0+CAR/2,0,-.62),(CAR-.5,1.6,.24),D)
    rect((x0+CAR/2+.2,0,1.745),(CAR-1.2,1.1,.08),'7f8887',b=.03)
    for y in (-.8,-.68,.68,.8): rect((x0+CAR/2+.2,y,1.49-(abs(y)-.68)*1.1),(CAR-1,.05,.05),'8b938f')
    for a in (2.2,6.4):
        rect((x0+a,0,1.84),(1.7,.84,.18),'8f9893',b=.05)
        for i in range(5): rect((x0+a-.6+.3*i,0,1.94),(.14,.6,.03),'5c5f6b')
    for a in (3.9,4.3,4.7): spin((x0+a,0,1.78),[(0,.13,.13),(.09,.13,.13),(.12,.17,.17),(.16,.05,.05)],'9aa29b',12)
    for _ in range(26): x=R(.7,CAR-.6); y=R(-.75,.5); mark(x0+x,y,1.79 if abs(y)<.5 else 1.47-(abs(y)-.68)*1.2,R(.08,.4),R(.012,.04),pick(['6d7272','b7bdb2']),7,0,.3)
rect((CAR+.15,0,.45),(.36,1.5,1.9),D)
group('TrainTrim',parent=train)
for x0 in (0,CAR+.3):
    a=x0+(.46 if x0==0 else .1); b=x0+CAR-.1
    for z,h,c in ((-.03,.28,'a9503f'),(.145,.06,'dcb468'),(1.3,.1,'a9503f')): rect(((a+b)/2,-W-.02,z),(b-a,.03,h),c)
    for z in (-.44,-.36,-.28,-.2): rect(((a+b)/2,-W+.005,z),(b-a,.03,.03),'8b9797')
    for d in (1.95,4.3,6.65):
        rect((x0+d,-W-.02,.5),(1.12,.04,1.6),'4a4658',b=.03)
        for q in (-1,1):
            rect((x0+d+q*.265,-W-.045,.5),(.5,.03,1.52),'c3c8bd',b=.02)
            rect((x0+d+q*.265,-W-.06,-.03),(.5,.02,.28),'a9503f'); rect((x0+d+q*.265,-W-.06,.145),(.5,.02,.06),'dcb468')
            rect((x0+d+q*.265,-W-.063,.72),(.36,.02,.76),'4a4658',b=.015)
    for d,w in ((.98,.52),(3.13,1.04),(5.47,1.04),(7.82,1.04)):
        rect((x0+d,-W-.03,.74),(w+.12,.04,.76),'4a4658',b=.03)
group('TrainGlow',parent=train)
for x0 in (0,CAR+.3):
    for d in (1.95,4.3,6.65):
        for q in (-1,1): rect((x0+d+q*.265,-W-.076,.72),(.29,.012,.69),'ffd68a')
    for d,w in ((.98,.52),(3.13,1.04),(5.47,1.04),(7.82,1.04)): rect((x0+d,-W-.055,.74),(w,.012,.64),pick(['ffd68a','ffdc96','ffd27e']))
# What the riders left behind the glass: straps, seat backs, a hat, a parcel, a plant
group('TrainRiders',parent=train)
for x0 in (0,CAR+.3):
    for d in (3.13,5.47,7.82):
        for i in range(3):
            x=x0+d-.32+.32*i
            line((x,-W-.066,1.05),(x,-W-.066,.93),.012,'8a5b4e',4); tube([(x+.045*cos(tau*q/8),-W-.066,.885+.045*sin(tau*q/8)) for q in range(9)],.011,'8a5b4e',4)
            rect((x,-W-.064,.49),(.28,.01,.15),pick(['c9713f','b9623c']),b=.004)
        line((x0+d+.46,-W-.066,.42),(x0+d+.46,-W-.066,1.06),.013,'b98a45',4)
    x=x0+3.0; panel([(x-.16,.57),(x+.16,.57),(x+.09,.61),(x+.07,.72),(x-.07,.72),(x-.09,.61)],-W-.071,'6b4a52')
    x=x0+5.75; panel([(x-.12,.57),(x+.12,.57),(x+.12,.77),(x-.12,.77)],-W-.071,'a9774a'); rect((x,-W-.073,.67),(.03,.004,.2),'e9dcc0')
    x=x0+7.6; panel([(x-.06,.57),(x+.06,.57),(x+.08,.68),(x-.08,.68)],-W-.071,'a8503f')
    for a in (-.9,-.4,.1,.6,1.0): panel([(x-.015,.68),(x+.015,.68),(x+.17*sin(a),.68+.2*cos(a))],-W-.071,'5d7a4c')
# The front, painted facing -Y and turned to lead
group('TrainFace',(0,0,0),(0,0,-pi/2),train)
rect((0,-.02,.5),(1.3,.06,1.75),'b7bfb8',b=.05)
rect((0,-.05,-.03),(1.42,.05,.28),'a9503f',b=.02); rect((0,-.055,.145),(1.42,.05,.06),'dcb468')
for x,w in ((-.45,.42),(0,.34),(.45,.42)): rect((x,-.06,.76),(w,.05,.66),'4a4658',b=.04)
for s in (-1,1):
    panel([(s*.45-.14,.5),(s*.45+.02,.5),(s*.45+.12,1.0),(s*.45-.04,1.0)],-.09,'8fa5ab')
    drum((s*.5,-.07,-.26),.15,.08,'4a4658',16,(pi/2,0,0))
rect((0,-.06,1.29),(1.2,.06,.42),D,b=.03)
rect((0,-.05,-.5),(1.3,.2,.16),D,b=.03); rect((0,-.16,-.52),(.2,.3,.14),'5c5963',b=.03)
group('TrainFaceGlow',(0,0,0),(0,0,-pi/2),train)
rect((0,-.09,.76),(.24,.01,.56),'ffd68a')
for s in (-1,1): egg((s*.5,-.11,-.26),(.115,.05,.115),'ffdf9c',n=14,m=7)
for a,x in (('3',-.5),('9',.08)):
    for path in STROKES[a]: ink([(x+.64*u,1.15+.28*v) for u,v in path],-.1,.034,'ffc866',1)

# Before it comes: light down the tunnel, and glints running along the far rail
group('ActTunnelGlow',(MOUTH+1.5,WALL-.12,0))
for x,c in ((0,'86604f'),(.3,'b9804f'),(.62,'ffd68a')):
    panel([(3,-1),(3,2)]+[(x+.32*(k/8-.45)**2*4+R(-.03,.03),2-3*k/8) for k in range(9)],-.02*x,c)
for i in range(3):
    group('ActGlintGlow%d'%i,(MOUTH-.4,3.92 if i%2==0 else 2.92,BED+.277))
    poly([(-.55,-.03,0),(0,-.055,0),(.55,-.03,0),(.55,.03,0),(0,.055,0),(-.55,.03,0)],'ffdf9c')
