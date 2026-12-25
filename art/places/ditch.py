"""The drainage ditch. Greta the badger's public works, where the channel meets the river.

The great pipe opens in a brick headwall behind Charlie. A trickle from it joins the
stream, which crosses the set in front of him and spills into the river on the right.
"""
from math import atan2, exp, hypot
BANK=['9c7f76','947770','a3857a','967b75','9a7c74']
MOSS=['7d8057','8b8b5c','6c7450']
WET=['875f5e','8b9696','aec1b9']
GLINT='ffdea1'
VERDIGRIS='7a9c8e'
WORKS='cf6f3c'
STREET=2.6
TOE=2.55; LEAN=-.37          # foot of the bank and how far it leans back
FACE=2.2; PX,PZ=-1.15,1.2    # face of the headwall, middle of the great pipe

def spline(pts,sub=6):
    """Points of any size, smoothed the way tube() does it."""
    path=[]
    for i in range(len(pts)-1):
        a,b,h,j=[V(pts[k]) for k in (max(0,i-1),i,i+1,min(len(pts)-1,i+2))]
        for k in range(sub):
            t=k/sub
            path.append(b+.5*((h-a)*t+(2*a-5*b+4*h-j)*t*t+(3*b-a-3*h+j)*t*t*t))
    return path+[V(pts[-1])]

def flow(path,z,c,k=1.,jitter=.07):
    """A ribbon of water. The path is a list of (x, y, half width)."""
    p=spline(path); left=[]; right=[]
    for i,(x,y,w) in enumerate(p):
        d=(p[min(len(p)-1,i+1)]-p[max(0,i-1)]).xy.normalized()
        for side,s in ((left,1),(right,-1)):
            u=s*w*k*R(1-jitter,1+jitter)
            side.append((x-d.y*u,y+d.x*u,z))
    n=len(p)
    mesh(left+right,[(i,i+1,n+i+1,n+i) for i in range(n-1)],c)

def bore(a,b,r,c,deep=.6,wall=.075,n=22):
    """A pipe from a to b, open and dark at b, with a collar round the mouth."""
    d=V(b)-V(a); L=d.length; M=d.to_track_quat('Z','Y').to_matrix(); q=r-wall
    rows=[(0,r,c),(L-.13,r,c),(L-.13,r*1.12,tint(c,1.12)),(L,r*1.12,tint(c,1.12)),(L,q,tint(c,.8)),(L-deep*.3,q,'4a4150'),(L-deep,q,'241d30')]
    loft([[(s*cos(tau*i/n),s*sin(tau*i/n),z) for i in range(n)] for z,s,_ in rows],[k for _,_,k in rows for _ in range(n)],False,tuple(a),M)

def flange(p,r,c,rot=(0,pi/2,0)):
    drum(p,r,.09,c,14,rot)
    M=Euler(rot).to_matrix()
    for i in range(6):
        a=tau*(i+.5)/6
        drum(tuple(V(p)+M@V((r*.76*cos(a),r*.76*sin(a),.05))),r*.13,.04,tint(c,.7),6,rot)

def run_down(x,z,w,l,y,c):
    """Where water has been running down a wall."""
    panel([(x-w,z),(x+w,z),(x+w*.8,z-l*.45),(x+w*.25,z-l*.62),(x+w*.1,z-l),(x-w*.35,z-l*.7),(x-w*.8,z-l*.5)],y,c)

def tide(x0,x1,z,h,y,c,step=.3):
    """A ragged band along a wall, z at its foot and about h tall."""
    n=max(2,round((x1-x0)/step))
    top=[(x0+(x1-x0)*i/n,y,z+h*R(.55,1.25)) for i in range(n+1)]
    foot=[(x0+(x1-x0)*i/n,y,z) for i in range(n+1)]
    mesh(foot+top,[(i,i+1,n+2+i,n+1+i) for i in range(n)],c)

def brush(pts,y,w,c):
    """A flat stroke of paint on a wall, round at the ends and corners."""
    for (a,b),(e,f) in zip(pts,pts[1:]):
        d=V((e-a,f-b)).normalized()*w
        panel([(a+d.y,b-d.x),(e+d.y,f-d.x),(e-d.y,f+d.x),(a-d.y,b+d.x)],y,c)
    for a,b in pts: mark_face(a,y-.0004,b,w,w,c,12)

def cattails(x,y,n,h=1.9,z=0.,spread=.5):
    for _ in range(n):
        a=R(0,tau); k=R(0,spread); u,v=x+k*cos(a),y+k*sin(a)
        tall=h*R(.72,1.08); lean=V((R(-.16,.16),R(-.12,.12),1))*tall
        tip=V((u,v,z))+lean
        tube([(u,v,z),V((u,v,z))+lean*.5+V((.02,0,0)),tip],[.022,.018,.012],'7e8a4f',5)
        d=lean.normalized()
        tube([tip-d*tall*k for k in (.25,.238,.071,.054)],[tall*k for k in (.012,.04,.04,.011)],pick(['7a4a38','8a5540','6c4037']),8)
        for _ in range(4):
            b=R(0,tau); s=V((u,v,z)); e=s+V((cos(b)*R(.12,.5),sin(b)*R(.12,.5),R(.55,.98)))*h*.8
            leaf(s,e,R(.035,.06),pick(greens+['6d8049']))

def moss(x,y,z,k):
    """A cushion of it, for stone and old rubber."""
    for i in range(6):
        u,v=x+R(-.34,.34)*k,y+R(-.18,.18)*k; r=R(.07,.17)*k
        egg((u,v,z),(r,r*.8,r*R(.25,.45)),pick(MOSS+['8f9650']),(0,0,R(0,3)),9,6)
        for _ in range(3): a=R(0,tau); mark(u+.5*r*cos(a),v+.4*r*sin(a),z+r*.38,r*.3,r*.2,pick(['a3a266','b0ab68','6c7450']),6,a,.3)

# ---------------------------------------------------------------- the floor and the water
STREAM=[(-14,-1.7,.95),(-10,-2.,.95),(-7,-2.4,.9),(-4.2,-2.8,.85),(-1.6,-3.,.8),(.8,-2.92,.74),(2.9,-2.8,.78),(4.3,-2.65,.85),(5.1,-2.6,.95)]
BROOK=[(3.05,1.35,.3),(3.25,.6,.5),(3.6,-.5,.4),(3.75,-1.4,.42),(4.05,-2.4,.6)]
TRICKLE=[(PX,3.4,.2),(PX,2.25,.24),(-.85,1.86,.24),(.2,1.8,.14),(1.5,1.72,.17),(2.7,1.25,.3)]
POOL=(3.15,.85)

col('01   Underfoot   /   concrete, water, weeds')
group('ChannelGround')
ground(-13,5.1,-4.1,2.8,CONCRETE,(2.9,2.3))
for x,y,s in [(-4.4,.1,1),(-1.9,-1.35,-1),(1.7,.35,1),(4.4,-1.2,1),(-6.3,.7,1),(.9,-1.6,-1),(-2.5,1.3,-1),(2.1,-1.5,1),(-7.7,-.4,-1),(4.5,1.3,-1)]: crack(x,y,s)
group('VergeGround')
rect((-3.95,-7.2,-.18),(18.1,6.1,.3),'6e5549')
for _ in range(110):
    mark(R(-12,4.9),R(-9.8,-4.5),-.026,R(.06,.6),R(.03,.2),pick(['7f6250','75594b','644c44','8a6b56','6c6a4a','5f6044']),9,R(-.5,.4),.3)
group('Kerb')
for i in range(12):
    x=-12.3+1.5*i
    if not .9<x<2.9: rect((x,-4.2,.05),(1.46,.4,R(.2,.25)),pick(['b38069','a87a68','b98a72']),(R(-.03,.03),0,R(-.02,.02)),.035)
