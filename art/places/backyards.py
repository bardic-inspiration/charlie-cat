"""Two back yards and a garage. Hugo naps in one, and Cass knits on the fence between them."""
from mathutils import noise
from math import atan2, ceil, floor

WEATHERED=['ad9072','bd9f7c','a08467','b7946f','9a7f69','c4a987']
SIDING=['8d9f97','9bab9f','83968f','aab6a4','94a59c','a0a994']
TRIM='e6d3a8'
MOWN=['9c9a5f','a8a266','8e9259','b3a86d']
LONG=['5d6d48','6b7b4c','7b8850','53644a','8a9253']
STRAW='bfa877'
EARTH='a98463'

def step(a,b,x):
    t=max(0.,min(1.,(x-a)/(b-a)))
    return t*t*(3-2*t)
def away(x,y,pts):
    """Distance from a path on the ground."""
    p=V((x,y)); best=99
    for a,b in zip(pts,pts[1:]):
        a=V(a); d=V(b)-a
        best=min(best,(a+d*max(0,min(1,(p-a).dot(d)/d.length_squared))-p).length)
    return best

# The mower runs along LAWN radians. Lanes are measured across that, and t along it.
LAWN=.5
LANE=1.12
TRACK=[(2.75,3.3),(2.3,2.4),(1.5,1.35),(.5,.75)]
WALK=[(-1.95,1.95),(-1.62,1.02),(-.82,.22),(-.08,-.7),(.3,-1.85),(.42,-3.05),(.3,-4.25),(.05,-5.45),(-.3,-6.6),(-.75,-7.7),(-1.3,-8.8)]
DOG=(3.5,.5)
def lane(x,y): return (y*cos(LAWN)-x*sin(LAWN)+3.45)/LANE, x*cos(LAWN)+y*sin(LAWN)
def fence_y(x): return 3.4-.2768*(x-1.4)
def uncut(x,y):
    s,t=lane(x,y)
    return (s<-1 or (s<0 and t>2.05)) and away(x,y,WALK)>1.02
def ours(x,y): return y<fence_y(x)-.1 or x<1.3

def turf(x,y):
    n=noise.noise(V((x*.42,y*.42,3.1))); m=noise.noise(V((x*1.6,y*1.6,8.2)))
    if not ours(x,y): c=mix(mix('7f8456','a59a62',.4+n),'b8c65c',1-step(.6,1.9,away(x,y,[(2.5,3.6),(3.4,4.9)])))
    elif uncut(x,y): c='59683f'
    else: c=mix('848a50' if floor(lane(x,y)[0])%2 else 'b0aa69',STRAW,.22+.9*n)
    bare=max((1-step(.25,.95,away(x,y,TRACK)+.3*m))*ours(x,y),.95*(1-step(.7,1.75,away(x,y,[(DOG[0]-.4,DOG[1]-1.1),(DOG[0]-.9,DOG[1]-.9)])+.5*m)),
        .55*(1-step(.85,1.3,away(x,y,WALK)+.4*m)))
    return tint(mix(c,mix(EARTH,'c39d76',.5+m),bare),1+.09*m)

col('01   Underfoot   /   half a lawn')
group('GroundLawn')
nx,ny=112,84
pts=[(-13+26*i/nx,-10+19.5*j/ny,-.012) for j in range(ny+1) for i in range(nx+1)]
mesh(pts,[(k,k+1,k+nx+2,k+nx+1) for j in range(ny) for i in range(nx) for k in [j*(nx+1)+i]],[turf(x,y) for x,y,_ in pts],True)

def blade(x,y,h,w,c,lean=.5,z=-.01,root=.62):
    a=R(-1.3,.5); u=cos(a)*w; v=sin(a)*w
    p,q=R(-lean,lean)*h,R(-lean,lean)*h
    mesh([(x-u,y-v,z),(x+u,y+v,z),(x+p*.4+u*.8,y+q*.4+v*.8,z+h*.55),(x+p*.4-u*.8,y+q*.4-v*.8,z+h*.55),(x+p,y+q,z+h)],
        [(0,1,2,3),(3,2,4)],[tint(c,root)]*2+[c]*2+[tint(c,1.16)],True)
# Clipped stubble, thicker along the lanes and in the seams of the walk
group('GroundStubble')
for _ in range(2000):
    x=R(-7.5,8.5); y=R(-6.5,4.6)
    if ours(x,y) and uncut(x,y) or away(x,y,TRACK)<.5 or away(x,y,WALK)<.86: continue
    a=R(-.5,.5)+LAWN*(R(0,1)<.6)
    if R(0,1)<.45: mark(x,y,.0005+R(0,.002),R(.05,.2),R(.008,.02),tint(turf(x,y),pick([.86,.92,1.1,1.15])),6,a,.3)
    else: blade(x,y,R(.06,.12),R(.016,.028),tint(turf(x,y),R(1.,1.25)),root=.9)
group('GroundWalk')
edges=[]
for i,p in enumerate(WALK):
    d=(V(WALK[min(i+1,len(WALK)-1)])-V(WALK[max(i-1,0)])).normalized(); edges.append((V(p),V((d.y,-d.x))))
for (a,u),(b,v) in zip(edges,edges[1:]):
    d=(b-a).normalized()*.045; c=pick(CONCRETE); w=[R(.78,.86) for _ in range(4)]
    quad=[a+d-u*w[0],a+d+u*w[1],b-d+v*w[2],b-d-v*w[3]]; m=sum(quad,V((0,0)))/4
    top=.006+R(0,.014)
    loft([[(*(m+(q-m)*k),z) for q in quad] for z,k in ((-.1,1),(top-.02,1),(top,.975))],c,False)
    for _ in range(11):
        t=R(.1,.9); q=a.lerp(b,t)+u.lerp(v,t)*R(-.7,.7); mark(q.x,q.y,top+.001,R(.02,.16),R(.008,.024),tint(c,pick([.84,.9,1.1])),7,R(-.6,.5),.34)
for x,y,k in ((-1.4,.75,.8),(.35,-2.2,.7),(.1,-4.4,.8)): crack(x,y,k,'a07f70',.02)

def clump(x,y,h,w,tones,n=6,spread=.12,root=.62):
    c=pick(tones)
    for _ in range(n): blade(x+R(-spread,spread),y+R(-spread,spread),h*R(.65,1.1),w*R(.8,1.2),tint(c,R(.9,1.12)),.55,root=root)
group('LeavesUncut')
for _ in range(500):
    x=R(-.5,9.); y=R(-8.,.4)
    if uncut(x,y) and away(x,y,[(5.05,-.75),(6.5,-.4)])>.62: clump(x,y,R(.3,.52),.036,LONG)
for i in range(46):
    x=-1+.17*i; clump(x+R(-.05,.05),fence_y(max(x,1.4))-.12 if x>1.4 else 3.3,R(.16,.36),.03,LONG+MOWN,5,.1,.75)
for a,b in zip(WALK,WALK[1:]):
    for _ in range(9):
        t=R(0,1); s=pick([-1,1]); d=(V(b)-V(a)); q=V(a)+d*t+V((-d.y,d.x)).normalized()*s*R(.83,.95)
        if q.length>1.15: clump(q.x,q.y,R(.1,.19),.026,MOWN,5,.09,.82)

group('LeavesSeedheads')
def tuft(q,r,tones):
    """A dandelion's ragged head, turned to the camera."""
    M=V((-.35+R(-.3,.3),-.75,.56+R(-.2,.3))).to_track_quat('Z','Y').to_matrix(); a=R(0,tau)
    for i,(k,n,c) in enumerate(zip((1,.74,.22),(17,12,6),tones)):
        poly([q+M@V((r*k*f*cos(a+pi*j/n),r*k*f*sin(a+pi*j/n),.012*i)) for j in range(2*n) for f in [(1,.82)[j%2]]],c)
SEED=('cdc3a6','f3ead0','9a8060'); BLOOM=('d19a34','ecbb48','b8742f')
for x,y,n,tones in [(4.5,-3.2,5,SEED),(3.4,-4.3,3,BLOOM),(4.2,-5.2,4,SEED),(2.1,-5.9,3,SEED),(5.6,-2.4,4,BLOOM),(4.2,-2.35,3,()),(5.2,-4.1,4,()),(7.,-1.6,4,SEED),(7.4,-3.3,3,BLOOM),(6.2,-4.6,3,SEED)]:
    for i in range(n):
        a=tau*i/n+R(-.4,.4); q=V((x+R(.1,.3)*cos(a),y+R(.1,.3)*sin(a),R(.42,.7))); line((x+.6*(q.x-x),y+.6*(q.y-y),0),q,.014,'93a25e',5)
        if tones: tuft(q,R(.085,.11),tones)
        else: tube([q-V((0,0,.02)),q+V((.02,0,.1)),q+V((.08,0,.2))],[.014,.03,.004],'b9ab6e',5,2)

# ---------------------------------------------------------------------------------------------
col('02   Number nine   /   the back of the house')
WALL=3.6
glows=[]
def glow(x,y,z,w,h,c='fcaa64'): glows.append((x,y,z,w,h,c))

