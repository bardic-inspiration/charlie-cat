"""The woods: Theophilus' treehouse up the old oak, Flops' nook between its roots, and the
log over the gully. The clearing sits on a bank, with the neighborhood's rooftops below."""
from mathutils import noise
from math import atan2, exp, hypot

BOARDS=['c08a5a','b97a58','cfa273','a5826f','bd8159','d6b07e','b0745c']
FADED=['6f8f84','c2a05e','ab5f50','7f93a0']
COVERS=['b9503f','42776b','d9a24c','6a6f95','e2c48d','a5607a','7f9a6b','4e5a78','c97a4a']
WOODGREENS=['4f6a48','62794a','748649','8a9550','9fa256','456052']
EARTH=['c39c79','b98f6d','cda985','b08564']

def ease(a,b,t):
    t=min(1.,max(0.,(t-a)/(b-a)))
    return t*t*(3-2*t)
def cloud(x,y,s=1.,k=0.): return noise.noise(V((x*s,y*s,k*7.31)))
def gully(y): return 4.62-.1*y+.17*sin(y*.9+.4)
def lay(x,y):
    """Height of the ground: a level clearing, a gully on the right and a bank down to the streets."""
    k=x-gully(y)
    z=.035*cloud(x,y,.9)*ease(1.8,3.2,hypot(x,y))
    z-=.98*(1-ease(.3,1.05,abs(k)))
    z+=.2*ease(.6,1.5,k)
    return z-9*ease(0,5.5,y-5.-.3*sin(x*.8+1))
def far(a,k):
    """Paint seen through k of evening haze."""
    return mix(a,'ffdcaa',k)

col('01   Underfoot   /   packed earth and moss')
TRAIL=[(-9,-3.4),(-4,-1.9),(0,-.3),(1.7,1.5),(3.,2.2),(6.5,1.1),(9,1.6)]
def trail(x,y):
    best=9.
    for (a,b),(c,d) in zip(TRAIL,TRAIL[1:]):
        t=min(1.,max(0.,((x-a)*(c-a)+(y-b)*(d-b))/((c-a)**2+(d-b)**2)))
        best=min(best,hypot(x-a-t*(c-a),y-b-t*(d-b)))
    return best
def soil(x,y):
    c=mix(mix('b48b69','c9a27d',.5+.9*cloud(x,y,.7)),'a5795a',ease(.0,.5,cloud(x,y,1.6,2)))
    c=mix(c,'d8b48c',.85*(1-ease(.5,2.2,trail(x,y)+.5*cloud(x,y,1.2,3))))
    green=ease(.02,.2,cloud(x,y,.55,5)+.35*cloud(x,y,1.9,6)+.05*max(0,hypot(x,y)-3.2)-.1)*ease(.9,1.9,trail(x,y))
    c=mix(c,pick(['8d9354','969a5a','838b50']),.8*green)
    k=abs(x-gully(y))
    c=mix(c,'7c5b4d',.75*(1-ease(.5,1.15,k)))
    c=mix(c,'86625c',.5*ease(3.2,7.5,hypot(x,y*1.25)))
    return mix(c,'6c7a52',.8*ease(4.6,5.6,y))
def dab(x,y,w,h,c,rot=0.,n=8,jitter=.3,up=.005):
    """A brush mark that follows the lie of the land."""
    a=[]
    for i in range(n):
        k=R(1-jitter,1+jitter); u=w*k*cos(tau*i/n); v=h*k*sin(tau*i/n)
        X=x+u*cos(rot)-v*sin(rot); Y=y+v*cos(rot)+u*sin(rot)
        a.append((X,Y,lay(X,Y)+up))
    poly(a,c)
group('GroundClearing')
xs=[-14+i*.8 for i in range(9)]+[-7.2+i*.2 for i in range(80)]+[8.8+i*.8 for i in range(8)]
ys=[-11+i*.8 for i in range(6)]+[-6.4+i*.2 for i in range(71)]+[7.9+i*.8 for i in range(6)]
mesh([(x,y,lay(x,y)) for y in ys for x in xs],
     [(j*len(xs)+i,j*len(xs)+i+1,(j+1)*len(xs)+i+1,(j+1)*len(xs)+i) for j in range(len(ys)-1) for i in range(len(xs)-1)],
     [soil(x,y) for y in ys for x in xs],True)
for _ in range(330):
    x=R(-8,8); y=R(-6,5)
    dab(x,y,R(.03,.22),R(.01,.03),tint(pick(EARTH),pick([.82,.9,1.1])),R(-.6,.4))
for _ in range(60):
    x=R(-7.5,8); y=R(-6,4.8)
    if trail(x,y)<1.3 or abs(x-gully(y))<1: continue
    for i in range(11): dab(x+R(-.45,.45),y+R(-.32,.32),R(.04,.16),R(.02,.07),pick(['8f9353','99a05a','8a9450','a9a963','7f8a50']),R(-.6,.4),9,.25,.006+i*.0008)

col('02   Beyond the trees   /   rooftops')
group('Haze',(8.4,20.3,0),(0,0,-.3927))
rect((0,0,-18),(60,.2,42),'fff0cf')
LIT=[]
def pane(x,y,z,w,h,c): panel([(x-w/2,z-h/2),(x+w/2,z-h/2),(x+w/2,z+h/2),(x-w/2,z+h/2)],y,c)
def rowhouse(x,y,w,top,c,depth=2.4,lit=(),floors=2,tar='f3d9bd'):
    """Flat-roofed brick with its face at y. Lit windows are (column, floor) from the top left."""
    stone=mix(c,'fbe3c6',.6)
    rect((x,y+depth/2,top-3.6),(w,depth,7.2),c)
    rect((x,y+depth/2,top),(w-.2,depth-.2,.03),mix(c,tar,.5))
    for p,q in [((x-w/2+.06,y+depth/2),(.12,depth)),((x+w/2-.06,y+depth/2),(.12,depth)),((x,y+depth-.06),(w,.12)),((x,y+.06),(w,.12))]:
        rect((*p,top+.08),(*q,.2),tint(c,1.05)); rect((*p,top+.2),(q[0]+.05,q[1]+.05,.05),stone)
    rect((x,y-.04,top-.08),(w+.06,.1,.07),stone)
    n=max(2,round(w/.72))
    for i in range(9*floors):
        pane(x+(i*.618%1-.5)*(w-.3),y-.02,top-.18-(i*.381%1)*.95*floors,.17,.06,tint(c,(.88,1.1)[i%2]))
    for j in range(floors):
        for i in range(n):
            u=x+(i+.5-n/2)*w/n; z=top-.5-j*.95
            rect((u,y-.02,z),(.36,.06,.52),stone)
            if (i,j) in lit: LIT.append((u,y,z)); continue
            pane(u,y-.06,z,.27,.43,mix(c,'5d4c6a',.62)); pane(u,y-.07,z,.27,.03,stone)
