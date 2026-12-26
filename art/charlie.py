"""Build Charlie: one sculpted skin on one skeleton. Run in factory Blender.

    blender -b --factory-startup --python-exit-code 1 -P art/charlie.py

Writes game/models/Charlie.glb and art/Charlie.blend. The proportions and the
muscles live in anatomy.py. This file meshes them, paints the coat, adds the
face and collar, places the bones and weights the skin.
"""
import sys
from pathlib import Path
kit=Path(__file__).with_name("kit.py")
exec(compile(kit.read_bytes(),str(kit),"exec"))
sys.path.insert(0,str(Path(__file__).parent))
import anatomy, bmesh
from anatomy import HEAD, EAR, EYE, EYE_SIZE, NOSE, FORE, HIND, SPINE, TAIL
from sculpt import Clay, Frame, rot

DRAFT='--draft' in sys.argv
VOXEL=.013 if DRAFT else .0096
TARGET=13000            # vertices kept by the reduction, before long edges are split again
scene.name="Charlie | sculpt and skeleton"

# --- palette. Black fur is indigo in shade and rusty where the sun has been.
fur='2a2839'; deep='191626'; sheen='3d3b54'; rust='41303a'; grey='4b4a62'
skin_ear='4f3543'; skin_ear_in='70485a'; leather='1b1526'

def B(p):
    """Sculpt space (x, forward, height) to Blender."""
    return V((float(p[0]),-float(p[1]),float(p[2])))

def ramp(lo,hi,t):
    u=np.clip((t-lo)/(hi-lo),0.,1.)
    return u*u*(3.-2.*u)

clay=anatomy.build(VOXEL)

def surface(points, rounds=4):
    """Pull points onto the skin along its gradient."""
    p=np.asarray(points,float).copy()
    for _ in range(rounds):
        p-=clay.normals(p)*clay.sample(p)[:,None]
    return p

def front(x,z,lift=0.):
    """First skin met by a ray into the face at head coordinates x, z."""
    y=np.linspace(.62,.05,400)
    pts=HEAD.o+np.stack([np.full_like(y,x),y,np.full_like(y,z)],1)@HEAD.b.T
    d=clay.sample(pts)
    i=int(np.argmax(d<0))
    k=d[i-1]/(d[i-1]-d[i]) if i else 0.
    return np.array((x,y[i-1]+(y[i]-y[i-1])*k+lift,z))

# --- coat --------------------------------------------------------------
col("01   Charlie   /   one skin, one skeleton")
pts,quads=clay.skin()
data=bpy.data.meshes.new('CatCoat')
data.from_pydata([B(p) for p in pts],[],quads.tolist())
coat=bpy.data.objects.new('CatCoat',data)
collection.objects.link(coat)
bpy.context.view_layer.objects.active=coat
coat.select_set(True)

# Spend vertices where silhouettes and expressions are read: face and paws.
dense=coat.vertex_groups.new(name='dense')
P=np.array(pts)
face=ramp(1.02,1.20,P[:,1])*ramp(1.16,1.26,P[:,2])
weight=np.clip(1.-.80*face-.55*(1.-ramp(.14,.24,P[:,2]))-.35*ramp(1.66,1.72,P[:,2])*ramp(.7,.8,P[:,1]),0.,1.)
for q in np.unique(np.round(weight,2)):
    dense.add(np.nonzero(np.round(weight,2)==q)[0].tolist(),float(q),'REPLACE')
for _ in range(2):
    now=len(coat.data.vertices)
    if now<=TARGET*1.02: break
    m=coat.modifiers.new('Reduce','DECIMATE')
    m.ratio=TARGET/now
    m.vertex_group='dense'
    m.vertex_group_factor=.002
    m.use_symmetry=True
    m.symmetry_axis='X'
    bpy.ops.object.modifier_apply(modifier=m.name)
coat.vertex_groups.clear()
m=coat.data
m.validate()

# Reduction leaves long slivers on the flanks and tail, and those crease when
# the spine bends. Split them to an even weave, then relax it over the sculpt.
def weave(p):
    """Wanted edge length at a point."""
    f_,h_=p[:,1],p[:,2]
    fine=np.maximum(ramp(1.02,1.18,f_)*ramp(1.12,1.24,h_),1.-ramp(.12,.22,h_))
    fine=np.maximum(fine,ramp(1.62,1.72,h_)*ramp(.7,.8,f_))
    legs=(1.-ramp(.60,.85,h_))*(f_>-.95)
    return np.minimum(.040-.022*fine,.040-.013*legs)
