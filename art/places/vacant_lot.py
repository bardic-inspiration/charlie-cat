"""The vacant lot: Tabs' skate spot between a painted warehouse and the railroad."""
from mathutils.geometry import tessellate_polygon
WALL=3.2                                  # face of the warehouse
FENCE=(1.72,3.2,0); TURN=(0,0,-.42)       # the fence and the tracks share this corner and angle
RUN=(-3.7,-1.42,0); HEADING=(0,0,-.095)   # the skate line, measured from the foot of the quarter pipe
SWEEP=radians(75); CURVE=1.9; TOP=CURVE*(1-cos(SWEEP))
KICK=4.2; LIP=radians(45); BEND=2.2
PLY=['c99c66','d2a872','bd8f5e','c79763']

def along(p,frame,turn):
    """A point given in the fence's or the skate line's own space, in the world's."""
    return tuple(Euler(turn).to_matrix()@V(p)+V(frame))
def spline(pts,sub=5,closed=True):
    n=len(pts); path=[]
    for i in range(n if closed else n-1):
        a,b,h,j=[V(pts[(i+k)%n if closed else min(n-1,max(0,i+k))]) for k in (-1,0,1,2)]
        for k in range(sub):
            t=k/sub
            path.append(tuple(b+.5*((h-a)*t+(2*a-5*b+4*h-j)*t*t+(3*b-a-3*h+j)*t*t*t)))
    return path if closed else path+[tuple(pts[-1])]
def disc(x,z,r,rz=None,n=20): return [(x+r*cos(tau*i/n),z+(rz or r)*sin(tau*i/n)) for i in range(n)]
def ribbon(pts,w):
    """A brush stroke with round ends, as polygons."""
    out=[disc(x,z,w/2,n=8) for x,z in pts]
    for a,b in zip(pts,pts[1:]):
        d=(V(b)-V(a)).normalized()*w/2
        out.append([(a[0]+d.y,a[1]-d.x),(b[0]+d.y,b[1]-d.x),(b[0]-d.y,b[1]+d.x),(a[0]-d.y,a[1]+d.x)])
    return out
def slab(outline,z0,z1,c):
    """A flat shape with some thickness, lying down."""
    loft([[(x,y,z) for x,y in outline] for z in (z0,z1)],c,False)
def pad(p,s,c,rot=O,k=.42,n=22,m=8):
    """A stuffed cushion: a box with everything rounded off."""
    x,y,z=(i/2 for i in s); f=lambda v: abs(v)**k*(1 if v>0 else -1)
    rings=[]
    for i in range(m+1):
        e=radians(-84+168*i/m)
        rings.append([(x*f(cos(e))*f(cos(tau*j/n+.01)),y*f(cos(e))*f(sin(tau*j/n+.01)),z*f(sin(e))) for j in range(n)])
    loft(rings,c,True,p,rot)

col('01   The painted warehouse')
DOOR=(-.92,1.12,.4,2.62)
group('WarehouseBricks')
brick_wall(-6.22,1.7,0,4.48,WALL,holes=(DOOR,(-5.42,-3.58,4.16,6.08)))
rect((-3.6,WALL+.35,6.3),(10.6,.6,4.2),'a4604c'); rect((-7.5,WALL+.35,2.2),(2.6,.6,4.5),'a4604c')
for j in range(24):
    for i in range(13 if j>13 else 2):
        x=-7.7+i*.74-(.37 if j%2 else 0); z=j*.32
        if -5.5<x+.36<-3.5 and 4.4<z<6: continue
        panel([(x+.012,z+.012),(min(1.7,x+.728),z+.012),(min(1.7,x+.728),z+.308),(x+.012,z+.308)],WALL+.04,pick(BRICK))
rect((-3.6,WALL-.02,7.72),(10.8,.34,.2),'d09070',b=.03)
for i in range(10):
    rect((-7.4+i*.98,WALL-.1,.15),(.96,.2,.3),pick(['8d6463','976b64','85605f']),b=.03)
group('Mural')
courses=[]
for j in range(14):
    x=-7.7-(.37 if j%2 else 0)
    while x<-1.12:
        courses.append((max(x,-7.7)+.013,min(x+.74,-1.04)-.013,j*.32+.013,(j+1)*.32-.013)); x+=.74
coats=0
def convex(s):
    """The shape itself if it has no hollows, or else its triangles."""
    turns=[(b[0]-a[0])*(c[1]-b[1])-(b[1]-a[1])*(c[0]-b[0]) for a,b,c in zip(s,s[1:]+s[:1],s[2:]+s[:2])]
    if min(turns)>=0 or max(turns)<=0: return [s]
    return [[s[i] for i in t] for t in tessellate_polygon([[V((x,z,0)) for x,z in s]])]
def paint(shapes,c,bare=.03,worn=.1):
    """Paint outlines onto the bricks one at a time, so the mortar and the missed bricks show."""
    global coats
    coats+=1
    tris=[t for s in shapes for t in convex(s)]
    boxes=[(min(p[0] for p in t),max(p[0] for p in t),min(p[1] for p in t),max(p[1] for p in t)) for t in tris]
    for l,r,s,t in courses:
        if R(0,1)<bare: continue
        k=c((l+r)/2,(s+t)/2) if callable(c) else c
        k=tint(mix(k,'b96a52',worn*R(.5,1.5)),R(.955,1.04))
        for tri,(a,b,d,e) in zip(tris,boxes):
            if a>r or b<l or d>t or e<s: continue
            for axis,edge,side in ((0,l,1),(0,r,-1),(1,s,1),(1,t,-1)):
                kept=[]
                for p,q in zip(tri,tri[1:]+tri[:1]):
                    u=(p[axis]-edge)*side; v=(q[axis]-edge)*side
                    if u>=0: kept.append(p)
                    if u*v<0: kept.append(tuple(p[i]+(q[i]-p[i])*u/(u-v) for i in (0,1)))
                tri=kept
                if len(tri)<3: break
            if len(tri)>2: panel(tri,WALL-.063-coats*.0011,k)
# An old evening sky, rolled on in bands and let run at the bottom
def sky(x,z):
    z+=.16*sin(x*1.7)
    return mix('e0b08d','8fb3aa',min(1,max(0,(z-.75)/.6))) if z<1.6 else mix('8fb3aa','5b7f97',min(1,(z-1.6)/2.))
edge=[(-7.3,.5),(-6.4,.38),(-5.5,.56),(-4.6,.42),(-3.4,.6),(-2.4,.4),(-1.5,.55),(-1.1,.9),(-1.16,2.),(-1.08,3.2),(-1.3,3.72),(-2.3,3.84),(-3.2,3.74),(-4.3,3.9),(-5.4,3.84),(-6.4,3.95),(-7.4,3.7),(-7.6,2.2)]
paint([spline(edge)],sky,.05,.2)
paint([s for x,l in [(-6.3,.24),(-5.1,.2),(-4.05,.3),(-2.95,.22),(-1.8,.3),(-1.35,.2)] for s in ribbon([(x,.62),(x,.62-l)],.07)],'c99a80',0,.2)
# Somebody's older 39 under everything
for j,a in enumerate('39'):
    for path in STROKES[a]: paint(ribbon([(-7.55+1.5*(j*1.02+u),1.5+1.5*v) for u,v in path],.3),'7d9aa0',.12,.12)
def cloud(x,z,s,c,under):
    puffs=[(-.95,.0,.3),(-.5,.18,.42),(.05,.3,.5),(.55,.14,.4),(.98,-.02,.28)]
    for dx,dz,k in ((.05,-.09,under),(0,0,c)):
        X,Z=x+dx,z+dz
        paint([disc(X+u*s,Z+v*s,r*s) for u,v,r in puffs]+[[(X-1.1*s,Z-.28*s),(X+1.12*s,Z-.28*s),(X+.9*s,Z+.1*s),(X-.9*s,Z+.1*s)]],k)
cloud(-4.55,2.42,.42,'efd8b4','c7aa9a')
cloud(-1.95,1.12,.62,'f2dcb8','cfae9a')
cloud(-4.3,1.2,.5,'ecd0ad','c9a593')
# The moon he is jumping for
moon=[(-4.3+.46*cos(a),3.22+.46*sin(a)) for a in [radians(67+i*15.4) for i in range(18)]]
moon+=[(-4.12+.36*cos(a),3.28+.36*sin(a)) for a in [radians(306-i*13.4) for i in range(17)]]
paint([[(-4.3+(x+4.3)*1.15,3.22+(z-3.22)*1.15) for x,z in moon]],'5d6b80')
paint([moon],'f4d488',.0,.05)
# The giant fish: a spine, and how thick he is along it
spine=lambda u:(-4.95+3.35*u,1.42+.78*sin(pi*(.1+.72*u)))
girth=spline([(0,.13),(.12,.16),(.32,.42),(.55,.58),(.76,.54),(.91,.34),(1.,.07)],4,False)
swim=lambda shapes:[[(-1.58+(x+1.6)*.76,1.88+(z-1.9)*.76) for x,z in q] for q in shapes]
def fish(d=0,top=1.,low=-1.):
    up=[]; down=[]
    for u,g in girth:
        a=V(spine(u-.01)); b=V(spine(u+.01)); n=(b-a).normalized(); n=V((-n.y,n.x)); p=V(spine(u))
        up.append(tuple(p+n*(g+d)*top)); down.append(tuple(p+n*(g+d)*low))
    return up+down[::-1]
