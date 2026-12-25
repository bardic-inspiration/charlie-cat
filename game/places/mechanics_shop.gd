extends "res://places/place.gd"
## The top tire of a stack goes for a roll, bonks Ralph's drum and finds its own way home.

const RADIUS := .47
const HALF := .14
## When it slips, drops, lands, bonks, lies flat, gets up, sets off home, jumps and arrives.
const SLIP := .9
const DROP := 1.25
const LAND := 1.65
const BONK := 3.05
const FLAT := 4.65
const RISE := 5.3
const LEAVE := 5.62
const JUMP := 7.
const HOME := 7.45
## The two trips across the lot, as curves over the ground.
const OUT := [Vector2(-3.33,.185),Vector2(-1.9,1.08),Vector2(0,3.),Vector2(2.15,2.05)]
const BACK := [Vector2(1.4,2.5),Vector2(-.3,2.95),Vector2(-2.2,1.7),Vector2(-3.33,.185)]
const HIT := Vector3(.915,0,-.404)

func _init() -> void:
    title="The mechanic's shop"
    mischief="Tip the tires"
    length=8.
    lamps=[Vector4(-3.1,.6,-3.1,2.5),Vector4(-3.22,2.5,-2.8,1.7),Vector4(3.7,2.1,-1.7,1.9),Vector4(3.,1.55,1.9,1.7),Vector4(.8,2.6,-3.,1.5)]
    shots={
        "Wide": [Vector3(0,1.05,0),34.,-22.5,12.6],
        "Bird's-eye": [Vector3(0,.8,-.3),47.,-30.,15.3],
        "Close": [Vector3(1.25,.72,.2),30.,-20.,10.6],
        "Ralph's corner": [Vector3(3.85,.95,1.3),31.,-22.,5.8],
        "The way up": [Vector3(-1.2,2.05,-2.3),38.,-28.,10.4],
    }

func enter(model: Node3D) -> void:
    super(model)
    part("LeavesOverhead").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

func idle(time: float) -> void:
    part("ActTroubleLight").rotation.x+=.05*sin(time*1.3)
    part("ActEngine").rotation.x+=.018*sin(time*.9)
    part("ActEngine").rotation.y+=.05*sin(time*.37)
    part("ActWheel").rotation.z-=time*.35
    _plunge(.02*sin(time*.8))

func act(t: float) -> void:
    _stack(t)
    var pose_ := _tire(t)
    var tire := part("ActRunaway")
    var turned := Basis(Quaternion(Vector3.UP,pose_[1])*Quaternion(Vector3.UP,pose_[2]))
    tire.transform=Transform3D(Basis.from_scale(Vector3(1.+.5*pose_[3],1.-pose_[3],1.+.5*pose_[3]))*turned,pose_[0]-Vector3(0,RADIUS*pose_[3],0))
    _drum(t)
    for i in 12:
        var at := BONK+.03+.021*(i*5%12)
        part("ActHub%d"%i).rotation.z+=(.34 if i%2 else -.38)*ring(t,at,17.+i%4*2.,1.7)
    part("ActHubcaps").rotation.z+=.05*ring(t,BONK+.05,11.,1.5)
    _contraption(t)

## The loose tires under the runaway lean with it, and give when it lands back on them.
func _stack(t: float) -> void:
    for i in 2:
        var tire := part("ActTire%d"%i)
        tire.position+=_sway(t)*(.4+.4*i)
        tire.rotation.z+=(.06+.07*i)*_wobble(t)
        tire.position.y-=(.02+.02*i)*ring(t,HOME,20.,7.)

static func _wobble(t: float) -> float:
    return smoothstep(0.,.75,t)*(1.-smoothstep(.85,1.3,t))*sin(t*16.3)-.4*ring(t,HOME,17.,7.)

static func _sway(t: float) -> Vector3: return Vector3(-.53,0,.85)*.12*_wobble(t)

