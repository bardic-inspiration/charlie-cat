"""An afternoon on the roof above Giovanni's. Painted scenery behind a sunlit parapet."""
actor('Roof')
part('Sky')
panel([(-8,-2),(8,-2),(8,5),(-8,5)],5,'6babb3')
for x,z,r in [(-1.32,1.19,.63),(.82,1.72,.67),(1.63,1.04,.37),(-.15,.907,.36)]:
    for u,v,k in [(-.38,0,.77),(.03,.087,.81),(.49,.052,.62)]:
        egg((x+u*r,4.8,z+v),(k*r,.038,r*.16),'fff1cd',n=20,m=8)
for layer,y in enumerate([4.,3.3,2.6]):
    for i in range(-6,6):
        x = i*.587+.32*layer
        top = R(.39,.94)-layer*.172
        paint = pick([['908187','b29987','b98573'],['9d6554','c18d75','946d68'],
                      ['8b4d3e','a35e4f','77575b']][layer])
        rect((x,y,top-1),(.589,.27,2),paint)
        rect((x,y,top),(.618,.338,.054),tint(paint,.88))
        rect((x+.167,y,top+.054),(.134,.225,.125),paint)
        for j in range(3):
            for k in range(3):
                rect((x+.158*(j-1),y-.14,top-.172-.249*k),(.081,.025,.129),
                     tint(paint,pick([.64,.71,.94,1.27])))
        if i%5==layer-1 or i==layer-3:
            # A TV aerial with an offset mast and paired crosspieces.
            mast = x-.113
            line((mast,y,top),(mast-.013,y,top+.357),.007,'574256')
            for j in range(3):
                width = .146-.031*j
                beam((mast-width,y,top+.345-.052*j),(mast+width,y,top+.304-.052*j),.009,'59475a')
        if layer==2 and i%2==0:
            for floor in range(3):
                z = top-.249*floor-.223
                rect((x,y-.214,z),(.501,.16,.021),'663f40')
                for j in range(6):
                    line((x+.093*(j-2.5),y-.296,z),(x+.093*(j-2.5),y-.296,z+.109),.006,'533e44')
                beam((x-.251,y-.296,z+.109),(x+.251,y-.296,z+.109),.012,'523643')
                beam((x-.131,y-.303,z),(x+.102,y-.303,z-.252),.029,'513546')
    if layer == 1:
        for x,z in [(-1.074,.958),(1.425,.781)]:
            for s in sides:
                beam((x+s*.092,y,z-.44),(x+s*.127,y,z),.023,'9e6963')
            drum((x,y,z+.135),.145,.31,'b4745e',20)
            drum((x,y,z+.329),.19,.124,'93605d',20,r2=.01)
            for h in [.048,.208]:
                loop(x,y,z+h,.145,.011,'674754')
            for s in sides:
                beam((x+s*.125,y,z-.413),(x-s*.125,y,z),.014,'694653')
for i in range(2):
    tube([(x,2.15,.233+.108*i+.058*(x-.32)**2-.048*i*x) for x in np.linspace(-4,4,36)],
         .006,'674255',7)
part('Ledge')
rect((0,0,-.106),(8,2.23,.208),'d59165',b=.015)
for i in range(-4,5):
    rect((i+.294,0,-.042),(.995,2.24,.084),pick(['b7815d','c28a65','ad745e']),b=.009)
    for j in range(18):
        mark(i+R(-.191,.78),R(-1.09,1.09),.001,R(.021,.087),.009,
             pick(['d69771','a56452','ce906a']),7,jitter=.37)
    rect((i-.04,-.002,-.296),(.992,2.139,.214),pick(['ad6354','bc7159','a6594c']),b=.011)