group('Rooftops')
for x,y,w,top,c,k,lit in [(-6.4,9.4,2.6,-3.,'b07a6c',.38,()),(-3.7,9.7,2.5,-2.6,'a8796f',.38,()),(-1.1,9.4,2.5,-3.2,'c98f76',.38,((1,1),)),
    (4.85,9.1,2.7,-3.45,'c98a70',.45,((1,1),(2,0))),(7.8,9.4,2.9,-2.6,'a8706a',.4,((0,0),(3,1))),
    (2.45,12.3,2.8,-1.35,'b98a86',.6,((0,0),(2,0),(3,1))),(5.3,12.6,2.2,-3.3,'b98a86',.68,())]:
    rowhouse(x,y,w,top,far(c,k),lit=lit)
rowhouse(2.15,9.3,2.3,-1.2,far('b0604c',.22),1.3,((0,0),(2,0),(1,1)),3,'7d6878')
for x,y,z,h in ((2.72,10.1,-1.2,.62),(6.9,10.,-2.6,.6)):
    rect((x,y,z+h/2),(.36,.32,h),far('a85a48',.3)); rect((x,y,z+h),(.46,.42,.09),far('e0b795',.3))
    for u in (-.09,.09): drum((x+u,y,z+h+.12),.06,.18,far('b0604c',.3),8)
rect((1.72,9.95,-1.12),(.5,.4,.12),far('8fa3a6',.3),(.22,0,0)); drum((2.2,10.2,-1.05),.07,.3,far('7b7580',.3),10); drum((2.2,10.2,-.9),.12,.06,far('8d8792',.3),10)
TX,TY,TZ=3.95,10.,-3.5
wood,iron=far('8f4f3e',.2),far('5d4c5c',.3)
for u in (-.34,.34):
    for v in (-.34,.34): line((TX+u,TY+v,TZ),(TX+u*.9,TY+v*.9,TZ+.7),.05,iron)
drum((TX,TY,TZ+.74),.52,.09,iron,18)
drum((TX,TY,TZ+1.2),.46,.86,wood,18,r2=.43)
for z in (.95,1.2,1.45): loop(TX,TY,TZ+z,.45,.018,iron,18)
spin((TX,TY,TZ+1.62),[(0,.56,.56),(.38,.03,.03)],far('5f7683',.25),18,soft=False)
line((7.6,10.2,-2.6),(7.6,10.2,-1.5),.03,iron); line((7.2,10.2,-1.6),(8.,10.2,-1.55),.022,iron); line((7.32,10.2,-1.78),(7.88,10.2,-1.74),.022,iron)
group('RooftopGlow')
for x,y,z in LIT:
    pane(x,y-.06,z,.27,.43,'f3b768'); pane(x,y-.07,z,.27,.03,'c98f62'); pane(x,y-.07,z,.025,.43,'c98f62')

def flat(name,k): group(name,(.383*k,.924*k,0),(0,0,-.3927))
def clump(x,z,w,h,y,c):
    q=pick([7,8,9]); s=R(0,tau)
    panel([(x+w*cos(a)*(.86+.17*abs(sin(a*q/2+s))),z+h*sin(a)*(.86+.17*abs(sin(a*q/2+s)))) for a in (tau*i/45 for i in range(45))],y,c)
col('03   Tree line   /   painted in layers')
for name,k,a,mist,row in [
    ('LeavesFar',8.6,'93a58c',.45,[(-9,-2),(-6.6,-1.6),(-4.4,-2.2),(-2.6,-1.9),(3.1,-2.6),(4.6,-1.9),(6.4,-2.1),(8.4,-1.5)]),
    ('LeavesMiddle',7.6,'6f8a72',.2,[(-8.4,-.6),(-6.2,-.2),(-4.2,-.9),(-2.4,-1.5),(4.4,-1.2),(5.8,-.5),(7.6,-.2),(9.6,0)])]:
    flat(name,k)
    for x,z in row:
        for i in range(4): clump(x+R(-.7,.7),z+R(-.6,.4)-i*.4,R(.7,1.15),R(.5,.8),-.03*i,far(tint(a,R(.86,1.12)),mist))

def fern(x,y,z,k,n=8,tones=('557048','6b8449','7f9650')):
    for i in range(n):
        a=tau*i/n+R(-.3,.3); l=k*R(.75,1.1); up=k*R(.5,.8); c=pick(tones)
        side=V((-sin(a),cos(a),0))
        p=[V((x+cos(a)*l*t,y+sin(a)*l*t,z+up*(2.5*t-1.9*t*t))) for t in (j/8 for j in range(9))]
        for j in range(8):
            d=p[j+1]-p[j]; w=k*.23*sin(pi*(.2+.75*(1-j/8)))
            for s in (-1,1):
                q=[p[j],p[j]+side*s*w+d*.9,p[j]+side*s*w*.72+d*1.25,p[j]+d*.62]
                mesh(q if s<0 else q[::-1],[(0,1,2,3)],tint(c,.85+.045*j+(.06 if s>0 else 0)))
def mushroom(x,y,z,k,c='b9603f',spots=True):
    spin((x,y,z),[(-.04*k,.09*k,.09*k),(.12*k,.07*k,.07*k),(.3*k,.06*k,.06*k)],'e8cfa4',9)
    spin((x,y,z+.26*k),[(-.02*k,.12*k,.12*k),(-.03*k,.25*k,.25*k),(.04*k,.26*k,.26*k),(.13*k,.19*k,.19*k),(.19*k,.09*k,.09*k),(.2*k,.01*k,.01*k)],c,13)
    if spots:
        for a in (3.6,4.6,5.5): egg((x+.18*k*cos(a),y+.18*k*sin(a),z+.385*k),(.035*k,.035*k,.02*k),PAPER,n=6,m=4)

col('04   The old oak   /   roots and limbs')
OAK=(-1.55,3.3)
LOBES=[(-2.55,.62),(-.8,.62),(-.02,.5),(.9,.4),(1.95,.4),(2.9,.55)]
def lobe(a): return max(k*exp(-(((a-b+pi)%tau-pi)/.3)**2) for b,k in LOBES)
def girth(a,z): return .84+.1*ease(1.9,3.,z)-.1*ease(3.2,4.4,z)+.25*exp(-z/.5)+lobe(a)*(1.1*exp(-z/.42)+.13)+.022*sin(a*13+z*1.7)
def bark(a,z):
    c=mix('684940','9a7560',.25+.75*lobe(a)+.5*cloud(a*3,z*.7,1.,3))
    return mix(c,'7d8650',ease(.05,.35,cloud(a*1.4,z*.9,1.,8)-.25*z+.12))
group('Oak')
N=56; zs=[-.12,.03,.14,.28,.45,.66,.92,1.25,1.7,2.2,2.7,3.2,3.7,4.3]
mesh([(OAK[0]+girth(a,z)*cos(a),OAK[1]+girth(a,z)*sin(a),z) for z in zs for a in (tau*i/N for i in range(N))],
     [(j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i) for j in range(len(zs)-1) for i in range(N)],
     [bark(tau*i/N,z) for z in zs for i in range(N)],True)
