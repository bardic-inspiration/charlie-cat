extends "res://places/place.gd"
## The drainage ditch. Knock on the pipe and it coughs up a rubber duck, which rides the
## stream over the lip into the river and turns up in the pipe again.

## The painted water, from upstream to the river's edge.
const STREAM: Array[Vector3] = [Vector3(-7.4,.012,2.35),Vector3(-4.2,.012,2.8),Vector3(-1.6,.012,3.),Vector3(.8,.012,2.92),Vector3(2.9,.012,2.8),Vector3(4.3,.012,2.65),Vector3(5.1,.012,2.6)]
const BROOK: Array[Vector3] = [Vector3(3.2,.012,-.7),Vector3(3.3,.012,-.3),Vector3(3.6,.012,.5),Vector3(3.75,.012,1.4),Vector3(4.05,.012,2.3)]
const RIVER: Array[Vector3] = [Vector3(5.7,-.85,5.),Vector3(6.4,-.85,2.),Vector3(6.6,-.85,-1.),Vector3(6.3,-.85,-4.5)]
## The duck's way down, and the lump's way along the pipe.
const DRIFT: Array[Vector3] = [Vector3(3.24,-.07,-.8),Vector3(3.4,-.07,.05),Vector3(3.68,-.07,1.1),Vector3(4.1,-.07,2.15),Vector3(4.75,-.07,2.52),Vector3(5.3,-.07,2.55)]
const RUN: Array[Vector3] = [Vector3(.92,1.2,-2.82),Vector3(1.4,1.2,-2.82),Vector3(1.95,1.2,-2.82),Vector3(2.28,1.42,-2.92),Vector3(2.32,1.9,-3.05)]
const MOUTH := Vector3(2.64,1.76,-2.16)
const LANDING := Vector3(3.24,0,-.8)
const PLUNGE := Vector3(5.8,-.87,2.3)
## When the water bursts out and runs dry. When the duck lands, goes over the lip, hits the
## river and comes back.
const BURST := 2.05
const DRY := 3.72
const LAND := 2.72
const OVER := 4.95
const DIVE := 5.4
const BACK := 6.9

func _init() -> void:
    title="The Drainage Ditch"
    mischief="Knock on the pipe"
    length=8.
    lamps=[Vector4(-4.14,1.1,-.86,1.9),Vector4(.36,3.,-1.6,2.6),Vector4(-2.95,1.15,1.1,.9),Vector4(-4.1,3.1,-4.7,1.1)]
    shots={
        "Wide": [Vector3(0,1.15,0),34.,-22.5,12.6],
        "Bird's-eye": [Vector3(.1,.8,-.3),47.,-22.,15.3],
        "Close": [Vector3(2.65,1.1,.1),30.,-20.,9.8],
        "Tunnel": [Vector3(-.45,1.5,0),10.,6.,7.],
    }

static func along(path: Array[Vector3], u: float) -> Vector3:
    var k := clampf(u,0.,.9999)*(path.size()-1)
    var i := int(k)
    return path[i].cubic_interpolate(path[i+1],path[maxi(i-1,0)],path[mini(i+2,path.size()-1)],k-i)

static func fall(s: float) -> Vector3:
    return MOUTH.lerp(LANDING,s)+Vector3(0,1.76*(s-s*s),0)

func show_part(name_: String, size: float) -> Node3D:
    var p := part(name_)
    p.visible=size>.02
    if p.visible: p.scale*=size
    return p

## A drop thrown from a place, drawn out along its path.
func throw(name_: String, from: Vector3, speed: Vector3, pull: float, s: float, size: float) -> void:
    var drop := show_part(name_,size)
    if not drop.visible: return
    var heading := speed-Vector3(0,2.*pull*s,0)
    drop.position=from+speed*s-Vector3(0,pull*s*s,0)
    drop.quaternion=Quaternion(Vector3.DOWN,heading.normalized())
    drop.scale*=Vector3(1.,1.+.12*heading.length(),1.)