tail=spline([(-4.86,1.72),(-5.2,2.02),(-5.72,2.18),(-5.6,1.78),(-5.44,1.56),(-5.68,1.24),(-5.62,.9),(-5.16,1.16),(-4.84,1.5)],4)
crest=spline([(-3.98,2.34),(-3.8,2.78),(-3.42,2.86),(-3.2,2.96),(-2.9,2.8),(-2.62,2.72),(-2.5,2.4),(-3.2,2.3)],4)
def grow(s,k):
    x,z=(sum(p[i] for p in s)/len(s) for i in (0,1))
    return [(x+(u-x)*k,z+(v-z)*k) for u,v in s]
OUTLINE='4c4258'
paint(swim([fish(.07),grow(tail,1.16),grow(crest,1.14)]),OUTLINE,.02,.05)
paint(swim([tail,crest]),'b4573f')
paint(swim([fish()]),'d97c58',.02)
paint(swim([fish(0,-.18)]),'f0cd9d',.02)
for i in range(3): paint(swim(ribbon([(-5.5+.06*i,2.02-.36*i),(-5.08,1.72-.12*i)],.045)+ribbon([(-3.66+.42*i,2.72),(-3.62+.42*i,2.42)],.045)),'8b4540',0,.05)
for i in range(6):
    for j in range(2):
        u=.27+.095*i+.045*j; p=V(spine(u)); r=.12
        paint(swim(ribbon([(p.x+r*cos(a),p.y+.27-.22*j+r*sin(a)) for a in [radians(110+i*28) for i in range(6)]],.036)),'f3bd8a' if (i+j)%2 else 'b45a45',0,.05)
paint(swim(ribbon(spline([(-2.42,2.5),(-2.3,2.2),(-2.34,1.88),(-2.5,1.66)],4,False),.06)),OUTLINE,0,.05)
fin=spline([(-2.86,1.92),(-3.2,1.72),(-3.5,1.36),(-3.12,1.4),(-2.78,1.56),(-2.62,1.78)],4)
paint(swim([grow(fin,1.22)]),OUTLINE,0,.05); paint(swim([fin]),'b4573f',0)
for r,c,x,z in [(.2,OUTLINE,-1.98,2.12),(.165,'fff0cc',-1.98,2.12),(.085,OUTLINE,-1.93,2.15),(.03,'fff0cc',-1.96,2.19)]: paint(swim([disc(x,z,r)]),c,0,.02)
paint(swim(ribbon(spline([(-1.58,1.86),(-1.78,1.78),(-1.96,1.8)],4,False),.055)),OUTLINE,0,.05)
# TABS, fat and hand drawn, with the paint still running
def bubble(text,x,z,h,pitch,layers):
    for width,c,dx,dz in layers:
        for j,a in enumerate(text):
            for path in STROKES[a]:
                lean=[(x+j*pitch+(u+.12*v)*h+dx,z+v*h+(.05 if j%2 else -.02)+dz) for u,v in path]
                paint(ribbon(lean,width),c if isinstance(c,str) else c[j],0,.04)
bubble('TABS',-3.62,2.86,.62,.69,[(.36,OUTLINE,.05,-.05),(.33,OUTLINE,0,0),(.2,['f3dfae','eab873','f3dfae','eab873'],0,0)])
paint([s for x,l in [(-3.5,.42),(-2.86,.3),(-2.1,.36),(-1.45,.5)] for s in ribbon([(x,2.82),(x,2.82-l)],.05)],'eab873',0,.05)
# Three stars, and Tabs' paw to sign it
star=lambda x,z,r:[(x+r*(1 if i%2 else .42)*sin(tau*i/10),z-r*(1 if i%2 else .42)*cos(tau*i/10)) for i in range(10)]
paint([star(-4.5,2.6,.1),star(-3.86,2.72,.09),star(-1.42,2.5,.12)],'f6e3b4',0,.05)
paint([disc(-2.72,1.0,.1,.085)]+[disc(-2.72+.12*i,1.14-.03*abs(i),.04,.05) for i in (-1,0,1)],'c44134',0,.05)

col('02   Loading door')
group('LoadingDoor')
cx=(DOOR[0]+DOOR[1])/2; w=DOOR[1]-DOOR[0]
rect((cx,WALL+.2,1.5),(w,.3,2.3),'2f2840')
for s in (-1,1): rect((cx+s*(w/2+.05),WALL-.12,1.53),(.2,.3,2.34),'5b4d5f',b=.03)
rect((cx,WALL-.13,2.72),(w+.42,.36,.24),'6d5b67',b=.04)
rect((cx,WALL-.02,2.86),(w+.5,.3,.09),'cf8b6c',b=.02)
for i in range(11):
    z=.72+i*.172
    if i in (6,7): continue
    rect((cx,WALL-.07,z),(w-.02,.09,.158),pick(['7d9a92','76928c','86a298','6f8b87']),b=.03)
rect((cx,WALL-.08,1.84),(w-.02,.09,.36),'66827f',b=.02)
rect((cx,WALL-.1,.63),(w-.02,.12,.09),'4f5562',b=.02)
for x in (-.3,.3): rect((cx+x,WALL-.17,.7),(.2,.07,.05),'d8b27c',b=.015)
for x,z in [(-.62,.92),(.9,1.42),(.86,.95),(-.66,1.5),(.7,2.4),(-.2,2.26)]:
    panel([(x-.14,z),(x-.05,z+.045),(x+.13,z+.02),(x+.05,z-.05)],WALL-.122,pick(['b56f4e','9a5b45','5f7b78']))
# A cat somebody chalked on the slats
for p in ([(-.12,1.0),(-.2,1.28),(-.16,1.62),(-.02,1.44),(.2,1.45),(.34,1.62),(.38,1.28),(.3,1.02),(.1,.94),(-.12,1.0)],[(-.02,1.24),(.02,1.19)],[(.19,1.24),(.23,1.19)],[(.04,1.1),(.1,1.06),(.17,1.1)],[(-.3,1.22),(-.46,1.27)],[(-.3,1.13),(-.44,1.12)],[(.48,1.22),(.64,1.27)],[(.48,1.13),(.62,1.12)]):
    ink([(x,z-.03) for x,z in p],WALL-.135,.02,'f2dfb8',3)
group('DoorGlow')
for i in range(4): rect((cx-.69+i*.46,WALL-.135,1.84),(.36,.03,.24),pick(['ffa95c','ffb26a','ffad60']))
group('Dock')
rect((cx,WALL-.36,.19),(2.62,.78,.4),'a58a80',b=.04)
rect((cx,WALL-.38,.37),(2.7,.8,.09),'c9a68e',b=.03)
for i in range(14):
    x=cx-1.3+i*.186
    if R(0,1)<.93: panel([(x,.335),(x+.186,.335),(x+.24,.408),(x+.054,.408)],WALL-.785,'dba852' if i%2 else '5f5060')
for x in (-.8,.8): rect((cx+x,WALL-.8,.17),(.3,.1,.2),'3b3345',b=.03)
for i in range(16): mark(cx+R(-1.2,1.2),WALL-R(.1,.7),.416,R(.03,.1),R(.01,.03),pick(['b5917d','dcb99d']),7,R(-.5,.5),.3)
group('DockLamp')
tube([(cx,WALL-.02,3.05),(cx,WALL-.2,3.24),(cx,WALL-.5,3.27),(cx,WALL-.66,3.16),(cx,WALL-.68,3.02)],.032,IRON,8,4)
drum((cx,WALL-.06,3.05),.11,.07,'5b4d5f',12,(pi/2,0,0))
spin((cx,WALL-.68,2.86),[(0,.23,.23),(.03,.24,.24),(.09,.16,.16),(.14,.08,.08),(.2,.06,.06)],'42776b',22,O,False)
for i in range(4): a=tau*i/4+.6; tube([(cx+q*cos(a),WALL-.68+q*sin(a),z) for q,z in ((.16,2.88),(.2,2.72),(.13,2.56),(0,2.52))],.012,'4c4258',5,2)
group('BulbGlow')
egg((cx,WALL-.68,2.71),(.165,.165,.175),'ffd070',n=16,m=9)
# Works window high up, with somebody still in
group('WorksWindow')
rect((-4.5,WALL+.16,5.12),(1.84,.2,1.92),'4a4358')
for i in range(5): rect((-5.38+i*.44,WALL-.02,5.12),(.07,.1,1.92),'6d5b67')
for i in range(5): rect((-4.5,WALL-.03,4.2+i*.46),(1.88,.1,.07),'6d5b67')
rect((-4.5,WALL-.08,4.08),(2.14,.34,.15),'d6987a',b=.03)
rect((-4.5,WALL-.03,6.18),(2.1,.2,.22),'8f5547',b=.03)
for i in range(4):
    for j in range(4):
        if (i,j) not in ((1,0),(1,1),(2,0),(2,1),(2,2)): rect((-5.16+i*.44,WALL+.04,4.43+j*.46),(.38,.03,.4),pick(['5d7186','677d8d','536479','7a8d95']))
