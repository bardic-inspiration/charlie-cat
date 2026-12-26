extends RefCounted
## One jump, from the first dip of the haunches to standing still again.
##
## Time is measured from the moment the hind paws leave the ground. Paws that
## bear weight are fixed in the alley, and the body passes over them. What the
## legs do in the air is keyed, and so is the trunk: gather, push, stretch,
## tuck, reach, absorb. See docs/feline-motion.md.
const Pose = preload("res://cat_pose.gd")
const Track = preload("res://cat_track.gd")
const REST = [Vector3(-.196,.085,.492),Vector3(.196,.085,.492),Vector3(-.205,.085,-.618),Vector3(.205,.085,-.618)]
const RISE = .10                # how long before lift-off the body starts up

var prep := .5                  # first dip to lift-off
var push := .2                  # the part of that spent extending
var flight := .45               # hind paws off to first forepaw down
var settle := .55               # first forepaw down to standing
var energy := 0.
var height := 0.                # how much higher he lands
var origin := Vector2.ZERO      # where he starts
var ahead := Vector2(0,1)
var turn := 0.
var enter := 0.                 # speed at the start
var pace := 0.                  # speed in the air
var length := 1.
var climb := 0.                 # upward speed at lift-off
var fall := 1.                  # gravity on this jump
var entry: Array[Vector3] = [REST[0],REST[1],REST[2],REST[3]]   # paws at the start, in the alley
var carried: Array[Vector4] = [Vector4.ZERO,Vector4.ZERO,Vector4.ZERO,Vector4.ZERO]   # their wrist, toes, turn and flatness
var body := Track.new()
var paws: Array[Track] = []

func setup(from: Vector2, to: Vector2, speed: float, e: float, up := 0.) -> void:
    origin=from
    length=from.distance_to(to)
    ahead=(to-from).normalized()
    turn=atan2(ahead.x,ahead.y)
    enter=speed
    energy=e
    height=up
    # The run-up slows into the gather, the push brings him to flight speed and
    # both ends of the landing absorb it. Solve for the speed that covers it.
    var wait := prep-push
    var slow := .30*enter
    pace=(length-wait*.5*(enter+slow)-push*.5*slow)/(push*.5+flight+settle*.34)
    var start := climb*RISE*.5
    fall=2.*(start+climb*flight-height)/(flight*flight)
    _paws()
    _body()

## Distance travelled at an age.
func travel(age: float) -> float:
    var wait := prep-push
    var slow := .30*enter
    var a := clampf(age+prep,0.,wait)
    var d := enter*a-(enter-slow)*a*a/(2.*wait)
    var b := clampf(age+push,0.,push)
    d+=slow*b+(pace-slow)*b*b/(2.*push)
    d+=pace*clampf(age,0.,flight)
    var u := clampf((age-flight)/settle,0.,1.)
    # Speed falls away as (1-u)^2, quickest while the forelegs take the load.
    return d+pace*settle*(1.-pow(1.-u,2.94))*.34

func speed(age: float) -> float:
    return (travel(age+.004)-travel(age-.004))/.008

func rise(age: float) -> float:
    if age<=-RISE: return 0.
    if age<0.: return climb*pow(age+RISE,2.)/(2.*RISE)
    if age<flight: return climb*RISE*.5+climb*age-.5*fall*age*age
    return height

func apex() -> float:
    return climb*RISE*.5+climb*climb/(2.*fall)

func place(age: float) -> Vector2:
    return origin+ahead*travel(age)

## An alley point as seen from the body at an age, less the standing paw.
func _local(p: Vector3, age: float, i: int) -> Vector3:
    var at := place(age)
    return Vector3(p.x-at.x,p.y-rise(age),p.z-at.y).rotated(Vector3.UP,-turn)-REST[i]

## Where a standing paw would be when the body is at distance d.
func mark(i: int, d: float, y: float, reach := 0.) -> Vector3:
    var at := origin+ahead*d
    return Vector3(at.x,y,at.y)+(REST[i]+Vector3(0,0,reach)).rotated(Vector3.UP,turn)

func landing(i: int) -> Vector3:
    return mark(i,length,height)

## A paw may be in mid-swing when he decides to jump. Take over its angles too.
func enter_from(p: Pose) -> void:
    for i in 4: carried[i]=Vector4(p.heel[i],p.toe[i],p.turn[i],p.flat[i])

