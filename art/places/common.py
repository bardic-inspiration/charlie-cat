"""Brushes the places share. Loaded by places.py after build_alley.py, in the same namespace.

One unit is about half of Charlie's sitting height. A door is 2.9 tall, a fence 2.6,
a trash can 1.2. Charlie sits near the origin at z=0 and looks toward -Y, where the
camera is. Every brush paints into the current group().
"""
CONCRETE=['bf9d87','c3a38f','bd9a88','b89888','bf9d8a','c6a18c','c1a08f','b49789']
BRICK=['bf7056','bf6d52','c4795c','c27155','b2604d','ce805b','d58661','b56551','bd7158','b76957']
TIMBER=['995755','b46850','9d6656','895154','a86a52']
DIRT=['a98468','b08d70','a07b63','b7947a','a5806b']
FOLIAGE=['516544','344e48','516742','708544','91a449','abb142']
RUST=['9a5b45','b56f4e','7f4a42','c58358']

def mix(a,b,k):
    """A color between two, from a at 0 to b at 1."""
    k=max(0.,min(1.,k))
    return ''.join('%02x'%round(int(a[i:i+2],16)*(1-k)+int(b[i:i+2],16)*k) for i in (0,2,4))

# Single-stroke capitals and digits on a .66 by 1 body.
STROKES={
 'A':[[(0,0),(.32,1),(.67,0)],[(.13,.42),(.52,.42)]],
 'B':[[(0,0),(0,1),(.48,1),(.63,.83),(.59,.62),(.42,.52),(0,.52)],[(.42,.52),(.65,.39),(.65,.14),(.5,0),(0,0)]],
 'C':[[(.64,.87),(.51,1),(.21,.96),(.04,.61),(.1,.14),(.25,0),(.51,.03),(.69,.21)]],
 'D':[[(0,0),(0,1),(.4,1),(.64,.74),(.64,.26),(.4,0),(0,0)]],
 'E':[[(.63,1),(0,1),(0,0),(.64,0)],[(0,.54),(.48,.54)]],
 'F':[[(0,0),(0,1),(.67,1)],[(0,.54),(.52,.54)]],
 'G':[[(.64,.84),(.5,1),(.2,1),(.02,.74),(.02,.24),(.2,0),(.5,0),(.65,.2),(.65,.46),(.38,.46)]],
 'H':[[(0,0),(0,1)],[(.65,0),(.65,1)],[(0,.52),(.65,.52)]],
 'I':[[(.33,0),(.33,1)]],
 'J':[[(.52,1),(.52,.2),(.36,0),(.14,.03),(.02,.2)]],
 'K':[[(0,0),(0,1)],[(.62,1),(0,.42)],[(.2,.6),(.66,0)]],
 'L':[[(0,1),(0,0),(.62,0)]],
 'M':[[(0,0),(0,1),(.33,.43),(.66,1),(.66,0)]],
 'N':[[(0,0),(0,1),(.66,0),(.66,1)]],
 'O':[[(.15,0),(0,.17),(0,.83),(.15,1),(.5,1),(.65,.83),(.65,.17),(.5,0),(.15,0)]],
 'P':[[(0,0),(0,1),(.48,1),(.64,.83),(.64,.6),(.47,.48),(0,.48)]],
 'Q':[[(.15,0),(0,.17),(0,.83),(.15,1),(.5,1),(.65,.83),(.65,.17),(.5,0),(.15,0)],[(.42,.24),(.7,-.08)]],
 'R':[[(0,0),(0,1),(.48,1),(.64,.83),(.64,.6),(.47,.48),(0,.48)],[(.31,.48),(.67,0)]],
 'S':[[(.64,.88),(.47,1),(.14,1),(0,.8),(.12,.61),(.53,.43),(.64,.22),(.5,0),(.15,0),(0,.12)]],
 'T':[[(0,1),(.67,1)],[(.34,1),(.34,0)]],
 'U':[[(0,1),(0,.15),(.15,0),(.5,0),(.66,.15),(.66,1)]],
 'V':[[(0,1),(.33,0),(.66,1)]],
 'W':[[(0,1),(.15,0),(.33,.6),(.51,0),(.66,1)]],
 'X':[[(0,0),(.66,1)],[(0,1),(.66,0)]],
 'Y':[[(0,1),(.33,.49),(.66,1)],[(.33,.49),(.33,0)]],
 'Z':[[(0,1),(.68,1),(0,0),(.68,0)]],
 '0':[[(.15,0),(0,.17),(0,.83),(.15,1),(.5,1),(.65,.83),(.65,.17),(.5,0),(.15,0)]],
 '1':[[(.12,.8),(.36,1),(.36,0)]],
 '2':[[(.02,.8),(.16,1),(.5,1),(.64,.8),(.6,.58),(0,0),(.66,0)]],
 '3':[[(.02,.9),(.2,1),(.5,1),(.62,.8),(.5,.55),(.26,.53)],[(.5,.55),(.65,.34),(.6,.1),(.42,0),(.15,0),(0,.12)]],
 '4':[[(.48,0),(.48,1),(0,.34),(.66,.34)]],
 '5':[[(.6,1),(.08,1),(.04,.55),(.42,.6),(.64,.4),(.6,.12),(.42,0),(.15,0),(0,.12)]],
 '6':[[(.56,.96),(.24,.88),(.03,.5),(.04,.16),(.2,0),(.5,0),(.65,.18),(.6,.44),(.4,.54),(.06,.4)]],
 '7':[[(0,1),(.66,1),(.24,0)]],
 '8':[[(.33,.54),(.08,.7),(.1,.92),(.33,1),(.56,.92),(.58,.7),(.33,.54),(.04,.34),(.06,.08),(.33,0),(.6,.08),(.62,.34),(.33,.54)]],
 '9':[[(.6,.56),(.3,.44),(.04,.6),(.04,.86),(.2,1),(.48,1),(.63,.84),(.6,.4),(.4,0)]],
 '&':[[(.68,.02),(.14,.72),(.2,.96),(.42,.96),(.46,.76),(.04,.36),(.06,.08),(.28,0),(.66,.42)]],
 "'":[[(.33,1),(.3,.76)]], '-':[[(.1,.5),(.56,.5)]], '.':[[(.3,0),(.36,.05)]], '!':[[(.33,1),(.33,.3)],[(.33,.05),(.33,0)]],
}
def sign(text,x,y,z,h,c,w=.085,tilt=0,gap=.946):
    """Hand-lettered capitals centered on x, facing -Y. z is the baseline and h the height."""
    for j,a in enumerate(text):
        if a==' ': continue
        pos=(j-(len(text)-1)*.5)*gap-.333
        for path in STROKES[a]:
            ink([(x+(pos+u)*h,z+v*h-tilt*(pos+u)*h) for u,v in path],y,h*w,c,1)

