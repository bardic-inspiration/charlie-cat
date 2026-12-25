"""Build Charlie on his feet and three vignette prop kits. Run in factory Blender."""
from pathlib import Path
model=Path(__file__).with_name("build_alley.py")
exec(compile(model.read_bytes(),str(model),"exec"))
finish()
# Reuse the original head, palette and brush shapes, without duplicating the alley.
previous=list(scene.collection.children)
scene.name="Charlie | On his rounds"
col("01   Charlie   /   walking")
walk=group("Walker",empty=True)
def linked_head():
    pivot=group("WalkHead",(0,-.966,1.413),(-.218,0,-.292),walk,True)
    for old in head.children:
        part=old.copy()
        part.name=old.name+'Walk'
        part.parent=pivot
        collection.objects.link(part)
        if part.name.startswith('CatTongue'): part.hide_set(True)
    return pivot
face=linked_head()
for c in previous: bpy.data.collections.remove(c)
bpy.data.orphans_purge(do_recursive=True)

# The spine runs down -Y in Blender, +Z in Godot. Cross sections through
# chest, lifted waist and hips form one silhouette even when he crouches.
group('CatRibs',parent=walk)
# The shoulder blade sits over the deep, pear-shaped chest. Pull up
# the flank in front of the high, rounded pelvis. Keep the underbelly soft.
body=[(-.941,.041,.057,1.064),(-.898,.171,.202,1.036),(-.808,.292,.332,1.018),
      (-.679,.351,.39,1.012),(-.536,.383,.419,.992),(-.406,.383,.412,.976),
      (-.26,.361,.389,.987),(-.12,.342,.368,1.005),(.028,.318,.343,1.036),
      (.15,.311,.328,1.056),(.281,.328,.34,1.072),(.429,.361,.365,1.079),
      (.573,.372,.378,1.074),(.722,.339,.342,1.068),(.83,.269,.278,1.067),
      (.915,.161,.169,1.052),(.949,.04,.054,1.042)]
def smooth_sections(keys,steps=4):
    # Interpolating cubic with tangents clamped to one segment at the ends.
    for i in range(len(keys)-1):
        a,b,c,d=[np.asarray(keys[j]) for j in (max(0,i-1),i,i+1,min(len(keys)-1,i+2))]
        for k in range(steps):
            t=k/steps
            yield b+.5*t*((c-a)+t*((2*a-5*b+4*c-d)+t*(3*b-a-3*c+d)))
    yield keys[-1]

rings=[]; colors=[]
for y,w,h,z in smooth_sections(body):
    ring=[]
    for j in range(48):
        a=-j*tau/48
        # A subtle ridge on either side of the withers gives the light
        # something to catch as the shoulder blades slide past each other.
        blade=np.exp(-((y+.513)/.196)**2-((abs(cos(a))-.389)/.31)**2)
        ring.append((w*cos(a)*(1.-.078*sin(a)),y,z+h*sin(a)+.026*blade*max(0,sin(a))))
        colors.append(twilight if sin(a)>.756 else fur if sin(a)>-.52 else charcoal)
    rings.append(ring)
loft(rings,colors)
# Taper from the withers into the jaw along the axis of the collar.
# Keep the coat under the strap clean, including the two welted edges.
throat=(0,-.766,1.232)
slope=(.862,0,0)
group('CatRuff',throat,slope,walk)
spin(O,[(-.36,.251,.243),(-.248,.328,.341),(-.145,.327,.346),
        (-.062,.304,.326),(0,.297,.316),(.093,.29,.303),
        (.192,.268,.265),(.274,.19,.189)],fur,48)