group('StreamGround')
for i,(c,k) in enumerate(zip(WET,(1.16,1.,.66))):
    z=.003+.0025*i
    flow(STREAM,z,c,k)
    if i==2: c='9fb7b6'; k=.6
    flow(BROOK,z,c,k); flow(TRICKLE,z,c,k); mark(*POOL,z,1.05*k**.6,.7*k**.6,c,26,-.2,.05); mark(3.62,-1.95,z,.62*k,.4*k,c,14,.9,.06)
for _ in range(20):
    x,y,w=pick(spline(STREAM))
    mark(x+R(-.3,.3),y+R(-.5,.5)*w,.0095,R(.12,.42),.017,GLINT,7,R(-.1,.15),.2)
for _ in range(26):
    x,y,w=pick(spline(BROOK)[2:]); k=R(.1,.34)
    mark(x+R(-.75,.75)*w,y+R(-.4,.4)*w,.0092,k,k*R(.1,.24),pick(['8b9f9f','c0d0c6','b2c5bf','879a9c',GLINT]),9,R(-1.3,-.2),.25)
# Round stones, worn smooth. The first three step across the stream.
group('SteppingStones')
for x,y,r in [(-1.02,-2.36,.4),(-.62,-3.,.44),(-1.1,-3.62,.38),(-4.9,-2.35,.3),(-3.3,-3.35,.26),(2.75,-3.5,.24),(-2.4,-3.5,.2),(-.35,1.98,.2),(2.32,1.6,.22),(4.02,.32,.2),(.45,-2.3,.17),(-6.2,-1.95,.24)]:
    c=pick(['b7a090','a8948a','c0a893','ad9a8c'])
    spin((x,y,-.02),[(0,r*1.04,r*.84),(r*.3,r,r*.82),(r*.46,r*.84,r*.68),(r*.52,r*.5,r*.4)],c,11,(0,0,R(0,3)),False)
    mark(x-r*.2,y+r*.12,r*.52-.018,r*.4,r*.17,tint(c,1.15),7,.3,.3)
    if r>.25: mark(x+r*.36,y-r*.28,r*.5-.03,r*.26,r*.14,pick(MOSS),7,.6,.3)

# ---------------------------------------------------------------- the great pipe
col('02   Outfall 9   /   the great pipe')
group('Headwall')
fan=[]
for i in range(48):
    a=tau*i/48+.01; u,v=cos(a),sin(a)
    t=min((2.1 if u>0 else -2.1)/u,((2.95-PZ) if v>0 else -PZ-.4)/v)
    fan.append(((PX+1.2*u,FACE+.04,PZ+1.2*v),(PX+t*u,FACE+.04,PZ+t*v)))
for a,b in zip(fan,fan[1:]+fan[:1]): poly([a[0],a[1],b[1],b[0]],'94594b')
for j in range(9):
    z=.16+.32*j; x=-3.2+(.36 if j%2 else 0)
    while x<1.:
        if hypot(x-PX,z-PZ)>1.36:
            c=pick(BRICK)
            rect((x,FACE,z),(.7,.1,.295),c,(0,R(-.013,.013),0),.018)
            if R(0,1)<.35: panel([(x-.12,z+.09),(x-.09,z+.06),(x+.07,z+.065),(x+.14,z+.1)],FACE-.053,tint(c,1.17))
        x+=.72
# Dressed stones: a ring round the pipe, a pier at each end, slabs on top
for i in range(20):
    a,b=tau*(i+.03)/20,tau*(i+.97)/20
    ring=lambda y,p,q:[(PX+r*cos(t),y,PZ+r*sin(t)) for r,t in ((p,a),(p,b),(q,b),(q,a))]
    c=pick(['c9ae97','bfa08c','b8998a','c4a58f','b39284'])
    loft([ring(FACE+.2,1.14,1.5),ring(FACE-.16,1.14,1.5),ring(FACE-.21,1.18,1.46)],c,False)
for x in (-3.2,.92):
    for i in range(7):
        rect((x,FACE+.6,.2+.41*i),(.5+.07*(i%2),1.4,.398),pick(['b89a86','c2a48f','b09080','bb9c8c']),b=.035)
for i in range(4):
    rect((-2.93+1.19*i,FACE+.55,2.99),(1.165,1.52,.25),pick(['cbb099','c4a690','bfa08f']),(0,0,R(-.01,.01)),.045)
for x0,x1 in ((-2.95,-2.42),(.14,.68)): tide(x0,x1,0,.5,FACE-.058,'8d6a5c',.15); tide(x0,x1,0,.27,FACE-.062,MOSS[0],.15)
for x,z,l in [(-2.62,2.82,.7),(.42,2.82,1.1),(-.2,2.85,.34)]: run_down(x,z,.09,l,FACE-.06,'8a5a4e')
# The barrel goes back into the dark, rib after rib
rows=[(FACE-.1,'93685a'),(2.4,'5a3f43'),(3.,'392b37'),(4.,'2a2131'),(5.,'262031'),(6.9,'1a1624')]
barrel=[(PX+1.15*cos(tau*i/28),y,PZ+1.15*sin(tau*i/28)) for y,_ in rows for i in range(28)]
mesh(barrel,[(k+i,k+(i+1)%28,k+28+(i+1)%28,k+28+i) for k in range(0,140,28) for i in range(28)]+[range(140,168)],[c for _,c in rows for _ in range(28)],True)
for y,c in [(2.75,'94685a'),(3.4,'7b5a58'),(4.15,'5d4852'),(5.,'46384a')]:
    tube([(PX+1.11*cos(tau*i/28),y,PZ+1.11*sin(tau*i/28)) for i in range(29)],.06,c,6)
wet=[(FACE-.15,WET[1]),(2.7,'718389'),(3.6,'465362'),(6.,'221e2e')]
mesh([(PX+s*.47,y,.15) for y,_ in wet for s in (-1,1)],[(k,k+1,k+3,k+2) for k in (0,2,4)],[c for _,c in wet for _ in (0,1)])
mesh([(PX+s*.2+.05,y,.155) for y,_ in wet[:3] for s in (-1,1)],[(0,1,3,2),(2,3,5,4)],[c for c in (WET[2],'8fa3a4','465362') for _ in (0,1)])
group('Bars')
def bar(pts,c): tube([(PX+x,FACE-.02,z) for x,z in pts],.052,c,9,5)
for x in (-.92,-.64,.44,.7,.95):
    h=sqrt(1.16**2-x*x); bar([(x,PZ-h),(x,PZ+h)],pick(RUST[:2]+['a8644a']))
bar([(-.2,2.33),(-.2,1.92),(-.24,1.62),(-.47,1.15),(-.51,.75),(-.36,.35),(-.27,.08)],'b56f4e')
bar([(.14,2.34),(.15,2.),(.19,1.83)],'9a5b45')
rect((PX,FACE-.07,1.96),(1.68,.05,.13),'8f5644',b=.012)
for x in (-.64,-.2,.15,.44): egg((PX+x,FACE-.1,1.96),(.035,.03,.035),'c58358',n=8,m=5)
# Enamel number plate, and a board that measures the high water
group('OutfallPlate',(PX,FACE-.27,2.86),(0,-.025,0))
rect(O,(1.86,.05,.4),PAPER,b=.02); rect((0,-.02,0),(1.79,.05,.335),'3f6367',b=.016)
sign('OUTFALL 9',0,-.052,-.09,.18,PAPER,.09)
for x in (-.84,.84): egg((x,-.05,0),(.03,.02,.03),'c58358',n=8,m=4)
group('FloodGauge',(.92,FACE-.12,0))
rect((0,0,1.08),(.32,.05,1.96),PAPER,b=.012)
for i in range(17):
    w=.17 if i%4==0 else .09
    rect((.16-w/2,-.03,.2+i*.11),(w,.02,.03),SHADE)