group('WindowGlow')
for i,j in ((1,0),(1,1),(2,0),(2,1),(2,2)): rect((-5.16+i*.44,WALL+.04,4.43+j*.46),(.38,.03,.4),pick(['ffb557','ffc866','ffd070']))
# Downspout, conduit and the box they run to
group('Pipework')
tube([(1.5,WALL-.24,.12),(1.5,WALL-.16,.3),(1.5,WALL-.16,2.9),(1.5,WALL-.16,7.1)],.1,'6a5767',12)
for z in (.5,1.9,3.3,4.9): drum((1.5,WALL-.16,z),.13,.1,'a56f5e',12); rect((1.5,WALL-.05,z),(.34,.08,.12),SHADE,b=.01)
rect((-1.24,WALL-.15,1.72),(.34,.2,.5),'7c8486',b=.03)
rect((-1.24,WALL-.26,1.72),(.27,.03,.41),'939b98',b=.01)
rect((-1.27,WALL-.28,1.8),(.14,.01,.1),'eeb552',(0,.2,0)); rect((-1.2,WALL-.28,1.62),(.12,.01,.12),'c25c41',(0,-.15,0))
tube([(-1.24,WALL-.1,1.96),(-1.24,WALL-.1,2.86),(-1.05,WALL-.1,3.02),(cx-.1,WALL-.1,3.02)],.028,'774f52',8,3)

col('03   Underfoot')
def off(x,y):
    """How far a spot is from the broken edge of the slabs. Below zero is dirt."""
    fx,fy=x-FENCE[0],y-FENCE[1]
    return -fx*sin(.42)-fy*cos(.42)+1.3*max(0,1.-x)-1.7*max(0,x-5.3)-2.
group('GroundDirt')
rect((0,-.4,-.18),(27,20,.3),'a98468')
for _ in range(230):
    x=R(-1,12.5); y=R(-7,6)
    if off(x,y)<1.4: mark(x,y,-.03+R(.002,.012),R(.2,.85),R(.1,.36),tint(pick(DIRT),R(.93,1.07)),12,R(-.7,.2),.24)
group('GroundSlabs')
for j in range(9):
    for i in range(11):
        x=-11.4+i*1.98+.3+(.7 if j%2 else 0); y=WALL-.96-j*1.72
        d=off(x,y)
        if d<-.6: continue
        c=pick(CONCRETE)
        if d>.75:
            cut((x,y,-.05),(1.95,1.69,.1),c,R(-.005,.005),.028 if abs(x)<7 and y>-5.5 else 0)
        else:
            # Broken slabs: a corner snapped off, each piece settling its own way
            k=R(-.35,.35); m=R(.0,.5)
            for piece in ([(-.97,-.84),(m-.06,-.84),(k-.05,.84),(-.97,.84)],[(m+.02,-.84),(.95,-.8),(.8,.2),(.3,.35)],[(.8,.28),(.6,.84),(k+.06,.84),(.27,.42)]):
                if R(0,1)<.2 and d<.3: continue
                a=R(-.05,.05); z=R(-.012,.006)
                q=[(x+u*cos(a)-v*sin(a),y+v*cos(a)+u*sin(a)) for u,v in piece]
                slab(q,z-.1,z,tint(c,R(.94,1.05)))
        if d>.75:
            for _ in range(5): mark(x+R(-.86,.86),y+R(-.75,.75),.0006,R(.024,.18),R(.009,.026),tint(pick(CONCRETE),pick([.85,.9,1.12])),7,R(-.6,.5),.34)
for _ in range(30):
    x=R(-7,5); y=pick([1.4,-.35,-2.05,-3.8])+R(-.1,.1)
    if off(x,y)>.9 and (x-4.3)**2+(y+3.7)**2>1.5: crack(x,y,pick([-1,1])*R(.8,1.5))
# Rain that never quite dries
group('GroundPuddle')
puddle(4.35,-3.75,.78,turn=-.15); puddle(3.4,-4.6,.3,turn=.1)
# Old oil, tar and where boards have skidded
group('GroundStains')
for x,y,r in [(-1.6,-3.1,.5),(3.4,-.2,.42),(-5.2,.7,.5),(1.5,-4.6,.6)]:
    for f,c in ((1,'a98a7c'),(.7,'98796f')): mark(x,y,.0014+(1-f)*.002,r*f,r*.6*f,c,16,.2,.14)
for x,y,l,a in [(-2.2,-1.7,.8,-.1),(-1.7,-1.42,.6,-.05),(3.9,-1.9,.7,-.2),(4.2,-2.2,.9,-.12),(2.9,-2.6,.6,.3),(-3.1,-1.62,.5,-.12)]:
    mark(x,y,.0024,l*.5,.022,'8c6f69',9,a,.2)
# The track his paws have worn, out of the lot and under the fence
group('GroundTrack')
trail=spline([(1.2,.42),(1.75,.92),(2.35,1.25),(2.8,1.62),(3.12,2.1),(3.42,2.55),(3.75,3.05),(4.1,3.5)],4,False)
for k,c in enumerate(['b8957a','cba788','dfc09a']):
    left=[]; right=[]
    for i,p in enumerate(trail):
        d=(V(trail[min(len(trail)-1,i+1)])-V(trail[max(0,i-1)])).normalized(); q=(.1+.3*min(1,i/9))*(1-.24*k)*R(.86,1.14)
        left.append((p[0]-d.y*q,p[1]+d.x*q)); right.append((p[0]+d.y*q,p[1]-d.x*q))
    slab(left[k:]+right[k:][::-1],.0,.004+.0025*k,c)
def paw(x,y,a,s=1.,c='a07b63',z=.0145):
    turn=lambda u,v:(x+s*(u*cos(a)-v*sin(a)),y+s*(v*cos(a)+u*sin(a)))
    mark(*turn(0,0),z,.062*s,.05*s,c,9,a)
    for u in (-.06,0,.06): mark(*turn(u,.085-abs(u)*.4),z,.021*s,.027*s,c,7,a)
for i,(x,y) in enumerate(trail[2:19:2]): paw(x+(.09 if i%2 else -.09)*.7,y-(.09 if i%2 else -.09)*.7,-.75+R(-.15,.15),1.15,z=.0125+.0003*i)
# Chalk: a line to follow, a spot to land on and Tabs' own portrait
group('GroundChalk')
CHALK=['f9d5a6','f8d6aa','efb29e','f9dcb8']
def chalk(pts,w=.018,c=None): tube([(x,y,.004) for x,y in pts],w,c or pick(CHALK),5)
for i in range(7):
    a=along((.45+i*.56,.0,0),RUN,HEADING); b=along((.78+i*.56,.0,0),RUN,HEADING); chalk([a[:2],b[:2]],.024,'f4cfa5')
for s in (-1,1):
    a=along((4.32,0,0),RUN,HEADING); b=along((4.05,.22*s,0),RUN,HEADING); chalk([a[:2],b[:2]],.024,'f4cfa5')
x,y=along((7.75,0,0),RUN,HEADING)[:2]
for r in (.66,.36): chalk([(x+r*cos(tau*i/22)*R(.97,1.03),y+r*sin(tau*i/22)*R(.97,1.03)) for i in range(23)],.026,'f4cfa5')
for a in (.6,2.2): chalk([(x+.18*cos(a),y+.18*sin(a)),(x-.18*cos(a),y-.18*sin(a))],.03,'f3b9a0')
face=lambda pts,**k: chalk([(-1.35+1.1*(.924*u+.383*1.35*v),-3.2+1.1*(.924*1.35*v-.383*u)) for u,v in pts],**k)
face(spline([(-.5,-.1),(-.52,.26),(-.46,.64),(-.2,.44),(.2,.44),(.46,.64),(.52,.26),(.5,-.1),(.26,-.36),(-.26,-.36)],3)+[(-.5,-.1)],w=.026)
face(spline([(-.6,.12),(-.5,.62),(0,.84),(.5,.62),(.6,.12)],4,False),w=.042,c='f3b9a0')
for s in (-1,1):
    face([(s*.6+.1*cos(tau*i/10),.08+.17*sin(tau*i/10)) for i in range(11)],w=.042,c='f3b9a0')
    face([(s*.2+.06*cos(tau*i/8),.08+.09*sin(tau*i/8)) for i in range(9)])
    for v in (-.06,-.15): face([(s*.36,v),(s*.74,v*1.5+.05)],w=.012)
face([(-.13,-.14),(-.05,-.2),(0,-.13),(.05,-.2),(.13,-.14)])

col('04   Railroad')
HOLE=1.95                                 # where the mesh is cut, along the fence
group('GroundBallast',FENCE,TURN)
rect((3.6,4.6,-.05),(18,8.2,.16),'94796d')
for _ in range(60): mark(R(-1,10),R(.3,5.4),.031+R(0,.004),R(.15,.6),R(.08,.26),pick(['a98a72','94776c','b4977f','8b8a5c']),11,R(-.4,.4),.25)
group('Railroad',FENCE,TURN)
loft([[(x,.6,0),(x,3.3,0),(x,2.95,.13),(x,1.,.13)] for x in (-4,12)],'a88d7c',False)
for i in range(100):
    x=R(-.5,6); y=R(.66,3.2)
    if y<1.1 and abs(x-HOLE)<.6: continue
    egg((x,y,.13 if 1<y<2.95 else .06),(R(.05,.09),R(.04,.07),R(.025,.05)),pick(['bfa594','9c8379','c9b09b','8a7470']),(0,0,R(0,3)),5,3)