bm=bmesh.new(); bm.from_mesh(m)
for step in range(4):
    bm.verts.ensure_lookup_table(); bm.edges.ensure_lookup_table()
    P=np.array([v.co for v in bm.verts])*(1,-1,1)
    ends=np.array([(e.verts[0].index,e.verts[1].index) for e in bm.edges])
    size=np.linalg.norm(P[ends[:,0]]-P[ends[:,1]],axis=1)
    long_=np.nonzero(size>1.38*weave((P[ends[:,0]]+P[ends[:,1]])/2))[0]
    if step<3:
        bmesh.ops.subdivide_edges(bm,edges=[bm.edges[k] for k in long_],cuts=1)
        bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3],quad_method='BEAUTY',ngon_method='BEAUTY')
    bmesh.ops.beautify_fill(bm,faces=bm.faces[:],edges=bm.edges[:],method='ANGLE')
    bm.verts.index_update(); bm.verts.ensure_lookup_table()
    P=np.array([v.co for v in bm.verts])*(1,-1,1)
    ends=np.array([(e.verts[0].index,e.verts[1].index) for e in bm.edges])
    deg=np.bincount(ends.ravel(),minlength=len(P))[:,None]
    for _ in range(3):
        n=clay.normals(P)
        mean=np.stack([np.bincount(ends[:,0],P[ends[:,1],k],len(P))+np.bincount(ends[:,1],P[ends[:,0],k],len(P)) for k in range(3)],1)/deg
        step_=mean-P
        P=surface(P+.45*(step_-n*(n*step_).sum(1,keepdims=True)),2)
    for v,q in zip(bm.verts,P*(1,-1,1)): v.co=q
bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
bm.to_mesh(m); bm.free()
m.validate()
P=np.empty((len(m.vertices),3)); m.vertices.foreach_get('co',P.ravel())
P[:,1]*=-1.
N=clay.normals(P,VOXEL*1.9)
ends=np.empty((len(m.edges),2),dtype=int); m.edges.foreach_get('vertices',ends.ravel())
size=np.linalg.norm(P[ends[:,0]]-P[ends[:,1]],axis=1)/weave((P[ends[:,0]]+P[ends[:,1]])/2)
print('Edge length against wanted',*(round(float(q),2) for q in np.percentile(size,(1,10,50,90,99,100))))
print('Coat vertices',len(m.vertices),'triangles',sum(len(p.vertices)-2 for p in m.polygons))

def paint():
    """Fur color with the light and shade of the forms worked in."""
    x,f,h=P.T
    ax=abs(x)
    c=np.tile(np.array(linear(fur)[:3]),(len(P),1))
    def wash(color,a):
        c[:]+=(np.array(linear(color)[:3])-c)*np.clip(a,0,1)[:,None]
    H=(P-HEAD.o)@HEAD.b                # head space
    hx=abs(H[:,0])
    on_head=ramp(.90,1.02,f)*ramp(1.10,1.22,h)
    up=ramp(.05,.95,N[:,2])
    cav=clay.cavity(P,N,VOXEL*3.5)
    wide=clay.cavity(P,N,VOXEL*8.)
    # Sun-bleached rust on the flanks and chest, cool sheen along the back.
    flank=np.exp(-((h-.93)/.20)**2)*(1.-on_head)*ramp(-.95,-.6,f)
    wash(rust,.40*flank*(1.-up))
    wash(sheen,.62*up*(1.-on_head)*ramp(.95,1.25,h))
    wash(sheen,.40*up*on_head)
    # Creases sink, ridges catch: elbow, hock, shoulder blade, thigh, toes.
    wash(deep,2.6*np.maximum(cav,0.)+2.4*np.maximum(wide,0.))
    wash(sheen,1.1*np.maximum(-wide-.16,0.)*(1.-ramp(.3,.8,-N[:,2]))*(1.-flank))
    # Underside and the inside of the legs.
    wash(deep,.62*ramp(.10,.85,-N[:,2])*(1.-on_head))
    # Smoky muzzle and cheeks, the grey bloom in the close-up photograph.
    muzzle=np.exp(-((hx-.075)/.115)**2-((H[:,2]+.125)/.080)**2)*ramp(.25,.36,H[:,1])
    wash(grey,.72*muzzle)
    wash(grey,.40*np.exp(-((hx-.30)/.12)**2-((H[:,2]+.10)/.09)**2)*ramp(.02,.16,H[:,1]))
    # Paws a touch lighter, so four feet can be counted against each other.
    wash(grey,.42*(1.-ramp(.09,.20,h))*ramp(-.2,.5,N[:,2]))
    wash('54404e',.85*ramp(.75,.95,-N[:,2])*(1.-ramp(.010,.03,h)))
    # Rims of the eyes. The iris reads against the darkest value on him.
    d=np.sqrt(((hx-EYE[0])/EYE_SIZE[0])**2+((H[:,2]-EYE[2])/EYE_SIZE[1])**2)
    ahead=(N@HEAD.b)[:,1]
    wash('120e1c',(1.-ramp(1.02,1.15,d))*ramp(.10,.2,H[:,1])*ramp(.30,.62,ahead))
    # Inside of the ear: dusky mauve skin deepening into the canal.
    E=anatomy.EAR_FRAME
    Q=P.copy(); Q[:,0]=ax
    e=(Q-E.o)@E.b
    cup=Clay((0.,.6,1.3),(.62,1.4,2.02),VOXEL)
    anatomy.ear_cup(cup)
    inside=1.-ramp(.004,.020,abs(cup.sample(P)))
    inside*=(f>.6)&(h>1.55)&(e[:,1]>-.03)&(e[:,2]>-.04)
    wash(skin_ear,inside)
    wash(skin_ear_in,inside*ramp(.02,.2,e[:,2])*.85*ramp(.0,.045,.115-abs(e[:,0])))
    wash(deep,inside*(1.-ramp(-.03,.075,e[:,2])))
    # Alpha says how ruffled the edge of a highlight may get: long on the body,
    # clipped on the face and paws.
    ruffle=(1.-.55*on_head)*(1.-.60*ramp(.12,.24,H[:,1])*on_head)*(.35+.65*ramp(.12,.40,h))*(1.-inside)
    return np.concatenate([c,ruffle[:,None]],1)