for i,k in enumerate('1234'): sign(k,-.06,-.03,.24+i*.44,.16,'a8443a',.13)
# Street lamp, bent over to look at the pipe
group('CopingPots')
for x,y,k in [(-2.75,2.35,.8),(-2.1,2.75,.62)]:
    z=3.11
    drum((x,y,z+k*.236),k*.233,k*.472,'ad4b36',14,r2=k*.35); drum((x,y,z+k*.471),k*.39,k*.144,'d77b47',16); drum((x,y,z+k*.546),k*.308,k*.021,SHADE,14)
for i in range(4): loop(-.95+.02*i,2.75,3.14+.045*i,.3-.02*(i%2),.034,['b99a70','c7a97d','a98a63','c7a97d'][i],20)
tube([(-.68,2.65,3.27),(-.5,2.35,3.17),(-.42,2.02,3.12),(-.41,1.95,2.9),(-.45,1.94,2.62)],.034,'c7a97d',8,3)
group('StreetLamp')
drum((1.35,3.25,2.95),.16,.5,IRON,12); drum((1.35,3.25,3.2),.12,.12,'695764',12)
tube([(1.35,3.25,3.),(1.35,3.25,3.75),(1.22,3.1,4.2),(.75,2.55,4.22),(.42,2.14,3.98),(.36,2.04,3.7)],[.085,.075,.065,.055,.05,.05],IRON,10,4)
spin((.36,2.04,3.3),[(.12,.31,.31),(.17,.3,.3),(.26,.19,.19),(.38,.09,.09),(.44,.05,.05)],'46665f',18,soft=False)
group('StreetLampGlow')
egg((.36,2.04,3.35),(.17,.17,.19),'ffd977',n=16,m=8)

# ---------------------------------------------------------------- bank and street
col('03   The bank   /   up to the street')
group('Bank',(0,TOE,0),(LEAN,0,0))
for x0,x1 in ((-13,-3.4),(1.15,4.5)):
    rect(((x0+x1)/2,.27,1.4),(x1-x0,.4,2.84),'7f6360')
    n=round((x1-x0)/1.68); w=(x1-x0)/n
    for i in range(n):
        for j in range(2):
            x=x0+(i+.5)*w; z=.7+1.4*j; c=pick(BANK)
            rect((x,.2,z),(w-.035,.4,1.365),c,(0,R(-.006,.006),0),.03)
            for _ in range(5):
                u,v=x+R(-.4,.4)*w,z+R(-.55,.55)
                panel([(u-.12,v),(u-.05,v-.03),(u+.1,v-.012),(u+.05,v+.025)],-.003,tint(c,pick([.86,.92,1.1])))
            if R(0,1)<.6: run_down(x+R(-.6,.6),z+.66,R(.05,.13),R(.5,1.1),-.004,tint(c,.84))
    tide(x0,x1,0,.75,-.006,'98806f'); tide(x0,x1,0,.4,-.009,MOSS[1]); tide(x0,x1,0,.2,-.012,MOSS[2])
    for _ in range(int((x1-x0)*3)):
        mark_face(R(x0,x1),-.014,R(.1,.8),R(.03,.1),R(.02,.05),pick(MOSS),7)
# Someone tagged it. Someone else began to paint it out.
for y,w,c in ((-.016,.125,'5f6673'),(-.019,.085,'c27a62')):
    for j,k in enumerate('TABS'):
        for path in STROKES[k]:
            brush([(1.62+j*.5+u*.5,.32+v*.6+.06*(j%2)) for u,v in path],y,w,c)
for x,z,l in ((1.95,.9,.3),(2.62,.34,.2),(3.2,.36,.22)): run_down(x,z,.035,l,-.0195,'c27a62')
panel([(2.98,.16),(3.7,.2),(3.68,.36),(3.76,.38),(3.74,.6),(3.05,.56),(3.08,.42),(2.95,.4)],-.022,'c3a591')
group('StreetTop')
ground(-13,4.5,3.45,5.4,['94797a','8d7274','9b8080','8a7072'],(2.2,2.),top=STREET)
for i in range(12):
    x=-12.3+1.44*i
    if x<4.3: rect((x,3.66,STREET+.06),(1.41,.34,.24),pick(['c0a28e','b69885','c6a994']),(0,0,R(-.012,.012)),.04)
group('Guardrail')
for i in range(10):
    x=-12.2+1.8*i
    rect((x,4.08,STREET+.42),(.15,.13,.86),'6f6468',b=.02)
for z in (.55,.74): tube([(-13,3.98,STREET+z),(4.4,3.98,STREET+z)],.075,'b3b1a4',8)
rect((-4.3,4.,STREET+.645),(17.4,.04,.36),'98968e')
for i in range(14): mark_face(R(-9,4),3.9,STREET+pick([.55,.74]),R(.06,.22),.035,pick(RUST),8)
group('BackFence')
board_fence(-2.9,4.4,5.2,1.75,['9c6f5f','8d6157','a57a66','96705f'],.42,z=STREET)
board_fence(-7.2,-6.4,5.2,1.75,['9c6f5f','8d6157','a57a66','96705f'],.4,z=STREET)
# Backs of houses: clapboard, a back door, somebody up early in the cellar
def house(x0,x1,c,windows,y=5.):
    for j in range(16): rect(((x0+x1)/2,y+.3-.02*(j%2),STREET+.42+.34*j),(x1-x0,.4,.33),tint(c,R(.93,1.06)),(.05,0,0))
    rect(((x0+x1)/2,y+.25,STREET+.12),(x1-x0+.06,.5,.26),'8d6f68',b=.02)
    for x in (x0+.08,x1-.08): rect((x,y+.08,STREET+2.9),(.2,.12,5.4),tint(c,1.2),b=.02)
    for x in windows:
        rect((x,y+.07,STREET+2.6),(1.1,.12,1.5),PAPER,b=.02); rect((x,y+.02,STREET+2.6),(.9,.08,1.3),'584b60')
        rect((x,y-.03,STREET+2.6),(.9,.04,.06),PAPER); rect((x,y-.03,STREET+2.6),(.05,.04,1.3),PAPER)
        rect((x,y-.05,STREET+1.78),(1.2,.3,.12),tint(c,1.22),b=.02)
group('Houses')
rect((.85,6.4,STREET-.05),(7.3,2.,.1),'856a58')
house(-13,-7.3,'b98f76',(-11.4,-8.9)); house(-6.3,-3.,'8f9b91',(-3.9,)); house(-2.7,4.4,'ab7463',(-1.2,.8,2.8),7.2)
rect((-5.35,5.05,STREET+1.42),(1.2,.14,2.3),'5d7a78',b=.02); rect((-5.35,4.97,STREET+1.36),(.94,.06,2.1),'39636a',b=.02)
for i in range(2): rect((-5.35,4.9-.24*i,STREET+.27-.14*i),(1.5-.1*i,.3,.16),'c0a28e',b=.03)
egg((-5.02,4.9,STREET+1.3),(.05,.05,.05),'d9a94e',n=8,m=5)
tube([(-3.2,4.95,STREET+.1),(-3.2,5.02,STREET+.3),(-3.2,5.02,STREET+5.4)],.07,'a9a79d',10)
rect((-4.1,5.02,STREET+.52),(1.,.1,.5),PAPER,b=.02); rect((-4.1,4.93,STREET+.52),(.05,.05,.42),PAPER)
group('CellarGlow'); rect((-4.1,4.98,STREET+.52),(.84,.07,.36),'ffc866')

# ---------------------------------------------------------------- the river
col('04   The river   /   the edge of the map')
group('River')
rect((11.,-1,-1.02),(11.9,22,.3),'5b6f7d')
for _ in range(90):
    x=R(5.6,13); y=R(-9,5); mark(x,y,-.866,R(.2,1.1),R(.03,.13),pick(['6b818c','7d959b','53677a','8fa7a6']),9,R(-.5,-.2),.25)