def ground(x0,x1,y0,y1,tones,tile=(2.4,2.1),bed='806060',top=0.,seed=None):
    """Uneven slabs over a darker bed, with flecks. Put it in a group named Ground..."""
    rect(((x0+x1)/2,(y0+y1)/2,top-.25),(x1-x0,y1-y0,.3),bed)
    nx=max(1,round((x1-x0)/tile[0])); ny=max(1,round((y1-y0)/tile[1]))
    w=(x1-x0)/nx; d=(y1-y0)/ny
    for j in range(ny):
        for i in range(nx):
            x=x0+(i+.5)*w; y=y0+(j+.5)*d
            cut((x,y,top-.102),(w-R(.02,.04),d-R(.02,.04),.2),pick(tones),R(-.004,.004),.03)
            for _ in range(5):
                mark(x+R(-.44,.44)*w,y+R(-.44,.44)*d,top+.0004,R(.024,.17),R(.009,.025),tint(pick(tones),pick([.84,.9,1.12])),7,R(-.6,.5),.34)

def crack(x,y,s,c='876159',z=0.):
    k=R(-.5,.5)
    tube([(x,y,z+.0004),(x+k*.28,y+s*.21,z+.0006),(x+k*.66,y+s*.22,z+.0004),(x+k*.63,y+s*.35,z+.0006),(x+k,y+s*.62,z+.0006)],[.009,.015,.009,.011,.002],c,5)

def brick_wall(x0,x1,z0,z1,y=0.,tones=BRICK,depth=.6,holes=(),size=(.74,.32)):
    """Running bond facing -Y with its face at y. Holes are (x0,x1,z0,z1) left without bricks."""
    rect(((x0+x1)/2,y+.05+depth/2,(z0+z1)/2),(x1-x0,depth,z1-z0),tint(tones[0],.84))
    w,h=size
    for j in range(round((z1-z0)/h)):
        z=z0+(j+.5)*h
        x=x0-(w*.5 if j%2 else 0)
        while x<x1-.02:
            a=max(x,x0); b=min(x+w,x1); x+=w
            if b-a<.08: continue
            m=(a+b)/2
            if any(l<m<r and s<z<t for l,r,s,t in holes): continue
            c=pick(tones)
            rect((m,y+R(-.01,.009),z),(b-a-.022+R(-.01,.006),.1,h-.023+R(-.012,.01)),c,(0,R(-.012,.012),0),.018)
            if R(0,1)<.2:
                panel([(m-.11,z+.09),(m-.09,z+.06),(m+.05,z+.065),(m+.12,z+.1)],y-.052,tint(c,1.17))

