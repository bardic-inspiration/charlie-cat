"""Shared mesh kit: palette, primitives and pivots. Loaded by every builder in this folder."""
from pathlib import Path
from math import sin, cos, pi, radians, sqrt
from mathutils import Vector as V, Euler, Matrix
import bpy, random, functools, numpy as np
from random import uniform as R, choice as pick

if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError("Build in a fresh background Blender, see README.")
root=Path(__file__).resolve().parent.parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name="Behind Giovanni's"
rnd=random.seed
rnd(524)
tau=pi*2
D='31273c'
IRON='474158'
SHADE='594255'
PAPER='ffebbd'
# Each painted prop is one mesh, with local pivots for the animated parts.
def col(name):
    global collection
    collection=bpy.data.collections.new(name)
    scene.collection.children.link(collection)

@functools.lru_cache(None)
def linear(h):
    return tuple(((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4))+(1.,)
def tint(c,k):
    return ''.join('%02x'%min(255,int(int(c[i:i+2],16)*k)) for i in (0,2,4))
def mat():
    m=bpy.data.materials.new('Gouache | vertex pigments')
    m.use_nodes=True
    n=m.node_tree.nodes
    bs=next(x for x in n if x.type=='BSDF_PRINCIPLED')
    a=n.new('ShaderNodeVertexColor')
    a.layer_name='Paint'
    a.location=bs.location-V((280,0))
    m.node_tree.links.new(a.outputs[0],bs.inputs[0])
    bs.inputs['Roughness'].default_value=0.91
    return m
base=mat()
obj=None
def finish():
    global obj
    if obj is None: return
    m=obj.data
    m.from_pydata(vs,[],fs)
    m.polygons.foreach_set('use_smooth',sm)
    ca=m.color_attributes.new(name="Paint",type='FLOAT_COLOR',domain='POINT')
    ca.data.foreach_set('color',np.array(cs,dtype='f').ravel())
    m.materials.append(base)
    m.update()
    obj=None
O=(0,0,0)
def group(name,p=O,rot=O,parent=None,empty=False):
    global obj,vs,fs,cs,sm
    finish()
    a=bpy.data.objects.new(name,None if empty else bpy.data.meshes.new(name))
    collection.objects.link(a)
    if parent: a.parent=parent
    a.location=p
    a.rotation_euler=rot
    if empty:
        a.empty_display_size=.15
    else:
        vs,fs,cs,sm=[],[],[],[]
        obj=a
    return a

def mesh(points,faces,c,smooth=False):
    o=len(vs)
    vs.extend(points)
    cs.extend([linear(c)]*len(points) if isinstance(c,str) else [linear(i) for i in c])
    fs.extend(tuple(o+i for i in f) for f in faces)
    sm.extend([smooth]*len(faces))

def poly(points,c):
    mesh(points,[range(len(points))],c)
def rect(p,s,c,rot=O,b=.0):
    x,y,z=(i*.5 for i in s)
    b=min(b,x*.85,y*.85,z*.85)
    if b>0:
        def path(x,y,w):
            return [(-x+w,-y),(x-w,-y),(x,-y+w),(x,y-w),(x-w,y),(-x+w,y),(-x,y-w),(-x,-y+w)]
        rings=[[(u,v,t) for u,v in path(x-r,y-r,b-r*.65)] for t,r in ((-z,b),(-z+b,0),(z-b,0),(z,b))]
    else:
        rings=[[(u,v,t) for u,v in [(-x,-y),(x,-y),(x,y),(-x,y)]] for t in (-z,z)]
    loft(rings,c,False,p,rot)
def loft(rings,c,soft=True,p=O,rot=O):
    n=len(rings[0])
    end=(len(rings)-1)*n
    faces=[tuple(reversed(range(n))), tuple(range(end,end+n))]
    for i in range(0,end,n):
        for j in range(n):
            a=i+j; b=i+(j+1)%n
            faces.append((a,b,b+n,a+n))
    pts=[v for r in rings for v in r]
    if p!=O or rot!=O:
        M=Euler(rot).to_matrix() if not isinstance(rot,Matrix) else rot
        P=V(p)
        pts=[M@V(v)+P for v in pts]
    mesh(pts,faces,c,soft)
def spin(p,profile,c,n=20,rot=O,soft=True):
    # height, x and y radii, optional center shift
    rings=[]
    for row in profile:
        z,x,y,*shift=row
        u,v=shift or (0,0)
        rings.append([(u+x*cos(i*tau/n),v+y*sin(i*tau/n),z) for i in range(n)])
    loft(rings,c,soft,p,rot)
def egg(p,s,c,rot=O,n=20,m=12):
    x,y,z=s
    a=[-1.56+3.12*i/m for i in range(m+1)]
    spin(p,[(z*sin(t),x*cos(t),y*cos(t)) for t in a],c,n,rot)
def drum(p,r,h,c,n=16,rot=O,r2=None,soft=False):
    q=r if r2 is None else r2
    spin(p,[(-h/2,r,r),(h/2,q,q)],c,n,rot,soft)
def beam(a,b,w,c,depth=None,bev=0):
    d=V(b)-V(a)
    rect(tuple((V(a)+V(b))*.5),(w,depth or w,d.length),c,d.to_track_quat('Z','Y').to_matrix(),bev)
def tube(pts,r,c,n=10,sub=1):
    pts=[V(v) for v in pts]
    if isinstance(r,(float,int)): r=[r]*len(pts)
    if sub>1:
        path=[]; rad=[]
        for i in range(len(pts)-1):
            a,b,h,j=pts[max(0,i-1)],pts[i],pts[i+1],pts[min(len(pts)-1,i+2)]
            for k in range(sub):
                t=k/sub
                path.append(b+.5*((h-a)*t+(2*a-5*b+4*h-j)*t*t+(3*b-a-3*h+j)*t*t*t))
                rad.append(r[i]*(1-t)+r[i+1]*t)
        pts=path+[pts[-1]];r=rad+[r[-1]]
    rings=[]
    for i,(p,radius) in enumerate(zip(pts,r)):
        d=(pts[min(len(pts)-1,i+1)]-pts[max(0,i-1)]).normalized()
        if not i: u=d.orthogonal().normalized()
        v=d.cross(u).normalized()
        u=v.cross(d)
        rings.append([p+radius*(cos(t*tau/n)*u+sin(t*tau/n)*v) for t in range(n)])
    loft(rings,c,True)
def line(a,b,r,c,n=8): tube([a,b],r,c,n)
def mark(x,y,z,w,h,c,n=12,rot=0,jitter=0):
    a=[]
    for i in range(n):
        k=R(1-jitter,1+jitter)
        u=w*k*cos(tau*i/n); v=h*k*sin(tau*i/n)
        a.append((x+u*cos(rot)-v*sin(rot),y+v*cos(rot)+u*sin(rot),z))
    poly(a,c)
def loop(x,y,z,r,w,c,n=28):
    tube([(x+cos(tau*i/n)*r,y+sin(tau*i/n)*r,z) for i in range(n+1)],w,c,8)
def cut(p,s,c,rot=0,b=.022): rect(p,s,c,(0,0,rot),b)
def ink(pts,y,w,c,sub=4):
    tube([(x,y,z) for x,z in pts],w,c,8,sub)
def panel(pts,y,c): poly([(x,y,z) for x,z in pts],c)

inkblack='161326'
def shade_rows(rows,n,colors):
    return [c for c in colors for _ in range(n)]