def flow():
    """Lie of the coat: across the hairs, then along them. Back over the body,
    down the legs, out from the nose on the head."""
    x,f,h=P.T; ax=abs(x)
    leg=1.-ramp(.55,.92,h); leg[f<-.95]=0.
    across=(h-.8*ax)*(1.-leg)+(f+.9*ax)*leg
    along=f*(1.-leg)+h*leg
    H=(P-HEAD.o)@HEAD.b-np.array((0,.42,-.05))
    face=ramp(.84,.96,f)*ramp(1.12,1.24,h)
    r=np.linalg.norm(H,axis=1); turn_=np.arctan2(H[:,2],abs(H[:,0])+1e-3)
    return np.stack([across*(1-face)+turn_*.30*face,along*(1-face)-r*face],1)

a=m.color_attributes.new(name="Paint",type='FLOAT_COLOR',domain='POINT')
a.data.foreach_set('color',paint().astype('f').ravel())
layer=m.uv_layers.new(name='Flow')
corner=np.empty(len(m.loops),dtype=int); m.loops.foreach_get('vertex_index',corner)
layer.data.foreach_set('uv',flow()[corner].astype('f').ravel())
m.materials.append(base)
m.polygons.foreach_set('use_smooth',[True]*len(m.polygons))
m.normals_split_custom_set_from_vertices((N*(1,-1,1)).tolist())
m.update()

# --- eyes --------------------------------------------------------------
def eye(side):
    """A lens fitted just proud of the socket. UV carries the eye shader's
    coordinates, because a skinned vertex has already left model space."""
    name='CatEyeR' if side<0 else 'CatEyeL'
    R=rot(.0,.50,.0)
    nu,nv=36,28
    P3=[];uv=[];faces=[];colors=[]
    for i in range(nu+1):
        u=i*2/nu-1
        arch=max(1e-4,1-u*u)**.5
        for j in range(nv+1):
            v=(j/nv*2-1)*arch
            local=np.array((EYE_SIZE[0]*1.04*u,0.,EYE_SIZE[1]*1.04*v+.002*u))
            q=np.array(EYE)+R@local
            n=R@np.array((0.,1.,0.))
            t=np.linspace(-.06,.14,90)
            ray=HEAD.o+(q+t[:,None]*n)@HEAD.b.T
            solid=np.nonzero(clay.sample(ray)<.0015)[0]
            floor_=t[solid[-1]] if len(solid) else -.06
            lens=-.030+.066*max(0.,1-u*u-v*v)**.62
            y=min(max(floor_+.003,lens),lens+.010)
            w=HEAD.p(q+n*y)
            P3.append(B((side*w[0],w[1],w[2])))
            uv.append((side*u,v))
            colors.append('d9e27e')
            if i and j:
                k=len(P3)-1
                f_=(k-nv-2,k-nv-1,k,k-1)
                faces.append(f_ if side>0 else tuple(reversed(f_)))
    o=group(name)
    mesh(P3,faces,colors,True)
    finish()
    layer=o.data.uv_layers.new(name='Lids')
    for loop_ in o.data.loops:
        a,b=uv[loop_.vertex_index]
        # Halved to stay inside the unit square. The exporter flips V.
        layer.data[loop_.index].uv=(.5+.25*a,.5+.25*b)
    return o