def siding(x0,x1,z0,z1,y,tones,holes=(),h=.29):
    """Lapped boards facing -Y. Holes are (x0,x1,z0,z1) left bare."""
    rect(((x0+x1)/2,y+.32,(z0+z1)/2),(x1-x0,.5,z1-z0),tint(tones[0],.7))
    for j in range(ceil((z1-z0)/h)):
        z=z0+(j+.5)*h; x=x0
        for a,b in sorted((a,b) for a,b,s,t in holes if s<z<t)+[(x1,x1)]:
            while a-x>.02:
                e=x+R(1.6,3.6); e=a if a-e<.6 else e
                c=pick(tones)
                rect(((x+e)/2,y,z),(e-x-.014,.06,h+.02),c,(-.13,0,R(-.003,.003)))
                rect(((x+e)/2,y-.036,z-h/2-.006),(e-x-.014,.03,.028),tint(c,.68))
                for _ in range(2):
                    if R(0,1)<.5:
                        u=R(x+.1,e-.1); w=R(.03,.13); v=z+R(-.1,.06)
                        panel([(u-w,v),(u-w*.4,v+.03),(u+w*.6,v+.02),(u+w,v-.012),(u,v-.03)],y-.056,pick(['c0a88a',tint(c,.84),tint(c,1.1)]))
                x=e
            x=max(x,b)

def curtain(x0,x1,z0,z1,y,tones,waves=3,amp=.022):
    """Gathered cloth, one strip of color at a time."""
    n=len(tones)
    for i,c in enumerate(tones):
        cols=[x0+(x1-x0)*(i+k/3)/n for k in range(4)]
        mesh([(x,y-amp*sin((x-x0)/(x1-x0)*tau*waves),z) for z in (z0,z1) for x in cols],[(k,k+1,k+5,k+4) for k in range(3)],c,True)

def sash(x,z,w,h,y=WALL-.05,trim=TRIM,cols=2,rows=2,sill=True,bars=None):
    """Painted window frame standing on the wall, around panes given to glow()."""
    bars=bars or tint(trim,.86)
    for s in (-1,1): rect((x+s*(w/2+.07),y-.05,z),(.15,.14,h+.1),trim,b=.02)
    rect((x,y-.06,z+h/2+.1),(w+.42,.17,.17),trim,b=.025)
    for i in range(1,cols): rect((x-w/2+w*i/cols,y-.05,z),(.05,.07,h),bars,b=.01)
    for j in range(1,rows): rect((x,y-.06,z-h/2+h*j/rows),(w,.08,.06),bars,b=.01)
    if sill:
        rect((x,y-.15,z-h/2-.05),(w+.5,.36,.1),tint(trim,1.06),b=.025)
        rect((x,y-.08,z-h/2-.15),(w+.3,.18,.12),tint(trim,.76),b=.015)

DOOR=-1.95
KITCHEN=(.12,2.36,1.62,1.36)
group('NumberNine')
siding(-8.4,1.3,.62,10.,WALL,SIDING,[(DOOR-.62,DOOR+.62,0,3.05),(KITCHEN[0]-.8,KITCHEN[0]+.8,1.65,3.05),(-4.55,-3.45,3.45,4.75)])
for j in range(2):
    x=-3.6
    while x<1.3:
        w=R(.5,.8); rect((x+w/2,WALL-.03,.155+.3*j),(min(w,1.32-x)-.02,.12,.285),pick(['a08078','9a7a74','ab8b7e','8f726f']),b=.03); x+=w
rect((-3.5,WALL-.06,.65),(9.7,.16,.1),'b9a889',b=.015)
rect((1.27,WALL-.05,5.3),(.17,.16,9.4),TRIM,b=.02)
# Kitchen: the light everyone steers by
kx,kz,kw,kh=KITCHEN
glow(kx,WALL-.06,kz,kw,kh)
sash(kx,kz,kw,kh)
for x0,x1 in ((kx-.8,kx-.28),(kx+.3,kx+.8)): curtain(x0,x1,kz-.08,kz+.66,WALL-.085,['d98a72','ead2a4']*3,2)
curtain(kx-.8,kx+.8,kz+.44,kz+.68,WALL-.095,['d98a72','ead2a4']*7,5)
ink([(kx-.8,kz-.08),(kx-.28,kz-.08)],WALL-.09,.016,'c06a58',1)
line((kx+.02,WALL-.075,kz+.68),(kx+.02,WALL-.075,kz+.28),.012,'7a4a3c',5)
spin((kx+.02,WALL-.075,kz+.12),[(0,.2,.02),(.05,.19,.02),(.17,.05,.02)],'9c5140',12)
for x,w,h,c in [(-.6,.1,.26,'9d5a43'),(-.4,.07,.33,'7f7750'),(.5,.12,.2,'8a5647'),(.68,.06,.3,'a8683f')]:
    spin((kx+x,WALL-.075,kz-.66),[(0,w,.02),(h*.6,w,.02),(h*.8,w*.45,.02),(h,w*.5,.02)],c,10)
# A pie cooling on the sill
px,py,pz=kx+.12,WALL-.28,kz-kh/2
spin((px,py,pz),[(0,.17,.14),(.09,.25,.2),(.1,.27,.22)],'c3cbc4',18)
spin((px,py,pz+.09),[(0,.25,.2),(.05,.22,.18),(.1,.11,.09),(.11,.01,.01)],'d9954f',16)
for a in (-.5,.5): beam((px-.17,py+a*.1,pz+.165),(px+.17,py+a*.1,pz+.165),.03,'b4642f',.03)
for x,k in ((-.62,.45),(.68,.4)):
    drum((kx+x,py,pz+.1),.1,.2,'b9573d',12,r2=.14); drum((kx+x,py,pz+.2),.15,.05,'cf7450',12)
# Upstairs, with a box air conditioner that drips on the garage
glow(-4,WALL-.05,4.1,1.,1.2,'c9b48c')
sash(-4,4.1,1.,1.2)
curtain(-4.48,-4.05,3.95,4.7,WALL-.08,['e4d4b4','d6c19c']*3,2)
rect((-3.78,WALL-.42,3.78),(.86,.72,.56),'c9c2ab',b=.04)
rect((-3.78,WALL-.79,3.78),(.74,.03,.44),'8f8b83',b=.01)
for i in range(6): rect((-3.78,WALL-.81,3.6+.072*i),(.7,.03,.03),'d8d1ba',(-.4,0,0))
for x in (-4.08,-3.48): beam((x,WALL-.05,3.2),(x,WALL-.6,3.5),.06,'7a736f')
glow(.1,WALL-.05,5.4,1.2,1.2,'c9b48c'); sash(.1,5.4,1.2,1.2)
# Downspout, meter, tap, and the wires that come in over the hood
tube([(1.02,WALL-.16,10),(1.02,WALL-.16,.5),(1.02,WALL-.3,.22),(1.02,WALL-.55,.12)],.075,'8b9a94',10)
for z in (1.3,3.05,4.6): drum((1.02,WALL-.16,z),.095,.07,'6f7d79',10)
rect((-.98,WALL-.16,1.75),(.34,.2,.5),'7c8583',b=.03); drum((-.98,WALL-.29,1.84),.12,.08,'d8d6c0',14,(pi/2,0,0)); line((-.98,WALL-.34,1.84),(-.93,WALL-.34,1.9),.012,D)
tube([(-.98,WALL-.1,2.),(-.98,WALL-.1,3.3),(-.6,WALL-.1,3.52),(1.2,WALL-.12,3.6)],.025,'5d5a62',7,3)
BRASS='b98f4c'
drum((-.5,WALL-.12,.9),.042,.24,BRASS,10,(pi/2,0,0)); egg((-.5,WALL-.22,.91),(.06,.065,.07),BRASS,n=10,m=6); tube([(-.5,WALL-.22,.9),(-.5,WALL-.31,.89),(-.5,WALL-.34,.84),(-.5,WALL-.35,.76)],[.04,.04,.044,.054],BRASS,10,3)
line((-.5,WALL-.22,.96),(-.5,WALL-.22,1.05),.02,BRASS,6); drum((-.5,WALL-.22,1.06),.085,.03,'b9573d',10)

group('BackDoor',(DOOR,WALL-.04,0))
rect((0,-.03,1.78),(1.5,.16,2.6),'5b4a52',b=.03)
for s in (-1,1): rect((s*.66,-.1,1.78),(.17,.2,2.62),TRIM,b=.025)
rect((0,-.1,3.06),(1.5,.22,.18),TRIM,b=.025)
glow(DOOR,WALL-.15,2.15,1.1,1.45,'f4a85c')
rect((0,-.12,.95),(1.12,.05,.9),'6f5148')
# Little shingled hood on brackets
for s in (-1,1): beam((s*.78,-.02,2.85),(s*.78,-.62,3.2),.09,'c5b088')
for i in range(4):
    for k in range(9):
        rect((-.96+.24*k+(.06 if i%2 else -.03),-.72+.22*i,3.24+.115*i),(.225,.27,.04),pick(['7d5f5f','8a6a63','735a62','91726a']),(.48,0,0),.012)