# Offsets by age while a paw is off the ground: x, y, z, wrist or hock, toes.
func _paws() -> void:
    paws.clear()
    var e := energy
    for i in 4:
        var side := 1. if i%2 else -1.
        var t := Track.new()
        var off := liftoff(i)
        var down := touchdown(i)
        var from := _local(plant(i),off,i)
        var to := _local(landing(i),down,i)
        var row := func(age: float, v: Vector3, heel: float, toe: float) -> void:
            t.key(age,PackedFloat32Array([v.x,v.y,v.z,heel,toe]))
        if i<2:
            # Wrists fold as the chest goes up, tuck under the chin, then both
            # forelegs reach down and forward for the landing.
            row.call(off,from,.30,0.)
            row.call(lerpf(off,0.,.60),from.lerp(Vector3(0,.42,.10),.55)+Vector3(0,.10,0),1.05,1.05)
            row.call(.16*flight,Vector3(-side*.03,.50+.08*e,.26+.10*e+.05*side),.95,1.10)
            row.call(.50*flight,Vector3(-side*.02,.40+.06*e,.50+.18*e+.06*side),.42,.70)
            row.call(.80*flight,Vector3(-side*.03,.12,.60+.20*e+.05*side),-.05,.05)
            row.call(down,to,-.06,-.12)
        else:
            # Long and straight behind him first. Then the stifles fold and the
            # hind paws swing through under the belly.
            row.call(0.,from,.34,.42)
            row.call(.20*flight,from+Vector3(0,.10+.03*side,-.16-.10*e),.52,1.22)
            row.call(.55*flight,Vector3(side*.02,.40+.04*side,-.16+.05*side),.30,1.05)
            row.call(.86*flight,Vector3(side*.02,.36+.03*side,.20+.05*side),.12,.45)
            row.call(down,to,.0,-.05)
        paws.append(t)

## Forepaws leave first, one just before the other. Hind paws leave together.
func liftoff(i: int) -> float:
    return (-push*.62-(.03 if i==0 else 0.)) if i<2 else 0.

func touchdown(i: int) -> float:
    if i<2: return flight+(0. if i==0 else .035+.02*energy)
    return flight+.125+(.03 if i==2 else 0.)

## He steps the hind paws up under his belly before the push.
func plant(i: int) -> Vector3:
    var d := travel(-push)
    return mark(i,d,0.,-.04 if i<2 else .30+.05*(1. if i==3 else -1.))

## Fill in the four paws. Returns how much each one bears.
func step(p: Pose, age: float) -> PackedFloat32Array:
    var bears := PackedFloat32Array([0.,0.,0.,0.])
    for i in 4:
        var off := liftoff(i)
        var down := touchdown(i)
        if age<off:
            # From wherever the last step left them to the push-off marks.
            # One that is already in the air goes first.
            var hangs: bool=entry[i].y>REST[i].y+.012
            var begin: float=-prep+(0. if hangs else [.0,.26,.12,.40][i]*(prep-push))
            var u := clampf((age-begin)/(.56*(prep-push)),0.,1.)
            var goal := plant(i)
            var far: float=Vector2(goal.x-entry[i].x,goal.z-entry[i].z).length()+entry[i].y-REST[i].y
            var at := entry[i].lerp(goal,smoothstep(0.,1.,u))
            var high := sin(PI*u)*minf(1.,far*3.)
            p.paw[i]=_local(at,age,i)+Vector3(0,.11*high,0)
            p.heel[i]=.55*high*(1. if i<2 else .4)
            p.toe[i]=.70*high
            # The heels come up last, as the whole leg straightens.
            var peel := smoothstep(-push*.45,0.,age) if i>1 else smoothstep(off-.07,off,age)
            p.heel[i]+=(.34 if i>1 else .30)*peel
            p.toe[i]+=(.42 if i>1 else 0.)*smoothstep(-.03,0.,age)
            bears[i]=1.-high
        elif age<down:
            var row := paws[i].at(age)
            p.paw[i]=Vector3(row[0],row[1],row[2])
            p.heel[i]=row[3]
            p.toe[i]=row[4]
        else:
            p.paw[i]=_local(landing(i),age,i)
            var after := smoothstep(0.,.10,age-down)
            p.heel[i]=lerpf(-.06 if i<2 else 0.,0.,after)
            p.toe[i]=lerpf(-.12 if i<2 else -.05,0.,after)
            bears[i]=1.
        var fade := 1.-smoothstep(-prep,-prep+.62*(prep-push),age)
        p.heel[i]+=carried[i].x*fade
        p.toe[i]+=carried[i].y*fade
        p.turn[i]=carried[i].z*fade
        p.flat[i]=carried[i].w*fade
    return bears