parts={}
for s in (-1,1): parts[eye(s).name]='Head'

# --- nose, mouth, whiskers ------------------------------------------------
def HP(v): return B(HEAD.p(v))
def nose():
    c=Clay((0.,1.22,1.25),(.16,1.60,1.60),.0042)
    c.muscle([(0,NOSE[1]-.030,NOSE[2]+.020,.066,.030),(0,NOSE[1]+.004,NOSE[2]+.006,.060,.030),(0,NOSE[1]+.016,NOSE[2]-.022,.036,.026),(0,NOSE[1]+.004,NOSE[2]-.048,.012,.016)],k=0.,flat=(0,.8,.55),frame=HEAD)
    c.muscle([(.036,NOSE[1]+.010,NOSE[2]-.004,.024),(.052,NOSE[1]-.010,NOSE[2]-.012,.018)],k=.012,frame=HEAD)
    c.muscle([(.026,NOSE[1]+.046,NOSE[2]-.014,.0085),(.042,NOSE[1]+.034,NOSE[2]-.020,.0085),(.060,NOSE[1]+.012,NOSE[2]-.014,.006)],k=.006,frame=HEAD,mode='cut')
    p,q=c.skin()
    n=c.normals(p)
    lit=np.clip(n[:,2]*.6+n[:,1]*.25,0,1)
    dark=ramp(.0,.25,c.cavity(p,n,.012))
    colors=[]
    A,Bc,C=(np.array(linear(k)) for k in (leather,'5b4a62','0d0914'))
    o=group('CatNose')
    mesh([B(v) for v in p],[tuple(f) for f in q.tolist()],leather,True)
    for i in range(len(p)): cs[i]=tuple(A+(Bc-A)*float(lit[i])**1.5*.8+(C-A)*float(dark[i])*.7)
    finish()
    bpy.context.view_layer.objects.active=o
    d=o.modifiers.new('Reduce','DECIMATE'); d.ratio=.22
    with bpy.context.temp_override(object=o,active_object=o): bpy.ops.object.modifier_apply(modifier=d.name)
    return o
parts[nose().name]='Head'

def drawn(points,widths,c,lift=.003,sub=4,n=6):
    """An ink line laid along the skin of the face."""
    path=[]
    for x,z in points: path.append(HP(front(x,z,lift)))
    tube(path,widths,c,n,sub)

group('CatFace')
for s in (-1,1):
    # Lip line: under the nose, around each whisker pad, up at the corner.
    drawn([(s*.001,-.112),(s*.002,-.142),(s*.016,-.176),(s*.062,-.197),(s*.118,-.192),(s*.160,-.168),(s*.188,-.136)],
          [.006,.0085,.0095,.0095,.0085,.007,.0015],leather)
    for x,z in ((.095,-.098),(.140,-.104),(.112,-.128),(.156,-.132),(.128,-.156)):
        p=front(s*x,z,.0005)
        egg(HP(p),(.0065,.0065,.0065),leather,n=7,m=4)
    # Brow whiskers, two each side.
    for x,z,dx,dz in ((.150,.168,.060,.150),(.175,.158,.105,.115)):
        a=front(s*x,z,-.004)
        tube([HP(a),HP(a+np.array((s*dx*.45,.055,dz*.6))),HP(a+np.array((s*dx,.060,dz)))],[.0035,.0032,.0006],'8d8aa3',5,4)
finish()
parts['CatFace']='Head'
for s in (-1,1):
    name='CatWhiskersR' if s<0 else 'CatWhiskersL'
    group(name)
    for i,(x,z,out,drop,fwd) in enumerate([(.140,-.104,.40,.085,.02),(.156,-.132,.43,-.005,.01),(.128,-.156,.36,-.095,.02),(.112,-.128,.30,.035,.06)]):
        a=front(s*x,z,-.006)
        b=a+np.array((s*out*.40,.050+fwd,drop*.35+.030))
        c=a+np.array((s*out*.78,.010+fwd,drop*.80+.022))
        d=a+np.array((s*out,-.060+fwd,drop-.020))
        tube([HP(p) for p in (a,b,c,d)],[.0042,.0042,.0030,.0006],'cfcbd6' if i<3 else '8d8aa3',5,5)
    finish()
    parts[name]='Whisker.R' if s<0 else 'Whisker.L'