for i in range(46):
    a=R(-pi,.4); s=R(.05,3.2); e=s+R(.35,1.1); w=R(-.12,.12)
    tube([(OAK[0]+(girth(b,z)-.014)*cos(b),OAK[1]+(girth(b,z)-.014)*sin(b),z) for z,b in ((s,a),(s*.6+e*.4,a+w),(e,a+w*.4))],[.004,R(.02,.042),.004],pick(['694b49','72534b','94705a','8a6655']),6,4)
def limb(pts,r): trunk([(OAK[0]+x,OAK[1]+y,z) for x,y,z in pts],r,'7d5b4c')
limb([(-.2,0,3.3),(-.9,.1,4.3),(-2.,.3,5.1),(-3.2,.4,6.4)],[.66,.46,.36,.2])
limb([(.2,.1,3.6),(.3,.5,5.),(.1,.9,7.)],[.7,.5,.3])
limb([(.35,-.15,2.75),(1.,-.3,3.1),(1.9,-.3,3.45),(3.,-.2,4.),(4.3,.1,4.9)],[.5,.34,.27,.2,.1])
limb([(1.8,-.3,3.4),(2.2,-.5,3.9),(2.4,-.6,4.6)],[.16,.12,.06])
for a,k in LOBES:
    b=a+R(-.25,.25)
    tube([(OAK[0]+r*cos(c),OAK[1]+r*sin(c),z) for r,c,z in ((1.05,a,.42),(1.55,a,.17),(2.05,(a+b)/2,.05),(2.55,b,.02),(3.,b+R(-.15,.15),-.06))],[.3,.21,.14,.085,.03],pick(['84624f','7b5a4a','8f6c56']),9,4)

group('KnockOnce',(-1.28,2.27,1.84),(-.04,.06,.12))
rect(O,(1.,.06,.56),'cfa877',b=.03)
for x in (-.42,.42): drum((x,-.035,.2),.022,.02,IRON,8,(pi/2,0,0))
sign('KNOCK',0,-.036,.03,.155,'6b4142',.1); sign('ONCE',0,-.036,-.2,.155,'6b4142',.1)
group('KnockBlock',(-1.25,2.22,1.14),(pi/2,0,.12))
drum((0,0,-.04),.155,.16,'7a5748',16); drum((0,0,.045),.14,.02,'dcae7c',16)
for q in (.1,.055): loop(0,0,.056,q,.007,'b27f55',18)
group('ActKnocker',(-1.,2.12,1.54))
drum((0,0,0),.035,.09,IRON,10,(pi/2,0,0))
line((0,0,.02),(0,0,-.4),.02,'ecc992',7)
drum((0,0,-.4),.075,.21,'c44134',14,(0,pi/2,0))
for s in (-1,1): drum((s*.09,0,-.4),.08,.035,'f0d9ae',14,(0,pi/2,0))
for i,c in enumerate(('e8c08a','b98658','d9a868')):
    group('ActChip%d'%i,(-1.14,2.05,1.16))
    rect(O,(.2-.03*i,.04,.09),c,(.4,.5*i,.6*i),.01)
group('Knot')
x,y=OAK[0]+girth(-2.05,2.4)*cos(-2.05),OAK[1]+girth(-2.05,2.4)*sin(-2.05)
for q,c in ((1.4,'86634f'),(1.,'6b4b48'),(.6,'4a3340')): egg((x,y,2.4),(.13*q,.03+.03/q,.17*q),c,(0,.2,-.48),14,8)

col('05   Listening room   /   Theophilus is in')
home=group('ActHouse',(-3.72,2.6,2.28),empty=True)
WINDOW=(-.78,.72,.3,1.3)
def planks(x0,x1,z0,z1,y,holes=(),h=.23):
    """Mismatched boards laid in rows on a wall facing -Y."""
    z=z0
    while z<z1-.06:
        t=min(h*R(.85,1.2),z1-z); x=x0
        while x<x1-.03:
            e=min(x1,x+R(.55,1.4)); e=x1 if x1-e<.3 else e
            spans=[(x,e)]
            for a,b,l,u in holes:
                if l<z+t/2<u: spans=[s for p,q in spans for s in ((p,min(q,a)),(max(p,b),q)) if s[1]-s[0]>.05]
            c=pick(FADED) if R(0,1)<.2 else pick(BOARDS)
            for p,q in spans:
                rect(((p+q)/2,y+R(-.012,.012),z+t/2),(q-p-.014,.07,t-.014),c,(0,R(-.014,.014),0),.012)
                for u in (p+.05,q-.05): mark_face(u,y-.052,z+t/2,.013,.013,SHADE,6)
                if q-p>.4: panel([(p+.1,z+t*.3),(q-.12,z+t*.26),(q-.2,z+t*.38)],y-.05,tint(c,.8))
            x=e
        z+=t
group('Deck',parent=home)
rect((.05,-.1,-.17),(2.85,1.8,.1),'5f4549')
for i in range(15):
    rect((-1.35+i*.197,-.15+R(-.04,.04),-.06),(.183,1.9+R(-.1,.1),.09),pick(BOARDS),(0,0,R(-.012,.012)),.015)
rect((.05,-1.0,-.19),(2.94,.1,.2),'86604f',b=.02)
rect((.05,.5,-.3),(2.8,.16,.2),'6f5149',b=.02)
beam((-1.2,-.85,-.2),(.75,.45,-1.35),.15,'7a5748',bev=.02)
beam((-1.2,.6,-.2),(.9,.6,-1.5),.15,'6d4d44',bev=.02)
group('Den',parent=home)
rect((-.05,.72,.8),(2.36,.06,1.6),'2b2038')
rect((-.05,-.03,.02),(2.36,1.5,.05),'4a3344')
rect((1.05,-.03,.8),(.06,1.5,1.6),'33263f')
rect((-1.15,-.03,.8),(.06,1.5,1.6),'33263f')
rect((-.62,-.06,.7),(.95,.2,.05),'8c5a43')
for i in range(8):
    h=R(.27,.34); rect((-1.+i*.1,-.06,.3+h/2),(.055,.2,h),pick(COVERS),(0,R(-.06,.06),0))