for i in range(140): mark(R(-.5,9),R(1.02,2.93),.132,R(.04,.12),R(.03,.06),pick(['957c70','bda28d','8a7369']),6,R(0,3),.3)
for i in range(27):
    rect((-3+i*.52,1.97+R(-.05,.05),.165),(.25,R(1.95,2.12),.12),pick(['75564e','805f52','6b4d4a','8a6857']),(0,0,R(-.05,.05)))
for y in (1.4,2.54):
    rect((3.8,y,.235),(16,.17,.03),'5c4a54'); rect((3.8,y,.29),(16,.06,.12),'6d5760'); rect((3.8,y,.355),(16,.11,.045),'e6c8a8')
    for i in range(20): rect((-1.2+i*.52,y-.09,.25),(.06,.05,.05),'8f6a5c')
# His track goes on from the hole, up the ballast to the ties
group('GroundTrackBeyond',FENCE,TURN)
for k,c in enumerate(['b8957a','cba788','dfc09a']):
    way=[(y,z+.0025*k,(.41-.1*k)*R(.93,1.07)*w) for y,z,w in ((.12,.0075,1),(.36,.022,1.06),(.52,.036,1),(.7,.036,.96),(.99,.142,.82))]
    for (y,z,q),(v,w,r) in zip(way,way[1:]): poly([(HOLE-.1-q,y,z),(HOLE-.1+q,y,z),(HOLE-.1+r,v,w),(HOLE-.1-r,v,w)],c)
for x,y,z in ((.03,.27,.032),(-.18,.56,.044)): paw(HOLE+x,y,.1,1.15,z=z)
# One boxcar, parked so long the weeds know it
group('Boxcar',FENCE,TURN)
A,B=3.05,9.2; mid=(A+B)/2; Y=1.05
rect((mid,1.97,.78),(B-A-.1,1.5,.22),'4d3d49',b=.03)
rect((mid,1.97,1.98),(B-A,1.84,2.24),'9c5a45',b=.05)
rust=['a86149','9c5842','b26b4f','94523f','a55d47']
x=A+.05
while x<B-.1:
    rect((x+.145,Y-.01,1.98),(.27,.06,2.14),pick(rust)); x+=.29
for z in (.95,3.02): rect((mid,Y-.03,z),(B-A+.04,.12,.16),'7f4a42',b=.03)
for x in (A+.02,B-.02): rect((x,Y-.03,1.98),(.14,.13,2.2),'7f4a42',b=.03)
rect((mid,1.97,3.14),(B-A+.1,1.95,.1),'74504f',b=.04)
door_=mid-.35
rect((door_,Y-.07,1.98),(1.7,.09,2.02),'b87355',b=.03)
for x in (-.8,0,.8): rect((door_+x,Y-.13,1.98),(.1,.05,2.),'8f523f',b=.01)
for a,b in (((-.75,1.1),(-.05,2.9)),((.05,2.9),(.75,1.1))): beam((door_+a[0],Y-.125,a[1]),(door_+b[0],Y-.125,b[1]),.09,'9a5b45',.04)
rect((door_+.6,Y-.17,1.7),(.09,.07,.36),'4d3d49',b=.02)
for z in (1.28,1.6,1.92,2.24,2.56,2.88): line((A+.18,Y-.13,z),(A+.6,Y-.13,z),.026,'5d4650')
for x in (A+.18,A+.6): line((x,Y-.13,1.0),(x,Y-.13,3.1),.026,'5d4650')
sign('39',A+1.22,Y-.05,1.6,.52,'e3c39b',.12)
sign('LINE',A+1.22,Y-.05,1.3,.17,'e3c39b',.12)
sign('NO. 1139',B-1.1,Y-.05,2.2,.2,'e3c39b',.11)
for _ in range(26):
    x=R(A+.2,B-.2); z=R(1.05,2.9); r=R(.05,.2)
    panel([(x-r,z),(x-.3*r,z+.6*r),(x+.7*r,z+.4*r),(x+r,z-.3*r),(x+.2*r,z-R(.7,1.8)*r)],Y-.046,pick(['7a4640','c58358','8a4d3f','6f4243']))
for x0 in (A+1.05,B-1.05):
    rect((x0,1.97,.62),(1.5,1.5,.14),'4d3d49',b=.03)
    for x in (-.45,.45):
        for y in (1.42,2.52):
            drum((x0+x,y,.68),.33,.12,'5a4a55',20,(pi/2,0,0)); drum((x0+x,y-.05,.68),.27,.1,'7d6468',20,(pi/2,0,0)); drum((x0+x,y-.1,.68),.09,.1,'c58358',10,(pi/2,0,0))
    rect((x0,1.22,.7),(1.2,.12,.2),'6a5059',b=.04)
rect((A-.2,1.97,.78),(.44,.22,.2),'4d3d49',b=.04)
# The far side: scrub, then the backs of other people's buildings
group('FarSide',FENCE,TURN)
rect((3.5,7.6,2.7),(18,.6,5.6),'8f5a55')
for i in range(8):
    rect((-3.4+i*1.9,7.28,3.3),(1.1,.16,1.5),'5d4759',b=.04); rect((-3.4+i*1.9,7.22,2.5),(1.3,.26,.14),'c07b64')
    rect((-3.4+i*1.9,7.2,3.3),(.08,.06,1.4),'8a5b5a')
rect((3.5,7.2,5.5),(18,.3,.24),'c07b64')
group('LeavesFarSide',FENCE,TURN)
for i in range(13): bush(-2.4+i*.78+R(-.2,.2),R(4.3,5.2),0,R(1.1,1.75),13,FOLIAGE[:5])
for i in range(8):
    x=R(-.6,3.2); y=pick([R(.45,.8),R(3.2,3.9)])
    if y>1 or abs(x-HOLE)>.8: sprig(x,y,.03,R(.5,1.))
for x in (3.6,4.5,5.6,6.9,8.1): sprig(x,R(.6,.85),.02,R(.8,1.2))

col('05   The fence and the way through')
high=2.2; CUT=(-.62,.68); CURL=.13
hem=lambda u:1.2*max(0.,1-((u-CUT[0])/(CUT[1]-CUT[0]))**3)**.6
gap=lambda x,z: CUT[0]<x-HOLE<CUT[1] and z<hem(x-HOLE)
group('Cyclone',FENCE,TURN)
chainlink(2.98,10.9,0,high,0,True)
line((-.06,0,high),(3.,0,high),.04,'776064')
line((-.06,0,.1),(HOLE+CUT[0],0,.1),.04,'776064'); line((HOLE+CUT[1],0,.1),(3.,0,.1),.04,'776064')
drum((.06,0,1.17),.07,2.34,'68616b',10); egg((.06,0,2.37),(.085,.085,.055),'d2a374',n=8,m=5)
beam((.06,0,2.3),(.06,-.3,2.72),.05,'68616b')
for k in range(3):
    q=(k+1)/3; yy=-.3*q; zz=high+.1+.42*q
    tube([(.06+2.92*t/5,yy,zz-(.03 if t%2 else 0)) for t in range(6)],.013,'5d5560',5)
    for t in range(7): line((.24+t*.42,yy,zz-.06),(.33+t*.42,yy,zz+.045),.009,'5d5560',4)
# The mesh is cut up one side and along the ground, and folded back like the corner of a page
def fold(x,z):
    """Where a point of the cut corner went: round the crease and back up over the fence."""
    s=0.
    while gap(x+.68*s,z+.73*s): s+=.01
    a=min(pi,s/CURL); far=max(0.,s-pi*CURL)
    k=s-CURL*sin(a)+far
    return (x+.68*k,-.02-CURL*(1-cos(a))-.12*far,z+.73*k)
def wire(pts,r,c):
    if pts and pts[0]!=pts[-1]: tube(pts,r,c,4)
for i in range(-8,12):
    for s in (-1,1):
        run=[]; flap=[]
        for k in range(61):
            x=.06+i*.26+1.76*k/60; z=.1+(high-.1)*(k/60 if s>0 else 1-k/60)
            gone=gap(x,z)
            if .06<=x<=2.98 and not gone: run.append((x,.014*s,z))
            elif run: wire([run[0],run[-1]],.0085,'a78b7e'); run=[]
            if gone: flap.append(fold(x,z))
        if run: wire([run[0],run[-1]],.0085,'a78b7e')
        wire(flap[::3]+flap[-1:],.012,'cdb09a')