rect((0,-.8,3.16),(2.08,.07,.12),TRIM,b=.02)
# The screen door never quite shuts
group('ScreenDoor',(DOOR-.55,WALL-.2,.52),(0,0,-.32))
G='5c8470'
for x in (.05,1.05): rect((x,0,1.2),(.12,.07,2.4),G,b=.015)
for z,h in ((.09,.18),(.92,.13),(2.33,.14)): rect((.55,0,z),(1.,.07,h),G,b=.015)
rect((.55,0,.5),(.92,.03,.76),tint(G,.8),b=.01)
for a,b in (((.1,.18),(1.,.84)),((1.,.18),(.1,.84))): beam((a[0],-.025,a[1]),(b[0],-.025,b[1]),.05,tint(G,1.15),.03)
for i in range(13): line((.11+.073*i,0,.98),(.11+.073*i,0,2.28),.0075,'5a5358',4)
for i in range(17): line((.1,0,1.02+.078*i),(1.,0,1.02+.078*i),.0075,'5a5358',4)
tube([(1.03,-.05,1.12),(1.03,-.12,1.15),(1.03,-.12,1.32),(1.03,-.05,1.35)],.018,'d2a35c',7)
rect((.3,-.02,1.85),(.2,.02,.16),'e3c890',(0,.2,0))

group('Stoop',(DOOR,WALL-.1,0))
deck=['a89b90','b3a598','9c8f87','ada093']
for i in range(7): rect((0,-.1-.145*i,.49),(1.96,.135,.07),pick(deck),(0,R(-.004,.004),0),.012)
rect((0,-1.02,.38),(1.9,.05,.16),'7d6d6b'); rect((0,-.5,.22),(1.84,.96,.44),'4c3f4b')
for i in range(8): rect((-.84+.24*i,-1.0,.17),(.2,.04,.34),pick(['8f7f78','85746f']),b=.01)
for i,z in ((0,.33),(1,.165)):
    y=-1.17-.27*i
    rect((0,y,z-.03),(1.6,.3,.065),pick(deck),b=.014); rect((0,y+.13,z-.12),(1.54,.04,.17),'85746f')
    mark(R(-.1,.1),y,z+.0045,.38,.09,'c3b3a2',12,0,.25)
for s in (-1,1):
    beam((s*.76,-1.05,.3),(s*.76,-1.62,-.02),.07,'8a7a74',.2)
    for y,z,h in ((-1.0,.5,.95),(-1.56,0,1.1)):
        rect((s*.9,y,z+h/2),(.12,.12,h),TRIM,b=.02); egg((s*.9,y,z+h+.03),(.085,.085,.07),tint(TRIM,1.05),n=10,m=6)
    beam((s*.9,-1.0,1.38),(s*.9,-1.56,1.02),.08,TRIM,.06); beam((s*.9,-.08,1.38),(s*.9,-1.,1.38),.08,TRIM,.06)
    for y in (-.25,-.45,-.65,-.85): line((s*.9,y,.5),(s*.9,y,1.36),.025,'d0bd95',6)
# Boots, a milk crate of empties and a dish somebody keeps full
rect((.05,-.62,.535),(.86,.46,.03),'a2604c',(0,0,.04),.01)
for i in range(5): rect((.05,-.8+.09*i,.552),(.8,.03,.008),'c98b63',(0,0,.04))
for x,a in ((-.72,.2),(-.52,-.1)):
    spin((x,-.6,.53),[(0,.075,.09),(.3,.085,.09),(.33,.095,.1)],'6c7a5a',12); egg((x-.02,-.69,.58),(.075,.14,.06),'617051',n=10,m=6)
drum((.72,-.86,.555),.13,.06,'cfd3c6',14,r2=.15); drum((.72,-.86,.58),.12,.02,'f3e6c8',12)

# ---------------------------------------------------------------------------------------------
col('03   The garage   /   next basket wins')
GX=-5.25; GY=1.72
def at_garage(x,y=0,z=0): return (GX+x,GY+y,z)
group('Garage',(GX,GY,0))
brick_wall(-3.8,1.62,0,3.05,0,['b56f58','ab6a56','bb7a60','a4614f','c0836a','9e6153'],1.8,[(-1.42,1.42,0,2.32)])
for x in (-1.36,1.36): rect((x,-.06,1.12),(.17,.2,2.24),TRIM,b=.02)
rect((0,-.07,2.3),(3.1,.24,.22),'c4ae8a',b=.03)
rect((-1.1,.86,3.1),(5.5,2.0,.12),'5e5560'); rect((-1.1,-.06,3.12),(5.6,.3,.16),'b79a80',b=.03); rect((1.6,.9,3.12),(.26,2.,.16),'b79a80',b=.03)
for x in (-3.3,-1.7,.2): rect((x,.95,3.17),(.06,1.6,.02),'6f6570')
# Raised-panel door in old butter paint
DOORS=['d8bd86','cfb27c','dcc491','c8aa76']
for j in range(4):
    z=.32+.54*j
    rect((0,0,z),(2.58,.1,.52),pick(DOORS),b=.02)
    for i in range(4):
        x=-.945+.63*i
        if j==3:
            rect((x,-.06,z),(.5,.05,.34),'8c7353',b=.012); rect((x,-.085,z),(.42,.02,.26),pick(['56606b','4e5663','5d6870']))
            panel([(x-.16,z-.1),(x-.02,z+.12),(x+.05,z+.12),(x-.08,z-.1)],-.098,'8d9da0')
        else:
            rect((x,-.055,z),(.5,.04,.36),tint(DOORS[0],.84),b=.012); rect((x,-.078,z),(.4,.03,.26),pick(DOORS),b=.012)
    for _ in range(7):
        x=R(-1.2,1.2); w=R(.03,.1); v=z+R(-.24,.2)
        panel([(x-w,v),(x-w*.2,v+.035),(x+w,v+.015),(x+w*.5,v-.02)],-.1,pick(['a97e58','b98f63','8f7a68']))
rect((0,-.11,.42),(.3,.05,.05),'6b6468',b=.012)
# The running score, in chalk
for i in range(4): line((-2.25+.09*i,-.07,1.15),(-2.23+.09*i,-.07,1.45),.012,'f0dcb8',5)
line((-2.33,-.075,1.2),(-1.88,-.075,1.4),.012,'f0dcb8',5)

group('Hoop',at_garage(-.05,-.12,2.55))
for s in (-1,1): beam((s*.3,.1,.15),(s*.3,-.24,.42),.08,'6b6468')
rect((0,-.27,.55),(1.3,.07,.9),'e8d8b4',(0,.03,0),.03)
for a,b in (((-.58,.17),(.58,.17)),((-.58,.95),(.58,.95)),((-.58,.17),(-.58,.95)),((.58,.17),(.58,.95)),((-.25,.28),(.25,.28)),((-.25,.62),(.25,.62)),((-.25,.28),(-.25,.62)),((.25,.28),(.25,.62))):
    line((a[0],-.312,a[1]),(b[0],-.312,b[1]),.02,'bf5a43',5)
for x,z,w in ((-.42,.8,.09),(.4,.35,.12),(.1,.82,.06)): panel([(x-w,z),(x-w*.3,z+.05),(x+w,z+.02),(x+w*.3,z-.04)],-.311,'c0a07c')
RIM=Euler((.16,.2,0)).to_matrix(); hub=V((.03,-.66,.2))
ring=[RIM@V((.36*cos(tau*i/20),.36*sin(tau*i/20),0))+hub for i in range(21)]
tube(ring,.03,'c65a34',8); beam((0,-.28,.24),tuple(RIM@V((0,.36,0))+hub),.12,'a84a30',.06)
for i in range(10):
    for s in (-1,1):
        p=[RIM@V((r*cos(tau*i/10+s*k*.314),r*sin(tau*i/10+s*k*.314),0))+hub+V((0,0,-.17*k)) for k,r in enumerate((.35,.29,.23,.2)[:3 if i in (2,3) else 4])]
        tube(p,.011,'efe0c0',4)

group('BarnLamp',at_garage(1.12,-.06,2.5))
tube([(0,0,0),(0,-.05,.62),(0,-.2,.86),(0,-.5,.88),(0,-.62,.72)],.03,'4c4653',8,4); rect((0,0,.05),(.14,.06,.22),'4c4653',b=.02)
spin((0,-.63,.5),[(0,.24,.24),(.05,.22,.22),(.14,.09,.09),(.22,.06,.06)],'5f8472',16,soft=False)
group('BarnGlow',at_garage(1.12,-.69,2.94)); egg(O,(.115,.115,.13),'ffd08a',n=12,m=7)
def ball(p,r,c,seam):
    egg(p,(r,r,r),c,n=18,m=10)
    for a in (0,1.05,2.1): tube([V(p)+Euler((.5,.3,a)).to_matrix()@V((r*1.004*cos(tau*i/20),0,r*1.004*sin(tau*i/20))) for i in range(21)],.012,seam,4)