drum((-.42,-.1,.77),.03,.12,'b9803f',8)
group('DenGlow',parent=home)
rect((-.52,.08,.75),(1.2,.04,1.3),'ffb557')
rect((-.62,.05,.95),(.8,.02,.4),'ffd977')
spin((-.42,-.12,.8),[(0,.15,.15),(.2,.09,.09)],'ffe098',12,soft=False)
for x in (-.77,.71): rect((x,-.62,.8),(.03,.3,.98),'ffb557')
group('Walls',parent=home)
planks(-1.25,1.15,-.02,1.58,-.8,[WINDOW])
l,r,b,t=WINDOW
for x in (l-.03,r+.03): rect((x,-.83,(b+t)/2),(.1,.16,t-b+.16),'e0b07a',(0,R(-.02,.02),0),.02)
rect(((l+r)/2,-.83,t+.04),(r-l+.22,.17,.1),'e0b07a',(0,.014,0),.02)
rect(((l+r)/2,-.86,b-.04),(r-l+.36,.36,.09),'d49a68',(0,-.012,0),.02)
group('SideWall',(-1.22,-.02,0),(0,0,-pi/2),home)
planks(-.78,.8,-.02,1.75,0)
group('Roof',(-.05,-1.2,1.56),(.27,.05,0),home)
for a,b,c,d in ((-1.52,-.55,'93a6a3',0),(-.6,.55,'a9694c',.05),(.5,1.5,'8f9b8e',-.04)):
    rect(((a+b)/2,1.03+d,.02+abs(d)*.4),(b-a,2.1,.035),c,b=.012)
    n=round((b-a)/.155)
    for i in range(n): rect((a+(i+.5)*(b-a)/n,1.03+d,.05+abs(d)*.4),(.085,2.12,.05),tint(c,R(.94,1.12)),b=.018)
    for _ in range(9): mark(R(a+.1,b-.1),R(.05,1.9),.081+abs(d)*.4,R(.03,.1),R(.03,.16),pick(['b56f4e','9a5b45','c58358']),8,0,.3)
rect((0,-.02,-.05),(3.02,.09,.11),'7f5a4b',b=.02)

def shutter(side):
    """Hinged at its outer edge, with a moon cut through to the light."""
    s=1 if side=='L' else -1
    group('ActShutter'+side,(l-.01 if s>0 else r+.01,-.93,.8),(0,0,0),home)
    for i in range(3): rect((s*(.125+.248*i),0,R(-.012,.012)),(.236,.055,.98),pick(['4d8073','47786d','568a7a']),(0,R(-.01,.01),0),.012)
    for z in (-.33,.34): rect((s*.373,-.04,z),(.7,.035,.1),'3c6860',b=.01)
    for z in (-.33,.34): rect((s*.05,-.065,z),(.16,.02,.05),IRON)
    group('ActGlowMoon'+side,parent=bpy.data.objects['ActShutter'+side])
    arc=[(tau-.75-(tau-1.5)*i/18) for i in range(19)]
    mesh([(s*.373+q*cos(a)+b,-.033,.01+q*sin(a)) for a in arc for q,b in ((.17,0),(.13,.055))],[(2*i,2*i+2,2*i+3,2*i+1) for i in range(18)],'ffc866')
shutter('L'); shutter('R')

player=group('Turntable',(-.3,-.52,.36),(.2,0,0),home)
rect((0,0,.05),(.68,.52,.13),'a4583f',b=.02)
rect((0,-.262,.05),(.6,.012,.06),'e0b07a')
drum((0,0,.125),.255,.03,'8d8792',24)
tube([(.27,.17,.13),(.27,.17,.2),(.22,-.02,.19),(.13,-.1,.165)],.015,'e3e4d4',7)
group('ActRecord',(-.03,0,.15),parent=player)
drum(O,.27,.018,'2b2434',30)
for q in (.13,.17,.21,.245): loop(0,0,.01,q,.003,'5a5068',30)
for a in (.5,.5+pi): poly([(.1*cos(a),.1*sin(a),.0125)]+[(.255*cos(a+u),.255*sin(a+u),.0125) for u in (0,.14,.28,.42)],'8a7f99')
drum((0,0,.012),.095,.012,'d4583f',18)
mark(.045,0,.0195,.028,.02,PAPER,8)
group('HornPipe',parent=home)
tube([(.95,-.35,.72),(1.18,-.4,.7),(1.28,-.42,.84),(1.24,-.44,1.)],[.05,.055,.06,.07],'b9803f',10,4)
eyes=group('ActEyes',(.28,-.56,.79),(0,0,-.33),home,True)
for s,side in ((-1,'L'),(1,'R')):
    eye=group('ActEye'+side,(s*.205,0,0),parent=eyes,empty=True)
    group('ActGlowIris'+side,parent=eye)
    egg(O,(.205,.05,.205),'e08a2e',n=26,m=10)
    egg((0,-.02,0),(.172,.045,.172),'ffcf52',n=26,m=10)
    group('ActPupil'+side,(0,-.045,0),parent=eye)
    egg(O,(.108,.035,.116),'241a30',n=18,m=8)
    egg((-.035,-.03,.04),(.032,.012,.034),'fff6dc',n=10,m=5)
group('ActHorn',(1.24,-.44,.96),V((.62,-.6,.46)).to_track_quat('Z','Y').to_euler(),home)
first=len(vs)
spin(O,[(.2,.02,.02),(.35,.055,.055),(.5,.1,.1),(.72,.21,.21),(.88,.345,.345),(.95,.45,.45),(.95,.465,.465),(.88,.37,.37),(.72,.24,.24),(.5,.14,.14),(.25,.085,.085),(-.02,.06,.06)],'d39b4c',22)
for i,c in enumerate(('3a2230','4a2a35','6f3f3c','9a5a40','b9763f','d39b4c')): cs[first+22*i:first+22*i+22]=[linear(c)]*22
loop(0,0,.95,.458,.026,'f0c878',24)
for i in range(11):
    a=tau*i/11
    tube([(q*cos(a),q*sin(a),z) for z,q in ((.5,.145),(.72,.247),(.94,.462))],[.004,.014,.016],'b9803f',5,2)
for i in range(3):
    group('ActNote%d'%i,(1.95,-1.3,1.1),parent=home)
    egg((0,0,0),(.085,.03,.062),PAPER,(0,-.4,0),12,6)
    line((.075,0,.02),(.075,0,.34),.016,PAPER,6)
    panel([(.075,.34),(.075,.22),(.2,.12),(.17,.24)],0,PAPER)
group('OpenLate',(-.58,-1.08,-.46),(0,.035,0),home)
for x in (-.62,.62): line((x,.02,.14),(x*.97,.06,.32),.012,'d8b98a',6)
rect(O,(1.62,.05,.36),'6b4142',b=.03)
rect((0,-.03,0),(1.54,.02,.29),'8f3f3a',b=.01)
sign('OPEN LATE',0,-.045,-.075,.15,PAPER,.1)

col('06   Reading nook   /   Flops was just here')
burrow=group('Burrow',(-1.76,1.99,0),(0,0,-.16),empty=True)
group('BurrowFrame',parent=burrow)
mark_face(0,.03,.52,.55,.55,'2a1f33',28)
for i in range(15):
    a=-.55+(pi+1.1)*i/14
    rect((.6*cos(a),-.02,.52+.6*sin(a)),(.2,.24,.24),pick(['a58d86','b79d8d','938088','c2a693']),(0,-a,0),.05)
