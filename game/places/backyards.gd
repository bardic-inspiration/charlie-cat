extends "res://places/place.gd"
## The washing hangs from ActWashing, whose own frame runs along the line: x to the pole,
## y up and z toward the camera. The shorts move in that frame, two halves and two cuffs.

const POP := .95
const SLIP := 2.2
const LAND := 4.2
const GUST := 5.6
const HOME := 6.8
## The middle of the cloth and the peg that holds, from the middle of the waistband.
const MIDDLE := Vector3(0,-.5,0)
const CORNER := Vector3(.5,.05,0)
## The roof's slope, which the two halves fold to.
const SLOPE := .683
const SWAY := {"ActShirt":0.,"ActSockA":1.1,"ActSockB":1.7,"ActSheet":2.6,"ActShorts":-.8}
const FLYAWAYS := ["ActLeafA","ActLeafB","ActLeafC","ActLeafD","ActLeafE"]
var perch: Transform3D
var ground: float

func _init() -> void:
    title="Backyards"
    mischief="Steal the shorts"
    length=7.9
    shots={
        "Wide":[Vector3(0,1.17,0),34.,-22.5,12.8],
        "Bird's-eye":[Vector3(0,.8,-.3),47.,-30.,15.3],
        "Close":[Vector3(1.55,1.6,-.5),32.,-22.5,8.8],
        "Garage":[Vector3(-2.9,1.35,-.5),31.,-24.,9.6],
    }
    lamps=[Vector4(.1,1.7,-2.7,2.1),Vector4(-1.05,2.1,-2.9,1.7),Vector4(3.1,.3,.6,1.25),Vector4(-4.1,2.5,-.8,1.7),Vector4(3.2,.9,-4.5,1.6)]

func enter(model: Node3D) -> void:
    super(model)
    var wash := part("ActWashing").transform
    perch=wash.affine_inverse()*part("Doghouse").transform*part("ActPerch").transform
    ground=-wash.origin.y+.06
    part("LeavesShade").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

func idle(time: float) -> void:
    for name_: String in SWAY:
        var at := time*1.7+float(SWAY[name_])
        part(name_).rotation.x+=.07+.06*sin(at)+.025*sin(at*2.3)
    part("ActSheetHem").rotation.x+=.05+.09*sin(time*1.7+1.7)
    for side: String in ["L","R"]:
        part("ActSleeve"+side).rotation.x+=.1*sin(time*1.7-.7)
        part("ActCuff"+side).rotation.x+=.07*sin(time*1.7-1.6)
    part("ActScarf").rotation.x-=.03+.025*sin(time*1.4)
    part("ActScarf").rotation.z+=.02*sin(time*1.1)
    part("ActPinwheel").rotate_object_local(Vector3.BACK,-time*2.1-.8*sin(time*.7))
    part("ActDuck").position.y+=.015*sin(time*1.9)
    part("ActDuck").rotation+=Vector3(.05*sin(time*1.9+1.),.3*sin(time*.4),.05*sin(time*1.5))

func act(t: float) -> void:
    # A breath of wind to start it, and a gust to put it right.
    var wind := .3*beat(t,0.,.5,1.,1.7)+beat(t,GUST-.3,GUST+.25,HOME-.2,length-.1)
    for name_: String in SWAY:
        if name_!="ActShorts": part(name_).rotation.x+=wind*(.42+.16*sin(t*8.+float(SWAY[name_])))
    part("ActSheetHem").rotation.x+=wind*(.3+.25*sin(t*8.-1.))
    for side: String in ["L","R"]: part("ActSleeve"+side).rotation.x+=wind*.3*sin(t*9.)
    part("ActPinwheel").rotate_object_local(Vector3.BACK,-TAU*3.*smoothstep(GUST-.3,length,t))

    var pull := _pull(t)
    part("ActLine").scale.y=1.+pull
    for name_: String in SWAY: _sag(name_,pull)
    _sag("ActPegA",pull)
    _sag("ActPegB",pull)
    part("ActPegB").rotation.z+=.5*ring(t,SLIP,26.,4.)
    _peg(t)
    _shorts(t)
    for i in FLYAWAYS.size(): _flyaway(part(FLYAWAYS[i]),clampf((t-GUST-.05*i)/(1.75+.08*i),0.,1.),i)