for _ in range(14): mark(R(5.8,9),R(-5,4),-.862,R(.12,.4),.02,GLINT,7,R(-.5,-.2),.2)
# The end of the bank, with a life ring on it, then the lip the stream falls over
group('CornerPier')
for i in range(5): rect((4.83,3.55,.29+.58*i),(.68+.05*(i%2),2.7,.565),pick(['b89a86','ad9082','b39485']),b=.04)
rect((4.83,3.5,2.98),(.92,2.95,.2),'c6a994',b=.045)
tide(4.52,5.14,0,.5,2.165,MOSS[1]); run_down(5.02,2.6,.08,.9,2.165,'937668')
group('LifeRing',(4.82,2.11,1.72))
M=Euler((pi/2,0,0)).to_matrix()
for i in range(4):
    for a,b,c in [(i-.32,i+.32,'d06b41'),(i+.32,i+.68,PAPER)]:
        tube([(.27*cos(t),0,.27*sin(t)) for t in ((a+(b-a)*k/6)*pi/2+.4 for k in range(7))],.085,c,9)
tube([(.37*cos(t),-.03-.03*sin(t*4),.37*sin(t)) for t in (tau*i/20 for i in range(21))],.014,'e6cfa4',5)
line((0,.06,.36),(0,-.04,.36),.03,IRON)
group('Lip')
for y in (-9.4,-8.2,-7.,-5.8,-4.6,-.95,.25,1.45):
    rect((5.03,y,.03),(.42,1.17,.24),pick(['b89a86','c0a28e','ad9082']),(0,0,R(-.015,.015)),.035)
# Far bank of the river, following the bend
def river_wall(name,a,b):
    d=V(b)-V(a); L=d.length
    group(name,(a[0],a[1],-.95),(0,0,atan2(d.y,d.x)))
    n=round(L/1.6)
    for i in range(n):
        for j in range(2): rect(((i+.5)*L/n,.2,.75+1.5*j),(L/n-.04,.4,1.46),pick(['8d7474','846c70','957b79','806a70']),b=.03)
    for h,c in ((.62,'857670'),(.4,MOSS[2]),(.22,'56604a')): tide(0,L,.1,h,-.005-.004*(1-h),c,.6)
    for _ in range(int(L*1.3)): run_down(R(.2,L-.2),2.95,R(.05,.12),R(.6,1.7),-.004,'8a726c')
    rect((L/2,.15,3.06),(L,.7,.16),'c0a493',b=.03)
river_wall('RiverWallNorth',(3.4,8.6),(6.5,4.5))
river_wall('RiverWallEast',(6.5,4.5),(14.2,1.1))
bore((.45,.1,1.3),(.45,-.4,1.27),.3,'a8715c',.32,.05,16); run_down(.45,1.05,.24,1.,-.012,'6a6a5c'); run_down(.47,1.05,.1,1.05,-.016,WET[1])
for i in range(8): tube([(1.7,0,.5+.3*i),(1.7,-.13,.5+.3*i),(2.1,-.13,.5+.3*i),(2.1,0,.5+.3*i)],.03,'7f4a42',6)

# ---------------------------------------------------------------- Greta's works
col("05   Public works   /   Greta's site office")
OFFICE=(-4.85,1.2)
group('CableSpool',(*OFFICE,0),(0,0,.3))
for z in (.06,.72):
    drum((0,0,z),.88,.11,'b87d50',26); drum((0,0,z+.057),.84,.006,'cf9a69',26)
    for i in range(-3,4):
        w=.82*sqrt(1-(i*.24/.84)**2); rect((0,i*.24,z+.062),(w*2,.014,.006),'8d5a42')
    for i in range(6): drum((.68*cos(tau*i/6),.68*sin(tau*i/6),z+.064),.035,.02,SHADE,7)
for i in range(14):
    a=tau*i/14; rect((.5*cos(a),.5*sin(a),.39),(.05,.215,.56),pick(['a86f49','94603f','b27a52']),(0,0,a))
# Patio umbrella through the hole in the spool, patched and faded
group('Umbrella',(*OFFICE,0),(.05,.05,.2))
line((0,0,.1),(0,0,3.22),.045,'8a5b45')
egg((0,0,3.24),(.07,.07,.08),WORKS,n=10,m=6)
for i in range(8):
    a,b=tau*i/8,tau*(i+1)/8; c=WORKS if i%2 else 'f0d3a3'
    rows=[(.03,3.2),(.48,3.06),(.9,2.8),(1.2,2.48)]
    for (p,z),(q,w) in zip(rows,rows[1:]):
        poly([(p*cos(a),p*sin(a),z),(q*cos(a),q*sin(a),w),(q*cos(b),q*sin(b),w),(p*cos(b),p*sin(b),z)],c)
    m=(a+b)/2
    hem=[(1.2,a,2.48),(1.14,a*.7+b*.3,2.36),(1.13,m,2.3),(1.14,a*.3+b*.7,2.36),(1.2,b,2.48)]
    poly([(r*cos(t),r*sin(t),z) for r,t,z in hem],tint(c,.94))
    line((.05*cos(a),.05*sin(a),3.18),(1.2*cos(a),1.2*sin(a),2.47),.018,'8a5b45',5)
# Her map of every pipe she knows, on a drawing board
group('PipeMap',(-4.97,.7,.86),(-.7,0,-.14))
rect((0,.03,.36),(1.26,.05,.82),'a86f49',b=.015)
rect((0,-.004,.36),(1.16,.02,.72),'5f8189')
for x0,x1 in ((-.58,-.5),(.5,.58)): panel([(x0,.66),(x1,.74),(x1+.02,.7),(x0+.02,.62)],-.017,'e8cf9d')
for pts,w in [([(-.5,.24),(-.2,.24),(-.12,.34),(.16,.34),(.2,.52),(.5,.52)],.014),([(-.12,.34),(-.18,.58),(-.42,.6)],.01),([(.16,.34),(.3,.18),(.5,.16)],.01),([(-.36,.24),(-.36,.1),(-.1,.08)],.01),([(.34,.52),(.36,.64)],.01)]:
    ink(pts,-.018,w,PAPER,1)
for x,z in ((-.36,.24),(.2,.52),(.3,.18),(-.42,.6)): mark_face(x,-.03,z,.035,.035,'e7b95d',10)
for s in (-1,1): ink([(-.02-.05*s,.13),(-.02+.05*s,.23)],-.03,.014,'c8553d',1)
# Lantern, lunch pail and mug around it
group('Lantern',(-4.14,.86,.79))
drum((0,0,.05),.15,.1,'a8443a',14); drum((0,0,.12),.11,.05,'8a3a35',12)
spin((0,0,0),[(.36,.1,.1),(.4,.14,.14),(.45,.09,.09),(.5,.045,.045)],'a8443a',14,soft=False)
for s in (-1,1): tube([(s*.12,0,.1),(s*.15,0,.25),(s*.12,0,.42)],.016,IRON,6,3)
tube([(-.13,0,.4),(-.11,0,.6),(0,0,.67),(.11,0,.6),(.13,0,.4)],.012,IRON,6,3)
group('LanternGlow',(-4.14,.86,.79))
spin((0,0,0),[(.14,.07,.07),(.2,.105,.105),(.28,.105,.105),(.36,.07,.07)],'ffc866',14)
group('LunchPail',(-2.5,.42,0),(0,0,-1.15))
rect((0,0,.2),(.34,.62,.4),'c08a58',b=.02)
for z in (.08,.2,.32): rect((0,0,z),(.36,.64,.09),'d19b68',b=.012)
rect((0,0,.54),(.3,.52,.26),'47756c',b=.03)
spin((0,-.26,.66),[(0,.15,.02),(0,.15,.13),(.52,.15,.13),(.52,.15,.02)],'47756c',16,(-pi/2,0,0),False)
tube([(0,-.12,.8),(0,-.1,.9),(0,.1,.9),(0,.12,.8)],.022,IRON,7,3)
rect((-.155,-.1,.6),(.02,.05,.09),'d9b45c')
group('Mug',(-4.42,.52,.79))
spin(O,[(0,.075,.075),(.17,.085,.085),(.17,.065,.065),(.12,.06,.06)],'efe0bd',12,soft=False)
tube([(-.08,-.02,.14),(-.14,-.03,.12),(-.14,-.03,.06),(-.07,-.02,.04)],.015,'efe0bd',6,3)
# The barricade everyone walks around
group('Barricade',(-3.75,-1.1,0),(0,0,.06))
for s in (-1,1):
    for t in (-1,1): beam((s*.8,t*.34,0),(s*.8,t*.03,.98),.1,pick(TIMBER),.07,.015)
    rect((s*.8,0,.34),(.07,.44,.08),'895154')