## A piece of the pour, laid along the fall between two points of it.
func lay(p: Node3D, from: float, to: float, a: float, b: float, girth: float) -> void:
    var now := fall(to)-fall(from)
    var was := fall(b)-fall(a)
    p.quaternion=Quaternion(was.normalized(),now.normalized())*p.quaternion
    p.scale=Vector3(girth,now.length()/was.length(),girth)
    p.position=fall(from)

func idle(time: float) -> void:
    for i in 26:
        var path := STREAM if i<14 else BROOK if i<19 else RIVER
        var u := fposmod(i*.618+time*(.045 if i<14 else .13 if i<19 else .035),1.)
        var at := along(path,u)
        var ahead := along(path,u+.02)-along(path,u-.02)
        var side := Vector3(-ahead.z,0,ahead.x).normalized()
        var p := part("ActRipple%d"%i)
        p.position=at+side*sin(i*2.4)*(.5 if i<14 else .28 if i<19 else .7)
        p.rotation.y=(atan2(-ahead.z,ahead.x) if i<19 else -.35)+.12*sin(time*1.7+i)
        p.scale=Vector3.ONE*maxf(.02,sqrt(sin(PI*u)))*(1.+.12*sin(time*2.3+i*1.9))
    var boat := part("ActBoat")
    boat.position+=Vector3(.03*sin(time*.9),.012*sin(time*2.1),0)
    boat.rotation+=Vector3(.05*sin(time*2.1+1.),.12*sin(time*.7),.06*sin(time*1.6))
    # The leak: a drop swells, lets go and rings the bucket.
    var c := fposmod(time,1.9)
    var leak := show_part("ActLeak",smoothstep(0.,1.1,c) if c<1.5 else 0.)
    leak.position.y-=.44*pow(clampf((c-1.2)/.3,0.,1.),2.)
    var w := (c-1.5)/.4
    show_part("ActLeakRing",clampf(w*1.9,0.,1.9) if w>0. and w<1. else 0.)
    part("ActDuck").visible=true
    part("ActLump").visible=true
    for pair in [["Gush",6],["Fleck",8],["Spray",10],["Ring",3],["Drip",4]]:
        for i in pair[1]: part("Act%s%d"%[pair[0],i]).visible=false
    for name_ in ["ActTail","ActCrown","ActFoam"]: part(name_).visible=false
    # Froth where the stream comes down, never still.
    for i in 4:
        var froth := part("ActFroth%d"%i)
        froth.position+=Vector3(.03*sin(time*1.9+i*2.),.02*sin(time*3.1+i*1.7),0)
        froth.scale*=1.+.12*sin(time*2.6+i*2.3)

func act(t: float) -> void:
    _pipe(t)
    _water(t)
    _duck(t)
    part("ActCone").rotation.z-=.2*ring(t,LAND+.12,12.,3.)
    part("ActSign").rotation.z+=.09*ring(t,LAND+.05,13.,2.6)+.07*ring(t,OVER,15.,3.)

## Two knocks, a lump on its way along, a shiver that builds, a burp, the burst and a hiccup.
func _pipe(t: float) -> void:
    var p := part("ActPipe")
    var shiver := smoothstep(.9,1.95,t)*(1.-smoothstep(BURST,3.7,t))
    p.rotation.y+=.035*ring(t,.12,46.,9.)+.035*ring(t,.42,46.,9.)+.075*shiver*sin(t*71.)
    p.rotation.x+=.05*shiver*sin(t*57.+1.)
    var swell := .2*beat(t,1.3,1.95,BURST,BURST+.12)-.1*beat(t,BURST,BURST+.09,BURST+.12,BURST+.4)+.1*ring(t,BACK+.02,20.,6.)+.09*ring(t,1.42,30.,8.)
    p.scale*=Vector3(1.+swell,1.+swell,1.-swell*.8)
    var u := smoothstep(.55,1.45,t)
    var lump := part("ActLump")
    lump.position=along(RUN,u if t<1.6 else 0.)
    lump.scale*=1.+.25*sin(t*24.)*beat(t,.55,.7,1.3,1.45)
    lump.visible=t<1.45 or t>BACK
    part("ActWheel").rotation.z-=5.*smoothstep(.5,1.9,t)+TAU*2.*smoothstep(1.9,3.2,t)-(5.+TAU*2.)*smoothstep(5.,7.9,t)