## The line sags, trembles, springs up when the shorts let go and dips as they come back.
func _pull(t: float) -> float:
    return .85*beat(t,.05,.6,POP-.05,POP+.12)+.08*sin(t*44.)*beat(t,.3,.6,POP-.05,POP+.05) \
        +.28*beat(t,POP,POP+.3,SLIP-.05,SLIP+.05)-.45*ring(t,SLIP,15.,3.4)+.6*ring(t,HOME,15.,4.6)

func _sag(name_: String, pull: float) -> void:
    part(name_).position.y+=rest[part(name_)].origin.y*pull

## The first peg pings off, lies in the grass, and rides the gust back up.
func _peg(t: float) -> void:
    var peg := part("ActPegA")
    var s := t-POP
    if s<=0. or t>=HOME: return
    var clip: Vector3=rest[peg].origin
    var from := clip*Vector3(1.,1.+_pull(POP),1.)
    var fall := 1.12
    var to := Vector3(from.x-.75,ground,1.75)
    var u := minf(s/fall,1.)
    var at := from.lerp(to,u)
    at.y=lerpf(from.y,to.y,u)+4.6*fall*fall*u*(1.-u)*.62+bounce(t,POP+fall,.3,10.,4.5)
    var spin := 13.*u*(1.-.3*u)
    var back := smoothstep(GUST+.1,HOME,t)
    at=at.lerp(clip,back)+Vector3(-.3,1.1,.5)*sin(PI*back)
    peg.position=at
    peg.rotation+=Vector3(PI*.5*u*(1.-back),0,spin*(1.-back))

func _shorts(t: float) -> void:
    var node := part("ActShorts")
    var at_rest: Transform3D=rest[node]
    var home := Transform3D(Basis.IDENTITY,Vector3(at_rest.origin.x,node.position.y,0))
    var to := home
    var fold := 0.
    var cuffs := Vector2.ZERO
    if t<POP:
        to.basis=Basis(Vector3.RIGHT,.1*sin(t*30.)*beat(t,.3,.6,POP,POP+.1))
    elif t<SLIP:
        to=_hung(t,home)
        fold=-.35*smoothstep(POP,POP+.35,t)+.3*ring(t,POP,9.,2.)
        cuffs=Vector2(.35,.2)*ring(t,POP+.1,9.,2.2)
    elif t<LAND:
        var u := (t-SLIP)/(LAND-SLIP)
        to=_flutter(u,_hung(SLIP,home))
        var loose := 1.-smoothstep(.8,1.,u)
        fold=lerpf(-.35,.5*sin(u*19.),smoothstep(0.,.2,u))*loose+SLOPE*.4*(1.-loose)
        cuffs=Vector2(sin(u*17.),sin(u*17.+.9))*.45*smoothstep(0.,.15,u)*loose-Vector2.ONE*.35*(1.-loose)
    else:
        # Down with a flop. The legs swing over the edge, hang a moment and lift with the gust.
        var stir := smoothstep(GUST-.4,GUST,t)
        fold=SLOPE*(.4+.6*smoothstep(LAND,LAND+.12,t))+.3*ring(t,LAND+.06,17.,5.)
        cuffs=Vector2(_flop(t,LAND),_flop(t,LAND+.07))
        to=perch
        to.origin.y+=.05*ring(t,LAND,17.,6.)
        fold+=(-.5+.3*sin(t*24.))*stir
        cuffs=cuffs.lerp(Vector2(sin(t*23.),sin(t*23.+1.))*.5-Vector2.ONE*.3,stir)
        if t>GUST:
            var u := minf((t-GUST)/(HOME-GUST),1.)
            to=_carried(u,home)
            fold=lerpf(fold,.35*sin(t*20.),smoothstep(0.,.3,u))*(1.-smoothstep(.75,1.,u))
            cuffs*=1.-smoothstep(.75,1.,u)
        if t>=HOME:
            to.basis=Basis(Vector3.RIGHT,.5*ring(t,HOME,11.,3.6))
            cuffs=Vector2.ONE*.6*ring(t,HOME+.05,11.,3.6)
    var hold := beat(t,0.,.35,length-.5,length-.02)
    node.transform=node.transform.interpolate_with(to,hold)
    var splay := .28*beat(t,LAND,LAND+.3,GUST-.2,GUST+.2)
    _shape("L",-fold,Vector2(cuffs.x,-splay),hold)
    _shape("R",fold,Vector2(cuffs.y,splay),hold)