## Where the runaway is: its middle, its axle, how far it has rolled and how squashed it is.
func _tire(t: float) -> Array:
    var top: Vector3=rest[part("ActRunaway")].origin
    var side := _axle(OUT,0.,1.)
    var gone := -_reach(OUT,1.)/RADIUS
    if t<LAND:
        # It rocks wider and wider, slides off the edge and tips as it falls.
        var slid := clampf((t-SLIP)/(DROP-SLIP),0.,1.)
        var fell := clampf((t-DROP)/(LAND-DROP),0.,1.)
        var tip := .33*_wobble(t)+.5*slid*slid+1.07*fell
        var at := top+_sway(t)+side*(.34*slid*slid+.76*fell)
        at.y=lerpf(top.y+RADIUS*.75*absf(sin(.33*_wobble(t)))+.07*slid,RADIUS,fell*fell)
        return [at,Vector3.UP*cos(tip)+side*sin(tip),0.,0.]
    if t<BONK:
        var k := (t-LAND)/(BONK-LAND)
        var u := k*(.45+k*(1.1-.55*k))
        var lean := .24*sin(PI*u)
        var at := _on(OUT,u)
        at.y=RADIUS*cos(lean)+_hop(t,LAND,.4,.36)+_hop(t,LAND+.4,.26,.14)+_hop(t,LAND+.66,.16,.05)
        return [at,_axle(OUT,u,1.)*cos(lean)+Vector3.UP*sin(lean),-_reach(OUT,u)/RADIUS,_thud(t,LAND,.24)+_thud(t,LAND+.4,.12)]
    if t<RISE:
        # Off the drum with a hop, then round and round and down like a coin.
        var back := 1.-pow(1.-clampf((t-BONK)/.8,0.,1.),2.)
        var k := clampf((t-BONK-.12)/(FLAT-BONK-.12),0.,1.)
        var tip := PI*.5*pow(1.-k*k,.8)
        var end := _axle(OUT,1.,1.)
        var facing_ := atan2(end.x,end.z)+TAU*(k+2.6*k*k*k)
        if t>FLAT+.12: # it gathers itself
            tip=.13*absf(sin((t-FLAT-.12)*17.))*beat(t,FLAT+.12,RISE-.12,RISE-.1,RISE)
            side=_axle(BACK,0.,-1.)
            facing_=atan2(side.x,side.z)
        var at := _on(OUT,1.).lerp(_on(BACK,0.),back)
        at.y=RADIUS*sin(tip)+HALF*cos(tip)+_hop(t,BONK,.38,.3)+_hop(t,BONK+.38,.22,.09)
        return [at,Vector3(sin(facing_)*sin(tip),cos(tip),cos(facing_)*sin(tip)),gone,0.]
    # Up again, home by the same road in a whole number of turns.
    var home := TAU*roundf((gone+_reach(BACK,1.)/RADIUS)/TAU)
    if t<JUMP:
        var up := smoothstep(RISE,LEAVE,t)
        var k := smoothstep(LEAVE-.08,JUMP-.12,t)
        side=_axle(BACK,k,-1.)
        var heave := RADIUS*.22*sin(PI*up)
        var at := _on(BACK,k)
        at.y=RADIUS*sin(up*PI*.5)+HALF*cos(up*PI*.5)+heave
        return [at,Vector3.UP*cos(up*PI*.5)+side*sin(up*PI*.5),lerpf(gone,home,_reach(BACK,k)/_reach(BACK,1.)),.26*beat(t,JUMP-.2,JUMP-.05,JUMP-.03,JUMP)+_thud(t,LEAVE,.14)]
    var k := clampf((t-JUMP)/(HOME-JUMP),0.,1.)
    var tip := PI*.5*(1.-smoothstep(.15,.95,k))
    side=_axle(BACK,1.,-1.)
    var at := _on(BACK,1.).lerp(top+_sway(t),k)
    at.y=lerpf(RADIUS,top.y,k)+2.2*k*(1.-k)-.05*ring(t,HOME,20.,7.)
    return [at,(Vector3.UP*cos(tip)+side*sin(tip)+Vector3(-.53,0,.85)*.14*_wobble(t)*k).normalized(),home,_thud(t,HOME,.2)]