func _water(t: float) -> void:
    # A drip or two first, then the pour: its front runs down the fall, and later its tail.
    for i in 2:
        var s: float=t-(1.2 if i==0 else 1.62)
        if s>0. and s<.72:
            var drip := show_part("ActDrip%d"%i,smoothstep(0.,.3,s))
            drip.position.y-=1.55*pow(clampf((s-.3)/.42,0.,1.),2.)
    var front := clampf((t-BURST)/(LAND-BURST),0.,1.)
    var tail := maxf(0.,(t-DRY)/.62)
    var weak := 1.-.3*smoothstep(DRY-.5,DRY+.5,t)
    for i in 6:
        var from := maxf(i/6.,tail)
        var to := minf(front,(i+1)/6.)
        if to-from<.01: continue
        var p := show_part("ActGush%d"%i,1.)
        lay(p,from,to,i/6.,(i+1)/6.,weak*(.75+.25*smoothstep(0.,.25,front-i/6.))+.05*sin(t*27.-i*1.7)*(1.-smoothstep(DRY-.3,DRY,t)))
    # It narrows to a point behind, and a few drops come after it, each thrown less far.
    if tail>0. and tail<1.4:
        lay(show_part("ActTail",1.),tail-.45,minf(tail+.03,1.),0.,1./3.,weak)
    for i in 4:
        var s: float=(t-DRY-[.3,.4,.54,.78][i])/.67
        if s>0. and s<.95:
            var reach := [.95,.75,.45,.12][i] as float
            var from := MOUTH.lerp(Vector3(2.65,1.52,-2.12),i/3.)
            throw("ActDrip%d"%i,from,Vector3(.6,0,1.36)*reach,from.y,s,(.85-.12*i)*smoothstep(0.,.15,s))
    for i in 8:
        var s := (t-BURST)/.67+i*.37
        s-=floorf(s)
        if s>front-.05 or s<tail+.08 or s>.95: continue
        var way := (fall(s+.01)-fall(s-.01)).normalized()
        var out := Vector3(-.3,.5,.81).slide(way).normalized().rotated(way,1.1*sin(i*2.4))
        var fleck := show_part("ActFleck%d"%i,1.)
        fleck.position=fall(s)+out*weak*(.25+.05*s)
        fleck.quaternion=Quaternion(Vector3.UP,way)
    # A crown where the duck comes down, and foam for as long as the water does.
    for hit in [[LANDING,LAND,1.2,4.2,1.],[PLUNGE,DIVE,.9,DIVE+.35,.8]]:
        var at: Vector3=hit[0]
        var s: float=t-hit[1]
        if s<-.05 or (at==LANDING and t>=OVER): continue
        var crown := show_part("ActCrown",hit[2]*beat(s,-.02,.15,.17,.44))
        if crown.visible:
            crown.position=at+Vector3(0,-.06,0)
            crown.scale.y*=(1.+.7*beat(s,0.,.15,.18,.42))*(1. if at==LANDING else .66)
        var foam := show_part("ActFoam",hit[4]*beat(t,hit[1]-.03,hit[1]+.15,hit[3],hit[3]+.6))
        if foam.visible:
            foam.position=at+Vector3(0,.02,0)
            foam.rotation.y=t*2.1
            foam.scale*=Vector3(1.+.06*sin(t*19.),1.+.3*sin(t*23.),1.+.06*cos(t*17.))
    for i in 10:
        var a := i*2.4
        if t>=OVER:
            var s := t-DIVE-i*.012
            var high := .75+.25*sin(i*4.1)
            if s>0. and s<.62: throw("ActSpray%d"%i,PLUNGE,Vector3(cos(a)*1.25,4.2*high,sin(a)*.9),7.,s,1.1*sin(PI*s/.62)-.1)
            continue
        var s := t-LAND-i*.061
        var n := floorf(s/.62)
        s-=n*.62
        if n<0. or LAND+i*.061+(n+1.)*.62>4.6: continue
        a+=n*1.3
        var far := 1.5 if n<1. else .9
        throw("ActSpray%d"%i,LANDING,Vector3(cos(a)*1.5,4.,sin(a)*1.1)*far,6.2*far,s,1.3*sin(PI*s/.62)-.12)
    # Rings run out from the pour, one after another, then from the dive. Each hides as it starts again.
    for i in 3:
        var s := (t-LAND-i*.27)/.81
        var at := LANDING
        if t<OVER:
            if s<0. or LAND+i*.27+(floorf(s)+1.)*.81>OVER: continue
            s-=floorf(s)
        else:
            s=(t-DIVE-i*.24)/1.05
            at=PLUNGE
        if s<0. or s>.94: continue
        var p := show_part("ActRing%d"%i,.4+1.5*s)
        p.position=at+Vector3(0,.02-.05*pow(s,4.),0)
        p.scale.z*=.72