rect((0,-.22,.02),(1.05,.42,.1),'a48b80',b=.04)
rect((0,-.55,.02),(.8,.42,.04),'b9704a',(0,0,.06),.012)
for x in (-.26,-.13,0,.13,.26): rect((x,-.55,.043),(.05,.4,.008),'dba56a',(0,0,.06))
group('ActDoor',(-.47,-.1,.52),(0,0,-.62),burrow)
drum((.47,0,0),.47,.07,'b04a3c',28,(pi/2,0,0))
for x in (.18,.37,.57,.76): line((x,-.038,-.37 if .3<x<.7 else -.28),(x,-.038,.37 if .3<x<.7 else .28),.008,'7d3436',4)
for z in (-.2,.2): rect((.42,-.05,z),(.74,.03,.08),IRON,b=.01)
drum((.47,-.04,.03),.13,.03,'7d3436',18,(pi/2,0,0))
egg((.83,-.08,0),(.045,.045,.045),'efb451',n=10,m=6)
group('DoorGlow',parent=bpy.data.objects['ActDoor'])
mark_face(.47,-.058,.03,.1,.1,'ffc866',16)

def book(x,y,z,w,d,h,c,a=0.):
    q=Euler((0,0,a)).to_matrix(); at=lambda u,v,t: tuple(V((x,y,z+t))+q@V((u,v,0)))
    rect(at(0,0,h/2),(w-.03,d-.03,h-.03),'f0d9ae',(0,0,a))
    for t in (.012,h-.012): rect(at(0,0,t),(w,d,.024),c,(0,0,a))
    rect(at(0,-d/2+.012,h/2),(w,.024,h),c,(0,0,a))
    for u in (-.3,.3): rect(at(u*w,-d/2-.002,h/2),(.03,.006,h*.8),'efc677',(0,0,a))
def stack(x,y,n,a,z=0.):
    for i in range(n):
        h=R(.09,.15)
        book(x+R(-.04,.04),y+R(-.03,.03),z,R(.44,.6),R(.34,.42),h,pick(COVERS),a+R(-.28,.28)); z+=h
    return z
def bookcase(name,p,a):
    """A crate on its side, full of books."""
    group(name,p,(0,0,a))
    for z in (.03,.5): rect((0,0,z),(1.02,.4,.06),'c6814c',b=.012)
    for s in (-1,1): rect((s*.48,0,.265),(.06,.4,.42),'a86a3f',b=.012)
    rect((0,.17,.265),(.92,.04,.42),'5f3f42')
    x=-.42
    while x<.36:
        w=R(.055,.11); h=R(.27,.38)
        rect((x+w/2,-.02,.06+h/2),(w-.008,.28,h),pick(COVERS),(0,R(0,.05),0)); x+=w
group('Library')
z=stack(-4.95,1.2,5,.2)
stack(-4.62,1.75,8,-.3); stack(-3.05,1.02,2,.5); stack(-3.35,2.35,6,.1)
for s in (-1,1): rect((-4.95+s*.13,1.18,z+.05),(.28,.36,.03),'f6e2b8',(0,s*-.22,.2),.008); rect((-4.95+s*.13,1.18,z+.025),(.31,.4,.02),'7f9a6b',(0,s*-.22,.2))
for i in range(5): rect((-5.02+.02*i,1.1+.055*i,z+.1),(.14,.01,.004),SHADE,(0,.22,.2))
bookcase('ShelfLow',(-4.05,2.62,0),.05); bookcase('ShelfHigh',(-3.98,2.64,.53),-.03)
group('Cushion',(-3.85,1.4,0),(0,0,.2))
egg((0,0,.13),(.52,.44,.15),'c98a4b',n=22,m=9)
egg((.0,.34,.42),(.46,.15,.36),'7a5d7c',(-.28,0,0),20,9)
for i in range(14):
    a=tau*i/14; egg((.5*cos(a),.42*sin(a),.13),(.035,.035,.035),'e9bd74',n=6,m=4)
rect((.12,-.16,.265),(.2,.17,.012),'b9503f',(0,0,.3)); egg((-.02,.2,.46),(.03,.02,.03),'e9bd74',n=8,m=5)
group('ActTorch',(-3.28,1.55,2.1))
line((0,0,.02),(0,0,-.32),.014,'d8b98a',6)
torch=group('ActTorchBody',(0,0,-.32),(-.62,.32,0),bpy.data.objects['ActTorch'])
drum((0,0,-.15),.075,.34,'b4483a',14); drum((0,0,-.01),.085,.05,'9db3b9',14)
spin((0,0,-.48),[(0,.15,.15),(.05,.15,.15),(.17,.078,.078)],'9db3b9',16,soft=False)
rect((0,-.078,-.13),(.05,.02,.09),PAPER)
group('ActTorchGlow',parent=torch)
spin((0,0,-.515),[(0,.06,.06),(.02,.12,.12),(.04,.135,.135)],'ffd977',16)
group('Hush',(-5.22,1.7,0),(0,0,-.1))
rect((0,.03,.4),(.09,.07,.85),'8f6f62',(0,.05,0),.015)
rect((0,-.02,.74),(.66,.05,.34),'cfa877',(0,-.05,0),.025)
sign('SHH',.0,-.055,.66,.17,'6b4142',.1,-.05)

group('ActLadder',(-2.72,1.52,2.2))
for s in (-1,1): tube([(s*.24,0,0),(s*.25,-.02,-1.),(s*.235,.03,-1.9),(s*.27,-.06,-2.16)],.022,'d8b98a',7,4)
for i in range(7): rect((R(-.02,.02),-.02,-.2-i*.29),(.62,.09,.07),pick(BOARDS),(0,R(-.07,.07),0),.015)

col('07   The crossing   /   log over the gully')
LOG=[(2.6,2.25,.22),(3.6,1.96,.3),(4.7,1.62,.33),(5.7,1.3,.36),(6.75,1.,.34)]
group('Log')
trunk(LOG,[.44,.42,.4,.37,.33],'8a6550')
near=V(LOG[0]); heading=(V(LOG[1])-near).normalized(); turn=heading.to_track_quat('Z','Y').to_matrix()
for q,h,c in ((.45,.03,'6b4b42'),(.4,.045,'dcae7c'),(.31,.055,'c4925f'),(.23,.065,'dcae7c'),(.14,.075,'b27f55'),(.07,.085,'8a5c46')):
    drum(tuple(near-heading*h*.5),q,h,c,20,turn)
tube([(4.4,1.75,.6),(4.5,1.75,.95),(4.75,1.8,1.2)],[.12,.09,.03],'7d5b4c',9,3)
group('Moss')
def along(t):
    i=min(3,int(t)); return V(LOG[i]).lerp(V(LOG[i+1]),t-i),.445-.025*t