group('OnTheRoof',at_garage(0,0,3.16))
spin((.35,1.05,.02),[(0,.24,.24),(.05,.25,.25),(.06,.2,.2)],'cf8a72',18); ball((-.55,.72,.12),.12,'b7b557','efe6c6')
poly([(1.05,.5,.02),(.62,.62,.05),(.7,.36,.05)],'efdcb0'); poly([(1.05,.5,.02),(.66,.5,.16),(.62,.62,.05)],'d6c19c')
rect((-1.3,1.2,.12),(.5,.5,.24),'8b9a94',b=.03); drum((-1.3,1.2,.3),.16,.16,'6f7d79',12)
group('GarageThings')
ball((-3.75,.72,.24),.24,'c4713f','5b3b3d')
x,y=-3.3,1.55
for i,(r,c) in enumerate([(.2,'b9573d'),(.19,'c56a4a'),(.18,'b9573d')]): spin((x,y,.09*i),[(0,r*.7,r*.7),(.24,r,r),(.24,r*1.12,r*1.12),(.32,r*1.12,r*1.12),(.32,r*.9,r*.9),(.28,r*.85,r*.85)],c,14,soft=False)
spin((-3.02,1.98,0),[(0,.2,.2),(.3,.21,.21),(.36,.18,.18),(.37,.02,.02)],'7f9c93',14); tube([(-3.2,1.94,.12),(-3.42,1.88,.3),(-3.5,1.86,.42)],[.045,.03,.03],'7f9c93',8); drum((-3.52,1.855,.45),.07,.05,'93ada3',10,(0,-.6,0)); tube([(-3.02,1.82,.34),(-3.02,1.9,.56),(-3.02,2.12,.54),(-3.02,2.18,.2)],.022,'6c877f',7,3)
# Rake and hula hoop against the brick
line((-3.72,1.35,.05),(-3.78,1.62,2.05),.03,'b98a58',7)
for i in range(9): tube([(-3.72,1.35,.3),(-3.72+.045*(i-4),1.33,.12),(-3.72+.055*(i-4),1.27,.02)],.011,'6d8276',4)
tube([(-6.72+.6*cos(tau*i/30),1.5-.12*sin(tau*i/30),.62+.6*sin(tau*i/30)) for i in range(31)],.035,'c98a93',8)
for x,y,c,paint in ((-6.1,1.3,'8fa3a0','6f8f86'),(-5.82,1.42,'c9b48c','b9573d')):
    drum((x,y,.16),.15,.32,c,16); drum((x,y,.325),.155,.025,'d8d6c0',16); mark(x,y,.34,.12,.12,paint,12)
    panel([(x-.09,.3),(x-.02,.3),(x-.03,.12),(x-.07,.16)],y-.155,paint)

group('GroundApron')
for i in range(3):
    for j in range(2):
        cut((-4.42-1.32*i,1.12-1.24*j,-.07),(1.29,1.21,.15+R(0,.015)),pick(['b49d8d','bda593','ab9486','b8a08d']),R(-.012,.012),.03)
for x,y in ((-4.3,.6),(-6,.9),(-5.2,-.2)): crack(x,y,.6)
mark(-5.1,.7,.012,.42,.24,'8c7a78',14,.3,.25); mark(-5.05,.72,.013,.24,.13,'7b6b70',14,.3,.25)
# Stepping stones over to the walk
for x,y,r in ((-3.35,.25,.4),(-2.5,.42,.36)): mark(x,y,.004,r,r*.76,'8d7b72',9,R(0,3),.1); mark(x,y+.015,.008,r*.93,r*.7,pick(CONCRETE),9,R(0,3),.1)
group('Chalk',(-5.05,-.12,.02),(0,0,-.3))
loop(0,0,0,.3,.014,'f3d79c',20)
for i in range(9): a=tau*i/9; line((.38*cos(a),.38*sin(a),0),(R(.5,.6)*cos(a),R(.5,.6)*sin(a),0),.014,'f3d79c',5)
for x in (-.1,.1): mark(x,.08,.002,.03,.045,'f3d79c',8)
tube([(-.13,-.06,0),(-.05,-.13,0),(.06,-.13,0),(.13,-.05,0)],.013,'f3d79c',5)

# ---------------------------------------------------------------------------------------------
col('04   The fence   /   and the neighbors')
def picket(x,h,w,c,y=0.,tilt=0.,z=0.,p=O):
    """Dog-eared board, tilted about its foot or about p."""
    e=w*.22; o=[(-w/2,z),(w/2,z),(w/2,h-e),(w/2-e,h),(-w/2+e,h),(-w/2,h-e)]
    M=Euler((0,tilt,0)).to_matrix()
    loft([[M@(V((x+u,d,v))-V(p))+V(p) for u,v in o] for d in (y-.035,y+.035)],c,False)
    grain=[(x+R(-.3,.3)*w,R(.1,.8)*h) for _ in range(3)]
    for u,v in grain:
        q=[M@(V((u+a,y-.038,min(v+b,h-.12)))-V(p))+V(p) for a,b in ((-.007,0),(.01,.02),(.006,R(.25,.6)),(-.002,R(.2,.5)))]
        poly(q,tint(c,pick([.78,.84,1.12])))
    for f in (.2,.8):
        u=x+R(-.03,.03); poly([M@(V((u+.017*cos(tau*i/7),y-.039,h*f+.017*sin(tau*i/7)))-V(p))+V(p) for i in range(7)],'5f4b4d')
GAP=(1.14,1.92)
group('BoardFence',(1.4,3.4,0),(0,0,-.27))
x=.12
while x<10.4:
    if not GAP[0]<x<GAP[1]: picket(x,2.02+R(-.07,.06)+.05*sin(x*1.3),.225,pick(WEATHERED),tilt=R(-.016,.016))
    x+=.24
for a,b in ((0,GAP[0]+.05),(GAP[1]-.05,10.5)): rect(((a+b)/2,.08,.42),(b-a,.08,.14),'7a5d55',b=.015)
rect((5.2,.08,1.62),(10.4,.08,.14),'7a5d55',b=.015)
for x in (0,GAP[1]+.1,4.6,7.4): rect((x,.14,1.05),(.17,.17,2.16),'86665a',b=.03)
# The way through: one board gone and one hanging from its top nail
picket(1.52,2.0,.225,'c4a987',-.06,-.36,p=(1.52,0,1.66))
rect((2.35,-.36,.03),(1.3,.23,.05),'ad9072',(0,.02,.1),.012)
# Cass's perch: a cap board, a cushion with a dent in it, and the basket
rect((.54,-.02,2.09),(1.4,.42,.06),'b08a6c',(0,.01,0),.02)
spin((1.0,0,2.12),[(0,.2,.15),(.05,.25,.19),(.09,.21,.16),(.065,.04,.04)],'8d7a9c',14)
NIBS=['c9a54f','b9573d','7f9fa0','d9bfa0','9a7f9f']
def yarn(p,r,c):
    egg(p,(r,r,r),c,n=14,m=9)
    for i in range(6):
        M=Euler((R(0,3),R(0,3),R(0,3))).to_matrix()
        tube([V(p)+M@V((r*1.01*cos(tau*k/12)*.94,r*1.01*sin(tau*k/12)*.94,r*.3*(i%2))) for k in range(13)],.011,tint(c,pick([.82,1.14])),4)
spin((.36,-.03,2.12),[(0,.2,.16),(.1,.25,.19),(.22,.28,.21),(.22,.25,.18),(.1,.22,.16)],'b98650',16,soft=False)
for j in range(4):
    for i in range(16):
        a=tau*(i+.5*(j%2))/16; r=.215+.024*j
        egg((.36+r*cos(a),-.03+r*.77*sin(a),2.15+.055*j),(.036,.02,.024),pick(['c99a5f','a87443','d3a86c']),(0,0,a+pi/2),6,4)
tube([(.36+.27*cos(a),-.03,2.33+.3*sin(a)) for a in (i*pi/12 for i in range(13))],.022,'a87443',7)
for dx,dy,r,c in ((-.12,-.04,.125,NIBS[1]),(.1,-.06,.12,NIBS[2]),(0,.05,.13,NIBS[0])): yarn((.36+dx,-.03+dy,2.38),r,c)
for a,b in (((.42,-.08,2.36),(.66,-.12,2.72)),((.3,-.08,2.36),(.2,-.14,2.76))):
    line(a,b,.014,'e8cf9c',6); egg(b,(.03,.03,.03),'b9573d',n=8,m=5)
