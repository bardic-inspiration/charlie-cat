extends "res://places/place.gd"
## Tabs' skate spot. A nudge sends his board down the quarter pipe, off the kicker and home again.

# The skate line, as art/places/vacant_lot.py builds it: from the foot of the quarter pipe,
# turned a little toward the camera. Distances run from the lip of the pipe.
const FOOT := Vector3(-3.7,0,1.42)
const HEADING := -.095
const CURVE := 1.9
const SWEEP := deg_to_rad(75.)
const DROP := CURVE*SWEEP
const KICK := 4.2
const BEND := 2.2
const LIP := deg_to_rad(45.)
const AXLE := .47
const RIDE := .24
const WHEEL := .12

# The ride: tip in, gather speed, slow a little up the kicker, fly, roll out, wait, go home.
const TIP := 1.1
const PUSH := .75
const SPEED := 6.
const LEAVE := 4.8
const EDGE := DROP+KICK+BEND*LIP
const LAUNCH := TIP+PUSH+(EDGE-.5*SPEED*PUSH)/(.5*(SPEED+LEAVE))
const LEAP := Vector2(2.2,4.3)
const GRAVITY := 12.5
const ROLL_OUT := .45
const HOME := 4.75
const BACK := 2.45

var takeoff: Array
var air_time: float
var landing: float
var stopped: float

func _init() -> void:
    title="Vacant lot"
    mischief="Nudge the board"
    length=7.8
    facing=-14.
    lamps=[Vector4(.1,2.1,-2.2,2.7),Vector4(-1.55,1.2,-2.4,2.),Vector4(-4.5,4.9,-3.,1.3),
        Vector4(4.2,1.35,-1.8,2.),Vector4(6.,.8,1.4,1.4),Vector4(-5.75,1.2,-.1,1.5)]
    shots={
        "Wide": [Vector3(0,1.05,0),34.,-22.5,12.6],
        "Bird's-eye": [Vector3(0,.8,-.3),47.,-30.,15.3],
        "Close": [Vector3(-.2,.75,.5),32.,-31.,11.2],
        "The way out": [Vector3(2.7,.9,-1.4),27.,-20.,7.],
        "Tabs' table": [Vector3(-2.7,.9,-1.6),33.,-20.,5.6],
    }
    takeoff=_riding(EDGE)
    var height: float=takeoff[0].y-RIDE
    air_time=(LEAP.y+sqrt(LEAP.y*LEAP.y+2.*GRAVITY*height))/GRAVITY
    landing=takeoff[0].x+LEAP.x*air_time
    stopped=landing+.5*LEAP.x*ROLL_OUT

## The ground under the board, as [along, up], `s` past the lip of the pipe.
func _track(s: float, ramp: bool) -> Vector2:
    if s<0.: return Vector2(s-CURVE*sin(SWEEP),CURVE*(1.-cos(SWEEP)))
    if s<DROP:
        var a := SWEEP-s/CURVE
        return Vector2(-CURVE*sin(a),CURVE*(1.-cos(a)))
    var x := s-DROP
    if not ramp or x<KICK: return Vector2(x,0)
    var a := minf((x-KICK)/BEND,LIP)
    return Vector2(KICK+BEND*sin(a),BEND*(1.-cos(a)))+maxf(0.,x-KICK-BEND*LIP)*Vector2(cos(LIP),sin(LIP))

## Where the deck is and how it tips, with both axles on the ground.
func _riding(s: float, ramp := true) -> Array:
    var tail := _track(s-AXLE,ramp)
    var nose := _track(s+AXLE,ramp)
    var tip := (nose-tail).angle()
    return [(tail+nose)*.5+Vector2(-sin(tip),cos(tip))*RIDE,tip]

## Eases in over `a` seconds and out over `b`, at one speed in between.
static func _glide(t: float, total: float, a: float, b: float) -> float:
    var v := 1./(total-.5*(a+b))
    if t<a: return .5*v*t*t/a
    if t<total-b: return v*(t-.5*a)
    return 1.-.5*v*pow(maxf(0.,total-t),2.)/b

func _touchdown() -> float: return LAUNCH+air_time

func idle(time: float) -> void:
    var sneakers := part("ActSneakers")
    sneakers.rotation.x+=.1*sin(time*1.13)
    sneakers.rotation.z+=.07*sin(time*.83+1.)
    # A breeze keeps trying to turn the page of his sketchbook.
    part("ActPage").rotation.z+=.42*pow(maxf(0.,sin(time*.9)*sin(time*2.3+.6)),2.)