collar('Walk',throat,slope,walk,.94)
# Joint centers from the planted pad up to the shoulder or hip, expressed
# as height and forward offset from the leg marker. These are shared by
# the editable Blender rig and the runtime IK chains.
chains={}
fore_chain=[(.12,0.),(.305,-.032),(.734,-.246),(1.07,.014)]
hind_chain=[(.12,0.),(.438,-.105),(.765,.253),(1.089,-.04)]
# Hips, high knees, reverse hocks, straight front wrists and soft paws.
# Closely spaced sections allow continuous joint bending in the ink and paint passes.
for fore in (True,False):
    for s in (-1,1):
        name=('Front' if fore else 'Rear')+('R' if s>0 else 'L')
        group('Cat'+name,(s*(.217 if fore else .231),-.498 if fore else .552,0),parent=walk)
        chains[name]=fore_chain if fore else hind_chain
        # Height, two radii, lateral offset, fore/aft offset. The long
        # forearm meets the carpus below the elbow. On a rear leg the
        # metatarsus runs back uphill to the heel before the stifle.
        rows=[(.102,.079,.083,0,-.026),(.163,.091,.093,0,-.012),(.228,.082,.088,0,.004),
              (.316,.082,.087,.004,.025),(.446,.086,.098,.009,.076),(.579,.102,.125,.014,.126),
              (.684,.119,.151,.014,.149),(.754,.131,.174,.014,.12),(.846,.14,.177,.009,.046),
              (.965,.154,.205,.002,-.025),(1.072,.162,.211,-.008,-.031),
              (1.193,.143,.174,-.031,-.014),(1.283,.096,.106,-.079,.035),
              (1.324,.033,.047,-.126,.061)] if fore else [
              (.102,.086,.089,0,-.033),(.167,.089,.096,0,-.017),(.231,.082,.09,0,.006),
              (.354,.084,.099,.005,.061),(.444,.097,.118,.011,.101),(.494,.116,.137,.012,.093),
              (.574,.131,.176,.014,.008),(.675,.151,.211,.018,-.108),(.767,.179,.251,.011,-.144),
              (.865,.192,.284,.009,-.104),(.988,.2,.306,-.001,-.044),(1.111,.183,.257,-.018,.007),
              (1.21,.153,.198,-.052,.026),(1.297,.092,.119,-.094,.017),(1.337,.043,.05,-.138,.008)]
        profile=[(z,w,h,x*s,y) for z,w,h,x,y in smooth_sections(rows)]
        spin(O,profile,shade_rows(profile,24,[twilight if r[0]<.554 else fur for r in profile]),24)
        paw((0,-.055,0),.934 if fore else .901,s*.063)
group("CatFlag",(0,.785,1.129),parent=walk)
tube([(0,0,0),(.009,.248,.078),(.017,.451,.319),(.032,.528,.662),
      (.058,.553,.957),(.098,.551,1.204),(.165,.532,1.388),
      (.253,.482,1.481),(.353,.409,1.501),(.413,.362,1.472),(.441,.341,1.45)],
      [.119,.12,.114,.11,.108,.104,.101,.099,.09,.064,.009],fur,20,5)
finish()