edge=[(HOLE+CUT[0]+.01,1.14-1.04*i/12) for i in range(13)]+[(HOLE+CUT[0]+.01+1.2*i/12,.1) for i in range(13)]
tube([fold(x,z) for x,z in edge],.02,'dcc0a4',6,2)
tube([(HOLE+CUT[0],R(-.02,.0),.1+1.08*i/6) for i in range(7)],.018,'a78b7e',6,2)
for i in range(5): z=.22+.2*i; line((HOLE+CUT[0],0,z),(HOLE+CUT[0]+R(.06,.11),-R(.03,.08),z+R(-.05,.05)),.0085,'cdb09a',4)
# Black fur, caught on his way through
for i in range(6): tube([(HOLE+CUT[0]+.01,-.02,.5),(HOLE+CUT[0]+R(.03,.07),-.05,.47),(HOLE+CUT[0]+R(.02,.12),-.06,.36+R(-.04,.04))],[.012,.012,.002],'2b2638',5,2)
group('FenceSign',along((HOLE+.12,-.06,1.62),FENCE,TURN),(0,.05,-.42))
rect(O,(1.5,.05,.44),'f1c78a',b=.03); rect((0,-.035,0),(1.43,.03,.37),'ac493c',b=.017)
sign('KEEP OUT',-.14,-.056,-.075,.14,PAPER,.1)
mark_face(.58,-.055,-.03,.07,.055,'efb451')
for i in (-1,0,1): mark_face(.58+i*.075,-.055,.065-.02*abs(i),.024,.03,'efb451',8)
for x in (-.62,.62): line((x,-.04,.18),(x,.07,.22),.012,'5d5560')
# Mechanic's lamps on long cords: one hooked over the rail by the hole, one on the pole by the ramp
def work_lamp(name,p,rot,cord):
    group(name,p,rot)
    tube([(0,.24,.66),(0,.1,.72),(0,0,.62),(0,0,.44)],.018,'5d5560',6,4)
    drum((0,0,.34),.05,.24,'c0674c',12); drum((0,0,.2),.085,.06,'5b4d5f',14)
    for z,r in ((.12,.13),(-.06,.145),(-.17,.08)): loop(0,0,z,r,.011,'5d5560',16)
    for i in range(6): a=tau*i/6+.5; tube([(r*cos(a),r*sin(a),z) for r,z in ((.08,.18),(.135,.08),(.145,-.06),(.08,-.17))],.01,'5d5560',5,2)
    tube([(0,0,.44)]+cord,.016,'c0674c',6,4)
    group(name+'Glow',p,rot); egg((0,0,-.02),(.1,.1,.14),'ffd070',n=14,m=9)
work_lamp('WorkLamp',along((2.98,-.24,1.62),FENCE,TURN),TURN,[(-.1,.16,.6),(-.5,.19,.62),(-1.3,.19,.55),(-2.2,.19,.61),(-2.86,.17,.56),(-2.98,.1,.1),(-3.04,.1,-1.2)])
work_lamp('PoleLamp',(-5.87,.37,1.3),(0,0,.785),[(.04,.08,.62),(.03,.1,1.3),(0,.13,2.4),(.02,.15,4.4)])

col('06   Skate spot')
arc=[(-CURVE*sin(SWEEP*i/14),CURVE*(1-cos(SWEEP*i/14))) for i in range(15)]
W=.82; back=arc[-1][0]-.86
def footing(x,y):
    if x<-2.3: cinder((x,y+(.24 if y<0 else -.1),.2),(0,0,pi/2+R(-.1,.1)))
    else:
        for i in range(3): rect((x+R(-.02,.02),y,.065+i*.13),(.36-.04*i,.4,.125),pick(TIMBER),(0,0,R(-.12,.12)),.015)
group('QuarterPipe',RUN,HEADING)
for y,c in ((-W,'6f9088'),(W,'8a6a58')):
    poly([(x,y,z-.03) for x,z in arc]+[(arc[-1][0],y,0)],c)