side=heading.cross(V((0,0,1))).normalized(); above=side.cross(heading); pts=[]; tones=[]
for i in range(56):
    t=.12+i*.068; p,q=along(t); w=max(.12,.75+1.1*cloud(t,0,1.7,4)); m=.4*cloud(t,3,1.2,2)
    for j in range(8):
        b=m+w*(j/3.5-1); pts.append(p+q*(.96+.12*sin(pi*j/7))*(cos(b)*above+sin(b)*side)); tones.append(pick(['7f8f4a','8b9c4e','74853f','9aa857','6b7c44']))
mesh(pts,[(8*i+j,8*i+j+1,8*i+j+9,8*i+j+8) for i in range(55) for j in range(7)],tones,True)
for t in (.5,1.3,1.42,2.5,3.1): sprig(*(along(t)[0]+V((0,0,.42))),.42)
for x,y,z,k in ((3.15,1.72,.38,.5),(3.42,1.62,.3,.36),(5.3,1.02,.42,.42)): spin((x,y,z),[(-.03,.2*k,.2*k),(0,.5*k,.42*k),(.05,.4*k,.34*k),(.09,.1*k,.1*k)],'d99a5b',12)
group('Brook')
reach=[-6.4+i*.35 for i in range(36)]
for w,c,u in ((.5,'6e5a58',0),(.43,'7f979a',.012),(.2,'a9c0b8',.02)):
    pts=[(gully(y)+s*w*(1+.3*sin(y*3.1+s+u*90)),y,-.95+u-9*ease(0,5.5,y-5.-.3*sin(gully(y)*.8+1))) for y in reach for s in (-1,1)]
    mesh(pts,[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(reach)-1)],c)
for _ in range(46):
    y=R(-5,4.6); mark(gully(y)+R(-.3,.3),y,-.922,R(.012,.026),R(.1,.34),pick(['d5dcc8','ffe3b0','c3d2c6']),7,.1-.153*cos(y*.9+.4),.2)
for y,n,s in ((3.4,3,1),(1.15,3,1),(-.05,5,1),(-1.3,4,1),(-3.2,3,1),(.75,3,-1),(-2.6,2,-1)):
    for i in range(n):
        v=y+.27*(i-n/2)+R(-.06,.06); k=R(.1,.22)
        egg((gully(v)+s*R(.36,.48),v,-.93),(k*1.1,k*1.4,k*.5),pick(['a28d84','8d7a77','b09a8c','7f6d70']),(0,0,R(-.4,.4)),10,6)

group('Banks')
def bank(y,k,up=0.):
    """A point on the far side of the gully, k from the middle of the stream."""
    x=gully(y)+k; return V((x-.03-up*.8,y,lay(x,y)+.045+up*.6))
reach=[-5.8+i*.15 for i in range(70)]
layers=[(.3,'63444f'),(.55,'94604c'),(.77,'c58c5e'),(1.,'dcae7c'),(1.06,None)]
def edge(j,y):
    if j==4: return edge(3,y)+.06
    return layers[j][0]+(.04*sin(y*2.3+j*2.1)+.07*cloud(y,j,1.9,7) if j else 0)
for j in range(4):
    pts=[bank(y,edge(j,y)*(1-s)+edge(j+1,y)*s,.02*j) for y in reach for s in (0,.33,.67,1)]
    mesh(pts,[(4*i+n,4*i+n+1,4*i+n+5,4*i+n+4) for i in range(len(reach)-1) for n in range(3)],layers[j][1])
for i in range(54):
    y=R(-5,4.2); j=pick([0,1,1,2,2]); k=edge(j,y)+R(.05,.15); l=R(.07,.24)
    poly([bank(y+l*cos(a),k+.016*sin(a),.02*j+.012) for a in (tau*n/8 for n in range(8))],tint(layers[j][1],pick([.84,1.14])))
for y,s in ((.45,1.),(-1.45,.8)):
    for path,r in ((((.75,1.75,0),(.5,1.35,.03),(.2,1.04,.09),(-.12,.8,.11),(-.5,.6,.08),(-.95,.4,-.05)),(.1,.12,.12,.1,.07,.02)),(((.02,.9,.08),(.12,.68,.1),(.08,.5,.06),(.16,.36,-.04)),(.07,.06,.045,.015))):
        tube([bank(y+v*s,k,u) for v,k,u in path],[q*s for q in r],'74504a',9,4)

col('08   Checkers   /   his move')
rnd(11)
group('Stump',(2.55,-1.0,0),(0,0,.2))
def ripple(a,z): return .64+.07*sin(a*5+1)*(1+1.6*exp(-z/.12))+.2*exp(-z/.13)
zs=[-.05,.06,.2,.42,.62]; N=40
mesh([(ripple(a,z)*cos(a),ripple(a,z)*sin(a),z) for z in zs for a in (tau*i/N for i in range(N))],[(j*N+i,j*N+(i+1)%N,(j+1)*N+(i+1)%N,(j+1)*N+i) for j in range(4) for i in range(N)],[mix('6d4c40','96705a',.5+.5*sin(tau*i*5/N+1)+R(-.15,.15)) for z in zs for i in range(N)],True)
poly([(ripple(a,.62)*cos(a),ripple(a,.62)*sin(a),.62) for a in (tau*i/N for i in range(N))],'dcae7c')
for q in (.57,.5,.43): loop(0,0,.622,q,.008,'b98658',30)
cut((0,0,.65),(.78,.78,.05),'6b4142',.1,.012)
q=Euler((0,0,.1)).to_matrix()
def square(i,j,z): return tuple(q@V(((i-2.5)*.12,(j-2.5)*.12,z)))
for i in range(6):
    for j in range(6): cut(square(i,j,.678),(.117,.117,.008),'ecc992' if (i+j)%2 else '8f4a40',.1,0)
for i,j,c in [(0,0,1),(2,0,1),(4,0,1),(1,1,1),(3,3,1),(5,5,0),(3,5,0),(1,5,0),(4,4,0),(0,4,0),(2,2,0)]:
    drum(square(i,j,.7),.046,.036,PAPER if c else '3c3044',12)
drum(square(5,1,.7),.046,.036,'c44134',12); drum(square(5,1,.738),.046,.036,'c44134',12)
group('Seats')
drum((1.75,-1.75,.17),.3,.34,'84624f',18,r2=.28); drum((1.75,-1.75,.35),.26,.02,'dcae7c',18); loop(1.75,-1.75,.362,.15,.008,'b98658',20)
spin((3.42,-1.75,0),[(0,.26,.26),(.05,.34,.34),(.09,.3,.3),(.36,.22,.22)],'b9603f',18,soft=False)
egg((3.42,-1.75,.4),(.26,.24,.08),'6a6f95',n=18,m=7)