# The one peeking fang, on his left.
group('CatFang')
f0=front(.104,-.196,-.004)
tube([HP(f0+(0,.0,.010)),HP(f0+(.003,.007,-.016)),HP(f0+(.005,.004,-.040))],[.014,.010,.0015],'fff4cb',9,4)
finish()
parts['CatFang']='Head'
group('CatTongue')
t0=front(0,-.176,-.045)
spin(O,[(.0,.030,.012),(.030,.040,.014),(.075,.043,.014),(.112,.036,.012),(.135,.018,.008),(.142,.004,.003)],
     shade_rows([],16,['b04a5e','d76b78','ea8089','f2959a','f2959a','f2959a']),16)
finish()
T=bpy.data.objects['CatTongue'].data
for v in T.vertices:
    x,y,z=v.co                       # a scoop that leaves the mouth and curls down
    k=max(0.,z/.142)
    v.co=HP(t0+np.array((x,z*.92,-.02-.045*k*k-y*(1.-1.6*(x/.04)**2*.4))))
T.update()
parts['CatTongue']='Tongue'

# --- collar and moon. Kept from the first pass, refitted to the new neck.
def collar():
    at=np.array((0.,.790,1.215)); lean=rot(-.93)
    F=Frame(at,lean)
    # Follow the actual fur, pressed in slightly, instead of a perfect ring.
    ring=[]
    for i in range(56):
        a=tau*i/56
        d=np.array((sin(a),cos(a),0.))
        r=np.linspace(.10,.48,200)
        p=F.o+(r[:,None]*d)@F.b.T
        out=np.nonzero(clay.sample(p)>-.004)[0]
        ring.append((d,r[out[0]]))
    rad=np.array([r for _,r in ring])
    for _ in range(3): rad=(np.roll(rad,1)+rad*2+np.roll(rad,-1))/4
    group('CatBand')
    def hoop(z,extra): return [B(F.p(d*(r+extra)+np.array((0,0,z)))) for (d,_),r in zip(ring,rad)]
    rows=[(-.034,-.006),(-.032,.012),(-.022,.018),(.022,.018),(.032,.012),(.034,-.006)]
    rings=[hoop(z,e) for z,e in rows]
    n=len(ring); pts_=[p for r in rings for p in r]; faces=[]
    for i in range(len(rings)-1):
        for j in range(n):
            a,b=i*n+j,i*n+(j+1)%n
            faces.append((a,a+n,b+n,b))
    mesh(pts_,faces,[c for c in ('243a55','2d4c70','3d6189','3d6189','4b719a','243a55') for _ in range(n)],True)
    for z in (-.026,.026):
        loop_=hoop(z,.018)
        tube(loop_+[loop_[0]],.0042,'88a2bf' if z>0 else '1b2a42',6)
    for s in (-1,1):
        k=int(round(s*.62/tau*56))%56
        d,r=ring[k][0],rad[k]
        egg(B(F.p(d*(r+.020))),(.012,.012,.012),'f4c77c',n=9,m=6)
    finish()
    parts['CatBand']='Collar'
    r=rad[0]
    return F, F.p(np.array((0.,r+.030,-.004)))
F_collar,TAG=collar()