for z,h in ((.86,.24),(.45,.2)):
    rect((0,-.09-.12*(z<.6),z),(2.02,.06,h),'f2d9ab',b=.015)
    y=-.123-.12*(z<.6)
    for i in range(7):
        x=-.92+.29*i; panel([(x,z-h*.46),(x+.13,z-h*.46),(x+.24,z+h*.46),(x+.11,z+h*.46)],y,WORKS)
group('PublicWorksSign',(-3.85,-1.13,1.32),(-.06,.045,.06))
for x in (-.5,.5): rect((x,.05,-.34),(.08,.05,.9),'9d6656')
rect(O,(1.5,.07,.7),'8d4f3b',b=.025); rect((0,-.02,0),(1.43,.07,.63),'f2c069',b=.02)
for text,x in (('PUBL',-.161),('I',.284),('C',.445)): sign(text,x,-.06,.045,.2,'54353a',.1)
sign('WORKS',0,-.06,-.235,.2,'54353a',.1)
for x in (-.65,.65):
    for z in (-.25,.25): egg((x,-.06,z),(.025,.015,.025),SHADE,n=7,m=4)
group('FlasherGlow',(-2.95,-1.06,1.0))
spin(O,[(.04,.09,.05),(.1,.12,.06),(.2,.12,.06),(.27,.07,.04)],'ffb557',14)
group('Flasher',(-2.95,-1.06,.98))
rect((0,0,.02),(.2,.13,.09),IRON,b=.015)
group('Cones'); cone((-2.6,-1.5,0),.92)
group('ActCone',(4.35,.9,0),(0,0,.3)); cone(O,.95)
# Shovel in the dig pile, with the hard hat hung on it
group('DigPile')
for x,y,a,b,h in [(-2.98,1.72,.6,.42,.3),(-2.6,1.55,.36,.3,.18),(-3.4,1.6,.4,.3,.2)]: egg((x,y,0),(a,b,h),pick(DIRT),n=11,m=8)
for _ in range(16): egg((-3.+R(-.75,.7),1.45+R(-.35,.2),R(0,.06)),(R(.03,.08),R(.03,.07),.04),pick(DIRT+['8d7262','c2a48f']),n=7,m=4)
group('Shovel',(-3.02,1.68,.22),(-.12,.1,.1))
line((0,0,.1),(0,0,1.22),.034,'b87d50'); tube([(0,0,-.05),(0,0,.2)],.05,IRON,8)
rect((0,0,-.02),(.32,.05,.3),'8d9a9c',b=.02)
tube([(0,0,1.18),(-.11,0,1.26),(-.11,0,1.4),(.11,0,1.4),(.11,0,1.26),(0,0,1.18)],.026,'8a4a3c',7,2)
group('HardHat',(-3.05,1.58,1.6),(.22,-.12,.95))
spin(O,[(-.03,.34,.42,0,-.05),(.01,.35,.43,0,-.05),(.03,.29,.33)],'b98a3d',20,soft=False)
spin(O,[(.02,.29,.33),(.14,.285,.325),(.26,.235,.275),(.34,.14,.17),(.365,.02,.02)],'d8aa4c',20)
for x in (-.11,0,.11): tube([(x,-.31+abs(x)*.3,.06),(x,-.25,.25),(x,-.06,.385-abs(x)*.3),(x,.1,.38-abs(x)*.3),(x,.27,.24),(x,.31-abs(x)*.3,.05)],.03,'e6bd68',7,3)
spin((-.27,-.02,.17),[(0,.02,.12),(.02,.07,.07),(.03,.01,.01)],'a87a38',9,(0,-1.3,0))
# Her good pipes, stacked by size
group('PipeStack',(-5.8,-.3,0),(0,0,.28))
for i,(x,z) in enumerate([(-.5,.22),(0,.22),(.5,.22),(-.25,.62),(.25,.62),(0,1.02)]):
    bore((x,.55,z),(x,-.5+R(-.04,.04),z),.21,['b56f4e','7a9c8e','a99c93','c58358','8f7f86','6f8f88'][i],.4,.05,14)
group('Elbows')
for x,y,a,c in [(-5.05,-1.62,.4,'c58358'),(-5.6,-1.5,-.3,'7a9c8e')]:
    d=V((sin(a),-cos(a),0))
    tube([V((x,y,.0)),V((x,y,.2)),V((x,y,.31))+d*.08,V((x,y,.33))+d*.3],.13,c,12,4)
    bore(V((x,y,.33))+d*.26,V((x,y,.33))+d*.42,.13,c,.12,.03,12); drum((x,y,.05),.18,.1,tint(c,1.1),12)

# ---------------------------------------------------------------- pipes on the bank
col('06   Knock on the pipe')
group('PipeRun')
tube([(.9,2.82,1.2),(1.95,2.82,1.2),(2.2,2.86,1.28),(2.3,2.95,1.5),(2.32,3.05,1.88)],.15,VERDIGRIS,12,3)
for x in (1.22,1.98): flange((x,2.82,1.2),.225,tint(VERDIGRIS,.9))
for x in (1.4,2.12): beam((x,2.82,1.02),(x,3.05,1.02),.07,RUST[2])
for x,w in ((1.5,.17),(1.6,.176),(1.7,.17)): drum((x,2.82,1.2),w,.13,pick(['d8cdb4','c9bda6','e6dcc2']),12,(0,pi/2,R(-.12,.12)))
drum((1.84,2.82,1.2),.18,.06,'8d9a9c',12,(0,pi/2,0)); rect((1.84,2.66,1.36),(.07,.1,.1),'8d9a9c',b=.01)
group('ActWheel',(2.1,2.5,1.24))
tube([(.19*cos(tau*i/16),0,.19*sin(tau*i/16)) for i in range(17)],.03,'b8493b',8)
for i in range(3):
    a=pi*i/3; line((-.18*cos(a),0,-.18*sin(a)),(.18*cos(a),0,.18*sin(a)),.02,'a03f36',6)