col('09   Lost and found   /   sleeves, crates, mushrooms')
def sleeves(name,p,a,c):
    group(name,p,(0,0,a))
    for z in (.05,.18,.3):
        for s in (-1,1): rect((0,s*.25,z),(.62,.05,.08),c,b=.012); rect((s*.3,0,z),(.05,.5,.08),tint(c,.88),b=.012)
    for s in (-1,1):
        for t in (-1,1): rect((s*.3,t*.25,.17),(.07,.07,.34),tint(c,.8),b=.012)
    rect((0,0,.03),(.6,.5,.03),SHADE)
    for i in range(8): rect((R(-.02,.02),-.19+i*.053,.31+R(-.01,.02)),(.5,.022,.5),pick(COVERS),(-.16+R(-.03,.03),0,0),.006)
sleeves('Borrowed',(.8,3.8,0),-.25,'c37b47')
def cover(name,p,rot,c,style):
    group(name,p,rot)
    rect((0,0,.27),(.54,.03,.54),c,b=.008)
    if style:
        mark_face(.04,-.017,.33,.14,.14,'f0d9ae',22); mark_face(.09,-.0185,.36,.11,.11,c,20)
        panel([(-.27,.0),(.27,.0),(.27,.1),(.05,.17),(-.12,.09),(-.27,.14)],-.018,'42776b')
        for x,z in ((-.17,.42),(-.1,.28),(-.2,.24),(.2,.2)): mark_face(x,-.017,z,.014,.014,'f0d9ae',6)
    else:
        for i in range(4): panel([(-.24+.12*i,.04),(-.14+.12*i,.04),(-.1+.12*i,.5),(-.2+.12*i,.5)],-.017,pick([PAPER,'e9b45c','42776b']))
cover('SleeveOne',(.27,2.9,0),(-.35,0,-.2),'4e5a78',1)
cover('SleeveTwo',(1.22,3.45,0),(-.3,.1,-.6),'b9503f',0)
group('Mushrooms')
for x,y,k in ((-.72,2.05,1.),(-.5,1.85,.65),(1.7,3.35,1.2),(1.98,3.15,.8),(1.5,3.1,.55),(-5.35,-.35,.8),(-5.1,-.5,.55),(2.75,2.95,.8),(3.3,-4.1,.9),(3.55,-4.3,.6),
    (1.5,-4.75,1.6),(1.95,-4.6,1.),(1.2,-4.5,.7),(-5.55,.2,1.),(-5.75,-.05,.6),(-5.6,-2.5,.9),(-5.35,-2.7,.6)):
    mushroom(x,y,lay(x,y),k*.8,pick(['c98a5b','d9a868','b9603f','dcb888']),R(0,1)<.5)

group('GroundGames')
MARBLES=(-.95,-3.2)
for i in range(34):
    a=tau*i/34; dab(MARBLES[0]+.8*cos(a)+R(-.012,.012),MARBLES[1]+.74*sin(a),.085,R(.012,.022),pick(['8f6850','9a7258']),a+pi/2,7,.25,.006)
for i in range(9):
    # Flops hops: two long feet ahead of two small ones
    u=i/8; x=-1.5+3.1*u; y=1.1-3.6*u+1.5*u*u; a=atan2(-3.6+3*u,3.1)
    if hypot(x,y)<1.15: continue
    for f,s,w in ((.13,.075,.085),(.13,-.075,.085),(-.09,.035,.04),(-.17,-.03,.04)):
        dab(x+f*cos(a)-s*sin(a),y+f*sin(a)+s*cos(a),w,w*.48,'a27a5e',a,8,.1,.007)
group('Marbles')
for x,y,c in ((-.12,.1,'42776b'),(.08,-.05,'c44134'),(-.02,.22,'d9a24c'),(.2,.14,'6a6f95'),(.55,-.2,'e9e0cc'),(-.95,.35,'5d8a96')):
    egg((MARBLES[0]+x,MARBLES[1]+y,.06),(.06,.06,.06),c,n=12,m=8); egg((MARBLES[0]+x-.02,MARBLES[1]+y-.03,.1),(.015,.015,.012),'fff6dc',n=6,m=4)
group('Kite',(5.15,3.8,1.05),(-.35,.45,-.35))
for a,b,c in (((-.42,.1),(0,.55),'c44134'),((0,.55),(.42,.1),'ecc992'),((.42,.1),(0,-.62),'c44134'),((0,-.62),(-.42,.1),'ecc992')): panel([(0,.1),b,a],0,c)
line((-.42,-.01,.1),(.42,-.01,.1),.014,'6b4142',5); line((0,-.01,-.62),(0,-.01,.55),.014,'6b4142',5)
tube([(0,0,-.62),(.12,-.05,-.8),(-.02,-.1,-1.),(.16,-.1,-1.2)],.012,'d8b98a',5,3)
for x,z in ((.1,-.79),(0,-1.),(.14,-1.16)): panel([(x-.1,z+.06),(x+.1,z-.06),(x+.1,z+.06),(x-.1,z-.06)],-.1,'5d8a96')
group('Signpost',(6.75,2.05,.18),(0,.04,-.25))
rect((0,.04,.5),(.1,.08,1.1),'8f6f62',b=.015)
panel([(-.48,.62),(.4,.62),(.6,.79),(.4,.96),(-.48,.96)],-.03,'cfa877')
rect((-.04,.0,.79),(.88,.05,.34),'cfa877',b=.02)
sign('YARDS',-.06,-.045,.71,.165,'6b4142',.1)

col('10   Greens   /   thickets, ferns and crowns')
group('Trunks')
for x,y,r,c in [(-6.3,3.6,.34,'6d5a58'),(-5.2,5.1,.26,'7b6a66'),(3.,3.75,.3,'7a5c50'),(5.1,5.3,.2,'8d7a70'),(6.2,4.4,.36,'75605a'),(8.1,2.,.44,'6d5654'),(-8.6,1.6,.5,'5f4d52'),(-.6,5.4,.22,'83716a')]:
    z=lay(x,y); a=R(-.25,.25)
    trunk([(x,y,z-.2),(x+R(-.08,.08),y,z+1.3),(x+a*.5,y,z+3.4),(x+a,y+.2,7.5)],[r*1.5,r,r*.86,r*.6],c)
def shrub(x,y,z,s,n,tones=WOODGREENS):
    """Big loose leaves over a dark heart."""
    for _ in range(3): egg((x+R(-.3,.3)*s,y+R(-.2,.2)*s,z+R(.25,.5)*s),(R(.4,.55)*s,R(.35,.5)*s,R(.35,.5)*s),pick(['3f5648','4a6049']),n=9,m=6)
    for _ in range(n):
        a=R(0,tau); e=R(-.35,1.3); v=V((cos(a)*cos(e),sin(a)*cos(e),sin(e)))
        p=V((x,y,z+.4*s))+v*s*R(.35,.6)
        leaf(p,p+(v+V((R(-.5,.5),R(-.5,.5),R(-.7,.1))))*R(.3,.5)*s,R(.1,.17)*s,pick(tones))