func _duck(t: float) -> void:
    var duck := part("ActDuck")
    var home := duck.position
    var turn := duck.rotation
    if t<LAND:
        # Jiggles in the mouth, is sucked back as the pipe draws breath, then flies.
        var shiver := smoothstep(.9,1.95,t)*(1.-smoothstep(BURST,BURST+.12,t))
        duck.position+=Vector3(.02*sin(t*71.),.03*absf(sin(t*31.)),0.)*shiver+Vector3(-.07,0,-.2)*smoothstep(1.75,1.98,t)
        duck.rotation.z+=.12*shiver*sin(t*43.)+.1*ring(t,.12,30.,7.)+.1*ring(t,.42,30.,7.)
        var s := maxf(0.,(t-BURST)/(LAND-BURST))
        duck.position=duck.position.lerp(fall(s)+Vector3(0,.2,.1).lerp(DRIFT[0]-LANDING,s),smoothstep(0.,.3,s))
        duck.rotation.x+=.75*sin(PI*pow(s,1.4))+.35*s
        duck.rotation.y+=.5*s
        duck.scale*=Vector3(1.-.14*sin(PI*s),1.-.1*sin(PI*s),1.+.2*sin(PI*s))
    elif t<BACK:
        var s := t-LAND
        var u := clampf(s/(OVER-LAND),0.,1.)
        u=.82*u+.18*u*u*u
        duck.position=along(DRIFT,u)
        var dunk := .62*beat(s,0.,.1,.14,.42)-.2*beat(s,.3,.48,.5,.75)
        duck.position.y+=-dunk+.045*sin(s*8.)*smoothstep(.6,1.,s)
        duck.rotation=turn+Vector3(.35*(1.-smoothstep(0.,.3,s))+.1*sin(s*6.3),.5+.75*sin(s*2.1),.15*sin(s*7.7))
        # Over the lip nose first and under. It pops up again, and the river takes it away.
        var over := clampf((t-OVER)/(DIVE-OVER),0.,1.)
        var wet := maxf(0.,t-DIVE)
        duck.position=duck.position.lerp(Vector3(PLUNGE.x,duck.position.y,PLUNGE.z),over)
        duck.position.y+=-.88*over*over-.8*beat(wet,0.,.13,.16,.38)+.3*beat(wet,.26,.44,.48,.72)
        duck.position+=Vector3(2.9,0,-1.3)*pow(clampf((wet-.42)/1.08,0.,1.),1.8)
        duck.rotation.x+=1.1*over*(1.-smoothstep(.05,.4,wet))
    else:
        var s := t-BACK
        var out := 1.-exp(-s*7.5)*cos(s*15.)
        duck.visible=s>.017
        duck.position=home+Vector3(-.17,0,-.46)*(1.-out)
        duck.scale*=lerpf(.7,1.,smoothstep(0.,.12,s))
        duck.scale*=Vector3(1.-.16*ring(s,.05,19.,6.),1.+.2*ring(s,.05,19.,6.),1.)
        duck.rotation.z+=.16*ring(s,.1,14.,4.)

func gaze(t: float) -> Vector2:
    var up := beat(t,.1,.4,2.6,3.)
    var after := beat(t,2.6,3.,BACK-.4,BACK)
    var again := beat(t,BACK-.1,BACK+.2,7.5,7.95)
    return Vector2(.5*up+(.55-.1*smoothstep(3.,5.,t))*after+.5*again,-.12*up+.14*after-.1*again)