def continuous_coat():
    """Fuse the sculpt volumes once. Godot deforms one closed, painted skin."""
    import bmesh
    bpy.context.view_layer.update()
    skin=bpy.data.objects['CatRibs']
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active=skin
    skin.select_set(True)
    for name in ['CatRuff','CatFrontL','CatFrontR','CatRearL','CatRearR','CatFlag']:
        part=bpy.data.objects[name]
        at=part.location.copy()
        part.select_set(True)
        # The empty markers retain the rest centers without extra draw calls.
        if name!='CatRuff':
            part.name=name+'Sculpt'
            group(name,tuple(at),parent=walk,empty=True)
    bpy.ops.object.join()
    m=skin.data
    m.remesh_voxel_size=.016
    m.remesh_voxel_adaptivity=0.
    bpy.ops.object.voxel_remesh()
    m=skin.data
    bm=bmesh.new()
    bm.from_mesh(m)
    vertices=list(bm.verts)
    for _ in range(6):
        bmesh.ops.smooth_vert(bm,verts=vertices,factor=.57,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    # Check the result is one continuous, watertight shell from toe to tail.
    seen=set()
    queue=[vertices[0]]
    while queue:
        v=queue.pop()
        if v in seen: continue
        seen.add(v)
        queue.extend(e.other_vert(v) for e in v.link_edges if e.other_vert(v) not in seen)
    print('Coat vertices',len(vertices),'connected',len(seen),'nonmanifold',sum(not e.is_manifold for e in bm.edges))
    assert len(seen)==len(vertices) and all(e.is_manifold for e in bm.edges)
    for f in bm.faces: f.smooth=True
    bm.to_mesh(m)
    bm.free()
    # Paint across the old joins. Keep the indigo sheen, just a little
    # shadow under the ribs, and two fine clefts on each paw.
    points=np.empty((len(m.vertices),3),dtype='f')
    m.vertices.foreach_get('co',points.ravel())
    x,y,z=points.T
    z-=min(z)*np.clip(1.-z/.11,0.,1.)
    m.vertices.foreach_set('co',points.ravel())
    def ramp(lo,hi,t):
        a=np.clip((t-lo)/(hi-lo),0.,1.)
        return a*a*(3.-2.*a)
    coat=np.tile(linear(fur),(len(points),1))
    def wash(c,alpha):
        coat[:]+=(linear(c)-coat)*alpha[:,None]
    wash(charcoal,.83*(1.-ramp(.732,.914,z)))
    wash(twilight,(1.-ramp(.49,.696,z))*.83)
    wash(twilight,ramp(1.276,1.37,z)*(1.-ramp(.74,.967,abs(y))))
    wash(charcoal,1.-ramp(.016,.054,z))
    fore=y<0.
    tip=np.where(fore,-.498,.552)-y
    dx=abs(x)-np.where(fore,.217,.231)-.063*tip
    wash(inkblack,np.exp(-((abs(dx)-.041)/.012)**2)*ramp(.155,.196,tip)*(1.-ramp(.102,.149,z)))
    for a in list(m.color_attributes): m.color_attributes.remove(a)
    a=m.color_attributes.new(name="Paint",type='FLOAT_COLOR',domain='POINT')
    a.data.foreach_set('color',coat.astype('f').ravel())
    m.update()
    bpy.ops.object.select_all(action='DESELECT')
    bpy.data.orphans_purge(do_recursive=True)

continuous_coat()
# Export the bind points independently of Blender's skinning modifier.
# Godot rotates the same bones in its shared ink and color vertex shader.
for name,chain in chains.items():
    for i,(height,forward) in enumerate(chain):
        group(name+'Joint'+str(i),(0,-forward,height),parent=bpy.data.objects['Cat'+name],empty=True)

def leg_armature():
    skin=bpy.data.objects['CatRibs']
    data=bpy.data.armatures.new('Charlie limbs')
    bones=bpy.data.objects.new('Charlie limbs',data)
    skin.users_collection[0].objects.link(bones)
    bones.parent=walk
    bones.show_in_front=True
    data.display_type='STICK'
    bpy.context.view_layer.objects.active=bones
    bones.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    trunk=data.edit_bones.new('Trunk')
    trunk.head=(0,.55,1.06)
    trunk.tail=(0,-.5,1.06)
    names={}
    for name,chain in chains.items():
        at=bpy.data.objects['Cat'+name].location
        points=[at+V((0,-f,h)) for h,f in chain]
        labels=['Paw','Metacarpus','Forearm','Humerus'] if name.startswith('Front') else ['Paw','Metatarsus','Tibia','Femur']
        names[name]=[label+'_'+name for label in labels]
        parent=trunk
        for i in reversed(range(4)):
            bone=data.edit_bones.new(names[name][i])
            bone.head=points[i]
            bone.tail=points[i-1] if i else points[0]+V((0,-.17,-.06))
            bone.parent=parent
            bone.use_connect=i<3
            parent=bone
    bpy.ops.object.mode_set(mode='OBJECT')
    groups={b.name:skin.vertex_groups.new(name=b.name) for b in data.bones}
    def ease(a,b,h):
        u=max(0.,min(1.,(h-a)/(b-a)))
        return u*u*(3-2*u)
    for v in skin.data.vertices:
        x,y,h=v.co
        name=('Front' if y<0 else 'Rear')+('R' if x>0 else 'L')
        w=(1-ease(.55,1.08,h))*ease(.014,.16,abs(x))*ease(.07,.36,abs(y))
        groups['Trunk'].add([v.index],1-w,'REPLACE')
        if w==0: continue
        chain=chains[name]
        boundaries=[1.,ease(.12,.205,h),ease(chain[1][0]-.084,chain[1][0]+.084,h),
                    ease(chain[2][0]-.135,chain[2][0]+.135,h),0.]
        for i,key in enumerate(names[name]):
            weight=w*(boundaries[i]-boundaries[i+1])
            if weight>0: groups[key].add([v.index],weight,'REPLACE')
    assert all(abs(sum(g.weight for g in v.groups)-1.)<1e-5 for v in skin.data.vertices)
    modifier=skin.modifiers.new('Limb volume','ARMATURE')
    modifier.object=bones
    modifier.use_deform_preserve_volume=True

kits=[]
def set_piece(title,name,p=O):
    col(title)
    kits.append(collection)
    return group(name,p,empty=True)

def daisies(x,y,z,h,petal):
    drum((x,y,z+.237*h),.26*h,.473*h,'a94635',20,r2=.353*h)
    drum((x,y,z+.466*h),.38*h,.109*h,'df7242',24)
    loop(x,y,z+.513*h,.358*h,.021*h,'ffae5f')
    drum((x,y,z+.52*h),.323*h,.009,'673946',22)
    sprig(x,y,z+.52*h,h*1.235)
    for i in range(6):
        a=tau*i/6
        b=V((x+.246*h*cos(a),y+.214*h*sin(a),z+h*R(.923,1.31)))
        tube([(x,y,z+.48*h),(x+.109*h*cos(a),y+.091*h*sin(a),z+.883*h),b],.014*h,'719245',7,3)
        for j in range(11):
            a=tau*j/11
            v=V((cos(a),sin(a)*.38,sin(a)*.927))
            egg(b+v*.1*h,(.038*h,.027*h,.071*h),petal,v.to_track_quat('Z','Y').to_matrix(),9,6)
        egg(b+V((0,-.019,.024)),(.067*h,.046*h,.066*h),'e88227' if petal==PAPER else '934329',n=14,m=8)
        egg(b+V((-.019,-.053,.041)),(.026*h,.017*h,.019*h),'ffc443',n=9,m=5)

# Enamel saucer, fresh milk in a delivery carrier and a stoop garden.
milk=set_piece("02   Breakfast   /   morning delivery","MilkBar",(-4.292,-1.701,0))
group('Saucer',parent=milk)
spin(O,[(.008,.395,.395),(.019,.426,.426),(.064,.43,.43),(.163,.361,.361),
        (.215,.369,.369),(.222,.354,.354),(.218,.334,.334),(.129,.287,.287)],
        shade_rows([],48,['274463','347396','4294bd','3884a6','1e5172',PAPER,PAPER,'bfd4da']),48)
for z,r in ((.034,.424),(.178,.364),(.222,.355)): loop(0,0,z,r,.012,PAPER,48)
for i in range(12):
    a=tau*i/12
    for u,z,r in ((0,.09,.033),(-.033,.127,.012),(0,.137,.012),(.033,.127,.012)):
        w=.427-(z-.065)*.68
        egg((w*cos(a)+u*sin(a),w*sin(a)-u*cos(a),z),(r*.82,r,r),PAPER,n=10,m=6)
drum((0,0,.194),.327,.015,'fff2ca',44)
mark(-.088,.157,.204,.125,.027,'fffbe1',19,.321)
group('MilkRing',(0,0,.204),parent=milk)
loop(0,0,.003,.23,.012,'e6bd8b',36)
loop(0,0,.007,.216,.01,'fffef0',36)
group("MorningDelivery",parent=milk)
daisies(-.861,1.112,0,1.12,'ffc734')
daisies(-1.313,.547,0,.75,PAPER)
for i in range(3):
    x=-.771+i*.281
    spin((x,.538,0),[(.015,.124,.124),(.049,.134,.134),(.443,.13,.13),(.541,.081,.081),
        (.684,.064,.064),(.723,.079,.079)],shade_rows([],20,['7bb7b6','d1ded1','fff2d3','ffffe8','bbdfd7','b6ddd7']),20)
    drum((x,.538,.731),.083,.044,'da4534' if i!=1 else '4691ad',18)
    line((x-.057,.431,.268),(x-.057,.434,.452),.012,'fffdee')
    egg((x,.415,.34),(.076,.015,.079),'de5340',n=14)
    egg((x,.398,.34),(.037,.009,.039),PAPER,n=14)
for z in (.051,.185):
    rect((-.49,.538,z),(.932,.417,.073),'a36142',b=.015)
for x in (-.901,-.079): rect((x,.533,.146),(.06,.443,.293),'cf8754',b=.012)
tube([(-.926,.51,.244),(-.925,.51,.868),(-.828,.51,.95),(-.115,.51,.95),(-.045,.51,.874),(-.045,.51,.256)],.016,IRON,8)
line((-.677,.51,.95),(-.265,.51,.95),.036,'80493a')
group("CreamDrops",parent=milk)
for i in (-1,1):
    egg((i*.058,-.523,-.222),(.056,.012,.021),'fff5d7',n=16,m=8)
egg((.08,-.52,-.248),(.016,.014,.027),'ffefcb',n=12,m=7)

# A painted monarch. Separate fore/hind wing lobes hinged along the thorax.
garden=set_piece("03   Hopscotch   /   a moving target","Garden")
group("CurbGarden",parent=garden)
for x,y,h,c in ((2.616,-1.33,1.225,PAPER),(2.091,-1.953,.777,'ff7e61'),(3.185,-1.644,.874,'ffbc35'),(-3.56,-3.506,.83,'ffc329')):
    daisies(x,y,0,h,c)
for i in range(34):
    x=R(-2.6,3.5); y=R(-4.31,-2.06)
    mark(x,y,.009,.051,.025,pick([PAPER,'f5bc3b','ef8064']),7,R(-3,3),.15)
for x,y,w in ((.223,-3.25,.225),(.646,-4.131,.162),(-.313,-2.904,.12)):
    pts=[]
    for j in range(11):
        a=j*.2*pi+.17
        k=w*(.474 if j%2 else 1.)
        pts.append((x+cos(a)*k,y+sin(a)*k,.012))
    tube(pts,.015,'ffda84',6)
for j,c in enumerate(['fdeca1','78c8c9','ef927e']):
    x=.962+j*.08
    line((x,-4.39,.031),(x+.064+j*.025,-4.235,.031),.031,c)
butterfly=group("Monarch",(-.482,-2.318,1.05),parent=garden,empty=True)
group("Thorax",parent=butterfly)
egg(O,(.022,.107,.027),'391c34')
egg((0,-.096,0),(.029,.032,.028),D,n=12,m=7)
for s in (-1,1):
    tube([(0,-.105,0),(.024*s,-.137,.024),(.067*s,-.167,.06)],.004,D,6,4)
    egg((.067*s,-.167,.06),(.009,.009,.009),D,n=7,m=5)
for s in (-1,1):
    group('WingL' if s<0 else 'WingR',parent=butterfly)
    def tile(pts,c,z):
        poly([(s*x,y,z) for x,y in pts],c)
    for lobe in [[(.009,-.074),(.13,-.174),(.226,-.206),(.251,-.19),(.249,-.122),(.213,-.033),(.162,.033),(.014,.058)],
                 [(.01,.013),(.157,-.004),(.182,.081),(.135,.152),(.074,.184),(.044,.17),(.009,.081)]]:
        tile(lobe,'321632',0.)
    for p in (1,-1):
        for points,c in [([(.017,-.057),(.119,-.137),(.178,-.159),(.15,-.095),(.025,-.023)],'ff931d'),
                         ([(.027,-.014),(.158,-.087),(.21,-.091),(.182,-.042),(.025,.011)],'ffb128'),
                         ([(.026,.022),(.173,-.03),(.15,.007),(.028,.041)],'ff6e24'),
                         ([(.022,.047),(.134,.018),(.155,.075),(.125,.099)],'fc701e'),
                         ([(.025,.057),(.111,.108),(.077,.15),(.047,.138)],'ffad21')]:
            tile(points,c,.003*p)
        for x,y in [(.204,-.159),(.219,-.123),(.208,-.062),(.167,.008),(.148,.111),(.114,.137)]:
            mark(s*x,y,.005*p,.011,.012,'fff4be',7)
# A fish seller's varnished blue delivery trunk with striped floats and crushed ice.
dock=set_piece("04   Fish delivery   /   one for the road","FishStand",(4.434,-1.847,0))
group("FishCase",parent=dock)
rect((0,0,.438),(2.691,1.453,.829),'245466',b=.044)
for s in (-1,1):
    for i in range(4):
        z=.156+i*.19
        rect((0,s*.752,z),(2.714,.08,.184),pick(['347386','468e9c','418795','2c7084']),b=.013)
        rect((s*1.354,0,z),(.071,1.469,.182),'2d6a7e',b=.016)
    for t in (-1,1):
        rect((1.241*s,.729*t,.447),(.148,.187,.87),'86b9b3',b=.013)
        for z in (.14,.725):
            drum((1.24*s,.833*t,z),.026,.022,'445169',9,(pi/2,0,0))
    tube([(s*1.36,-.342,.594),(s*1.44,-.287,.534),(s*1.462,-.017,.424),
          (s*1.44,.281,.534),(s*1.36,.34,.59)],.033,'e3ad69',9,4)
for j in range(7):
    rect((0,(j-3)*.23,.873),(2.812,.225,.113),pick(['bd7449','ca8758','e29658','cf7952']),b=.019)
for z in (.069,.81): rect((0,-.804,z),(2.804,.093,.078),'f0bb72',b=.012)
for i in range(24):
    x=R(-1.25,1.23); y=R(-.742,.727)
    poly([(x-.042,y,.932),(x+.123,y,.932),(x+.036,y+.016,.932)],'ad6446')
rect((0,-.82,.438),(1.308,.063,.568),'1d455a',b=.031)
rect((0,-.86,.438),(1.217,.021,.479),'f6d798',b=.021)
letters("FIS",-.137,-.879,.291,.289,'2b566b',.092)
for x in (.311,.496):
    line((x,-.879,.291),(x,-.879,.58),.026,'2b566b')
line((.311,-.879,.439),(.496,-.879,.439),.025,'2b566b')
for x in (-.906,.918):
    panel([(x-.196,.444),(x-.054,.348),(x+.189,.531),(x+.189,.328),(x-.045,.537)],-.799,PAPER)
    egg((x-.094,-.806,.442),(.019,.011,.019),D,n=7,m=5)
for j in range(4):
    loop(1.635,.087,.053+.071*j,.37-j*.019,.047,'eeb566' if j%2 else 'ca8048',24)
for j in range(2):
    x=1.527+.254*j
    spin((x,-.41,.024),[(0,.062,.062),(.064,.108,.108),(.209,.108,.108),(.218,.108,.108),
        (.361,.103,.103),(.41,.051,.051)],shade_rows([],18,['cb4130','ed5230','f06a37',PAPER,PAPER,'ffefd1']),18)
    line((x,-.41,.41),(x,-.41,.52),.021,'663947')
for i in range(2):
    cut((.897,-.014,.939+i*.003),(.804,1.235,.009),'dce1cc' if i else '9bbdbd',.124-.164*i)
for i in range(29):
    x=R(.789,1.228); y=R(-.511,.522)
    rect((x,y,.973),(.124,.111,.071),pick(['abcacc','86b1c0','cce3d7','e6edde']),(R(-.3,.2),.125,R(-1,1)),.019)

def sardine():
    # Local horizontal fish. Dark dorsal stripe, gold fins, silver belly.
    prof=[(-.388,.008,.017),(-.352,.044,.066),(-.258,.079,.122),(-.144,.087,.141),
          (-.016,.086,.139),(.126,.071,.108),(.244,.044,.064),(.329,.024,.037)]
    rings=[]; colors=[]
    for x,w,h in prof:
        ring=[]
        for i in range(24):
            a=tau*i/24
            ring.append((x,w*cos(a),h*sin(a)))
            colors.append('346589' if sin(a)>.68 else '63caca' if sin(a)>.33 else 'b0e6df' if sin(a)>-.28 else 'f8eac4')
        rings.append(ring)
    loft(rings,colors)
    panel([(.254,.0),(.452,.146),(.493,.143),(.441,.013),(.499,-.116),(.446,-.122)],0,'e58532')
    panel([(-.135,.101),(.014,.213),(.08,.098)],0,'e79b39')
    for s in (-1,1):
        egg((-.251,s*.074,.033),(.054,.023,.054),'ffdd79',n=16,m=9)
        egg((-.264,s*.096,.036),(.032,.011,.034),'282139',n=16,m=9)
        egg((-.271,s*.108,.052),(.01,.004,.01),'ffffea',n=8,m=5)
        panel([(-.125,.017),(.033,-.063),(.016,.023)],s*.092,'ffaf39')
        for i in range(4):
            x=.019+i*.045
            egg((x,s*(.086-i*.008),.029),(.009,.004,.012),'2d7887',n=7,m=5)
    tube([(-.378,-.028,-.011),(-.346,-.048,-.027),(-.302,-.064,-.029)],.006,'30405b',6)
for j in range(2):
    group("SmallFry"+str(j),(.986,.165+j*.235,1.062),(.37,.051,-.146+j*.309),dock).scale=(.79,)*3
    sardine()
group("Sardine",(.906,-.259,1.127),(0,0,.172),dock)
sardine()
finish()

# Keep the neutral model ready for sculpting and the sets available in the Outliner.
for kit in kits:
    for part in kit.objects: part.hide_set(True)
scene.render.resolution_x,scene.render.resolution_y=1600,900
bpy.context.view_layer.update()
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D': continue
        space=area.spaces.active
        space.overlay.show_overlays=False
        space.shading.color_type='VERTEX'
        space.shading.light='FLAT'
        space.region_3d.view_location=(0,0,1.05)
        space.region_3d.view_rotation=(V((0,0,1.05))-V((3.85,-4.2,2.6))).to_track_quat('-Z','Y')
        space.region_3d.view_perspective='ORTHO'
        space.region_3d.view_distance=4.
bpy.context.preferences.filepaths.save_version=0
bpy.ops.export_scene.gltf(filepath=str(root/'game'/'models'/'Rounds.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_materials='NONE',export_yup=True)
leg_armature()
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'Rounds.blend'),compress=True)