drum((0,.02,0),.05,.12,IRON,8,(pi/2,0,0))
group('WheelStem'); line((2.1,2.84,1.24),(2.1,2.5,1.24),.03,IRON)
group('ActLump',(.92,2.82,1.2))
egg(O,(.27,.235,.235),tint(VERDIGRIS,1.04),n=16,m=9)
group('ActPipe',(2.32,3.1,1.9),(0,0,.35))
bore((0,.15,0),(0,-.98,0),.44,VERDIGRIS,.75)
flange((0,-.38,0),.5,tint(VERDIGRIS,.88),(pi/2,0,0))
for i in range(5): egg((R(-.3,.3),R(-.8,-.1),.38),(R(.05,.12),R(.06,.15),.05),pick(['a7bda9','b56f4e']),n=8,m=4)
group('PipeBracket')
beam((2.42,3.05,1.3),(2.55,2.62,1.44),.1,RUST[2]); drum((2.32,3.3,1.9),.74,.3,'b89a86',10,(pi/2+LEAN,0,0)); drum((2.32,3.18,1.86),.6,.2,'8d6f65',14,(pi/2+LEAN,0,0))
# The leak she hasn't got to yet
group('LowPipe')
bore((4.02,3.2,1.08),(3.98,2.32,1.05),.25,'b56f4e',.4,.05,16)
group('Bucket',(3.98,2.02,0))
spin(O,[(0,.22,.22),(.02,.23,.23),(.42,.3,.3),(.45,.315,.315),(.45,.285,.285),(.33,.275,.275)],'9db3b9',20,soft=False)
drum((0,0,.34),.272,.02,'8b9696',18); mark(-.05,.03,.353,.15,.08,'c4d3c9',9,.3,.1)
for z in (.12,.3): loop(0,0,z,.245+.06*z,.014,'677587',18)
tube([(-.31,0,.43),(-.27,-.18,.28),(0,-.3,.2),(.27,-.18,.28),(.31,0,.43)],.015,IRON,6,3)
group('ActLeak',(3.98,2.27,.8)); spin(O,[(-.075,.012,.012),(-.055,.045,.045),(-.015,.05,.05),(.05,.018,.018),(.1,.004,.004)],'c4d6cf',10)
group('ActLeakRing',(3.98,2.1,.36)); loop(0,0,0,.12,.014,'e2e8d8',16)

# The duck, and the water that brings it. Water is a chain of short pieces along the fall.
group('ActDuck',(2.63,2.28,1.6),(0,0,.12))
DUCK='e3b24e'
spin(O,[(-.04,.13,.19),(.03,.24,.32),(.15,.285,.37),(.25,.25,.33),(.33,.13,.2),(.35,.02,.03)],DUCK,18)
tube([(0,.24,.2),(0,.38,.3),(0,.46,.42)],[.16,.1,.015],DUCK,10,3)
egg((0,-.2,.5),(.205,.2,.2),tint(DUCK,1.05),n=16,m=10)
for s in (-1,1):
    egg((s*.26,.05,.2),(.05,.2,.11),tint(DUCK,.9),(.25,0,0),n=12,m=7)
    egg((s*.105,-.365,.55),(.036,.02,.05),D,(0,0,s*.3),n=9,m=6)
    egg((s*.112,-.388,.572),(.012,.008,.015),PAPER,n=6,m=4)
egg((0,-.43,.475),(.115,.12,.035),'cf6236',n=12,m=6); egg((0,-.41,.445),(.09,.09,.026),'b5512f',n=12,m=5)
fall=lambda s:V((2.64+.6*s,2.16-1.36*s,1.76-1.76*s*s))
POUR=fall(1)
BANDS=['b4c9c5','dde6d8','c4d6cf','9db6b5','b4c9c5','f3f0dc','c4d6cf','86a3a8','a9c1bf','dfe6d6','b4c9c5','93aeb1','dde6d8','c4d6cf','8fabb0','b4c9c5','eef0df','a9c1bf','9db6b5','c4d6cf']
def pour(name,a,b,rows):
    """A rope of water from a to b on the fall, banded and lumpy. Rows are (how far down, radius)."""
    Q=(fall(b)-fall(a)).to_track_quat('Z','Y'); group(name,tuple(fall(a)),Q.to_euler()); rings=[]
    for s,r in rows:
        d=V((.6,-1.36,-3.52*s)).normalized(); u=(V((1,0,0))-d*d.x).normalized(); v=d.cross(u)
        rings.append([Q.inverted()@(fall(s)-fall(a)+r*(1+.07*sin(.942*i+s*7)+.05*sin(1.571*i-s*11))*(cos(q)*u+sin(q)*v)) for i,q in ((i,tau*i/20+.4*sin(s*5)) for i in range(20))])
    loft(rings,BANDS*len(rows))
for i in range(6):
    pour('ActGush'+str(i),i/6,(i+1)/6,[(s,k*(.27+.08*(2*s-.8)**2)) for s,k in (((i+t)/6,k) for t,k in ((-.3,.1),(-.27,.5),(-.17,.9),(0,1),(.33,1),(.67,1),(1,1),(1.17,.9),(1.27,.5),(1.3,.1)))])
# The end of the pour runs out to a point, and single drops follow it
pour('ActTail',0,1/3,[(t/3,.29*k) for t,k in ((0,.02),(.12,.12),(.28,.27),(.46,.48),(.64,.72),(.8,.91),(.92,1),(1,.9),(1.06,.5),(1.08,.1))])
for i in range(8):
    group('ActFleck'+str(i),tuple(fall(0))); l=.17+.05*(i%3)
    spin(O,[(-l,.004,.004),(-l*.5,.03,.03),(l*.2,.042,.042),(l*.8,.022,.022),(l,.004,.004)],['fbf6e2','eef0df','86a3a8','f3f0dc'][i%4],8)
for i in range(10):
    group('ActSpray'+str(i),(*POUR[:2],-.2)); k=.8+.3*(i%3); spin(O,[(z*k,r*k,r*k) for z,r in ((-.06,.012),(-.045,.035),(-.01,.045),(.04,.028),(.1,.003))],pick(['eef0df','dfe6d6','c4d6cf']),9)
for i in range(3):
    group('ActRing'+str(i),(*POUR[:2],-.06)); loop(0,0,0,.5,.022,['eef0df','dfe6d6','c4d6cf'][i],26)
group('ActCrown',(*POUR[:2],-.3))
rim=[]
for r,z,tones in ((.3,-.05,(WET[1],'9fb3b3')),(.42,.1,('b3c6c0',WET[1])),(.58,.2,('e6ebdc','a9bfbd'))): rim.append([(r*cos(tau*i/24),r*.88*sin(tau*i/24),z,tones[i%2]) for i in range(24)])
rim.append([((.68+.14*(i%2))*cos(tau*i/24),(.6+.12*(i%2))*sin(tau*i/24),.2+R(.02,.24)*(i%2),'f5f1dd') for i in range(24)])
mesh([v[:3] for r in rim for v in r],[(24*j+i,24*j+(i+1)%24,24*j+24+(i+1)%24,24*j+24+i) for j in range(3) for i in range(24)],[v[3] for r in rim for v in r],True)
for x,y,z,_ in rim[3][1::10]: egg((x*1.03,y*1.03,z+R(0,.03)),(.045,.045,.05),'f5f1dd',n=8,m=5)
group('ActFoam',(*POUR[:2],-.5))
for i in range(15):
    a=tau*i/15; k=R(.3,.52); egg((k*cos(a)*1.15,k*sin(a)*.85,.0),(R(.1,.17),R(.1,.16),R(.09,.17)),pick(['eef0df','dfe6d6','f5f0dc','c4d6cf']),n=9,m=6)
for i in range(4):
    group('ActDrip'+str(i),(2.65,2.12,1.5)); spin(O,[(-.17,.02,.02),(-.13,.11,.11),(-.03,.12,.12),(.1,.05,.05),(.22,.005,.005)],['c4d6cf',WET[2]][i%2],10)
# Ripples, carried along by the script
for i in range(26):
    group('ActRipple'+str(i),(0,0,.0115))
    w=R(.14,.34); c=pick(['dfe6d6','c4d6cf','eef0df',GLINT])
    tube([(-w,-.02,0),(-w*.3,.035,0),(w*.35,.03,0),(w,-.025,0)],[.004,.021,.018,.004],c,5,3)

