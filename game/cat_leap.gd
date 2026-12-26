extends RefCounted
## One timeline for the alley, butterfly and counter. Age zero is the last
## hind toe leaving the ground. Distances are along the committed heading.
const Track = preload("res://cat_track.gd")
const SETTLE = .50
var prep: float
var push: float
var flight: float
var length: float
var height: float
var pace: float
var enter: float
var arc: float
var rise_time: float
var trunk := Track.new()
var paws: Array[Track] = []

func _init(distance: float, speed: float, windup: float, duration: float, up: float, energy: float, pounce: bool) -> void:
    prep=windup
    push=minf(.21,prep*.52)
    flight=duration
    length=distance
    height=up
    enter=speed
    # Slow to a quarter of approach speed, accelerate through the push,
    # then coast to a stop. Integrate all three to hit the landing mark.
    pace=(length-enter*(.625*(prep-push)+.125*push))/(flight+.5*push+SETTLE/5.)
    arc=.551 if pounce else .517+.356*height+.193*energy
    rise_time=minf(.085,push*.75)
    _back(energy,pounce)
    for i in 4: _paw(i,energy,pounce)

func travel(age: float) -> float:
    var wait := prep-push
    var a := clampf(age+prep,0.,wait)
    var b := clampf(age+push,0.,push)
    var distance := enter*a*(1.-.375*a/wait)
    distance+=.25*enter*b+(pace-.25*enter)*b*b/(2.*push)
    distance+=pace*clampf(age,0.,flight)
    var u := clampf((age-flight)/SETTLE,0.,1.)
    return distance+pace*SETTLE*.2*(1.-pow(1.-u,5.))

func rise(age: float) -> float:
    # Build vertical speed while the hocks are still opening.
    var start := .5*rise_time*(height+4.*arc)/(flight+.5*rise_time)
    if age<0.: return start*pow(maxf(0.,1.+age/rise_time),2.)
    var t := minf(1.,age/flight)
    return lerpf(start,height,t)+4.*arc*t*(1.-t)

func _back(e: float, pounce: bool) -> void:
    # Offsets from the standing sockets, then the rise of the lumbar arc.
    # The front end goes up first. The hips trail the chest on landing.
    #                chest y   hips y   gather    bow
    trunk.key(-push, [-.26-.05*e, -.466 if pounce else -.38, .145, .092])
    trunk.key(-.49*push, [-.088, -.45 if pounce else -.336, .092, .045])
    trunk.key(0., [.166, -.097-.044*height, .016, .005])
    trunk.key(.25*flight, [.095, -.067, .0, -.027])
    trunk.key(.52*flight, [.0, .045, .0 if pounce else .061, .016 if pounce else .065])
    trunk.key(.80*flight, [-.066, .144, .112, .102])
    trunk.key(flight, [-.145, .169, .066, .061])
    trunk.key(flight+.088, [-.323-.039*e, .066, .102, .09])
    trunk.key(flight+.166, [-.273, -.067, .146, .098])
    trunk.key(flight+.266, [-.11, -.226-.03*e, .078, .055])
    trunk.key(flight+.415, [.007, -.045, .012, .008])
    trunk.key(flight+SETTLE, [.0, .0, .0, .0])

func plant(i: int) -> float:
    return travel(-push)+(-.035 if i<2 else (.226 if i==2 else .294))

func _paw(i: int, e: float, pounce: bool) -> void:
    var t := Track.new()
    var side := 1. if i%2 else -1.
    var front := i<2
    var off := -push*(.78 if i==0 else .58) if front else 0.
    var down := flight+(.04*e*i if front else (.145 if i==2 else .121))
    # Height over the standing pad, forward displacement, wrist/hock,
    # toe angle, then sideways reach. The ground keys cancel root travel.
    var start := plant(i)-travel(off)
    if front:
        t.key(off, [-rise(off), start, .22, .0, .0])
        t.key(.11*flight, [.447+.06*e, .167+.085*side, .89, .94, .0])
        # A butterfly gets a two-paw swat. Reach through the wrist, with
        # daylight between the two mitts even in profile.
        if pounce:
            t.key(.51*flight, [.544+.072*side, 1.07+.014*side, -.24, -.15, .032*side])
        else:
            t.key(.51*flight, [.438, .65+.16*e+.069*side, .04, .08, -.032*side])
        t.key(.78*flight, [.16, .623+.176*e+.05*side, -.036, -.082, .044*side*e])
    else:
        t.key(off, [-rise(off), start, .14, .22, .0])
        t.key(.23*flight, [.246, -.77-.11*e, .18, 1.38, .05*side])
        if pounce:
            t.key(.52*flight, [.58+.045*side, -1.093+.035*side, .22, 1.57, .032*side])
        else:
            t.key(.52*flight, [.444, -.49+.08*side, .093, 1.07, .032*side])
        t.key(.87*flight, [.352+.026*side, .146+.036*side, .104, .32, .016*side])
        t.key(flight, [.217, .256, .084, .167, .0])
    t.key(down, [.0,length-travel(down),.0,.0,.0])
    paws.append(t)

## Start with the actual step, including any fold already in the wrist.
## Between push and landing the tracks take over. After contact only the
## root moves forward. The paws stay fixed against the floor or counter.
func step(age: float, i: int, toe: Vector3, heel: float, roll: float, gait: PackedVector4Array) -> void:
    var track := paws[i]
    var off := track.times[0]
    if age<off:
        var begin := -prep
        if toe.y<.01: begin+=[.0,.20,.09,.32][i]*(prep-push)
        var u := clampf((age-begin)/(-push-begin),.0,1.)
        var dest := Vector3(0.,0.,plant(i))
        var high := sin(PI*u)*minf(1.,toe.distance_to(dest)*3.)
        var f := smoothstep(.0,1.,u)
        var lift := .10 if i<2 else .049
        toe=toe.lerp(dest,f)+Vector3(0.,lift*high-rise(age),-travel(age))
        var peel := smoothstep(-push,off,age)
        heel=heel*(1.-f)+(.35 if i<2 else .08)*high+track.rows[0][2]*peel
        roll=roll*(1.-f)+.49*high+track.rows[0][3]*peel
    elif age<track.times[-1]:
        var row := track.at(age)
        toe=Vector3(row[4],row[0],row[1])
        # Match the speed of the floor just before the pads touch down.
        toe.z=lerpf(toe.z,length-travel(age),smoothstep(track.times[-1]-.084,track.times[-1]-.017,age))
        heel=row[2]
        roll=row[3]
    else:
        toe=Vector3(0.,0.,length-travel(age))
        heel=0.
        roll=0.
    gait[i*4]=Vector4(toe.x,toe.y,toe.z,roll)
    gait[i*4+1]=Vector4(heel,0.,0.,0.)