## The board at `t`: along, up and toward the camera, then its tip, turn and flip, how far it
## has rolled and how squashed it is.
func _ride(t: float) -> Dictionary:
    var down := _touchdown()
    if t<LAUNCH:
        # Rocks out over the edge, thinks better of it, then goes.
        var s := -AXLE+.36*smoothstep(0.,.36,t)-.24*smoothstep(.36,.68,t)+.35*smoothstep(.7,TIP,t)
        var push := clampf(t-TIP,0.,PUSH)
        var coast := maxf(0.,t-TIP-PUSH)
        s+=.5*SPEED/PUSH*push*push+SPEED*coast-.5*(SPEED-LEAVE)/(LAUNCH-TIP-PUSH)*coast*coast
        var on := _riding(s)
        return {at=on[0],side=0.,tip=on[1],turn=0.,flip=0.,rolled=s,squash=0.}
    if t<down:
        var u := t-LAUNCH
        return {at=takeoff[0]+LEAP*u-Vector2(0,.5*GRAVITY*u*u),side=0.,turn=0.,
            tip=lerpf(takeoff[1],0.,smoothstep(0.,.62,u))+.22*sin(PI*u/air_time),
            flip=TAU*smoothstep(.1,air_time-.1,u),rolled=lerpf(EDGE,DROP+landing,u/air_time),squash=-.12*sin(PI*u/air_time)}
    if t<HOME:
        var u := minf(t-down,ROLL_OUT)
        var x := landing+LEAP.x*(u-.5*u*u/ROLL_OUT)
        return {at=Vector2(x,RIDE+bounce(t,down,.13,11.,6.)),side=0.,turn=0.,flip=0.,
            tip=-.16*ring(t,down,15.,5.)+.06*beat(t,HOME-.35,HOME-.12,HOME-.1,HOME),rolled=DROP+x,squash=.22*ring(t,down,22.,9.)}
    # Round the kicker the other way, across the lot and up to its perch.
    var s := lerpf(DROP+stopped,-AXLE,_glide(t-HOME,BACK,.5,.75))
    var on := _riding(s,false)
    var x: float=on[0].x
    var wobble := .035*sin((t-HOME)*13.)*beat(t,HOME,HOME+.3,HOME+1.6,HOME+2.)
    return {at=on[0],side=_swerve(x),turn=atan((_swerve(x+.05)-_swerve(x-.05))/.1)+wobble,flip=0.,
        tip=on[1]+.05*ring(t,HOME+BACK-.06,14.,7.),rolled=s,squash=0.}

func act(t: float) -> void:
    var ride := _ride(t)
    var board := part("ActBoard")
    var line := Basis(Vector3.UP,HEADING)
    board.position=FOOT+line*Vector3(ride.at.x,ride.at.y,ride.side)
    board.basis=line*Basis(Vector3.UP,-ride.turn)*Basis(Vector3.BACK,ride.tip)*Basis(Vector3.RIGHT,ride.flip)
    part("ActDeck").scale=Vector3(1.+.3*ride.squash,1.-ride.squash,1.)
    for letter in ["A","B","C","D"]: part("ActWheel"+letter).rotation.z-=(ride.rolled+AXLE)/WHEEL
    # The landing shakes the cone.
    var hit := _touchdown()+.03
    var cone := part("ActCone")
    cone.position.y+=bounce(t,hit,.2,8.,5.)
    cone.rotation.z+=.24*ring(t,hit,12.,3.4)

## How far toward the camera the board swings to clear the kicker on its way back.
static func _swerve(x: float) -> float:
    return 1.15*smoothstep(.8,3.6,x)*(1.-smoothstep(5.9,7.7,x))

func gaze(t: float) -> Vector2:
    var ride := _ride(t)
    var x: float=FOOT.x+ride.at.x
    return Vector2(clampf(x*.17,-.58,.58),clampf(.2-.14*(ride.at.y-RIDE)-.02*absf(x),-.12,.3))*beat(t,.05,.45,length-.6,length)

func dust(t: float) -> Array:
    var line := Basis(Vector3.UP,HEADING)
    var hit := _touchdown()
    return [[FOOT+line*Vector3(landing-.3,.05,.1),t-hit],[FOOT+line*Vector3(landing+.35,.05,-.1),t-hit-.05],[FOOT+line*Vector3(takeoff[0].x-.3,.5,0),t-LAUNCH]]