# ---------------------------------------------------------------- what washed up
col('07   Washed up')
# The plank Greta calls a bridge
group('Bridge')
cinder((1.62,-1.72,.2),(0,0,.12)); cinder((2.1,-4.2,.2),(0,0,.2))
plank((1.52,-1.42,.445),(2.18,-4.5,.455),.46,'ab7650',.08)
plank((1.93,-1.5,.47),(2.42,-4.2,.45),.2,'94603f',.07)
for x,y in ((1.5,-1.62),(1.66,-1.66),(2.03,-4.22),(2.2,-4.26)): drum((x,y,.49),.022,.02,SHADE,7)
for i in range(4): beam((1.55+.09*i,-2.1-.42*i,.488),(1.74+.09*i,-2.13-.42*i,.488),.02,'94603f',.006)
# Shopping cart, stuck on the kerb with reeds growing through it
group('Cart',(3.35,-4.72,.06),(-.2,-.06,.3))
wire='7d6c69'; rust='9a5f4a'
low=[(-.5,-.25,.5),(.52,-.22,.58),(.52,.22,.58),(-.5,.25,.5)]; high=[(-.62,-.36,1.06),(.76,-.3,.98),(.76,.3,.98),(-.62,.36,1.06)]
at=lambda a,b,t:tuple(V(a).lerp(V(b),t))
for t,w in ((0,.036),(.5,.02),(1,.046)):
    q=[at(a,b,t) for a,b in zip(low,high)]
    for a,b in zip(q,q[1:]+q[:1]): line(a,b,w,wire,8)
for k,n in enumerate((5,2,5,2)):
    for t in range(n): line(at(low[k],low[(k+1)%4],t/n),at(high[k],high[(k+1)%4],t/n),.02 if t else .036,pick([wire,wire,rust]),6)
for t in range(1,4): line(at(low[0],low[1],t/4),at(low[3],low[2],t/4),.02,wire,6)
for s in (-1,1):
    tube([(-.82,s*.36,1.16),(-.66,s*.36,1.08),(-.52,s*.29,.5),(-.5,s*.28,.24),(.52,s*.24,.24)],.034,wire,8,2)
    for x,y in ((-.46,.28),(.48,.24)):
        line((x,s*y,.24),(x+.05,s*y,.1),.045,IRON); drum((x+.05,s*y,.1),.12,.08,'3f3848',14,(pi/2,0,0)); drum((x+.05,s*(y+.035),.1),.05,.03,'a99c93',10,(pi/2,0,0))
line((-.82,-.42,1.16),(-.82,.42,1.16),.06,'c24a3b',10)
for s in (-1,1): egg((-.82,s*.42,1.16),(.075,.04,.075),IRON,n=9,m=6)
group('Tire'); tire((.98,-3.86,.15),(-.16,.1,0),.5,.3)

# No swimming. The duck can't read.
group('ActSign',(4.72,-.55,0),(0,.03,-.05))
rect((0,0,.95),(.11,.09,1.9),'8a5b45',b=.02)
rect((0,-.07,1.62),(1.24,.06,.74),PAPER,b=.025); rect((0,-.1,1.62),(1.17,.05,.67),'a8443a',b=.02)
sign('NO',0,-.13,1.68,.2,PAPER,.1); sign('SWIMMING',0,-.13,1.38,.145,PAPER,.1,.0,.86)
group('Pilings',(7.2,2.1,-.95))
for x,y,h in ((0,0,2.),(.4,.1,1.7),(.16,.4,1.85)):
    drum((x,y,h/2),.2,h,pick(['7d6058','8a6a5e','73575a']),12); drum((x,y,h+.01),.18,.03,'b39484',12)
for z in (1.3,1.38,1.46): tube([(-.18,-.1,z),(.05,-.23,z),(.42,-.12,z),(.61,.12,z),(.4,.5,z),(.12,.62,z),(-.08,.45,z),(-.21,.08,z),(-.18,-.1,z)],.035,'b99a70',7,2)
# A paper boat, moored against a stone, and somebody's lunch
group('ActBoat',(-2.72,-2.75,.0),(0,0,-.35))
for t in (1,-1):
    poly([(-.6,0,.36),(-.25,t*.2,.24),(.25,t*.2,.24),(.6,0,.36),(.34,t*.2,-.05),(-.34,t*.2,-.05)],'fff0d0' if t<0 else 'b89f85')
    poly([(-.24,t*.13,.2),(.24,t*.13,.2),(0,0,.68)],'fbeccb' if t<0 else 'cdb594')
for i in range(4): line((-.17+.035*i,-.125+.02*i,.26+.07*i),(.17-.035*i,-.125+.02*i,.26+.07*i),.009,'8d7a72',4)
tube([(-.58,-.01,.35),(-.25,-.205,.235),(.25,-.205,.235),(.58,-.01,.35)],.014,'b8493b',5)
group('Cola',(4.45,-1.5,0),(0,0,.8))
drum((0,0,.142),.087,.282,'fff0cd',14,r2=.123); drum((0,0,.151),.101,.172,'c94a3b',14,r2=.124); drum((0,0,.284),.131,.03,PAPER,16)
tube([(0,0,.29),(0,0,.407),(.12,0,.451)],.014,'e74f3f',7)
# Muddy prints from the drawing board into the pipe, and Greta's paint marks for the water main
group('MarksGround')
for i in range(9):
    t=i/8; x,y=-2.75+1.6*t+.1*(i%2),-.35+1.95*t**1.4; a=.75-.3*t
    mark(x,y,.004,.075,.06,'9a715c',9,a,.1)
    for k in range(4):
        b=a+(k-1.5)*.5; mark(x+.115*sin(b),y+.115*cos(b),.004,.026,.022,'9a715c',6)
group('PaintGround',(-.35,-1.62,.003),(-pi/2,0,.12))
for p in ([(-1.35,0),(-.72,0)],[(.72,0),(1.35,0)],[(1.12,.16),(1.37,0),(1.12,-.16)],[(-1.12,.13),(-1.36,0),(-1.12,-.13)]): ink(p,0,.022,'e0d0b0',1)
sign('H2O',0,0,-.17,.34,'e0d0b0',.07)

# Where the stream spills into the river: a torn sheet over the lip, stones that split it, foam
FALLS=(-1.66,-3.56)
def reach(y): return .82+.13*sin(y*6.)+.07*sin(y*13.+1.)-.34*max(exp(-((y-s)/.17)**2) for s in (-2.08,-3.02))
def spill(y,s): return (4.98+(.12+reach(y))*s,y+.05*s*sin(y*9.),.0145-.9*s*s)
group('LipSpill')
n=30; steps=(0,.14,.3,.5,.72,.9,1.02); ys=[FALLS[0]+(FALLS[1]-FALLS[0])*i/n for i in range(n+1)]
tones=[pick(['aec1b9','9fb3b3','c4d6cf','8b9f9f','b4c9c5','dfe6d6']) for _ in ys]
mesh([spill(y,s) for s in steps for y in ys],[(j*(n+1)+i,j*(n+1)+i+1,(j+1)*(n+1)+i+1,(j+1)*(n+1)+i) for j in range(len(steps)-1) for i in range(n)],[mix(mix('aec1b9',c,s*4),'eef0df',(s-.6)*1.6) for s in steps for c in tones],True)
for _ in range(17):
    y=R(FALLS[1]+.08,FALLS[0]-.08); a=R(0,.35); b=R(.65,1.)
    tube([V(spill(y,a+(b-a)*k/5))+V((.012,0,.012)) for k in range(6)],[.003,.016,.022,.024,.018,.004],pick(['f3f0dc','eef0df','dfe6d6','7f989c']),6)