for i,((x,z),(u,v)) in enumerate(zip(arc,arc[1:])):
    c=PLY[(i//5)%4]
    poly([(x,-W-.03,z),(x,W+.03,z),(u,W+.03,v),(u,-W-.03,v)],tint(c,R(.98,1.02)))
    for y in (-W-.03,W+.03): poly([(x,y,z),(u,y,v),(u,y,v-.075),(x,y,z-.075)],'8f6848')
def patch(a,b,y0,y1,c):
    """A sheet screwed onto the curve between two angles."""
    r=CURVE-.012; p=[(-r*sin(a+(b-a)*i/5),CURVE-r*cos(a+(b-a)*i/5)) for i in range(6)]
    for (x,z),(u,v) in zip(p,p[1:]): poly([(x,y0,z),(x,y1,z),(u,y1,v),(u,y0,v)],c)
    for x,z in (p[0],p[-1]):
        for y in (y0+.06,y1-.06): egg((x+(.05 if x==p[-1][0] else -.05),y,z+(-.03 if x==p[-1][0] else .02)),(.02,.02,.014),'6d5760',n=6,m=4)
patch(.0,.34,-.8,.1,'8fa79a'); patch(.42,.78,.05,.78,'d9b384'); patch(.72,1.12,-.76,-.1,'c0674c')
patch(.12,.22,.2,.7,'b5835a'); patch(.9,1.24,.2,.7,'a9805a')
rect((back/2+arc[-1][0]/2,0,TOP-.05),(.9,2*W+.12,.09),'a9764c',b=.015)
for i in range(4): rect((back/2+arc[-1][0]/2,-.63+i*.42,TOP-.008),(.9,.4,.035),pick(PLY),b=.012)
line((arc[-1][0],-W-.07,TOP-.01),(arc[-1][0],W+.07,TOP-.01),.045,'b9b3b0',10)
for x in (back+.08,arc[-1][0]-.1):
    for y in (-W+.03,W-.03):
        beam((x,y,.38),(x,y,TOP-.08),.13,pick(TIMBER)); footing(x,y)
beam((back+.08,-W-.05,.45),(arc[-1][0]-.1,-W-.05,TOP-.16),.12,'b7825a',.05)
beam((back+.02,-W,TOP-.2),(back+.02,W,TOP-.2),.14,'a9764c',.05); beam((back+.02,-W+.1,.45),(back+.02,W-.1,TOP-.3),.12,'c08a5c',.05)
# Painted side: a wave, a star and the only trick everybody can spell
side=-W-.012
panel([(-.45,.0),(-1.83,.0),(-1.83,.62),(-1.6,.5),(-1.45,.66),(-1.2,.36),(-1.02,.42),(-.8,.14)],side,'4f7d7c')
panel([(-1.83,.62),(-1.6,.5),(-1.45,.66),(-1.2,.36),(-1.02,.42),(-.8,.14),(-1.02,.33),(-1.2,.27),(-1.45,.55),(-1.6,.4),(-1.83,.52)],side-.004,'ead2a4')
panel([(u,v) for u,v in star(-1.58,.98,.17)],side-.004,'e6b45c')
for a,x in zip('OLLIE',(0,.93,1.83,2.43,3.05)): sign(a,-1.6+.155*x,side-.012,.045-.008*x,.155,'f3dfb0',.15)
for _ in range(10):
    x=R(-1.75,-.4); z=R(.03,max(.05,CURVE-sqrt(CURVE*CURVE-x*x)-.12)); panel([(x-.06,z),(x+.02,z+.03),(x+.07,z-.01)],side-.006,pick(['a98a63','557b78','c7a877']))
# Kicker: the same curve in small, shimmed level with whatever was lying around
group('Kicker',along((KICK,0,0),RUN,HEADING),HEADING)
low=[(BEND*sin(LIP*i/9),BEND*(1-cos(LIP*i/9))) for i in range(10)]; k=.56
for y,c in ((-k,'c0674c'),(k,'8a5a4c')): poly([(x,y,z-.02) for x,z in low]+[(low[-1][0],y,0)],c)
poly([(low[-1][0],-k,0),(low[-1][0],k,0),(low[-1][0],k,low[-1][1]),(low[-1][0],-k,low[-1][1])],'7d5648')
for i,((x,z),(u,v)) in enumerate(zip(low,low[1:])):
    poly([(x,-k-.03,z+.012),(u,-k-.03,v+.012),(u,k+.03,v+.012),(x,k+.03,z+.012)],tint('d2a872' if i<5 else 'c39362',R(.98,1.03)))
    for y in (-k-.03,k+.03): poly([(x,y,z+.012),(u,y,v+.012),(u,y,v-.06),(x,y,max(0,z-.06))],'8f6848')
for j in (0,1):
    p=[(x,z) for x,z in low[2+j*3:6+j*3]]
    for (x,z),(u,v) in zip(p[:-1],p[1:]):
        f=lambda t:.42*(1-(t-low[2+j*3][0])/(p[-1][0]-low[2+j*3][0]))
        for s in (-1,1): poly([(x,s*f(x),z+.017),(u,s*f(u),v+.017),(u,s*max(0,f(u)-.17),v+.017),(x,s*max(0,f(x)-.17),z+.017)],'f0dcae')
line((low[-1][0]+.01,-k-.05,low[-1][1]),(low[-1][0]+.01,k+.05,low[-1][1]),.032,'b9b3b0',8)
panel([(.75,.02),(1.5,.02),(1.5,.5),(1.3,.3),(1.18,.36),(1.02,.12)],-k-.006,'d99a55')
panel([(1.12,.05),(1.32,.25),(1.24,.25),(1.42,.46),(1.26,.32),(1.33,.31)],-k-.01,'f3dfb0')
cinder((low[-1][0]+.24,-.2,.2),(0,0,1.4)); rect((low[-1][0]+.16,.3,.12),(.34,.4,.22),'b98a5c',(0,0,.2),.02)

# The board waits with its nose out over the edge
AXLE=.47; RIDE=.24
board=group('ActBoard',along((arc[-1][0]-AXLE,0,TOP+RIDE),RUN,HEADING),HEADING,empty=True)
group('ActDeck',parent=board)
def ply(z0,z1,c,a=-.76,b=.76):
    rings=[]
    for i in range(17):
        x=a+(b-a)*i/16; q=min(.999,abs(x)/.77); y=.262*(1-q**7)**.5+.01; lift=max(0,abs(x)-.5)*.42
        rings.append([(x,-y,z0+lift),(x,y,z0+lift),(x,y,z1+lift),(x,-y,z1+lift)])
    loft(rings,c,False)
ply(-.03,-.004,'42776b'); ply(-.004,.014,'e6c08a'); ply(.014,.036,'c44134')
for x in (-.3,-.2,.2,.3): poly([(x-.03,-.255,.038),(x+.03,-.255,.038),(x+.03,.255,.038),(x-.03,.255,.038)],'f3dfb0')
poly([(p[0],p[1],.0385) for p in star(0,0,.17)],'f3dfb0')
poly([(p[0],p[1],-.032) for p in disc(0,0,.19)],'f3dfb0'); poly([(p[0],p[1],-.034) for p in disc(.07,.03,.15)],'42776b')
for s in (-1,1):
    for x in (-.06,.06):
        for y in (-.07,.07): egg((s*AXLE+x,y,.04),(.014,.014,.008),'e8dcc8',n=6,m=4)
    poly([(s*.3-.05,-.2,-.032),(s*.3+.05,-.2,-.032),(s*.3+.05,.2,-.032),(s*.3-.05,.2,-.032)],'e6b45c')
    rect((s*AXLE,0,-.055),(.22,.15,.05),'8f8a92',b=.015); beam((s*AXLE,0,-.06),(s*(AXLE-.03),0,-.125),.12,'a9a5a8'); line((s*AXLE,-.23,-.12),(s*AXLE,.23,-.12),.028,'c3bfbd')
for name,x,y in [('ActWheelA',-AXLE,-.215),('ActWheelB',-AXLE,.215),('ActWheelC',AXLE,-.215),('ActWheelD',AXLE,.215)]:
    group(name,(x,y,-.12),parent=board)
    spin((0,.065,0),[(0,.1,.1),(.02,.12,.12),(.11,.12,.12),(.13,.1,.1)],'fbe6b6',18,(pi/2,0,0),False)
    for s in (-1,1):
        drum((0,s*.067,0),.05,.012,'5a4a5a',10,(pi/2,0,0))
        for a in (0,tau/3,2*tau/3): rect((.078*cos(a),s*.067,.078*sin(a)),(.03,.008,.03),'d98a4a',(0,-a,0))

col("07   Tabs' corner")
# A sofa somebody left out, and somebody else moved in
group('Sofa',(-3.98,2.24,0),(0,0,-.07))
MUSTARD='e3a745'; deep='a06a38'
rect((0,.02,.27),(2.36,.86,.3),deep,b=.07)
for x in (-1.05,1.05):
    for y in (-.33,.36): drum((x,y,.07),.07,.14,'5a4048',10)
pad((0,.36,.8),(2.3,.34,1.02),MUSTARD,(-.13,.015,0),.36)
for x,r in ((-1.16,.02),(1.16,-.05)): pad((x,-.02,.56),(.34,.98,.66),tint(MUSTARD,.93),(0,r,0),.45); drum((x,-.5,.7),.125,.05,'f3c572',16,(pi/2,0,0))
for x,z,r,c in ((-.52,.5,.07,'eeb85a'),(.5,.47,-.05,'e6ac4e')): pad((x,-.08,z),(.98,.82,.26),c,(.03,r,0),.4)
for x in (-.56,0,.56): egg((x,.17,.92),(.045,.03,.045),deep,n=8,m=5)
for x,z in ((-.52,.5),(.5,.47)): tube([(x-.47,-.3,z+.06),(x-.44,-.49,z+.05),(x+.44,-.49,z+.05),(x+.47,-.3,z+.06)],.017,deep,6,2)
tube([(-1.08,.17,1.18),(-.8,.2,1.27),(.8,.2,1.27),(1.08,.17,1.18)],.018,deep,6,3)
rect((.66,-.12,.6),(.4,.36,.012),'c0674c',(.03,-.05,.2)); rect((-.78,.175,.98),(.3,.012,.26),'6f9088',(-.13,.1,0))
for i in range(5): egg((-.12+R(-.08,.08),-.5,.42+R(-.05,.04)),(R(.05,.09),.05,R(.04,.07)),'f3e3c2',n=8,m=5)
for i in range(4): line((-.95+i*.62,-.415,.19),(-.95+i*.62+R(-.03,.03),-.43,.05),.01,'d9b878',4)
# Striped blanket thrown over the arm
for i in range(7):
    c=['c0674c','ead2a4','4f7d7c','ead2a4'][i%4]; y=-.34+i*.09
    tube([(1.0,y,.76),(1.1,y,.92),(1.26,y,.91),(1.37,y,.72),(1.38,y+R(-.02,.02),.3+R(-.03,.03))],.055,c,6,3)
# Cable spool for a table
group('Spool',(-2.2,1.36,0),(0,0,.3))
for z in (.06,.74):
    drum((0,0,z),.72,.11,'a87550',30)
    for i in range(6):
        a,b=-.72+i*.24+.006,-.48+i*.24-.006; r=.715; h=lambda x:sqrt(max(0,r*r-x*x))
        slab([(x,-h(x)) for x in (a,(a+b)/2,b)]+[(x,h(x)) for x in (b,(a+b)/2,a)],z+.05,z+.07,pick(['c08a5c','cc9a68','b7805a','d2a372']))
drum((0,0,.4),.33,.6,'8a5a48',16)
for i in range(16): a=tau*i/16; beam((.34*cos(a),.34*sin(a),.1),(.34*cos(a),.34*sin(a),.7),.1,pick(['b07c55','9c6a4c','a87550']),.05)
for i in range(4): a=tau*i/4+.5; drum((.46*cos(a),.46*sin(a),.815),.04,.02,'6d5760',8)
sign('39',0,-.4,.26,.24,'5a4048',.12)
# His sketchbook, markers and walkman, as he left them
group('TabsThings',(-2.2,1.36,.81),(0,0,.12))
for s in (-1,1):
    rect((s*.17-.12,-.2,.022),(.34,.46,.03),'f3dcaa',(0,-s*.05,0),.006); rect((s*.17-.12,-.2,.006),(.36,.48,.014),'42776b')
flat=lambda pts,c,w=.009: tube([(x-.12,y-.2,.046) for x,y in pts],w,c,5)
flat(spline([(-.27,-.06),(-.28,.12),(-.22,.04),(-.14,.04),(-.08,.12),(-.09,-.06),(-.18,-.12)],3)+[(-.27,-.06)],'54353a',.011)
for x in (-.22,-.14): flat([(x,-.03),(x+.005,-.01)],'54353a',.014)
for x,y,a,c in [(.2,-.42,.5,'c44134'),(.3,-.33,1.1,'4f7d7c'),(-.42,-.02,1.8,'e6b45c'),(-.5,-.14,1.3,'7a5a78')]:
    d=V((cos(a),sin(a),0))*.13; line(V((x,y,.045))-d,V((x,y,.045))+d,.036,c,10); line(V((x,y,.045))+d,V((x,y,.045))+d*1.6,.03,PAPER,10)
rect((.36,.12,.055),(.24,.34,.1),'4f7d8c',(0,0,-.35),.02); rect((.355,.15,.108),(.15,.15,.01),'2f2840',(0,0,-.35)); rect((.4,.01,.108),(.16,.05,.014),'e6b45c',(0,0,-.35))
tube([(-.3,.3,.1),(-.32,.32,.3),(-.12,.36,.46),(.08,.36,.3),(.08,.34,.1)],.022,'cfc8c2',8,5)
for x in (-.3,.08): egg((x,.3,.1),(.065,.11,.11),'d2703f'); drum((x+(-.05 if x<0 else .05),.31,.1),.07,.05,'3c3648',12,(0,pi/2,0))
tube([(.08,.3,.03),(.16,.38,.015),(.28,.4,.015),(.36,.28,.05)],.009,'3c3648',5,4)
# The page the breeze keeps lifting
group('ActPage',along((-.12,-.2,.05),(-2.2,1.36,.81),(0,0,.12)),(0,0,.12))
poly([(0,-.22,0),(.33,-.22,.006),(.33,.22,.006),(0,.22,0)],PAPER)
flat=lambda pts,c,w=.009: tube([(x,y,.012) for x,y in pts],w,c,5)
flat(spline([(.06,.0),(.15,.09),(.24,.0),(.15,-.09)],3)+[(.06,.0)],'c0674c',.011); flat([(.24,0),(.3,.07),(.3,-.07),(.24,0)],'c0674c',.011)
flat([(.06,-.16),(.29,-.16)],'4f7d7c'); flat([(.06,.17),(.24,.17)],'4f7d7c')
# Spray cans and house paint, by the wall where he stopped
def spray(x,y,c,z=0,rot=O):
    M=Euler(rot).to_matrix(); at=lambda h:tuple(V((x,y,z))+M@V((0,0,h)))
    spin(at(0),[(0,.075,.075),(.02,.085,.085),(.3,.085,.085),(.345,.05,.05),(.36,.05,.05)],'d8d0c4',14,rot,False)
    spin(at(.05),[(0,.087,.087),(.2,.087,.087)],c,14,rot,False); spin(at(.35),[(0,.055,.055),(.09,.05,.05)],c,12,rot,False)
group('SprayCans')
for x,y,c in [(-1.72,2.72,'c0674c'),(-1.5,2.84,'4f7d7c'),(-1.28,2.66,'e6b45c'),(-1.95,2.86,'8c6c86')]: spray(x,y,c)
spray(-1.35,2.3,'c0674c',.087,(pi/2,0,.9)); spray(-4.75,1.32,'4f7d7c',.087,(pi/2,0,-.6))
for x,y,c in [(-2.32,2.82,'8faea5'),(-2.62,2.7,'d97c58')]:
    spin((x,y,0),[(0,.17,.17),(.34,.18,.18),(.34,.155,.155),(.29,.15,.15)],'b8b4b4',18,O,False); drum((x,y,.3),.15,.01,c,16)
    for a in (-1.2,-1.9,-2.6): tube([(x+.182*cos(a),y+.182*sin(a),.34),(x+.186*cos(a),y+.186*sin(a),.34-R(.08,.24))],.022,c,6)
line((-2.32,2.68,.4),(-2.2,2.5,.02),.02,'b07c55')
# The lamp that came with the sofa, still good
group('FloorLamp',(-1.56,2.74,0))
drum((0,0,.04),.2,.08,'7a5a58',18); tube([(0,0,.06),(0,0,.6),(.02,0,1.2),(.02,0,1.6)],.026,'c08a5c',8); egg((0,0,.62),(.05,.05,.07),'c08a5c',n=10,m=6)
tube([(.1,.1,.03),(.3,.3,.02),(.42,.36,.5),(.34,.36,1.5)],.013,'3c3648',5,4)
group('LampshadeGlow',(-1.54,2.74,0),(.03,.05,0))
spin(O,[(1.32,.29,.29),(1.74,.185,.185)],'ffb966',20,O,False)
for z,r in ((1.32,.29),(1.74,.185)): loop(0,0,z,r,.018,'b5703f',20)
# Giovanni's sent him home with one, and he saved a slice
pizza_carton('Takeout',(-3.52,2.08,.6),-.2)
group('LastSlice',(-3.42,2.24,.8),(0,0,.5)); slice_of_pie()
group('Cup',(-3.0,1.02,0)); drum((0,0,.142),.087,.282,'fff0cd',14,r2=.123); drum((0,0,.151),.101,.172,'c94a3b',14,r2=.124); drum((0,0,.284),.131,.03,PAPER,16); tube([(0,0,.29),(0,0,.407),(.12,0,.451)],.014,'e74f3f',7)
# Gino's half of the lot: a radio and the shades he forgot
group('Radio',(.66,WALL-.42,.42),(0,0,-.12))
rect((0,0,.24),(.92,.26,.46),'5a5468',b=.05); rect((0,-.135,.24),(.86,.02,.4),'8b8794',b=.01)
for x in (-.29,.29):
    drum((x,-.15,.2),.155,.03,'3c3648',20,(pi/2,0,0)); drum((x,-.17,.2),.115,.02,'6d6679',20,(pi/2,0,0)); drum((x,-.185,.2),.04,.02,'d8b27c',12,(pi/2,0,0))
rect((0,-.15,.17),(.22,.02,.17),'3c3648'); rect((0,-.16,.18),(.16,.02,.08),'e6b45c')
for i in range(5): rect((-.12+i*.06,-.15,.38),(.045,.03,.04),pick(['c0674c','ead2a4','ead2a4']))
tube([(-.4,0,.46),(-.4,0,.62),(.4,0,.62),(.4,0,.46)],.026,'3c3648',8); line((.34,.08,.46),(.62,.1,.96),.01,'c3bfbd',5)
for s in (-1,1): egg((s*.09-.05,-.1,.5),(.075,.02,.05),'2f2840',(-.5,0,0),12,6); line((s*.16-.05,-.1,.51),(s*.15-.05,.1,.475),.009,'2f2840',5)
line((-.08,-.105,.515),(-.02,-.105,.515),.01,'2f2840',5)
group('MilkCrate',(-4.72,.62,0),(0,0,.22))
for z in (.05,.18,.32,.45): rect((0,0,z),(.76,.6,.07),'4f7d7c',b=.014)
for x in (-.35,-.21,-.07,.07,.21,.35):
    for s in (-1,1): rect((x,s*.285,.24),(.04,.04,.44),'5f8f8b')
for y in (-.2,0,.2):
    for s in (-1,1): rect((s*.365,y,.24),(.04,.04,.44),'5f8f8b')
pad((0,0,.5),(.7,.54,.12),'8c6c86',k=.4)

col('08   Left behind')
by_fence=lambda x,y,z=-.02: along((x,y,z),FENCE,TURN)
group('Tires')
for i,(x,y) in enumerate([(5.85,-.62),(5.9,-.58),(5.8,-.67)]): tire((x,y,.12+i*.25))
tire((5.2,-.72,.4),(1.2,0,.5)); tire((-5.7,-4.45,.13))
tire(by_fence(3.42,-.42,.43),(1.33,0,-.3))
group('PaintedDrum',by_fence(4.35,-.55),(0,0,-.3))
oil_drum(O,'5f8a86')
for z in (.2,.62,1.05):
    for _ in range(5): a=R(4.,5.35); mark_face(.44*cos(a),.44*sin(a)-.02,z+R(-.1,.1),R(.03,.08),R(.02,.06),pick(['b56f4e','9a5b45','78a29a']))
for x in (-.12,.12): mark_face(x,-.452,.82,.035,.06,'f3dfb0')
ink(spline([(-.19,.58),(0,.46),(.19,.58)],4,False),-.448,.022,'f3dfb0',1)
drum((0,0,1.25),.4,.02,'4a3f52',22)
for a,b,c in [((.1,.05,.6),(.32,.1,2.05),'b07c55'),((-.12,.05,.6),(-.3,.2,1.8),'c79763'),((0,.12,.6),(.05,.35,1.95),'a9764c')]: beam(a,b,.12,c,.05)
roadwork=group('ActCone',(6.05,-1.25,0),(0,0,.3)); cone(O,.92)
rect((0,0,.73),(.2,.13,.14),'5b4d5f',(0,0,-.69),.02); drum((0,0,.91),.145,.1,'5b4d5f',20,(pi/2,0,-.69))
group('ActConeGlow',(0,0,.91),(0,0,-.69),roadwork)
for s in (-1,1): spin((0,s*.045,0),[(0,.105,.105),(.025,.09,.09),(.04,.04,.04)],'ffb04c',18,(-s*pi/2,0,0))
group('SpareCone'); cone((-6.15,-3.2,.16),.8,(1.45,0,.9))
group('Offcuts')
for a,b,w_,c in [((-6.9,-3.4,.05),(-5.1,-4.1,.05),.3,'b7825a'),((-7.2,-3.9,.06),(-5.6,-4.4,.12),.26,'9d6656'),((1.52,2.5,.0),(1.44,2.9,1.2),.2,'9d6656'),((1.8,2.62,.0),(1.7,2.92,1.42),.2,'b7825a'),((1.72,2.4,.0),(1.6,2.84,.86),.17,'8a5a4c')]: plank(a,b,w_,c)
crate('Borrowed',(-6.55,-.12,0),-.25)
group('Ball',(4.12,.6,.27),(.5,.3,.4))
egg(O,(.27,.27,.27),'bf6a42',n=20,m=12)
for r in ((0,0,0),(pi/2,0,0),(0,pi/2,0)):
    M=Euler(r).to_matrix(); tube([M@V((.27*cos(tau*i/24),.27*sin(tau*i/24),0)) for i in range(25)],.01,'5a3d42',5)
# The board before this one, in two pieces
for name,p,a,s in (('SnappedNose',(1.2,-4.16,.05),.2,-1),('SnappedTail',(1.88,-4.42,.05),-.34,1)):
    group(name,p,(0,0,a))
    for z0,z1,c in ((-.03,-.004,'8a5a4c'),(-.004,.014,'e6c08a'),(.014,.036,'4f7d7c')): ply(z0,z1,c,*sorted((s*.06,s*.76)))
    for i in range(6):
        y=-.22+.088*i
        for z,l,c in ((.005,R(.08,.22),'efcf9a'),(.035,R(.0,.1),'4f7d7c')): poly([(s*.07,y-.045,z),(s*.07,y+.045,z),(s*(.05-l),y+R(-.03,.03),z)],c)
    for x in (s*.2,s*.3): poly([(x-.03,-.255,.038),(x+.03,-.255,.038),(x+.03,.255,.038),(x-.03,.255,.038)],'f3dfb0')
# Sneakers over the wire
group('Wires')
tube([(-6.1,.6,6.6),(-2.6,1.3,5.25),(1.28,1.62,3.78),(4.2,2.8,4.6),(7.4,4.2,6.4)],.022,D,7,7)
tube([(-6.1,.6,6.9),(-2.4,1.9,5.2),(1.5,WALL-.1,5.3)],.022,D,7,7)
group('ActSneakers',(1.28,1.62,3.78))
for s,l,a in ((-1,.34,.36),(1,.47,.28)):
    M=Euler((0,a,-.39+(pi if s<0 else 0)+.2)).to_matrix(); h=V((s*.33*.92,-s*.33*.38,-l)); at=lambda u,v,w_:tuple(h+M@V(((u+.02)*1.2,w_*1.2,(v-.38)*1.2)))
    tube([(0,0,.03),(s*.03,-.02,-.12),tuple(h)],.013,'f3e3c2',5,3)
    for outline,w_,c in (([(-.22,-.03),(.29,-.03),(.35,.01),(.35,.03),(-.22,.03)],.1,'6b4a50'),([(-.225,.025),(.35,.025),(.34,.085),(-.225,.085)],.098,'fbeccb'),
        ([(-.2,.08),(.335,.08),(.325,.13),(.29,.165),(.22,.185),(.13,.21),(.065,.27),(.03,.36),(-.17,.38),(-.215,.22)],.082,'dea23f'),
        ([(.21,.085),(.338,.085),(.328,.132),(.292,.168),(.215,.19)],.086,'bd8233'),([(-.218,.085),(-.12,.085),(-.12,.19),(-.18,.27),(-.22,.22)],.086,'4f7d7c'),
        ([(-.18,.33),(.035,.32),(.025,.385),(-.175,.405)],.088,'4f7d7c'),([(-.01,.3),(.05,.3),(.05,.46),(0,.47)],.05,'efbb5c')):
        mu,mv=(sum(q[i] for q in outline)/len(outline) for i in (0,1))
        loft([[at(mu+(u-mu)*f,mv+(v-mv)*f,k*w_) for u,v in outline] for k,f in ((-1,.88),(-.75,1),(.75,1),(1,.88))],c,False)
    for i in range(3): line(at(.13-.035*i,.215+.045*i,-.086),at(.13-.035*i,.215+.045*i,.086),.018,'fbeccb',6)
    for k in (-.084,.084):
        egg(at(-.04,.19,k),(.036,.012,.03),'fbeccb',M,8,5)
        for i in (-1,0,1): egg(at(-.04+.036*i,.236-.01*abs(i),k),(.014,.01,.017),'fbeccb',M,6,4)
group('LightPole',(-6.1,.6,0))
drum((0,0,5.2),.2,10.4,'7c4b3f',14,r2=.15)
for j in range(16):
    a=R(0,tau); tube([(.2*cos(a),.2*sin(a),R(.2,1.2)),(.185*cos(a),.185*sin(a),R(2.2,3.6)),(.17*cos(a),.17*sin(a),5.4)],[.006,.014,.001],pick(['523940','976448']),5)
for z in (1.1,2.9,4.6): drum((0,0,z),.2,.09,IRON); drum((0,0,z+.05),.2,.02,'94766d')
for z,a,c in [(1.75,.12,'e3c890'),(2.32,-.1,'c7755a')]:
    rect((.02,-.2,z),(.36,.03,.5),c,(0,a,-.2),.01)
    for j in range(3): rect((.02,-.222,z+.15-.07*j),(.26,.012,.034),SHADE,(0,a,-.2))
    egg((.02,-.222,z-.13),(.08,.016,.075),SHADE,n=10,m=5)

col('09   What grows anyway')
greens=['5f7a49','819044','9ea34d','8a944a','b2a951','7f913c']
def sunflower(x,y,h,lean=0.,s=1.):
    top=V((x+lean,y-.12,h)); n=V((-.3+lean*.5,-.8,.42)).normalized(); a=n.orthogonal().normalized(); b=n.cross(a)
    tube([(x,y,0),(x+lean*.3,y+.02,h*.5),(x+lean*.8,y+.03,h*.93),tuple(top)],[.045*s,.04*s,.034*s,.03*s],'76883f',7,3)
    for i in range(6):
        z=h*(.16+.12*i); w_=R(0,tau); p=V((x+lean*z/h*.7,y,z)); leaf(p,p+V((cos(w_)*.42,sin(w_)*.42,R(-.12,.1)))*s,.13*s,pick(greens))
    for ring_,l,c in ((0,.36,'d9963a'),(1,.31,'efb84c')):
        for i in range(13):
            t=tau*(i+.5*ring_)/13; d=a*cos(t)+b*sin(t); p=top+d*.13*s+n*.02*ring_
            leaf(p,top+d*l*s+n*R(.0,.06),.062*s,tint(c,R(.93,1.06)))
    M=n.to_track_quat('Z','Y').to_matrix(); spin(tuple(top),[(-.03,.1*s,.1*s),(.03,.17*s,.17*s),(.07,.14*s,.14*s),(.08,.05*s,.05*s)],'6b4340',14,M); spin(tuple(top),[(.075,.08*s,.08*s),(.09,.04*s,.04*s)],'8f5c3f',12,M)
group('LeavesSunflowers')
for x,y,h,l,s in [(6.5,.2,2.3,-.1,1.1),(6.1,.55,1.8,.05,.95),(6.85,-.35,1.7,-.05,1.),(6.95,.3,2.8,.0,1.05)]: sunflower(x,y,h,l,s)
def dandelion(x,y,z,k):
    """A rosette of toothed leaves, three flowers and one gone to seed."""
    for i in range(8):
        a=tau*i/8+R(-.25,.25); d=V((cos(a),sin(a),R(.12,.4)))*R(.3,.46)*k; p=V((x,y,z)); c=pick(greens); leaf(p,p+d,.055*k,c)
        for s in (-1,1): leaf(p+d*.52,p+d*.68+V((-d.y,d.x,0))*s*.32,.04*k,c)
    for i in range(4):
        a=.5+tau*i/3+R(-.3,.3); h=R(.4,.58)*k if i<3 else .74*k; far=R(.2,.3)*k if i<3 else .06*k
        top=V((x+far*cos(a),y+far*.7*sin(a),z+h)); tube([(x,y,z),(x+(top.x-x)*.3,y+(top.y-y)*.3,z+h*.55),tuple(top)],.011*k,'a9a262',5,2)
        if i<3:
            n=V((R(-.4,0),-.62,R(.6,.8))).normalized(); u=n.orthogonal().normalized(); v=n.cross(u)
            for m,l,h,c in ((13,.105,0,'e79f2c'),(8,.076,.022,'ffc83c')):
                for j in range(m): t=tau*j/m; leaf(top+n*h*k,top+(u*cos(t)+v*sin(t))*l*k+n*(h+.024)*k,.036*k,c)
            egg(tuple(top+n*.02*k),(.034*k,.034*k,.03*k),'ffd75e',n=7,m=4)
        else:
            egg(tuple(top),(.115*k,.115*k,.115*k),'f0e4cd',n=12,m=8); egg(tuple(top-V((0,0,.11*k))),(.022*k,.022*k,.03*k),'8a7a55',n=6,m=4)
            for j in range(36):
                t=j*2.4; q=1-2*(j+.5)/36; d=V((cos(t)*sqrt(1-q*q),sin(t)*sqrt(1-q*q),q))*k; leaf(top+d*.1,top+d*.138,.014*k,'fff3dc')
group('LeavesWeeds')
for x,y,k,f in [(-5.3,2.9,1.1,1),(-2.55,2.96,.7,0),(-1.05,2.35,.55,0),(2.02,2.62,.75,1),(-2.95,2.2,.5,0),(4.75,-1.15,.6,0),(5.4,-1.55,.95,1),(3.0,-3.2,.4,0),(4.6,-3.6,.8,0),(-3.2,-3.0,.45,0),(-3.4,-.2,.6,1),(-5.4,-.1,.8,0),(2.1,.2,.32,0),(.9,-4.95,.6,0),(-3.9,-5.2,.8,0),(4.2,.8,.55,0),(-4.2,-3.2,.6,0),(2.5,-1.55,.34,0)]: (dandelion if f else sprig)(x,y,0,k)
for i in range(20):
    x=R(.3,8.5); p=by_fence(x,-R(.02,.35),0)
    if abs(x-HOLE)>.95: (dandelion if i in (4,17) else sprig)(p[0],p[1],-.02,R(.35,.95))
for i in range(16):
    x=R(2,7.5); y=R(-1,1.8)
    if -1.9<off(x,y)<.5 and all((x-p[0])**2+(y-p[1])**2>.3 for p in trail): sprig(x,y,-.02,R(.25,.55),False)
group('LeavesThicket')
for x,y,z,s in [(-7.6,2.2,0,1.3),(-8.3,.9,0,1.6),(-8.9,-.8,0,1.5),(-8.6,-2.6,0,1.2),(7.7,-.9,0,1.3),(8.4,-2.1,0,1.5),(7.9,-3.6,0,1.4),(6.9,-4.7,0,1.2),(-7.9,-4.6,0,1.3)]: bush(x,y,z,s,46,FOLIAGE)
group('LeavesCanopy')
for x,y,z,s in [(-7.3,.9,6.75,1.15),(-7.25,.1,4.,.95),(3.95,-6.05,.75,1.15),(5.95,-4.95,.9,1.),(6.7,-4.2,1.7,1.25),(-7.5,-5.6,.7,.9),(8.2,.6,3.,1.2)]: canopy(x,y,z,s,12)
group('Pebbles')
for _ in range(130):
    x=R(-7,8); y=R(-5,3)
    if x*x+y*y>2.2 and (off(x,y)<.3 or R(0,1)<.25): egg((x,y,0),(R(.02,.06),R(.02,.05),R(.012,.035)),pick(['c3a38f','9c8078','8d7470','d3b294']),(0,0,R(0,3)),6,4)
group('Litter')
litter(58,-6.5,7,-5.4,2.3)