def moon(at):
    group('CatCharm')
    S=1.12
    def Q(x,y,z): return B(at)+V((x,y,z))*S
    def ring(x,y,z,r,w,c):
        tube([Q(x+r*cos(tau*i/24),y,z+r*sin(tau*i/24)) for i in range(25)],w*S,c,8)
    tube([Q(0,.030,.012),Q(0,.000,.0),Q(0,-.004,-.022)],.010*S,'e6a33f',8,3)
    ring(0,-.004,-.034,.030,.009,'db9038')
    def crescent(y,w,c):
        p=[];faces=[]
        for j in range(37):
            a=j/36; t=.805+a*(tau-1.61); r=.105*w
            for edge in (0,1):
                x,z=r*cos(t),r*sin(t)
                if edge:
                    x+=.052*w*(sin(a*pi)**.68)
                    z*=1-.31*(sin(a*pi)**.55)
                p.append(Q(x,y,-.162+z))
            if j: faces.append((2*j-2,2*j-1,2*j+1,2*j))
        mesh(p,faces,c)
    crescent(.012,1.11,'ad5825'); crescent(.0,1.11,'c97a2c'); crescent(-.006,1.03,'f0a431'); crescent(-.014,.935,'ffdf6a')
    def bead(p,r,c): egg(Q(*p),tuple(v*S for v in r),c,n=12,m=8)
    bead((.022,-.018,-.198),(.026,.013,.038),'ffe88b'); bead((.022,-.020,-.158),(.025,.014,.023),'ffe88b')
    for s in (-1,1): tube([Q(.021+s*.014,-.022,-.149),Q(.022+s*.021,-.024,-.119)],[.011*S,.001],'ffe88b',7)
    tube([Q(.025,-.024,-.216),Q(.036,-.028,-.248),Q(.058,-.028,-.264),Q(.078,-.026,-.258)],[.008,.007,.006,.002],'fdc951',7,4)
    finish()
    parts['CatCharm']='Charm'
moon(TAG)
# The moon must never sink into his chest. The rig keeps it ahead of this line.
brisket=[]
for z in np.arange(.60,1.21,.10):
    y=np.linspace(1.3,.4,900); d=clay.sample(np.stack([0*y,y,0*y+z],1))
    brisket.append(round(float(y[int(np.argmax(d<0))]),3))
print('Front of the chest from .60 up',brisket)

# --- skeleton ----------------------------------------------------------
rig_data=bpy.data.armatures.new('Charlie')
rig=bpy.data.objects.new('Rig',rig_data)
collection.objects.link(rig)
rig.show_in_front=True
rig_data.display_type='STICK'
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
E=rig_data.edit_bones
def bone(name,a,b,parent=None,deform=True):
    e=E.new(name)
    e.head=B(a); e.tail=B(b)
    e.parent=E[parent] if parent else None
    e.use_deform=deform
    # One convention everywhere: local Z points as far toward the sky or the
    # nose as the bone allows, so rest rolls never surprise the solver.
    d=(e.tail-e.head).normalized()
    e.align_roll(V((0,0,1)) if abs(d.z)<.8 else V((0,-1,0)))
    return e
spine=[(n,(0.,*p)) for n,p in SPINE]
bone('Root',(0,0,0),(0,.3,0),deform=False)
for i,(n,p) in enumerate(spine):
    q=spine[i+1][1] if i+1<len(spine) else HEAD.p((0,.10,.05))
    bone(n,p,q,'Root' if i==0 else spine[i-1][0])
bone('Jaw',HEAD.p((0,.06,-.130)),HEAD.p((0,.36,-.215)),'Head')
bone('Tongue',HEAD.p(t0),HEAD.p(t0+(0,.13,-.04)),'Jaw',False)
bone('Collar',F_collar.o,F_collar.p((0,.2,0)),'Neck2',False)
bone('Charm',TAG,TAG+np.array((0,0,-.25)),'Neck2',False)
bone('Pouch',(0,-.16,.80),(0,-.20,.62),'Lumbar1')
for i in range(9):
    a,b=TAIL[i],TAIL[i+1]
    bone('Tail%d'%i,(0,*a),(0,*b),'Pelvis' if i==0 else 'Tail%d'%(i-1))
ear_top=anatomy.EAR_FRAME
for s,t in ((1,'.L'),(-1,'.R')):
    X=lambda p: (s*p[0],p[1],p[2])
    chain=[('Scapula','blade'),('Humerus','shoulder'),('Radius','elbow'),('Carpus','carpus'),('Fingers','knuckle')]
    for i,(n,j) in enumerate(chain):
        nxt=FORE[chain[i+1][1]] if i<4 else FORE['toe']
        bone(n+t,X(FORE[j]),X(nxt),'Chest' if i==0 else chain[i-1][0]+t)
    chain=[('Femur','hip'),('Tibia','stifle'),('Metatarsus','hock'),('Toes','knuckle')]
    for i,(n,j) in enumerate(chain):
        nxt=HIND[chain[i+1][1]] if i<3 else HIND['toe']
        bone(n+t,X(HIND[j]),X(nxt),'Pelvis' if i==0 else chain[i-1][0]+t)
    bone('Ear'+t,X(ear_top.p((0,-.01,-.05))),X(ear_top.p((.012,-.02,.26))),'Head')
    p=HEAD.p(front(.12,-.13)); bone('Whisker'+t,X(p),X(p+np.array((.25,0,0))),'Head',False)