func _body() -> void:
    body=Track.new()
    var e := energy
    var h := clampf(height,0.,1.)
    var keys := [
        # age, hips y z pitch, chest y z pitch, head y z pitch, tail root..tip
        # Gather. Haunches sink and slide forward, eyes stay on the mark.
        [-push,          -.40,.17,.20,  -.24-.05*e,-.05,.02+.16*h,  .00,.02,.02+.20*h, -.25,.05,.35,.40],
        # Chest first: the forelegs throw the front of him up.
        [-push*.55,      -.37,.18,.42,   .02+.04*e,.05,.44+.10*h,   .02,.03,.10+.12*h, -.40,-.15,.10,.25],
        # Lift-off. One line from the hind toes to the nose.
        [0.,             -.34,.30,.54+.12*h, .05,.25,.50+.14*h,     .02,.09,.16+.10*h, -.62,-.50,-.25,.00],
        [.26*flight,     -.04,.03,.26,   .07,.13,.24,               .02,.08,.04,       -.35,-.45,-.30,-.05],
        # Hind legs swing through and the back rounds.
        [.60*flight,      .05,.15,.02,   .00,.00,-.10,              .04,.05,-.08,       .10,.05,.10,.20],
        [.86*flight,      .15,.10,-.20, -.10,.03,-.27+.12*h,        .07,.03,-.08,       .55,.55,.40,.25],
        # Forepaws take the weight. Elbows fold and the blades ride up.
        [flight,          .19-.05*h,.07,-.26, -.13,.03,-.30+.10*h,  .07,.02,-.06,       .72,.80,.60,.30],
        [flight+.09,      .10-.06*h,.12,-.16, -.31-.05*e,.02,-.20,  .03,.00,-.05,       .75,1.00,.90,.55],
        [flight+.17,     -.12,.17,.06,  -.27-.04*e,.00,-.08,        .02,.00,-.04,       .60,1.00,1.10,.80],
        # Then the hips come down over the hind legs.
        [flight+.29,     -.23-.05*e,.09,.12, -.12,-.02,.00,         .02,.01,-.04,       .55,.95,1.20,1.05],
        [flight+settle*.80, -.03,.01,.01, .005,.0,.01,              .02,.02,-.06,       .85,1.25,1.42,1.00],
        [flight+settle,   .0,.0,.0,      .0,.0,.0,                  .03,.02,-.07,      1.02,1.42,1.50,.86]]
    for k: Array in keys:
        var p := Pose.new()
        p.hips=Vector3(0,k[1],k[2])
        p.hips_turn.x=k[3]
        p.chest=Vector3(0,k[4],k[5])
        p.chest_turn.x=k[6]
        p.head=Vector3(0,k[7],k[8])
        p.head_turn.x=k[9]
        p.tail_lift=Vector4(k[10],k[11],k[12],k[13])
        var air := 1. if k[0]>=0. and k[0]<=flight else 0.
        p.ears.assign([Vector2(.05,.04+.20*air*e),Vector2(.05,.04+.20*air*e)])
        p.whiskers=.5*air
        p.lids=.86
        p.pupil=.98
        p.knee=.10*(1.-air)
        p.elbow=.14 if k[0]>flight and k[0]<flight+.3 else 0.
        var press := .06 if k[0]>flight and k[0]<flight+.25 else 0.
        p.blade.assign([Vector2(0,press),Vector2(0,press)])
        body.key(k[0],p.pack())

## The trunk, head, tail and face at an age.
func trunk(age: float) -> Pose:
    var p: Pose=Pose.new().unpack(body.at(age))
    # The rib cage drops on after the paws stop, then comes back up.
    var a := maxf(0.,age-flight)
    p.chest.y-=.55*a*exp(-a*13.)
    # A fast jump leads with one shoulder and the tail swings against it.
    var air := smoothstep(0.,.3*flight,age)*(1.-smoothstep(flight*.8,flight+.12,age))
    p.chest_turn.z+=energy*.13*air
    p.hips_turn.z-=energy*.08*air
    p.tail_side+=Vector4(-.12,-.30,-.42,-.50)*energy*air
    p.pouch.y+=.05*air-.05*smoothstep(flight,flight+.12,age)*(1.-smoothstep(flight+.15,flight+.4,age))
    p.ground=-rise(age) if age<flight else 0.
    return p