def board_fence(x0,x1,y=0.,h=2.6,tones=TIMBER,w=.24,gaps=(),z=0.):
    """Upright boards facing -Y. Gaps are (x0,x1) with the boards missing."""
    x=x0+w/2
    while x<x1:
        if not any(a<x<b for a,b in gaps):
            c=pick(tones); t=h+R(-.09,.08)
            rect((x,y,z+t/2),(w-.022,.07,t),c,(0,R(-.018,.018),0),.018)
            if R(0,1)<.35: mark_face(x+R(-.05,.05),y-.037,z+R(.3,.9)*t,.03,.045,tint(c,.72))
        x+=w
    for f in (.2,.78): rect(((x0+x1)/2,y+.07,z+h*f),(x1-x0,.07,.13),tint(tones[0],.74),b=.012)

def mark_face(x,y,z,w,h,c,n=10):
    """A flat dab on a wall that faces -Y."""
    panel([(x+w*cos(tau*i/n),z+h*sin(tau*i/n)) for i in range(n)],y,c)

def chainlink(x0,x1,y=0.,h=2.2,z=0.,barbed=False,step=.26):
    """Cyclone fence facing -Y, with posts about every 2.6 and optional barbed wire."""
    for t in (.1,h): line((x0-.06,y,z+t),(x1+.06,y,z+t),.04,'776064')
    n=max(1,round((x1-x0)/2.6))
    for i in range(n+1):
        x=x0+(x1-x0)*i/n
        drum((x,y,z+(h+.14)/2),.07,h+.14,'68616b',10)
        egg((x,y,z+h+.17),(.085,.085,.055),'d2a374',n=8,m=5)
        if barbed: beam((x,y,z+h+.1),(x,y-.3,z+h+.52),.05,'68616b')
    run=h*.8
    i=-int(run/step)-1
    while x0+i*step<x1:
        a=x0+i*step
        for s in (-1,1):
            l=max(x0,a); r=min(x1,a+run)
            if l<r:
                f=lambda u:z+.1+(h-.1)*((u-a)/run if s>0 else 1-(u-a)/run)
                line((l,y+.014*s,f(l)),(r,y+.014*s,f(r)),.0085,'a78b7e',4)
        i+=1
    if barbed:
        for k in range(3):
            q=(k+1)/3; yy=y-.3*q; zz=z+h+.1+.42*q
            tube([(x0+(x1-x0)*t/8,yy,zz-(.03 if t%2 else 0)) for t in range(9)],.013,'5d5560',5)
            for t in range(int((x1-x0)/.42)):
                x=x0+.2+t*.42
                line((x-.045,yy,zz-.06),(x+.045,yy,zz+.045),.009,'5d5560',4)

def tire(p,rot=O,r=.46,w=.26,hub=False):
    """Lying flat at rot=O with its middle at p. Rotate by pi/2 about X to stand it up facing -Y."""
    M=Euler(rot).to_matrix()
    k=w/2
    loft([[M@V((q*cos(a),q*sin(a),z))+V(p) for a in (i*tau/28 for i in range(28))]
        for z,q in [(-k*.7,r*.56),(-k,r*.68),(-k*.9,r*.9),(-k*.5,r),(k*.5,r),(k*.9,r*.9),(k,r*.68),(k*.7,r*.56)]],'3a3344',True)
    for i in range(18):
        a=tau*i/18
        beam(tuple(M@V((r*1.004*cos(a),r*1.004*sin(a),-k*.52))+V(p)),tuple(M@V((r*1.004*cos(a+.12),r*1.004*sin(a+.12),k*.52))+V(p)),.03,'544a5b',.03)
    for z in (-k*1.01,k*1.01):
        tube([M@V((r*.79*cos(tau*i/28),r*.79*sin(tau*i/28),z))+V(p) for i in range(29)],.012,'6a5e6e',5)
    if hub:
        spin(p,[(-k*.6,r*.55,r*.55),(k*.5,r*.55,r*.55),(k*.78,r*.4,r*.4),(k*.9,r*.12,r*.12)],'b9c4c4',20,rot,False)

def pipe(a,b,r,c,wall=.08,n=24,lips=True,dark='2a2237'):
    """Open pipe from a to b, hollow and dark inside at both ends."""
    a=V(a); b=V(b); d=b-a
    M=d.to_track_quat('Z','Y').to_matrix(); L=d.length; q=r-wall
    spin(tuple(a),[(.0,q,q),(.0,r,r),(L,r,r),(L,q,q)],c,n,M,False)
    spin(tuple(a),[(.012,q*.995,q*.995),(L-.012,q*.995,q*.995)],dark,n,M,False)
    if lips:
        for z in (.05,L-.05): spin(tuple(a),[(z-.055,r,r),(z-.055,r*1.09,r*1.09),(z+.055,r*1.09,r*1.09),(z+.055,r,r)],tint(c,1.12),n,M,False)