bpy.ops.object.mode_set(mode='OBJECT')

# --- skin weights ---------------------------------------------------------
# Bone heat gives anatomical falloff at the hips and shoulders. A few regions
# are then assigned by hand because they are cartilage, fat or fur, not bone.
bpy.ops.object.select_all(action='DESELECT')
coat.select_set(True); rig.select_set(True)
bpy.context.view_layer.objects.active=rig
bpy.ops.object.parent_set(type='ARMATURE_AUTO')
names=[b.name for b in rig_data.bones if b.use_deform]
index={n:i for i,n in enumerate(names)}
for n in names:
    if n not in coat.vertex_groups: coat.vertex_groups.new(name=n)
W=np.zeros((len(P),len(names)))
lookup={g.index:index.get(g.name,-1) for g in coat.vertex_groups}
for v in coat.data.vertices:
    for g in v.groups:
        if lookup[g.group]>=0: W[v.index,lookup[g.group]]=g.weight
empty=W.sum(1)<1e-4
print('Heat missed',int(empty.sum()),'vertices')
x,f,h=P.T
if empty.any():
    seg=[(np.array((*rig_data.bones[n].head_local,)),np.array((*rig_data.bones[n].tail_local,))) for n in names]
    Q=P[empty]*(1,-1,1)
    d=[]
    for a_,b_ in seg:
        ab=b_-a_; t=np.clip(((Q-a_)@ab)/(ab@ab),0,1)
        d.append(np.linalg.norm(Q-a_-t[:,None]*ab,axis=1))
    W[np.nonzero(empty)[0],np.argmin(d,0)]=1.
W/=W.sum(1,keepdims=True)

def give(name,amount,source=None):
    """Move weight to one bone, from everything or from a list of bones."""
    k=index[name]; amount=np.clip(amount,0,1)
    if source is None:
        W[:]*=(1-amount)[:,None]; W[:,k]+=amount
    else:
        for s in source:
            W[:,k]+=W[:,index[s]]*amount; W[:,index[s]]*=1-amount
H=(P-HEAD.o)@HEAD.b
# The spine is shared out by distance along it. Heat favours whichever bone
# happens to lie nearest the skin, which starves the neck.
axial=[n for n,_ in SPINE]
joints=np.array([(p[0],p[1]) for _,p in SPINE]+[tuple(HEAD.p((0,.10,.05))[1:])])
arc=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(joints,axis=0),axis=1))])
best=np.full(len(P),9.); s_=np.zeros(len(P))
for i in range(len(joints)-1):
    a_,b_=joints[i],joints[i+1]; ab=b_-a_
    t=np.clip(((P[:,1:]-a_)@ab)/(ab@ab),0,1)
    d=np.linalg.norm(P[:,1:]-a_-t[:,None]*ab,axis=1)
    near_=d<best; best[near_]=d[near_]; s_[near_]=(arc[i]+t*(arc[i+1]-arc[i]))[near_]
share=np.zeros((len(P),len(axial)))
# The back bends over a whole joint's length, the neck over less.
reach=[.125 if i<5 else .085 for i in range(len(axial))]
edge_=[np.ones(len(P))]+[ramp(arc[i]-reach[i],arc[i]+reach[i],s_) for i in range(1,len(axial))]+[np.zeros(len(P))]
for i in range(len(axial)): share[:,i]=edge_[i]-edge_[i+1]
collared=ramp(.66,.80,f+.30*(h-1.1))*ramp(.95,1.06,h)
for t in ('.L','.R'):
    for n in ('Scapula','Humerus'): give('Neck1',collared,[n+t])
k_=[index[n] for n in axial]
W[:,k_]=share*W[:,k_].sum(1,keepdims=True)
skull=ramp(-.20,-.02,H[:,1]+.30*H[:,2])*ramp(1.10,1.22,h+.25*(f-.9))
for n in ('Jaw','Ear.L','Ear.R'): W[:,index['Head']]+=W[:,index[n]]; W[:,index[n]]=0
give('Head',skull)
for s,n in ((1,'Ear.L'),(-1,'Ear.R')):
    Q=P.copy(); Q[:,0]*=s
    e=(Q-ear_top.o)@ear_top.b
    give(n,ramp(-.035,.075,e[:,2])*(x*s>.05)*(1.-ramp(.13,.20,abs(e[:,1])))*(h>1.55),['Head'])