## Hanging from one peg, they swing down until the middle is under it.
func _hung(t: float, home: Transform3D) -> Transform3D:
    var s := t-POP
    var turn := Basis(Vector3.BACK,.85*(1.-exp(-2.4*s)*(cos(5.4*s)+.44*sin(5.4*s))))
    return Transform3D(turn,home.origin+CORNER-turn*CORNER)

## Three slow swings to and fro like a falling leaf, turning face up at the end.
func _flutter(u: float, from: Transform3D) -> Transform3D:
    var e := u*u*1.08/(u+.08)
    var swing := TAU*1.5*e
    var room := sqrt(1.-e)*smoothstep(0.,.12,e)
    var a := from*MIDDLE
    var b := perch*MIDDLE
    var middle := a.lerp(b,smoothstep(0.,.6,e))
    # A breath lifts them clear of the ridge, and they come down in front of it.
    middle.y=lerpf(a.y,b.y,e*e)+.36*sin(PI*e)+.1*absf(sin(swing))*room
    middle+=Vector3(.85*sin(swing)*room,0,.3*sin(PI*e))
    var turn := from.basis.slerp(Basis.IDENTITY,smoothstep(0.,.2,e))
    turn=Basis(Vector3.UP,.45*sin(swing+.8)*room)*Basis(Vector3.BACK,.6*sin(swing)*room)*turn
    turn=turn.slerp(perch.basis,smoothstep(.6,1.,e))
    return Transform3D(turn,middle-turn*MIDDLE)

## Up off the roof, once round, and back under the line.
func _carried(u: float, home: Transform3D) -> Transform3D:
    var e := smoothstep(0.,1.,u)
    var a := perch*MIDDLE
    var b := home*MIDDLE
    var middle := a.bezier_interpolate(a+Vector3(.7,1.,1.3),b+Vector3(.5,1.3,1.1),b,e)
    var turn := Basis(Vector3.UP,TAU*smoothstep(.1,.95,u))*perch.basis.slerp(Basis.IDENTITY,smoothstep(0.,.55,u))
    return Transform3D(turn,middle-turn*MIDDLE)

func _flop(t: float, at: float) -> float:
    return lerpf(-.35,.95,smoothstep(at,at+.22,t))+.7*ring(t,at+.16,12.,4.)

## Folds one half about the middle seam. Its cuff bends along the hem line and splays outward.
func _shape(side: String, fold: float, bend: Vector2, hold: float) -> void:
    part("ActHalf"+side).basis=Basis(Vector3.UP,fold*hold)
    var cuff := part("ActCuff"+side)
    cuff.basis=cuff.basis.slerp(Basis(Vector3.RIGHT,bend.x)*Basis(Vector3.BACK,bend.y),hold)

## A fallen leaf that the gust takes round in a loop and puts back.
func _flyaway(leaf: Node3D, u: float, i: int) -> void:
    var e := smoothstep(0.,1.,u)
    leaf.position+=Vector3(sin(TAU*e)*(.7+.12*i),sin(PI*e)*(1.5+.3*i),(1.-cos(TAU*e))*-(.4+.1*i))
    leaf.rotation+=Vector3(TAU*2.*e,TAU*e,0)

func gaze(t: float) -> Vector2:
    var up := Vector2(.42,-.22)
    var down := Vector2(.5,.02)
    var look := up*beat(t,.15,.5,SLIP+.3,LAND-.2)+down*beat(t,SLIP+.3,LAND-.2,LAND+.35,LAND+.6)
    look.x+=.14*sin((t-SLIP)*4.7)*beat(t,SLIP,SLIP+.3,LAND-.5,LAND)
    return look+up*beat(t,GUST-.05,GUST+.4,HOME+.3,length-.1)