group('LeavesThicket')
for x,y,s in [(-7.6,1.1,1.1),(-4.7,4.6,1.2),(3.7,4.9,.8),(5.6,4.7,1.),(6.9,3.9,1.1),(7.7,2.9,1.1),(8.3,.4,1.)]:
    shrub(x,y,lay(x,y)-.1,s,int(56*s))
group('LeavesFerns')
for x,y,k in [(-.1,4.1,.7),(1.3,4.3,.8),(2.05,3.9,.75),(2.45,3.1,.6),(-5.5,2.6,.9),(-6.2,1.9,.8),(3.45,3.1,.6),(5.9,2.5,.8),(6.9,.2,.8),(3.55,-2.4,.6),(5.95,-1.6,.7),(-6.1,-1.2,.8),(-4.6,-3.35,.7),(-6.4,-4.,1.),(4.2,-5.,.9),(5.7,.3,.5),(-2.4,-4.7,.7),(6.3,-.8,.6)]:
    fern(x,y,lay(x,y),k)
def crownlet(name,p,s,n,tones=WOODGREENS):
    group(name,p)
    for _ in range(n): shrub(R(-1,1)*s,R(-.4,.4)*s,R(-.35,.3)*s,s*R(.55,.8),27,tones)
group('ActLeavesSide',(-6.1,3.2,0))
shrub(.5,.5,-.1,1.15,62); shrub(-.7,-.4,-.1,1.2,62); shrub(.55,-.75,-.1,.62,34)
crownlet('ActLeavesWest',(-4.6,3.8,5.),1.2,5)
crownlet('ActLeavesMid',(-1.8,3.3,5.4),1.3,5)
crownlet('ActLeavesEast',(.55,3.,3.75),.95,5)
for i in range(8):
    group('ActLeaf%d'%i,(-4.6+.62*i,1.2+.25*(i%3),4.6))
    leaf((-.21,0,0),(.21,0,0),.11,['cb6536','dd8a39','9fa256','edb544'][i%4])
group('ActAcorn',(-2.95,2.6,5.9))
egg(O,(.14,.14,.18),'e3b054',n=14,m=8); egg((0,0,.1),(.17,.17,.105),'5f4245',n=14,m=6); line((0,0,.19),(.03,0,.29),.026,'5f4245',6)

col('11   Fireflies in jars   /   strung from the oak')
def jar(name,p,k,hung=True):
    group(name,p)
    if hung: line((0,0,0),(0,0,-.14),.01,'5d5560',5)
    else: tube([(-.09,0,-.19),(-.075,0,-.08),(0,0,-.04),(.075,0,-.08),(.09,0,-.19)],.01,'5d5560',5,2)
    drum((0,0,-.17),.085,.06,'b56f4e' if k%2 else '9db3b9',14)
    spin((0,0,-.46),[(0,.09,.09),(.02,.115,.115),(.2,.12,.12),(.26,.08,.08)],['ffc866','ffd977','ffb557'][k%3],14)
    loop(0,0,-.44,.115,.012,'d2a374',14)
def swag(a,b,sag,n,first):
    a=V(a); b=V(b)
    at=lambda t: a.lerp(b,t)-V((0,0,4*sag*t*(1-t)))
    group('Line%d'%first)
    tube([at(i/14) for i in range(15)],.015,D,6)
    for i in range(n):
        jar('ActGlowJar%d'%(first+i),at((i+.7)/(n+.4)),first+i)
swag((-.75,2.75,3.),(2.95,3.6,2.6),.42,5,0)
jar('GlowStump',(3.03,-.72,1.09),1,False)
jar('GlowLog',(6.3,1.14,1.16),2,False)

col('12   Where the streets begin')
group('Fence',(5.75,3.35,.2),(0,0,-.2))
chainlink(0,5.2,h=2.1)
group('StreetLamp')
line((5.2,7.2,-6),(5.2,7.2,-.8),.05,far('4f5560',.25))
for z in (-1.15,-1.95): drum((5.2,7.2,z),.085,.08,far('6d7078',.25),10)
spin((5.2,7.2,-.8),[(0,.09,.09),(.05,.2,.2),(.36,.24,.24),(.4,.3,.3),(.55,.08,.08),(.62,.03,.03)],far('4f5560',.2),10,soft=False)
group('StreetLampGlow')
spin((5.2,7.2,-.75),[(0,.19,.19),(.3,.245,.245)],'ffd977',10,soft=False)

col('13   Close to us   /   the edges of the frame')
rnd(4)
group('Birch',(-7.75,-2.25,0))
tube([(0,0,-.1),(.02,0,.3),(-.03,0,2.),(.05,.02,4.5),(-.05,.1,9.4)],[.42,.3,.25,.22,.17],'d9c8b0',16,5)
for _ in range(34):
    z=R(.3,7.); a=R(-2.6,.2); w=R(.1,.4); q=.262-.012*z
    tube([(q*cos(a+u)-.02,q*sin(a+u),z+R(-.01,.01)) for u in (-w,0,w)],[.003,R(.012,.03),.003],pick(['6b5560','4f4152','8d7a78']),5,3)
for z,a,c in ((1.45,.1,'d9a24c'),(2.05,-.08,'ead2a0')):
    rect((-.05,-.29,z),(.42,.03,.52),c,(0,a,-.16),.012)
    egg((-.05,-.31,z+.07),(.12,.012,.1),SHADE,(0,a,0),12,5)
    for j in range(2): rect((-.05,-.31,z-.1-.07*j),(.28,.012,.03),SHADE,(0,a,-.16))
group('LeavesBirch')
canopy(-7.8,-2.2,9.2,.75)
for i,p in enumerate([(-8.3,-2.2,3.1,.9),(-8.5,-.3,3.,1.),(-7.1,-4.6,.9,1.),(3.6,-6.9,1.6,1.1),(5.3,-5.8,2.3,1.1),(6.7,-4.8,2.6,1.4),(8.,.6,2.3,.9)]):
    group('LeavesFrame%d'%i)
    canopy(*p)
group('Stones')
for x,y,a,b,c,k in ((-5.55,-3.55,.55,.42,.36,'9a8a88'),(-4.95,-3.95,.36,.3,.22,'8c7d82'),(-6.2,-3.2,.42,.4,.3,'a89790'),(2.6,-5.35,.4,.3,.2,'9a8a88')):
    egg((x,y,.08),(a,b,c),k,(0,0,R(-.4,.4)),14,8); egg((x-.05,y+.06,.08+c*.5),(a*.72,b*.72,c*.56),pick(['7f8f4a','8b9c4e']),(.1,0,.3),12,7)
group('Weeds')
for x,y,k in [(-5.7,-3.2,.6),(-3.5,-3.3,.5),(1.95,-1.7,.6),(3.2,-1.5,.5),(-.75,1.6,.5),(2.3,1.35,.6),(3.1,.9,.5),(.9,3.3,.6),(2.9,.1,.45),(-2.4,1.3,.45)]:
    sprig(x,y,lay(x,y),k)
litter(120,-7,3.4,-5.6,4.,.012)