# Lower lip and chin swing with the jaw. The lip line stays sharp.
lip=np.interp(abs(H[:,0]),[0,.06,.12,.19,.30],[-.182,-.199,-.194,-.140,-.150])
give('Jaw',(1.-ramp(-.010,.006,H[:,2]-lip))*ramp(.02,.20,H[:,1])*(1.-ramp(.16,.26,abs(H[:,0]))),['Head'])
# Belly fat hangs from the lumbar spine.
bag=np.exp(-((f+.20)/.30)**2)*(1.-ramp(.62,.86,h))*(1.-ramp(.17,.27,abs(x)))
for n in ('Pouch',): W[:,index['Lumbar1']]+=W[:,index[n]]; W[:,index[n]]=0
give('Pouch',.80*bag,['Pelvis','Lumbar1','Lumbar2','Thorax1','Femur.L','Femur.R'])
# Ribs are a cage. Limb bones may slide under the skin, not drag the sternum.
mid=1.-ramp(.03,.13,abs(x))
for t in ('.L','.R'):
    for n in ('Humerus','Scapula','Radius'): give('Chest',.85*mid,[n+t])
    give('Pelvis',.75*mid*ramp(-1.,-.4,f),['Femur'+t,'Tibia'+t])

# Relax over the surface so elbows and stifles fold through a wide band.
edges=np.empty((len(m.edges),2),dtype=int); m.edges.foreach_get('vertices',edges.ravel())
deg=np.bincount(edges.ravel(),minlength=len(P)).astype(float)
sharp=np.maximum((h<.16)*1.,(skull>.5)*1.)          # toes and face keep their edges
# The loose skin between shoulder blade and ribs needs a wider band still.
flank=ramp(-.50,-.25,f)*(1.-ramp(.50,.66,f))*ramp(.66,.82,h)*ramp(.10,.20,abs(x))
for pass_ in range(27):
    S=np.stack([np.bincount(edges[:,0],W[edges[:,1],j],len(P))+np.bincount(edges[:,1],W[edges[:,0],j],len(P)) for j in range(W.shape[1])],1)
    k=(.5*(1.-sharp)*(1. if pass_<7 else flank))[:,None]
    W=W*(1-k)+S/deg[:,None]*k
# Four influences, as the game reads them. Take the fifth off the others, so a
# bone fades out before it is dropped and neighbors never part company.
order=np.argsort(-W,axis=1)
W=np.maximum(W-W[np.arange(len(P)),order[:,4]][:,None],0.)
keep=np.zeros_like(W); rows_=np.arange(len(P))[:,None]
keep[rows_,order[:,:4]]=W[rows_,order[:,:4]]
W=keep/keep.sum(1,keepdims=True)
coat.vertex_groups.clear()
for n in names: coat.vertex_groups.new(name=n)
for j,n in enumerate(names):
    g=coat.vertex_groups[n]
    for i in np.nonzero(W[:,j]>.002)[0]: g.add([int(i)],float(W[i,j]),'REPLACE')

for name,b in parts.items():
    o=bpy.data.objects[name]
    o.parent=rig
    g=o.vertex_groups.new(name=b)
    g.add(list(range(len(o.data.vertices))),1.,'REPLACE')
    o.modifiers.new('Rig','ARMATURE').object=rig
for o in collection.objects:
    if o.type=='MESH':
        assert all(v.groups for v in o.data.vertices), o.name
near=np.abs((P-F_collar.o)@F_collar.b[:,2])<.03
near&=(np.linalg.norm(P-F_collar.o,axis=1)<.42)
print('Under the collar',{n:round(float(w),2) for n,w in zip(names,W[near].mean(0)) if w>.02})
print('Bones',len(rig_data.bones),'parts',len(parts))

# --- save ---------------------------------------------------------------
if '--no-save' not in sys.argv:
    bpy.ops.object.select_all(action='DESELECT')
    bpy.ops.export_scene.gltf(filepath=str(root/'game'/'models'/'Charlie.glb'),export_format='GLB',
        export_vertex_color='ACTIVE',export_materials='NONE',export_yup=True,export_skins=True,
        export_animations=False,export_all_influences=False,export_influence_nb=4,export_def_bones=False)
    scene.render.resolution_x,scene.render.resolution_y=1600,900
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type!='VIEW_3D': continue
            space=area.spaces.active
            space.shading.color_type='VERTEX'
            space.shading.light='STUDIO'
            space.shading.show_cavity=True
            space.region_3d.view_location=(0,0,1.)
            space.region_3d.view_rotation=(V((3.85,-4.2,2.))).to_track_quat('Z','Y')
            space.region_3d.view_distance=4.5
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'Charlie.blend'),compress=True)