static func _on(road: Array, u: float) -> Vector3:
    var p: Vector2=road[0].bezier_interpolate(road[1],road[2],road[3],u)
    return Vector3(p.x,0,p.y)

## The level axle of a tire rolling along a road, on the side that faces the camera.
static func _axle(road: Array, u: float, way: float) -> Vector3:
    var d: Vector2=road[0].bezier_derivative(road[1],road[2],road[3],u).normalized()*way
    return Vector3(-d.y,0,d.x)

static func _reach(road: Array, u: float) -> float:
    var sum := 0.
    for i in 16: sum+=_on(road,u*i/16.).distance_to(_on(road,u*(i+1)/16.))
    return sum

static func _hop(t: float, at: float, time: float, height: float) -> float:
    var k := clampf((t-at)/time,0.,1.)
    return 4.*height*k*(1.-k)

static func _thud(t: float, at: float, amount: float) -> float: return amount*beat(t,at-.015,at+.03,at+.05,at+.18)

## The drum rocks from edge to edge, and what stood on it jumps.
func _drum(t: float) -> void:
    var tilt := .3*ring(t,BONK,8.5,1.7)
    var drum := part("ActDrum")
    var edge := HIT*.43*signf(tilt)
    var lean := Basis(Vector3.UP.cross(HIT).normalized(),tilt)
    drum.position+=edge-lean*edge+HIT*.1*beat(t,BONK,BONK+.12,6.,7.5)
    drum.basis=lean*drum.basis
    var funnel := part("ActFunnel")
    funnel.position.y+=_hop(t,BONK+.02,.62,.95)+_hop(t,BONK+.64,.24,.12)
    funnel.rotation.x+=TAU*smoothstep(BONK+.02,BONK+.64,t)
    var jar := part("ActJarLamp")
    jar.position.y+=_hop(t,BONK+.02,.3,.16)+_hop(t,BONK+.32,.18,.05)
    jar.rotation.z+=.16*ring(t,BONK+.02,15.,3.)

## The jolt sets off Ralph's machine. For once it works: the plunger lifts the lid.
func _contraption(t: float) -> void:
    part("ActWheel").rotation.z-=TAU*3.*(1.-pow(1.-clampf((t-BONK-.05)/3.6,0.,1.),3.))
    var drop := .24*beat(t,BONK+.2,BONK+.36,BONK+.6,BONK+1.1)
    var lift := .14*beat(t,BONK+.7,BONK+1.2,BONK+2.2,BONK+2.9)
    _plunge(lift-drop+.03*ring(t,BONK+1.75,20.,5.))
    var lid := part("ActLid")
    var held := (.24+.14)*smoothstep(BONK+.6,BONK+1.15,t)
    var fell := clampf((t-BONK-1.72)/.2,0.,1.)
    lid.position.y+=held*(1.-fell*fell)+_hop(t,BONK+1.92,.16,.05)
    lid.rotation.z+=.12*ring(t,BONK+1.92,24.,5.)*fell

## Raises the plunger, and its string stretches from the pulley to match.
func _plunge(up: float) -> void:
    part("ActPlunger").position.y+=up
    part("ActString").scale.y-=up/.27

func gaze(t: float) -> Vector2:
    var at: Vector3=_tire(t)[0]
    var turn := atan2(at.x,at.z)-deg_to_rad(facing)
    return Vector2(clampf(turn*.62,-.58,.58),clampf(.26-at.y*.3,-.24,.2))*beat(t,.15,.55,7.45,7.95)

func dust(t: float) -> Array:
    var after := _on(OUT,.18)
    return [[_on(OUT,0.),t-LAND],[after,t-LAND-.4],[_on(OUT,1.)+Vector3(.1,0,.4),t-BONK],[_on(BACK,0.)+Vector3(-.2,0,.55),t-FLAT],[_on(BACK,.06),t-LEAVE],[_on(BACK,1.),t-JUMP]]
