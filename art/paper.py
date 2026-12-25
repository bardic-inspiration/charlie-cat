"""Generate wraparound paper tooth and dry-brush masks plus a ground contact map.
Run via export_scene.py or places.py with Blender's bundled numpy.
"""
def data_texture(name, arr):
    h,w=arr.shape[:2]
    img=bpy.data.images.new(name,width=w,height=h,alpha=False,float_buffer=False,is_data=True)
    img.colorspace_settings.name='Non-Color'
    rgb=np.ones((h,w,4),dtype='f')
    rgb[:,:,:3]=arr
    img.pixels.foreach_set(np.clip(rgb,0,1).flatten())
    img.filepath_raw=str(root/'game'/'models'/(name+'.png'))
    img.file_format='PNG'
    img.save()
    bpy.data.images.remove(img)
def paper():
    size=768
    xx=np.fft.fftfreq(size)[None,:]
    yy=np.fft.fftfreq(size)[:,None]
    rand=np.random.default_rng(657)
    def layer(u,v,r=0):
        a=xx*cos(r)-yy*sin(r)
        b=yy*cos(r)+xx*sin(r)
        filt=np.exp(-7*((a*u)**2+(b*v)**2))
        tile=np.fft.ifft2(np.fft.fft2(rand.normal(size=(size,size)))*filt).real
        return tile/tile.std()
    co=layer(32,23)
    rb=layer(8,3,.36)
    gr=layer(.67,.65)
    brush=layer(32,2.47,.294)*.42+layer(8,1.03,-.65)*.24+layer(5,18,-.25)*.31+layer(2,2)*.3
    dabs=layer(7.6,5.6,.35)*.61+layer(3.63,2.95,-.23)*.31+layer(20,19)*.48
    data_texture('Paper',np.stack([.5+.179*(co+rb*.46+gr*.34),.5+.255*brush,.5+.226*dabs],axis=-1)[::-1])
FLAT=('Pavement','Runoff','Grate','SummerChalk','CityWorks','Jackpot','Tin','Lid')
def contact(skip=lambda o: o.name in FLAT or o.name.startswith('Cat')):
    # Project nearby geometry onto the street and blur according to clearance.
    # Rows run from the camera's side of the set to the back wall.
    n=768
    zmin=np.full((n,n),2.,dtype='f')
    for o in scene.objects:
        if o.type!='MESH' or skip(o): continue
        points=np.array([tuple(o.matrix_world@v.co) for v in o.data.vertices])
        if points[:,2].min()>.91: continue
        points[:,:2]=(points[:,:2]/20.+.5)*n
        for f in o.data.loop_triangles:
            a,b,c=points[list(f.vertices)]
            z=min(a[2],b[2],c[2])
            if z>.92: continue
            extent=max(np.max(np.abs(a-b)[:2]),np.max(np.abs(c-b)[:2]))
            steps=int(min(45,extent+1))
            if steps<2:
                x,y=int(a[0]),int(a[1])
                if 0<=x<n and 0<=y<n: zmin[y,x]=min(zmin[y,x],z)
                continue
            u,v=coords(steps)
            P=a+(b-a)*u+(c-a)*v
            xx,yy=P[:,:2].T.astype(int)
            ok=(xx>=0)&(xx<n)&(yy>=0)&(yy<n)
            np.minimum.at(zmin,(yy[ok],xx[ok]),P[ok,2])
    t=np.fft.fftfreq(n)**2
    dist=t[:,None]+t[None,:]
    ao=np.zeros((n,n))
    for zz,s,k in [(.11,2.5,.5),(.4,6,.37),(.91,13,.44)]:
        ao+=np.fft.ifft2(np.fft.fft2((zmin<zz)*1.)*np.exp(-19.74*s*s*dist)).real*k
    return ao[:,:,None]
@functools.lru_cache(None)
def coords(n):
    i,j=np.triu_indices(n+1)
    return i[:,None]/n,(n-j[:,None])/n
