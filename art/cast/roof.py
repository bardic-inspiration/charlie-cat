"""An afternoon on the roof above Giovanni's. Painted scenery behind a sunlit parapet."""
actor('Roof')
part('Sky')
panel([(-8,-2),(8,-2),(8,5),(-8,5)],5,'f8d7a8')
for x,z,r in [(-1.32,1.19,.63),(.82,1.72,.67),(1.63,1.04,.37),(-.15,.907,.36)]:
    for u,v,k in [(-.38,0,.77),(.03,.087,.81),(.49,.052,.62)]:
        egg((x+u*r,4.8,z+v),(k*r,.038,r*.16),'fff1cd',n=20,m=8)
for layer,y in enumerate([4.,3.3,2.6]):
    for i in range(-6,6):
        x = i*.587+.32*layer
        top = R(.37,1.16)-layer*.198
        paint = pick([['dca389','dbb297','dca78f'],['bb8780','cea290','c18875'],
                      ['aa6562','b87a66','8e6968']][layer])
        rect((x,y,top-1),(.589,.27,2),paint)
        rect((x,y,top),(.618,.338,.054),tint(paint,.88))
        rect((x+.167,y,top+.054),(.134,.225,.125),paint)
        for j in range(3):
            for k in range(3):
                rect((x+.158*(j-1),y-.14,top-.172-.249*k),(.081,.025,.129),
                     tint(paint,pick([.84,.87,1.09,1.22])))
    if layer == 1:
        for x,z in [(-1.074,.958),(1.425,.781)]:
            for s in sides:
                beam((x+s*.092,y,z-.44),(x+s*.127,y,z),.023,'9e6963')
            drum((x,y,z+.135),.145,.31,'b4745e',20)
            drum((x,y,z+.329),.19,.124,'93605d',20,r2=.01)
            for h in [.048,.208]:
                loop(x,y,z+h,.145,.011,'996162')
for i in range(2):
    tube([(x,2.31,.664+.23*i+.112*(x-.12)**2-.065*i*x) for x in np.linspace(-3,3,25)],
         .006,'976661',7)
part('Ledge')
rect((0,0,-.106),(8,2.23,.208),'d59165',b=.015)
for i in range(-4,5):
    rect((i+.294,0,-.042),(.995,2.24,.084),pick(['e1a478','e4ac7a','dda17a']),b=.009)
    for j in range(18):
        mark(i+R(-.191,.78),R(-1.09,1.09),.001,R(.021,.087),.009,
             pick(['f0b784','d59267','ecc28d']),7,jitter=.37)
    rect((i-.04,-.002,-.296),(.992,2.139,.214),pick(['ad6354','bc7159','a6594c']),b=.011)