def oil_drum(p,c='4e7d86',h=1.25,r=.43,rot=O):
    spin(p,[(0,r,r),(h*.3,r,r),(h*.33,r*1.05,r*1.05),(h*.36,r,r),(h*.63,r,r),(h*.66,r*1.05,r*1.05),(h*.69,r,r),(h-.03,r,r),(h,r*1.03,r*1.03),(h,r*.94,r*.94),(h-.04,r*.93,r*.93)],c,26,rot,False)

def cone(p,s=1.,rot=O):
    M=Euler(rot).to_matrix(); at=lambda z:tuple(V(p)+M@V((0,0,z*s)))
    rect(at(.025),(.52*s,.52*s,.05*s),'c8562f',rot,.015)
    for z0,z1,r0,r1,c in [(.05,.27,.19,.145,'dd6b35'),(.27,.44,.145,.11,PAPER),(.44,.74,.11,.045,'dd6b35')]:
        spin(p,[(z0*s,r0*s,r0*s),(z1*s,r1*s,r1*s)],c,16,rot,False)

def cinder(p,rot=O):
    M=Euler(rot).to_matrix()
    rect(p,(.82,.4,.4),'a59a93',rot,.02)
    for s in (-1,1): rect(tuple(V(p)+M@V((s*.2,0,.196))),(.27,.25,.02),'5d5258',rot)

def plank(a,b,w=.34,c=None,t=.07): beam(a,b,w,c or pick(TIMBER),t,.015)

def trunk(pts,r,c='7c4b3f'):
    """Bark along a path. r is one radius or one for each point."""
    tube(pts,r,c,14,4)
    rs=[r]*len(pts) if isinstance(r,(float,int)) else r
    for i in range(9):
        a=tau*i/9+R(-.2,.2)
        tube([(p[0]+q*.97*cos(a),p[1]+q*.97*sin(a),p[2]) for p,q in zip(pts,rs)],[.004]+[.02]*(len(pts)-2)+[.004],tint(c,pick([.76,1.18])),5,3)

def bush(x,y,z,s,leaves=26,tones=None):
    """Rounded core with leaves over it. Put bushes and canopies in a group named Leaves..."""
    for _ in range(3): egg((x+R(-.3,.3)*s,y+R(-.25,.25)*s,z+.42*s),(R(.45,.62)*s,R(.45,.6)*s,R(.4,.52)*s),pick(['3e5751','4d6350','556340']),n=9,m=6)
    for _ in range(leaves):
        a=R(0,tau); e=R(-.1,1.25)
        n=V((cos(a)*cos(e),sin(a)*cos(e),sin(e)))
        p=V((x,y,z+.42*s))+n*s*.52
        leaf(p,p+(n+V((R(-.4,.4),R(-.4,.4),R(-.5,.2))))*.34*s,.12*s,pick(tones or greens))

def canopy(x,y,z,s,sprays=13,tones=None):
    """Overhanging branches with big leaves, for framing the shot."""
    for _ in range(sprays):
        a=R(0,tau); p=V((x,y,z)); q=p+V((cos(a)*s,sin(a)*s,R(-.43,.55)))
        tube([p,(p+q)*.5+V((0,0,.147)),q],[.065,.039,.009],'503946',6)
        for _ in range(9):
            b=R(0,tau); v=p.lerp(q,R(.1,1.045))
            leaf(v,v+V((cos(b)*.663,sin(b)*.663,R(-.39,.25)))*s,R(.118,.221)*s,pick(tones or FOLIAGE))

def litter(n,x0,x1,y0,y1,z=0.,keep=1.6):
    """Fallen leaves, clear of the spot where Charlie sits."""
    for _ in range(n):
        x=R(x0,x1); y=R(y0,y1)
        if x*x+y*y<keep*keep: continue
        a=R(0,tau); d=R(.142,.327)
        leaf((x,y,z+.009),(x+d*cos(a),y+d*sin(a),z+R(.012,.043)),d*.235,pick(['cb6536','dd8a39','af4935','edb544','a78842']))

def puddle(x,y,l,z=0.,tones=('875f5e','8b9696','aec1b9'),turn=-.3):
    for i,(c,f) in enumerate(zip(tones,(1.,.95,.72))):
        mark(x,y,z+.003+i*.002,l*1.29*f,l*.667*f,c,21,turn,.15)
    for _ in range(4): mark(x+R(-.7,.7)*l,y+R(-.33,.33)*l,z+.0095,l*R(.09,.3),.017,'ffdea1',7,turn,.18)