yarn((.32,-.62,.13),.13,NIBS[1])
tube([(.16,-.16,2.3),(.12,-.24,2.05),(.17,-.1,1.5),(.1,-.1,.9),(.18,-.12,.35),(.12,-.25,.05),(0,-.42,.02),(.16,-.7,.03),(.3,-.72,.14)],.013,NIBS[1],5,4)
for a,b in (((.55,-.2,2.15),(1.02,-.24,2.2)),((.6,-.24,2.17),(.98,-.16,2.24))): line(a,b,.016,'e8cf9c',6); egg(b,(.03,.03,.03),'7f9fa0',n=8,m=5)
fence=obj
group('ActScarf',(.76,-.235,2.13),parent=fence)
P=[(x*(1+.05*sin(j*2.1)),-.02-.012*cos(x*40)-.03*sin(j*.7),-.115*j) for j in range(12) for x in (-.16,-.08,0,.08,.16)]
for j in range(11):
    c=NIBS[j//2%5]; mesh(P[j*5:j*5+10],[(k,k+1,k+6,k+5) for k in range(4)],[tint(c,.95+.12*(k%2)) for k in range(5)]+[tint(c,.84+.12*(k%2)) for k in range(5)],True)
for i in range(7): x=-.15+.05*i; line((x,-.03,-1.25),(x+R(-.02,.02),-.04,-1.4),.012,NIBS[0],4)

group('NextDoor')
rect((6.9,5.7,2.5),(11.2,.6,1.8),'a06053')
brick_wall(1.3,12.5,0,2,5.35,['a8685a','a06053','b1745f','965a50','b87f69'],.7,[(3.3,4.9,.55,2),(6.3,7.9,.55,2)],(1.05,.4))
for x,c in ((4.1,'fcaa64'),(7.1,'c9a878')):
    glow(x,5.27,1.25,1.5,1.3,c); sash(x,1.25,1.5,1.3,5.3,'c9b896',3,2)
    curtain(x-.74,x-.3,.9,1.9,5.25,['a9b5a6','d9cfae']*3,2); curtain(x+.35,x+.74,.9,1.9,5.25,['a9b5a6','d9cfae']*3,2)
for x in (3.6,3.95,4.4): drum((x,5.05,.68),.09,.18,'b9573d',10,r2=.13)

def sunflower(x,y,h,k=1.):
    tube([(x,y,0),(x+.04,y,h*.5),(x-.02,y-.05,h),(x-.03,y-.13,h+.03)],[.035,.03,.025,.02],'6d7d47',7,3)
    c=V((x-.03,y-.15,h+.03)); M=Euler((-.35,0,R(-.6,.1))).to_matrix()
    for i in range(16):
        a=tau*i/16; p=c+M@V((.09*cos(a)*k,0,.09*sin(a)*k)); q=c+M@V((.25*cos(a)*k,-.03,.25*sin(a)*k))
        leaf(p,q,.062*k,pick(['e2ae48','edc25f','d69c3e']))
    spin(tuple(c),[(0,.12*k,.12*k),(.04,.1*k,.1*k),(.06,.03*k,.03*k)],'6b4334',12,M@Euler((pi/2,0,0)).to_matrix())
    for z,s in ((h*.45,1),(h*.62,-1),(h*.78,1)): leaf((x,y,z),(x+s*.34*k,y-.12,z+.03),.12*k,pick(LONG[1:]+MOWN[:1]))
group('LeavesOverTheFence')
for x,h,k in ((3.42,2.35,1.1),(3.8,2.6,1.),(4.3,2.3,.95),(7.6,2.4,1.1)): sunflower(x,fence_y(x)+.42,h,k)
for x,y,z,s in ((4.3,4.6,0,.6),(5.5,4.2,0,.75),(6.6,4.,.1,1.1),(8.2,3.4,.1,1.4),(9.8,2.6,0,1.3),(11.5,1.8,0,1.2)): bush(x,y,z,s,34,LONG+FOLIAGE[:4])

# ---------------------------------------------------------------------------------------------
col('05   Hugo   /   do not wake')
hut=group('Doghouse',(DOG[0],DOG[1],0),(0,0,-.26),empty=True)
W=.86; D0=-.72; EAVE=.92; RIDGE=1.62
PITCH=atan2(RIDGE-EAVE,W)
OCHRE=['d2a565','c99a5c','dab074','c39255']
group('HutWalls',parent=hut)
rect((0,0,.05),(1.84,1.56,.1),'7a5d55',b=.02)
rect((0,.06,.5),(1.6,1.3,.84),'5d4346')
for i in range(8):
    x=-.77+.22*i; h=EAVE+(1-abs(x)/W)*(RIDGE-EAVE)-.05
    if abs(x)<.4: rect((x,D0+.05,(h+.82)/2),(.21,.06,h-.82),pick(OCHRE),b=.01)
    else: rect((x,D0+.05,(h+.1)/2),(.21,.06,h-.1),pick(OCHRE),b=.01)
for i in range(6): rect((-W+.03,-.6+.24*i,.52),(.06,.23,.86),pick(OCHRE),b=.01)
panel([(-.44,.1),(.44,.1),(.44,.46)]+[(.44*cos(pi*i/12),.46+.3*sin(pi*i/12)) for i in range(1,12)]+[(-.44,.46)],D0+.015,'3a2937')
tube([(-.46,D0,.1),(-.46,D0,.46)]+[(.46*cos(pi-pi*i/12),D0,.46+.32*sin(pi*i/12)) for i in range(1,12)]+[(.46,D0,.46),(.46,D0,.1)],.05,'a5714a',7)
# His blanket spills out over the step
tube([(-.36,D0,.15),(-.1,D0-.12,.17),(.16,D0-.1,.15),(.38,D0,.16)],[.07,.1,.095,.06],'7f93a0',9,3)
tube([(-.3,D0-.1,.09),(0,D0-.24,.09),(.3,D0-.12,.08)],[.05,.08,.05],'b98a8a',9,3)
rect((0,D0-.02,.945),(.94,.05,.25),'efdcb0',(0,.035,0),.02)
sign('HUGO',0,D0-.055,.86,.17,'b8442f',.13,.035)
for x in (-.42,.42): egg((x,D0-.05,.945-x*.03),(.018,.012,.018),'6b5148',n=6,m=4)
group('HutGlow',parent=hut); egg((.2,D0-.03,.33),(.055,.04,.075),'ffc070',n=12,m=7)
group('NightLight',parent=hut); rect((.2,D0-.02,.24),(.09,.06,.05),'ecd9b2',b=.012)
ROOF=['4f7a6e','568375','487065','5d8a7c','4a746c']
group('HutRoof',(0,0,RIDGE),parent=hut)
for s in (-1,1):
    M=Euler((0,s*PITCH,0)).to_matrix(); L=1.14
    rect(tuple(M@V((s*L/2,0,0))),(L,1.86,.07),'6a4c47',M,.01)
    for j in range(5):
        for i in range(8):
            u=L-.1-.235*j; y=-.83+.237*i+(.05 if j%2 else -.04)
            rect(tuple(M@V((s*u,max(-.86,min(.86,y)),.055+.004*(i%2)))),(.27,.225,.035),pick(ROOF),M@Euler((0,s*.07,0)).to_matrix())
for i in range(6): rect((0,-.78+.31*i,.075),(.2,.33,.05),pick(ROOF),b=.02)

def bone(x,y,z,l,a,c='ecdcb8'):
    u=V((cos(a),sin(a),0)); v=V((-sin(a),cos(a),0)); p=V((x,y,z+.05))
    tube([p-u*l,p-u*l*.4,p+u*l*.4,p+u*l],[.05,.036,.036,.05],c,8,2)
    for s in (-1,1):
        for t in (-1,1): egg(tuple(p+u*s*l*1.06+v*t*.05),(.062,.062,.055),c,n=9,m=6)
group('HugosThings')
bone(2.62,-.72,0,.19,.5); bone(3.62,-1.02,0,.15,-.5,'e0cba2'); bone(2.98,-1.22,0,.13,1.3)
spin((2.32,.12,0),[(0,.27,.27),(.02,.28,.28),(.17,.21,.21),(.17,.18,.18),(.09,.15,.15)],'7d9ba0',20,soft=False)
drum((2.32,.12,.12),.165,.03,'8a5a40',14)
for i in range(9): egg((2.32+R(-.1,.1),.12+R(-.1,.1),.15),(.04,.04,.03),pick(['a9714a','96603f']),n=7,m=4)
for i in range(4): panel([(2.2+.075*i,.05),(2.25+.075*i,.05),(2.247+.075*i,.12),(2.205+.075*i,.12)],-.155,'efdcb0')
spin((3.32,-1.38,0),[(0,.1,.1),(.04,.135,.13),(.085,.12,.115),(.09,.05,.05)],'b7b557',14); tube([(3.21,-1.42,.07),(3.29,-1.36,.095),(3.38,-1.4,.092),(3.44,-1.36,.06)],.011,'efe6c6',5,3)
# The hole he has been meaning to finish
group('GroundDug')
mark(2.35,-.62,.0005,.32,.2,'7c5c4e',14,.4,.2); mark(2.33,-.6,.0015,.21,.12,'5b4245',12,.4,.2)
for _ in range(60): mark(DOG[0]-.6+R(-.9,.9),DOG[1]-1.35+R(-.5,.5),.001,R(.02,.09),R(.01,.03),pick(['8f6d56','c09a76','b58d69']),7,R(0,3),.3)
for i in range(9):
    t=(i+.5)/9; x=2.3*(1-t)+.95*t+.13*(-1)**i; y=2.55*(1-t)+1.15*t
    for u,v,r in ((0,0,.045),(-.05,-.05,.018),(-.018,-.075,.018),(.02,-.075,.018),(.052,-.05,.018)): mark(x+u,y+v,.001,r,r*.9,'82624f',8)

# ---------------------------------------------------------------------------------------------
col('06   Wash day')
A=V((1.28,3.42,3.14)); B=V((6.12,-.12,3.14)); SPAN=(B-A).length; SAG=.34
wash=group('ActWashing',tuple(A),(0,0,atan2(B.y-A.y,B.x-A.x)),empty=True)
def dip(s): return -SAG*(1-(2*s/SPAN-1)**2)
group('ActLine',(SPAN/2,0,0),parent=wash)
tube([(SPAN*(i/24-.5),0,dip(SPAN*i/24)) for i in range(25)],.02,'e6d6b4',6)
def peg(x,z=0.,c=None):
    for s in (-1,1): rect((x+s*.022,-.02,z),(.036,.07,.2),c or pick(['d2a46a','c4945c','ddb67e']),(0,s*.07,0),.008)
    tube([(x-.045,-.055,z+.015),(x+.045,-.055,z+.015)],.012,'8b8a88',5)

def cloth(name,s,w,h,tones,parent=wash,z=None,rows=5,seed=0.,start=0.,ripple=.05):
    """Hanging cloth in vertical stripes. start is how far down the whole cloth this piece begins."""
    a=group(name,(s,0,dip(s) if z is None else z),parent=parent)
    n=len(tones)
    for i,c in enumerate(tones):
        cols=[w*((i+k/3)/n-.5) for k in range(4)]
        P=[]; C=[]
        for j in range(rows+1):
            for x in cols:
                v=start+h*j/rows; f=sin(x*7.5+seed)
                P.append((x,-ripple*(.35+min(v,.8))*f,start-v-.05*(v==0)*abs(sin(pi*(x/w+.5)*2))))
                C.append(tint(c,1+.09*f-.1*v))
        mesh(P,[(j*4+k,j*4+k+1,j*4+k+5,j*4+k+4) for j in range(rows) for k in range(3)],C,True)
    return a
cream,blue='ecd9b2','9fb4b4'
ticking=[cream,blue,cream,cream,blue,cream,cream]
sheet=cloth('ActSheet',5.38,1.0,.62,ticking,seed=.4)
for x in (-.46,0,.46): peg(x)
cloth('ActSheetHem',0,1.0,.62,ticking,sheet,-.62,start=.62,seed=.4)

def sock(name,s,a,b,h=.62):
    group(name,(s,0,dip(s)),parent=wash)
    peg(0); n=7
    for i in range(n):
        z0=-.04-h*.68*i/n; tube([(0,0,z0),(0,0,z0-h*.68/n-.004)],[.105-.003*i,.103-.003*i],a if i%2 else b,12)
    z=-.04-h*.68
    tube([(0,0,z+.02),(.01,-.005,z-.08),(.08,-.02,z-.17),(.2,-.045,z-.2)],[.085,.1,.1,.09],b,12,3)
    egg((.23,-.05,z-.2),(.085,.085,.085),a,n=12,m=8); egg((-.02,0,z-.1),(.095,.095,.09),a,n=12,m=8)
sock('ActSockA',4.38,'e9d8ae','6f9a94'); sock('ActSockB',4.68,'e9d8ae','6f9a94',.66)

# Bowling shirt, dried by the shoulders
shirt=group('ActShirt',(3.74,0,dip(3.74)),parent=wash)
MUS='c99b4b'
spin((0,0,0),[(-1.02,.42,.1),(-.98,.43,.12),(-.5,.41,.13),(-.25,.44,.12),(-.1,.4,.1),(-.03,.24,.07),(0,.13,.05)],MUS,18)
for s in (-1,1):
    group('ActSleeve'+'LR'[s>0],(s*.36,0,-.13),parent=shirt)
    tube([(0,0,0),(s*.16,0,-.18),(s*.26,0,-.42)],[.12,.125,.14],tint(MUS,.95),12,2); tube([(s*.255,0,-.4),(s*.27,0,-.45)],.146,'efdcb0',12)
group('ActShirtFront',(0,0,0),parent=shirt)
ink([(0,-.06),(0,-.98)],-.135,.014,'8d6535',2)
for s in (-1,1): panel([(0,-.16),(s*.05,0),(s*.17,0),(s*.2,-.12)],-.125,'efdcb0'); panel([(s*.26,-.2),(s*.36,-.2),(s*.36,-.97),(s*.26,-.97)],-.138,'8c5a45')
for i in range(5): egg((.03,-.145,-.24-.16*i),(.018,.01,.018),'efe6c6',n=7,m=4)
for x in (-.24,.24): peg(x)

# The shorts: two halves that fold along the middle, each with a loose cuff
SHORTS=2.36; HEM=.72
CLOTH='f0dcb4'; RED='b8442f'; INSIDE='4a2c3c'
def section(z):
    """Middle, half width and half depth of one half, z below the waist."""
    t=min(1,z/.42)
    inner=.17*step(.42,1.0,z); outer=.58+.04*t+.1*step(.4,1.02,z)
    return (outer+inner)/2,(outer-inner)/2,.085+.045*t
def around(z,s,k=1.,n=18,flat=1.):
    c,w,d=section(z)
    f=lambda v,e: (1 if v>0 else -1)*abs(v)**e
    return [(s*c+w*k*f(cos(tau*i/n),.7),d*k*flat*f(sin(tau*i/n),.8),-z) for i in range(n)]
def gathers(rings): return [tint(CLOTH,1.02-.13*(i%4==1)-.09*min(1,-v[2]/HEM)) for r in rings for i,v in enumerate(r)]
def heart(x,z,r,s,top=0.):
    c,w,d=section(z)
    for side in (-1,1):
        P=[]
        for i in range(16):
            a=tau*i/16; u=x+r*.062*16*sin(a)**3; v=z-r*.062*(13*cos(a)-5*cos(2*a)-2*cos(3*a)-cos(4*a))
            q=min(.97,abs(u-s*c)/w)**(1/.7); P.append((u,side*(d*(1-q*q)**.4+.016),top-v))
        poly(P,RED)
shorts=group('ActShorts',(SHORTS,0,dip(SHORTS)-.05),parent=wash,empty=True)
for s,k in ((-1,'L'),(1,'R')):
    half=group('ActHalf'+k,parent=shorts)
    rings=[around(z,s) for z in (HEM,.64,.5,.36,.2,.08,0)]; loft(rings,gathers(rings))
    loft([around(z,s,1.06) for z in (.1,.09,0,-.015)],RED)
    for x,z in ((.14,.22),(.42,.2),(.28,.35),(.14,.47),(.49,.41),(.34,.53),(.2,.64),(.54,.6)): heart(s*x,z,.072,s)
    if s>0: ink([(0,-.1),(.02,-.4)],-.115,.011,'c9a878',2)
    group('ActCuff'+k,(0,0,-HEM),parent=half)
    # Dark inside, then a red band, the cloth and a rounded top, so that it bends like cloth
    rings=[around(z,s) for z in (.95,.88,.8,HEM)]
    for a in (.25,.6,1.,1.35): k=1-.35*sin(a)**2; rings.append([(x,y,.13*sin(a)-HEM) for x,y,_ in around(HEM,s,k,flat=cos(a)/k)])
    hem=[around(z,s,k) for z,k in ((.94,.9),(1.03,.93),(1.03,.93),(1.04,1.07),(1.04,1.07),(.95,1.07),(.95,1.))]
    loft([[(x,y,z+HEM) for x,y,z in r] for r in hem+rings],[c for c in (INSIDE,)*2+(RED,)*5 for _ in range(18)]+gathers(rings))
    for x,z in ((.3,.85),(.57,.82)): heart(s*x,z,.075,s,HEM)
for s,k in ((-1,'A'),(1,'B')):
    group('ActPeg'+k,(SHORTS+s*.5,0,dip(SHORTS+s*.5)),parent=wash); peg(0,0,'d2a46a')
# Where they come to rest: over the ridge, legs hanging down in front
group('ActPerch',(0,-.24,RIDGE+.17),(-pi/2,0,0),hut,True)

group('LinePole',(B.x,B.y,0))
drum((0,0,1.75),.13,3.5,'8a6354',12,r2=.115); egg((0,0,3.52),(.14,.14,.08),'a5806b',n=12,m=6)
rect((0,0,3.2),(.14,1.3,.14),'94705f',(0,0,-.63),.02)
for i in range(6): a=R(0,tau); tube([(.13*cos(a),.13*sin(a),.1),(.125*cos(a),.125*sin(a),R(1,2.6))],[.012,.004],pick(['6b4b46','a57e68']),4)
drum((-.12,.08,3.14),.1,.05,'7c7f86',14,(pi/2,0,-.63)); drum((-.12,.08,3.14),.03,.09,'4b4650',8,(pi/2,0,-.63))
tube([(-.12,-.13,1.1),(-.2,-.12,1.16),(-.2,-.12,1.4),(-.12,-.13,1.46)],.02,'6b6468',7); tube([(-.18,-.15,1.12),(-.22,-.16,1.3),(-.15,-.16,1.44),(-.2,-.16,1.2),(-.13,-.16,1.1),(-.2,-.17,.9)],.02,'e6d6b4',6,3)
group('LeavesGlory')
def glory(p,k):
    M=Euler((R(1.,1.6),0,R(-.7,.3))).to_matrix(); spin(p,[(0,.015,.015),(.05*k,.03*k,.03*k),(.085*k,.1*k,.1*k)],pick(['9c8ba6','929bb0','b098aa']),9,M); egg(tuple(V(p)+M@V((0,0,.07*k))),(.022*k,)*3,'efe6c6',n=6,m=4)
for i in range(70):
    z=2.7*(i/70)**1.1; a=i*.55-1.6; q=V((B.x+.16*cos(a),B.y+.16*sin(a),z)); r=V((cos(a+R(-.6,.6)),sin(a+R(-.6,.6)),R(-.3,.5)))
    leaf(q,q+r*R(.16,.26),R(.06,.09),pick(LONG+MOWN[:1]))
    if i%8==3: glory(tuple(q+r*.12+V((-.05,-.1,0))),.95)
for i in range(110):
    x=R(5.6,8.6); q=V((x,fence_y(x)-.07,R(.1,1.9)*(1-abs(x-7.1)/2.4))); leaf(q,q+V((R(-.2,.2),R(-.14,-.04),R(-.2,.12))),R(.06,.1),pick(LONG+MOWN[:1]))
    if i%9==4: glory(tuple(q+V((0,-.12,.02))),1.)
group('Rigging')
tube([tuple(A.lerp(B,i/12)+V((0,0,.15-.1*sin(pi*i/12)))) for i in range(13)],.015,'cdbb98',6)
rect((A.x-.05,A.y+.02,A.z+.05),(.12,.3,.34),'6b6468',b=.02); drum((A.x,A.y,A.z+.07),.09,.05,'7c7f86',14,(pi/2,0,-.63))
for z,d in ((3.45,.5),(3.6,.42)): tube([(1.2,WALL-.12,z+.2),(4,2,z+.05),(9.5,1.2,z+1.)],.018,D,6,6)
tube([(-9,1.2,5.2),(-5,2.4,4.75),(-2.6,3.4,4.35),(1.2,WALL-.12,3.7)],.02,D,6,6)
# Somebody large has been dragging the basket about
group('WashBasket',(1.78,-3.12,0),(0,0,.4))
spin(O,[(0,.34,.25),(.36,.44,.33),(.36,.4,.29),(.1,.33,.24)],'d2ab72',18,soft=False)
for z in (.06,.16,.26,.35): tube([((.352+.245*z)*cos(tau*i/20),(.26+.225*z)*sin(tau*i/20),z) for i in range(21)],.022,pick(['b88c55','dfc08a']),5)
for x,y,c in ((-.14,.05,'9fb4b4'),(.13,-.04,'ecd9b2'),(.02,.12,'c98a93')): egg((x,y,.38),(.2,.17,.12),c,(R(-.3,.3),0,R(0,3)),12,7)
tube([(.24,-.05,.4),(.42,-.02,.4),(.52,.02,.2),(.62,.06,.05),(.85,.16,.04),(1.0,.12,.04)],[.05,.085,.08,.075,.08,.06],'ecd9b2',10,3)
for a in ((.5,.01,.27),(.72,.1,.045),(.9,.15,.04)): egg(a,(.05,.092,.09),'c98a93',(0,0,.3),10,6)

# ---------------------------------------------------------------------------------------------
col('07   Summer   /   pool, mower, tomatoes')
PX,PY=-3.72,-2.3
group('Pool',(PX,PY,0))
for i,c in enumerate(('7fa7a2','ecd9b2','cf8a72')): loop(0,0,.12+.2*i,1.05,.135,c,36)
for i in range(14): a=tau*i/14; egg((1.17*cos(a),1.17*sin(a),.32),(.045,.045,.055),'7fa7a2',n=8,m=5)
drum((0,0,.36),1.0,.02,'7ba6a6',36)
for r,w,c in ((.86,.7,'93bcb6'),(.55,.42,'a8cbc0')): mark(R(-.05,.05),R(-.05,.05),.372+(1-r)*.006,r,r*.93,c,24,0,.1)
for _ in range(11): a=R(0,tau); r=R(.2,.85); mark(r*cos(a),r*sin(a),.3795,R(.06,.2),.016,'e8f0d6',7,R(-.4,.2),.2)
group('ActDuck',(PX+.2,PY+.12,.38),(0,0,-.6))
YOLK='e3b548'
egg((0,0,.1),(.17,.23,.13),YOLK,n=16,m=9); egg((0,.2,.17),(.07,.1,.07),YOLK,(.5,0,0),10,6); egg((0,-.13,.3),(.12,.12,.115),YOLK,n=14,m=8)
egg((0,-.26,.28),(.07,.065,.03),'cf7038',n=10,m=5)
for s in (-1,1): egg((s*.065,-.225,.335),(.018,.014,.024),'2b2438',n=8,m=5); egg((s*.155,.02,.12),(.04,.13,.075),'d2a03c',(.2,0,0),10,6)
group('Poolside')
def flop(x,y,a,c):
    M=Euler((0,0,a)).to_matrix(); f=lambda u,v,w:M@V((u,v,w))+V((x,y,0))
    loft([[f(.09*cos(t)*(1 if sin(t)<0 else 1.15),.21*sin(t),z) for t in (tau*i/14 for i in range(14))] for z in (.01,.05)],c,False)
    for s in (-1,1): tube([f(0,.13,.05),f(s*.06,.06,.1),f(s*.095,-.03,.05)],.016,'efdcb0',5,2)
flop(-2.35,-1.95,.5,'b9573d'); flop(-2.08,-2.1,.15,'b9573d')
# Webbed lawn chair with the paper left in it
group('LawnChair',(-5.35,-.95,0),(0,0,.55))
ALU='c3cbc4'
for s in (-1,1):
    tube([(s*.42,-.42,0),(s*.42,-.46,.46),(s*.42,.36,.42),(s*.42,.68,1.3)],.028,ALU,8); tube([(s*.42,.52,0),(s*.42,-.2,.44)],.028,ALU,8)
    tube([(s*.45,-.46,.46),(s*.47,-.44,.7),(s*.47,.42,.7)],.022,ALU,7); rect((s*.47,-.05,.725),(.09,.62,.04),'a87443',b=.015)
for y,z in ((-.46,.46),(.36,.42),(.68,1.3)): line((-.42,y,z),(.42,y,z),.028,ALU)
WEB=['7f9c93','ecd9b2']
for i in range(5):
    x=-.32+.16*i; rect((x,-.05,.455),(.12,.84,.02),WEB[i%2],(-.048,0,0)); beam((x,.36,.44),(x,.67,1.29),.12,WEB[i%2],.02)
for i in range(4):
    rect((0,-.34+.19*i,.47-.009*i),(.82,.1,.02),WEB[i%2],(-.048,0,0)); t=(i+.6)/4.4; rect((0,.36+.32*t-.015,.44+.86*t),(.82,.02,.12),WEB[(i+1)%2],(-.35,0,0))
rect((.02,-.05,.51),(.44,.32,.03),'e6c89a',(-.05,0,.3),.008); rect((-.05,-.04,.53),(.2,.14,.008),SHADE,(-.05,0,.3))
for i in range(4): rect((.14,.03-.04*i,.53),(.12,.012,.006),'88615b',(-.05,0,.3))
group('Radio',(-4.72,-.72,0),(0,0,-.2))
rect((0,0,.2),(.62,.2,.36),'b26a55',b=.04); rect((-.14,-.105,.2),(.27,.02,.27),'5b4a52',b=.01); drum((.16,-.11,.24),.085,.03,'ecd9b2',16,(pi/2,0,0)); line((.16,-.13,.24),(.2,-.13,.29),.009,RED,4)
for i in range(4): line((-.25,-.12,.11+.06*i),(-.03,-.12,.11+.06*i),.008,'8c7a78',4)
tube([(-.26,0,.37),(-.24,0,.47),(.24,0,.47),(.26,0,.37)],.022,'5b4a52',7); line((.27,.05,.36),(.52,.12,.95),.008,ALU,5)

# Reel mower, parked where the long grass won
MT,MS=1.62,-.5
def on_lane(t,s): s=s*LANE-3.45; return t*cos(LAWN)-s*sin(LAWN),t*sin(LAWN)+s*cos(LAWN)
mx,my=on_lane(MT,MS)
group('Mower',(mx,my,0),(0,0,LAWN))
for s in (-1,1):
    y=s*.43
    drum((0,y,.31),.31,.1,'443c49',24,(pi/2,0,0)); drum((0,y,.31),.25,.115,'c25a42',24,(pi/2,0,0)); drum((0,y+s*.004,.31),.2,.12,'6a3a3c',20,(pi/2,0,0))
    for i in range(5): a=tau*i/5; beam((0,y+s*.05,.31),(.22*cos(a),y+s*.05,.31+.22*sin(a)),.045,'c25a42',.03)
    egg((0,y+s*.07,.31),(.06,.03,.06),'ecd9b2',n=10,m=6)
    beam((0,s*.36,.31),(-.62,s*.1,.66),.045,'6b6468')
for i in range(5):
    tube([(.17*cos(tau*i/5+k*.35),-.36+.12*k,.29+.17*sin(tau*i/5+k*.35)) for k in range(7)],.018,'9fa9a8',5)
line((0,-.4,.29),(0,.4,.29),.03,'5b5560'); rect((-.06,0,.5),(.2,.78,.05),'c25a42',(0,.3,0),.015); drum((-.3,0,.09),.07,.8,'a5714a',10,(pi/2,0,0))
beam((-.58,0,.63),(-1.5,0,1.2),.06,'b98a58'); tube([(-1.5,-.3,1.2),(-1.5,.3,1.2)],.045,'b98a58',8)
for s in (-1,1): tube([(-1.5,s*.2,1.2),(-1.5,s*.34,1.2)],.055,'5b4a52',8)
group('GroundClippings')
for _ in range(260):
    x,y=on_lane(R(-3.5,1.3),R(-1.02,.05)); mark(x,y,.001+R(0,.003),R(.03,.1),R(.007,.014),pick(['c3bb72','b3ad63','9aa058','d0c484']),5,R(0,3),.2)

BED=(5.62,-.42); BA=.22
group('TomatoBed',(BED[0],BED[1],0),(0,0,BA))
for s in (-1,1): rect((0,s*.46,.13),(2.4,.1,.3),pick(WEATHERED),b=.02); rect((s*1.18,0,.13),(.1,.9,.28),pick(WEATHERED),b=.02)
rect((0,0,.12),(2.3,.86,.2),'6d4e48')
for _ in range(40): egg((R(-1.05,1.05),R(-.36,.36),.225),(R(.03,.07),R(.03,.06),.03),pick(['7c5a50','614442','8a6656']),n=6,m=4)
STAKES=[(-.78,.05,1.5),(-.02,-.05,1.62),(.76,.06,1.45)]
for x,y,h in STAKES:
    rect((x+.06,y,.1+h/2),(.055,.055,h),'c9a26a',(0,R(-.05,.05),0),.01); tube([(x-.03,y,.2),(x+.03,y-.03,h*.5),(x,y,h*.95)],.024,'74804f',6,3)
    for z in (.6,1.05): loop(x+.03,y,z,.06,.01,'efdcb0',10)
    for _ in range(7):
        a=R(-2.8,-.2); r=R(.12,.22); z=R(.4,h*.85); k=R(.075,.11); q=(x+r*cos(a),y+r*sin(a),z)
        egg(q,(k,k,k*.9),pick(['c44134','c44134','d06a3c','9aa04e','cf5236']),n=12,m=7); egg((q[0],q[1],z+k*.8),(k*.5,k*.5,.018),'6b7b4c',n=6,m=3)
line((-1.12,-.3,.2),(-1.12,-.3,.62),.018,'c9a26a',5); rect((-1.12,-.325,.63),(.25,.02,.34),'c9a45c',(0,.08,0),.01); rect((-1.125,-.338,.75),(.23,.012,.07),'5c8470',(0,.08,0)); egg((-1.12,-.34,.6),(.075,.012,.07),'c44134',n=10,m=5)
for a in (-.7,0,.7): panel([(-1.12,.66),(-1.12+.07*sin(a)-.015,.68+.03*cos(a)),(-1.12+.09*sin(a),.67+.05*cos(a))],-.354,'5d6d48')
group('LeavesTomato',(BED[0],BED[1],0),(0,0,BA))
for x,y,h in STAKES:
    for _ in range(34):
        z=R(.3,h); a=R(0,tau); k=R(.16,.34)*(1.15-.4*z/h); p=(x+.06*cos(a),y+.05*sin(a),z)
        leaf(p,(x+(k+.05)*cos(a),y+(k+.05)*sin(a),z+R(-.16,.06)),R(.06,.095),pick(['63754b','748350','83915a','556a47']))
group('ActPinwheel',(BED[0]+.98,BED[1]+.02,1.18),(0,0,-.3))
for i in range(6):
    a=tau*i/6; poly([(0,-.03,0),(.27*cos(a),-.02,.27*sin(a)),(.2*cos(a+.75),-.09,.2*sin(a+.75))],['c9806b','ecd9b2','7fa7a2'][i%3])
egg((0,-.06,0),(.035,.025,.035),RED,n=8,m=5)
group('PinwheelStick'); line((BED[0]+.98,BED[1]+.05,.1),(BED[0]+.98,BED[1]+.05,1.2),.018,'ecd9b2',6)

group('ToyTruck',(-1.05,-3.05,0),(0,0,.5))
for x in (-.3,.3):
    for y in (-.19,.19): drum((x,y,.11),.11,.09,'443c49',14,(pi/2,0,0)); drum((x,y*1.24,.11),.05,.02,'ecd9b2',10,(pi/2,0,0))
rect((0,0,.16),(.86,.3,.08),'6b5560',b=.02); rect((-.3,0,.34),(.26,.34,.32),'c99b4b',b=.05); rect((-.44,0,.4),(.02,.26,.13),'6f8a92'); rect((-.3,-.172,.4),(.15,.02,.12),'6f8a92'); rect((-.3,0,.505),(.2,.28,.03),'dab074',b=.01)
rect((.17,0,.28),(.56,.36,.16),'6f9a94',b=.03); rect((.17,0,.37),(.5,.3,.03),'47605f')
bone(.17,0,.36,.15,.5)
group('Hose')
tube([(-.5,WALL-.34,.84),(-.5,WALL-.42,.6),(-.42,2.75,.1),(-.62,2.35,.045),(-1.1,1.78,.06),(-1.95,1.42,.06),(-2.75,.95,.045),(-3.05,.1,.04),(-2.5,-.75,.04),(-2.75,-1.45,.04)],.042,'5f8472',8,6)
tube([(-2.75,-1.45,.04),(-2.98,-1.62,.3),(-3.05,-1.7,.66),(-3.12,-1.8,.55)],[.042,.042,.042,.05],'5f8472',8,4)
for i in range(3): loop(-.12,2.92,.05+.075*i,.34-.02*i,.042,tint('5f8472',pick([.92,1.08])),22)

def pot(name,x,y,k,z=0.):
    group('Pot'+name)
    drum((x,y,z+k*.236),k*.233,k*.472,'b05a42',14,r2=k*.35); drum((x,y,z+k*.471),k*.39,k*.144,'cc7450',16); drum((x,y,z+k*.546),k*.308,k*.021,SHADE,14)
    group('LeavesPot'+name); sprig(x,y,z+k*.52,k*1.3,True)
pot('ByTheHose',.45,2.98,.7); pot('ByTheYarn',.95,2.72,.52); pot('OnTheStep',DOOR+.52,2.06,.47,.165)
group('LeavesWeeds')
for x,y,k,f in [(1.5,3.1,.8,True),(-2.9,1.3,.6,False),(-3.6,-.35,.5,True),(-2.5,-3.2,.8,True),(5.5,1.75,.8,True),(-1.5,-1.9,.45,False),(1.25,-2.55,.5,True),(-6.4,-.75,.9,False),(2.7,1.75,.5,False),(-2.2,-3.9,.5,False),(-1.1,-4.1,.6,True)]: sprig(x,y,0,k,f)
for x,z,k in ((kx-.62,pz+.2,.5),(kx+.68,pz+.2,.45)): sprig(x,py,z,k,True)
group('LeavesFrame')
canopy(-6.9,-2.7,.35,1.2,15); canopy(5.1,-5.8,.65,1.1,13); canopy(6.9,-4.3,1.,1.1,12); canopy(8.1,.6,2.2,1.05,12); canopy(-8.5,-.9,.8,1.2,13)
# A maple behind the camera, there only for its shade
group('LeavesShade')
for x,y,k in ((-5.4,-3.6,1.5),(-3.4,-4.6,1.4),(-1.7,-4.6,1.4),(.7,-3.8,1.6),(1.6,-5.4,1.6),(4.6,-3.7,1.5),(6.5,-2.7,1.7)):
    for _ in range(6 if .5<x<2 else 22): a=R(0,tau); d=k*R(0,1)**.6; mark(x-5.72+d*cos(a),y-4.27+d*sin(a),8,k*R(.25,.5),k*R(.13,.25),FOLIAGE[0],7,R(0,3),.25)
group('GroundLitter')
litter(46,-6.5,6.5,-4.6,2.6)
# Five more leaves, for the gust to play with
for k,(x,y) in zip('ABCDE',((2.0,-1.0),(2.75,-1.75),(4.05,-1.15),(1.75,-.15),(3.4,-.75))):
    group('ActLeaf'+k,(x,y,.02),(0,0,R(0,tau))); leaf((-.14,0,0),(.16,0,.03),.075,pick(['cb6536','dd8a39','edb544']))
# Porch lamp and the lit windows
group('PorchLamp')
LX,LY,LZ=DOOR+.94,WALL-.34,2.5
rect((LX,WALL-.07,LZ+.12),(.16,.06,.3),'4c4653',b=.02); tube([(LX,WALL-.1,LZ+.18),(LX,LY-.02,LZ+.3),(LX,LY,LZ+.2)],.025,'4c4653',7,3)
spin((LX,LY,LZ+.1),[(0,.17,.17),(.03,.16,.16),(.1,.06,.06),(.13,.02,.02)],'4c4653',14,soft=False)
group('PorchGlow'); egg((LX,LY,LZ),(.105,.105,.125),'ffd977',n=14,m=9)
group('WindowGlow')
for x,y,z,w,h,c in glows: mesh([(x+u*w/2,y,z+v*h/2) for u,v in ((-1,-1),(1,-1),(1,1),(-1,1))],[(0,1,2,3)],[c]*2+[tint(c,.94)]*2)