group('LipStones')
for x,y,z,r in [(5.02,-2.08,0,.23),(5.06,-3.02,0,.27),(4.98,-3.66,0,.24),(4.95,-1.56,0,.19),(5.78,-1.66,-.9,.3),(5.88,-3.62,-.9,.36),(6.3,-3.2,-.93,.22)]:
    c=pick(['a8948a','9c8a84','ad9a8c']); spin((x,y,z-.04),[(-.12,r*1.05,r*.9),(r*.4,r,r*.86),(r*.68,r*.8,r*.68),(r*.78,r*.42,r*.36)],c,10,(0,0,R(0,3)),False)
    mark(x-r*.12,y+r*.1,z-.04+r*.782,r*.3,r*.16,tint(c,1.15),7,.3,.3); mark(x+r*.24,y-r*.12,z-.04+r*.784,r*.2,r*.12,pick(MOSS),7,.6,.3)
group('LipFoam')
for _ in range(26):
    y=R(FALLS[1],FALLS[0]); mark(5.+R(-.13,.08),y,.0155,R(.02,.06),R(.03,.13),pick(['f3f0dc','eef0df','dfe6d6']),8,R(-.2,.2),.3)
for z,c,k in ((-.8665,'7d959b',1.5),(-.864,'a9c1bf',1.),(-.8615,'dfe6d6',.6)):
    for i in range(12):
        y=-1.6-2.1*(i+R(.2,.8))/12; mark(4.98+.12+reach(y)+R(-.02,.2),y,z,R(.14,.24)*k,R(.12,.2)*k,c,11,R(-.4,.4),.22)
for _ in range(9): mark(R(6.1,6.7),R(-3.3,-.6),-.8612,R(.1,.3),R(.015,.03),pick(['c4d6cf','dfe6d6']),8,R(-.5,-.2),.25)
for i in range(4):
    y=-1.95-.45*i; group('ActFroth'+str(i),(5.08+reach(y),y,-.87))
    for _ in range(6): r=R(.05,.11); egg((R(-.1,.13),R(-.2,.2),0),(r*1.2,r*1.2,r*.7),pick(['f5f1dd','eef0df','dfe6d6','c4d6cf']),n=9,m=6)

# A tree that came up through the slab, with a notice on it
group('Tree',(-6.68,-1.15,0))
mark(0,0,.004,.8,.5,'7d6050',13,.2,.2)
trunk([(0,0,-.05),(.06,0,1.4),(-.06,.05,3.1),(.05,.15,5.2),(-.1,.3,9.),(-.5,.5,14.)],[.36,.27,.25,.23,.2,.15])
for a in (-2.6,-1.5,-.5,.6): tube([(.2*cos(a),.2*sin(a),.3),(.42*cos(a),.42*sin(a),.07),(.8*cos(a+.2),.8*sin(a+.2),-.02)],[.14,.09,.02],'754739',8,3)
group('LostDuck',(-6.84,-1.42,3.42),(.02,.07,-.36))
rect(O,(.56,.03,.74),'f0d9ac',b=.008)
sign('LOST',0,-.02,.165,.105,'54353a',.12)
mark_face(-.03,-.025,-.03,.15,.085,'d9a748',14); panel([(-.13,-.02),(-.24,.07),(-.06,.04)],-.026,'d9a748'); mark_face(.09,-.03,.08,.075,.075,'d9a748'); panel([(.15,.09),(.24,.065),(.15,.045)],-.032,'c8553d'); mark_face(.11,-.036,.1,.014,.014,SHADE)
for z in (-.2,-.26,-.32): rect((-.02+.04*(z<-.3),-.02,z),(.38-.1*(z<-.3),.01,.025),'8d6a62')
egg((0,-.025,.34),(.025,.02,.025),'b8493b',n=7,m=4)

col('08   Green things')
group('LeavesReeds'); rnd(8)
cattails(3.95,-6.5,8,1.4); cattails(3.75,-4.6,3,1.35,spread=.2); cattails(2.5,-5.3,4,1.1,spread=.25); cattails(-6.5,-3.3,8,1.7); cattails(1.62,2.12,5,1.1,spread=.24)
cattails(-5.35,-1.95,3,.8,spread=.15); cattails(-1.4,-4.75,4,.9,spread=.2); cattails(1.2,-4.75,4,1.,spread=.2); cattails(-3.7,-4.5,5,1.2,spread=.3)
group('LeavesWeeds')
for x,y,k in [(-7.4,1.9,1.2),(-3.75,2.2,.9),(-2.2,2.0,.5),(1.35,2.2,.95),(1.9,2.35,.6),(4.35,2.4,.8),(-1.9,-1.5,.45),(2.2,-1.35,.5),(-5.4,-1.75,.8),(.35,-4.05,.7),(-.2,-4.3,.9),(1.1,-4.6,.8),(3.9,-4.4,.7),(-3.6,-4.3,1.1),(-1.6,-4.7,.8),(4.75,-1.5,.6),(-6.6,.9,.9),(4.8,1.5,.6),(-3.1,-1.7,.4)]:
    sprig(x,y,0,k)
for i in range(22): sprig(R(-8,4.8),R(-9.,-4.7),0,R(.6,1.2))
for x,y,k in [(-4.6,3.5,1.1),(-6.2,3.45,1.3),(2.2,3.5,1.),(3.6,3.5,1.2),(-3.9,3.9,.9),(-8.,3.5,1.2)]: sprig(x,y,STREET+.1,k)
for x,y,k in [(-2.75,2.35,.8),(-2.1,2.75,.62)]: sprig(x,y,3.11+k*.52,k*1.238,True)
group('Moss')
for x,y,z,k in [(-.55,-4.2,.15,1.),(1.5,-4.5,.02,.9),(-2.2,-4.2,.15,.8),(-4.4,-4.2,.14,1.),(4.4,2.42,.02,1.),(-3.6,2.1,.02,.8),(.8,-3.7,.32,.7),(5.05,.35,.15,.7),(-4.9,3.62,STREET+.18,1.1),(-6.3,3.6,STREET+.18,1.2),(.9,2.75,3.1,.8),(-3.2,2.5,3.02,.8)]: moss(x,y,z,k)
group('LeavesLitter')
litter(46,-6.5,4.9,-4,2.2); litter(14,-3.1,.7,1.95,3.2,3.115); litter(12,-8,-3.4,3.9,4.7,STREET)
# Ivy over the edge of the bank and the headwall
group('LeavesIvy')
def ivy(x,y,z,n,l,w=.5,lean=.36):
    for _ in range(n):
        u=x+R(-w,w); d=R(0,1)**1.4*l*(1-.5*abs(u-x)/w); p=V((u,y-d*lean-R(.03,.12),z-d))
        a=R(-pi,0); leaf(p,p+V((cos(a)*.22,sin(a)*.1-.05,-R(.08,.24))),R(.07,.11),pick(FOLIAGE[1:]+greens[:2]))
ivy(-3.3,2.1,3.1,90,1.7,.55,0.02); ivy(3.35,3.45,2.75,80,1.3,.7); ivy(-6.4,3.45,2.75,150,2.,1.6); ivy(.3,2.05,3.1,40,.7,.45,.02)
group('LeavesHedge')
for x,y,s in [(-10.2,4.75,.9),(-7.,4.8,.85),(-2.3,4.85,.75),(3.3,4.85,.9)]: bush(x,y,STREET,s,34)
for x,y,s in [(7.6,5.,1.2),(9.4,4.3,1.3),(11.3,3.5,1.3),(6.3,6.2,1.2),(12.9,2.8,1.3),(5.2,7.6,1.1)]: bush(x,y,2.,s,40)
group('LeavesCanopy'); rnd(3)
canopy(-7.9,-2.7,2.7,.95); canopy(-7.4,-1.,4.95,1.1); canopy(-8.3,.6,3.,1.1)
canopy(7.5,-1.7,2.7,1.1); canopy(6.9,-4.2,2.2,1.2); canopy(3.05,-8.5,1.3,.85,tones=FOLIAGE[:4])
