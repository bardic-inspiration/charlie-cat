extends RefCounted
## Four-footed character direction. Coordinates on the paving are X, Z.
## Vignettes can be sampled at any time without simulating the previous frames.
const TITLES = ["Walk","Milk run","Butterfly","Fresh fish"]
const LIMBS = ["CatFrontL","CatFrontR","CatRearL","CatRearR"]
const MILK = Vector2(-3.015,1.316)
const GARDEN = Vector2(-1.17,2.677)
const POUNCE = Vector2(1.872,.78)
const DOCK = Vector2(4.097,1.913)
const WALK_STRIDE = 1.382
const TROT_STRIDE = 1.81
const WALK_SPEED = 1.516
const RUN_SPEED = 3.47
const REAR_LEAD = 1. - 1.05 / WALK_STRIDE
const CAN = Vector2(1.34,.12)
const HOME = Vector2(-1.427,1.485)

var lab
var rig: Node3D
var face: Node3D

var flag: Node3D
var bug: Node3D
var fish: Node3D
var pieces := {}
var neutral := {}
var floor_mat: ShaderMaterial
var mode := -1
var time := 0.
var place := HOME
var heading := .976
var steps := 0.
var weight := 0.
var fast := 0.
var speed := 0.
var approach_speed := 0.
var energy := 0.
var leap_active := false
var leap_origin := Vector2.ZERO
var leap_vector := Vector2.ZERO
var release_point := Vector2.ZERO
var contact_point := Vector2.ZERO
var leap_start := 0.
var entry_weight := 0.
var entry_turn := 0.
var entry_steps := 0.
var entry_fast := 0.
const Leap = preload("res://cat_leap.gd")
var jump: Leap
var jumping := false
var entry := PackedVector4Array()
var walk_span := 0.
var absorb := 0.
var bank := 0.
var leap_age := 0.
var flight := 0.
var canopy: Node3D
var preset_time := 0.
var deck: ShaderMaterial
var camera_side := 1.
const LOOP_SAMPLES = 512
var patrol_steps := PackedFloat64Array([0.])
var manual := false
var goal := HOME
var route: Array[Vector2] = []
var turn_rate := 0.
var seeking := false
var angle := 0
var foot_positions := PackedVector3Array()
var prints := PackedVector2Array()
var swing_start := PackedVector2Array()
var swinging := PackedFloat32Array()
var inherited := PackedFloat32Array()
var gait := PackedVector4Array()
const LimbRig = preload("res://limb_rig.gd")
var legs: LimbRig
var rise := 0.
var bow := 0.
var spring := 0.
var air := 0.
var lunge := 0.
var wag := 0.
var nod := 0.
var yaw := 0.
var tilt := 0.
var chin := 0.
var wink := 0.
var opening := .82
var pupils := .96
var eyes := Vector2.ZERO
var lick := 0.
var dip := 0.
var curl := 0.
var sit_back := 0.
var lock_on := 0.
var target := Vector3.ZERO
var held := 0.
var focus := Vector3.ZERO
var pitch := 24.
var pan := -9.
var width := 9.

func _init(host) -> void:
    lab=host
    canopy=lab.block.find_child("Canopy",true,false)
    var art: Node3D = preload("res://models/Rounds.glb").instantiate()
    lab.block.add_child(art)
    for item: Node3D in art.find_children("*","Node3D",true,false):
        pieces[str(item.name)] = item
        neutral[item] = item.transform
    rig=pieces.Walker
    face=pieces.WalkHead

    flag=pieces.CatFlag
    bug=pieces.Monarch
    fish=pieces.Sardine
    foot_positions.resize(4)
    gait.resize(16)
    entry.resize(16)
    legs=LimbRig.new(pieces,LIMBS)
    # Count the extra travel of the shoulders on the tight ends of the loop.
    # Inverting this table lets each paw find its landing before the root turns.
    for i in LOOP_SAMPLES:
        var tangent := _tangent((i+.5)*TAU/LOOP_SAMPLES)
        var turn := 3.34*1.017/tangent.length_squared()
        var distance := sqrt(tangent.length_squared()+pow(1.04*turn,2.))
        patrol_steps.append(patrol_steps[i]+distance*TAU/(LOOP_SAMPLES*WALK_STRIDE))
    for n in [rig,pieces.MilkBar,pieces.Garden,pieces.FishStand]: n.visible=false

func choose(which: int, pace := -1.) -> void:
    var incoming := speed if mode==0 and manual and not leap_active else WALK_SPEED
    if which==3 and mode==3: incoming=approach_speed
    leap_active=false
    _set_approach((incoming if pace<0. else pace) if which==3 else 0.)
    if mode>0:
        lab.looks[0].evening=preset_time
    elif which>0:
        preset_time=lab.looks[0].evening
    if which>0: lab.looks[0].evening=[0.,-.846,.0,.744][which]
    if which>0 or mode>0: lab._apply_look(lab.active)
    mode=which
    canopy.visible=mode<0
    time=0.
    angle=0
    lab.frame=0
    lab.zoom=1.
    if lab.cam_move: lab.cam_move.kill()
    rig.visible = which>=0
    pieces.MilkBar.visible=which==1
    pieces.Garden.visible=which==2
    pieces.FishStand.visible=which==3
    floor_mat=lab.paints["pavement"]
    deck=lab.paints["deck"]
    floor_mat.set_shader_parameter("walking",rig.visible)
    floor_mat.set_shader_parameter("vignette",which)
    if which>=0:
        lab.resting=false
        lab.groom=-1.
        lab.gag=-1.
        lab.shot=0
        lab.frozen=false
        manual=false
        seeking=false
        place=HOME
        heading=.976
        speed=0.
        weight=0.
        turn_rate=0.
        fast=0.
        steps=0.
        camera_side=1.
        prints.clear()
        entry.fill(Vector4.ZERO)
        for i in 4:
            var limb: Vector3=pieces[LIMBS[i]].position
            var at := place+Vector2(limb.x,limb.z+.057).rotated(-heading)
            foot_positions[i]=Vector3(at.x,at.y,.741)
    if mode==2:
        jump=Leap.new(POUNCE.length()*1.15,0.,.4,.622,0.,0.,true)
    if mode==3:
        jump=Leap.new(2.553+.371*energy,maxf(WALK_SPEED,approach_speed),.57-.375*energy,.801-.129*energy,.939,energy,false)
    if lab.monitor: lab.monitor.queue_redraw()

func direct(p: Vector2) -> void:
    if leap_active: return
    manual=true
    goal=limit_point(p)
    route.clear()
    # An outside lane lets him round the box, the can and the skip even
    # when the destination is in the narrow space by the kitchen.
    for j in range(1,25):
        var q := place.lerp(goal,j/25.)
        if q.distance_to(limit_point(q))>.013:
            if place.y<1.64: route.append(Vector2(place.x,1.732))
            if goal.y<1.64: route.append(Vector2(goal.x,1.732))
            break
    route.append(goal)
    seeking=true
    lab.frozen=false

func limit_point(p: Vector2) -> Vector2:
    p=p.clamp(Vector2(-4.87,-.505),Vector2(5.165,4.105))
    # Leave room for his shoulders along the carton, the stacked pizza boxes
    # and the skip. The water, chalk and sewer cover remain walkable.
    var edge := 1.543-2.048*smoothstep(-2.538,-.793,p.x)+1.603*smoothstep(1.08,2.603,p.x)
    p.y=maxf(edge,p.y)
    var d := absf(p.x-CAN.x)
    if d<1.318:
        var rim := CAN.y+sqrt(maxf(.0,1.318*1.318-d*d))
        p.y=maxf(p.y,rim)
    elif d<1.68:
        p.y=maxf(p.y,lerpf(CAN.y,-.505,(d-1.318)/.362))
    return p

func _tangent(u: float) -> Vector2:
    return Vector2(-3.34*sin(u),1.017*cos(u))

func _loop_point(u: float) -> Vector2:
    return Vector2(3.34*cos(u),2.502+1.017*sin(u))

func _distance_at(u: float) -> float:
    var f := fposmod(u,TAU)*LOOP_SAMPLES/TAU
    var i := floori(f)
    return floorf(u/TAU)*patrol_steps[-1]+lerpf(patrol_steps[i],patrol_steps[i+1],f-i)

func _print_at(step: float, rest: Vector2) -> Vector2:
    var d := fposmod(step+_distance_at(-1.901),patrol_steps[-1])
    var i := maxi(1,patrol_steps.bsearch(d))
    var u := (i-1+inverse_lerp(patrol_steps[i-1],patrol_steps[i],d))*TAU/LOOP_SAMPLES
    var tangent := _tangent(u)
    var forward := tangent.normalized()
    # Widen the landing tracks before the bend so opposite paws can
    # support him at once without crossing as the shoulders rotate.
    rest.x+=signf(rest.x)*.136*(1.-smoothstep(1.18,2.37,tangent.length()))
    return _loop_point(u)+forward*rest.y+forward.orthogonal()*rest.x

func _travel(dt: float) -> void:
    var stick := Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
    if stick.length()>.1:
        manual=true
        seeking=false
        stick=stick.normalized().rotated(-deg_to_rad(pan))
    if not manual:
        # A loose loop up the sunny side of the alley. Arc distance drives
        # the paw cycle so changing speed doesn't drag a planted foot.
        var u := time*.628-1.901
        var tangent := _tangent(u)
        var pace := tangent.length()*.628
        var facing := atan2(tangent.x,tangent.y)
        steps=_distance_at(u)-_distance_at(-1.901)
        turn_rate=-.628*3.34*1.017/tangent.length_squared()
        heading=facing
        place=_loop_point(u)
        weight=1.
        speed=pace
        fast=0.
        return
    if seeking:
        var to := goal-place
        while route.size()>0 and place.distance_to(route[0])<(.164 if route.size()>1 else .067):
            route.pop_front()
        if route.is_empty(): seeking=false
        else:
            to=route[0]-place
            stick=to.normalized()
    var target_speed := 0.
    var last_heading := heading
    if stick.length_squared()>.01:
        var desired := atan2(stick.x,stick.y)
        heading=rotate_toward(heading,desired,dt*3.4)
        var alignment := cos(angle_difference(heading,desired))
        target_speed=(RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED)*smoothstep(.2,.961,alignment)
        if seeking: target_speed=minf(target_speed,route[0].distance_to(place)*4.789)
    speed=move_toward(speed,target_speed,dt*8.8)
    var wanted := place+Vector2(sin(heading),cos(heading))*speed*dt
    var bounded := limit_point(wanted)
    if bounded.y-wanted.y>speed*dt*.9:
        bounded=limit_point(Vector2(place.x,wanted.y))
    var next := place.move_toward(bounded,speed*dt)
    turn_rate=lerpf(turn_rate,angle_difference(last_heading,heading)/dt,minf(1.,dt*15.))
    var distance := next.distance_to(place)
    speed=minf(speed,distance/dt)
    fast=move_toward(fast,smoothstep(1.83,3.2,speed),dt*4.8)
    var motion := Vector2(distance,turn_rate*dt*.72).length()
    steps+=motion/lerpf(WALK_STRIDE,TROT_STRIDE,fast)
    weight=move_toward(weight,smoothstep(.02,.58,motion/dt),dt*6.)
    place=next

func _set_approach(pace: float) -> void:
    approach_speed=clampf(pace,0.,RUN_SPEED)
    energy=smoothstep(WALK_SPEED,RUN_SPEED,approach_speed)
    flight=lerpf(.546,.618,energy)

func leap() -> bool:
    if mode!=0 or leap_active or lab.frozen: return false
    _set_approach(speed)
    var forward := Vector2(sin(heading),cos(heading))
    var distance := lerpf(1.376,3.106,energy)
    # Restrict the whole sweep, including the braking step, to the same
    # clear lane as a walk. Refuse a jump facing directly into a wall.
    var free := 0.
    for i in range(1,49):
        var test := place+forward*distance*i/48.
        if test.distance_to(limit_point(test))>.001: break
        free=distance*i/48.
    if free<.69: return false
    leap_active=true
    prints.clear()
    manual=true
    seeking=false
    route.clear()
    leap_start=time
    leap_origin=place
    leap_vector=forward*free
    jump=Leap.new(free,approach_speed,lerpf(.346,.17,energy),flight,0.,energy,false)
    release_point=place+forward*(jump.plant(3)-.49)
    contact_point=place+forward*(free+.52)
    entry_weight=weight
    entry_steps=steps
    entry_fast=fast
    entry_turn=turn_rate
    return true

func _bound(t: float) -> void:
    var age := t-leap_start-jump.prep
    var u := smoothstep(-jump.prep,-jump.push,age)
    var recovery := clampf((age-flight)/jump.SETTLE,0.,1.)
    place=leap_origin+leap_vector*(jump.travel(age)/jump.length)
    steps=entry_steps
    weight=entry_weight*(1.-u)
    fast=entry_fast*(1.-u)
    turn_rate=entry_turn*(1.-u)
    speed=approach_speed*(1.-u)
    _stroll()
    _launch(age)
    var forward := leap_vector.normalized()
    var mark := leap_origin+leap_vector+forward*1.97
    target=Vector3(mark.x,.11,mark.y)
    lock_on=smoothstep(.0,.87,u)*(1.-smoothstep(-.02,1.,recovery))
    wink*=1.-lock_on
    focus.y+=.53*rise
    if recovery>=1.:
        leap_active=false
        energy=0.

# The same weight transfer drives the pounce and both kinds of leap.
func _launch(age: float) -> void:
    leap_age=age
    flight=jump.flight
    jumping=age>=-jump.prep and age<=flight+jump.SETTLE
    var e := energy
    var u := clampf(age/flight,0.,1.)
    var after := age-flight
    var coil := beat(age,-jump.prep,-jump.push,-jump.push,.018)
    var catch := beat(after,-.065,.088,.11,.36)
    absorb=catch
    air=sin(PI*u)
    rise=jump.rise(age)
    spring=air*(u-.5)*.87
    bow=(.258+.086*e)*coil+(.223+.126*e)*catch
    lunge=beat(u,.0,.367,.524,.992)
    # The fast leap rolls one shoulder forward. The tail counters the
    # twist and the opposite paw checks the overshoot on landing.
    bank=e*(air*sin(TAU*u+.44)-.79*catch+.37*beat(after,.142,.218,.23,.38))
    tilt+=.146*bank
    yaw+=.109*bank
    nod+=-.053*coil+.048*air-.068*e*catch
    curl=maxf(curl,beat(age,-jump.prep,.14*flight,.59*flight,flight+.32))
    opening+=.146*e*(air+catch)

func sample(at: float, dt: float) -> void:
    time=at
    var t := time
    bow=0.
    rise=0.
    spring=0.
    air=0.
    lunge=0.
    wag=0.
    nod=0.

    yaw=0.
    tilt=.033*sin(t*1.591)
    chin=0.
    lick=0.
    dip=0.
    curl=0.
    sit_back=0.
    lock_on=0.
    jumping=false
    absorb=0.
    bank=0.
    held=0.
    wink=beat(fposmod(t,6.78),.652,.702,.732,.972)
    opening=.82
    pupils=.969
    eyes=Vector2(.031,.04)
    var scale_factor: float = float(lab.canvas.size.x)/lab.canvas.size.y
    match mode:
        0:
            if leap_active: _bound(t)
            else:
                if dt>0. or not manual: _travel(dt)
                _stroll()
        1: _breakfast(t)
        2: _hunt(t)
        3: _heist(t)
    _pose(t,dt)
    if mode==1: _milk_props(t)
    if mode==2: _butterfly(t)
    if mode==3: _sardine(t)
    if mode>0 and not lab.capture and not lab.monitor.clean: width*=1.095
    if angle==1:
        focus=Vector3(place.x*.66,.76,place.y*.65+.15)
        width=12.1
        pan=-15.
        pitch=49.
    elif angle==2:
        focus=rig.position+Vector3(0,1.107,0)
        width=5.12
        pan=32.*camera_side
        pitch=17.
    lab.focus=focus
    lab.pitch=pitch
    lab.pan=pan
    lab.width=width*maxf(1.,minf(1.14,scale_factor/1.85))
    lab._compose()

func _stroll() -> void:
    var glance := beat(fposmod(time,7.32),.381,.941,2.021,2.711)
    var happy := beat(fposmod(time,9.89),4.21,4.62,4.726,5.31)
    yaw=clampf(angle_difference(heading,0.),-1.051,1.051)*smoothstep(-1.,-.38,cos(heading))*(.64+.394*glance)
    chin=-.018-.124*glance+.093*fast
    eyes=Vector2(.37*yaw,.119*glance)
    tilt+=.092*glance
    wink=maxf(wink,happy)
    curl=.714*fast
    focus=Vector3(place.x*.906,.973,place.y*.807+.212)
    width=8.29
    pan=4.
    pitch=26.

func beat(t: float, a: float,b: float,c: float,d: float) -> float:
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func _walk_in(step: float) -> float:
    var a := minf(1.,(step-.078)*WALK_STRIDE*.855/walk_span)
    var stop := maxf(0.,a-.71)
    return walk_span*(a-stop*stop/.58)/.855

func _approach(start: Vector2, end: Vector2, duration: float) -> void:
    # The body eases to a stop. Keep the beat going while each trailing
    # paw finishes its step, with the last print exactly under its socket.
    walk_span=start.distance_to(end)
    steps=.078+time*walk_span/(.855*duration*WALK_STRIDE)+2.3*maxf(0.,time-duration)
    place=start.lerp(end,_walk_in(steps)/walk_span)
    heading=atan2(end.x-start.x,end.y-start.y)
    weight=1.-smoothstep(.74*duration,duration+.12,time)
    fast=0.

func _breakfast(t: float) -> void:
    _approach(Vector2(-.55,.575),MILK,2.12)
    target=pieces.MilkRing.global_position
    lock_on=beat(t,.27,1.11,2.475,2.837)
    var drink := beat(t,2.124,2.836,4.375,5.049)
    var satisfied := smoothstep(4.551,5.272,t)
    var laps := sin((t-2.8)*16.)
    dip=drink
    sit_back=.163*beat(t,2.507,3.286,4.114,4.962)
    bow=.264*drink+.072*lock_on*(1.-drink)
    nod=.026*laps*drink
    lick=drink*maxf(.0,laps)+beat(t,5.131,5.301,5.466,5.72)
    wink=maxf(wink,maxf(beat(t,2.67,3.07,4.317,4.878),beat(t,5.186,5.513,5.792,6.321)))
    yaw=.244+.201*beat(t,.08,.44,.978,1.442)+.613*satisfied-.201*drink
    chin=.046-.177*satisfied
    eyes=Vector2(.223*satisfied,-.23+.34*satisfied)
    tilt+=.124*satisfied
    curl=.486+.105*drink+.146*satisfied
    var push := smoothstep(.624,3.58,t)
    focus=Vector3(place.x-.477-.047*push,1.124-.134*drink,place.y+.165)
    width=6.65-push*.724
    pan=-19.-5.*push
    pitch=20.+2.*drink

func _hunt(t: float) -> void:
    _approach(Vector2(-2.601,2.082),GARDEN-POUNCE*.15,2.264)
    target=_flutter(t)
    lock_on=1.-smoothstep(3.26,3.68,t)
    var stalk := 1.-smoothstep(3.062,3.261,t)
    var coil := beat(t,.18,2.25,3.083,3.265)
    var load := beat(t,2.458,3.09,3.105,3.286)
    var age := t-3.178
    var land := beat(t,3.697,3.914,4.135,4.949)
    var surprise := smoothstep(4.144,5.17,t)
    var track := beat(t,3.943,4.303,4.856,5.452)
    var departure := smoothstep(6.264,7.138,t)
    place+=POUNCE.normalized()*jump.travel(age)
    _launch(age)
    bow=.19*stalk+.148*coil+.087*load+.323*land
    sit_back=.059*coil+.121*load
    nod=-.102*stalk-.052*coil+.038*load+.058*air
    lunge=beat(t,3.113,3.448,3.54,3.829)
    var tension := clampf((t-2.32)/.81,0.,1.)
    wag=.49*tension*sin(9.*tension+6.*tension*tension)*(1.-smoothstep(3.077,3.207,t))
    curl=.33*stalk+.668*beat(t,.27,1.986,3.151,3.592)+.85*beat(t,3.147,3.41,3.68,4.123)+.413*land+.389*surprise
    yaw=-.185-.733*surprise-.317*departure
    tilt-=.172*beat(t,4.61,5.17,6.43,6.932)
    chin=.263*coil-.155*surprise+.357*air+.242*land-.327*track-.193*departure
    eyes=Vector2(.106-.164*surprise+.178*track-.208*departure,-.145+.167*surprise-.097*coil-.273*air+.362*track+.27*departure)
    opening+=.181*surprise-.188*stalk+.37*beat(t,.451,1.912,3.493,3.792)
    pupils+=.463*coil+.176*surprise
    wink*=1.-stalk
    wink=maxf(wink,maxf(beat(t,3.794,3.87,3.937,4.057),beat(t,6.036,6.132,6.287,6.494)))
    focus=Vector3(place.x+.526,1.155+.469*rise-.212*coil,place.y+.17)
    width=6.72+.274*air-.962*surprise
    pan=14.-11.*surprise
    pitch=17.+7.*coil-3.*surprise

func _heist(t: float) -> void:
    var direction := Vector2(1.,.155).normalized()
    var age := t-1.734
    var before := minf(0.,age+jump.prep)
    var u := clampf(age/jump.flight,0.,1.)
    var after := age-jump.flight
    var start := DOCK-direction*jump.length
    place=start+direction*(before*jump.enter+jump.travel(age))
    heading=atan2(direction.x,direction.y)
    release_point=start+direction*(jump.plant(3)-.48)
    contact_point=DOCK+direction*.48
    weight=1.-smoothstep(-jump.prep,-jump.push,age)
    speed=jump.enter*weight
    fast=energy
    steps=.30+before*jump.enter/lerpf(WALK_STRIDE,TROT_STRIDE,energy)
    target=fish.get_parent_node_3d().to_global(neutral[fish].origin)
    lock_on=beat(t,-.26,.654,3.725,4.056)
    var land := beat(after,-.155,.076,.14,.644)
    var snatch := beat(t,3.381,4.05,4.263,4.94)
    var proud := smoothstep(4.287,5.23,t)
    var sight := beat(t,.146,.689,.822,1.37)
    _launch(age)
    nod+=.096*sight
    bow+=.054*sight+.241*snatch
    dip=snatch
    curl+=.172+.174*smoothstep(2.79,3.657,t)+.46*fast*weight
    held=smoothstep(4.059,4.207,t)
    chin=-.163*(1.-u)+.138*land-.061*proud+.243*air
    yaw+=-.151-1.04*proud+.126*snatch+.14*beat(t,2.68,2.92,3.05,3.376)
    tilt+=.138*proud-.116*sight
    var slow_blink := .36*beat(t,5.416,5.703,6.36,6.868)+.64*beat(t,5.686,5.986,6.174,6.537)
    wink=maxf(wink,maxf(beat(t,4.017,4.133,4.362,4.663),slow_blink))
    eyes=Vector2(-.066-.054*proud,.131*(1.-u)-.234*land-.184*snatch-.195*air)
    var push := smoothstep(2.59,5.502,t)
    focus=Vector3(place.x+.616-.379*push,1.083+rise*.916-.145*push,place.y+.115)
    width=7.344+.941*air-.397*push
    pan=11.-15.*push
    pitch=16.+8.*snatch+2.*push


func _pose(t: float, dt: float) -> void:
    rig.position=Vector3(place.x,rise,place.y)
    rig.rotation.y=heading
    # Use the same phase for the loaded foreleg and its moving shoulder.
    # A walking rear foot leads by just under a quarter-cycle. At a trot
    # diagonal partners carry the load and compress together.
    var cycle := TAU*steps
    var rear_cycle := cycle+TAU*lerpf(REAR_LEAD,.5,fast)
    var load := cycle-PI*_stance(true)
    var rear_load := rear_cycle-PI*_stance(false)
    var shoulder_swing := weight*cos(load)
    var hip_swing := weight*cos(rear_load)
    var breath := (.014-.011*weight)*sin(2.38*t)
    # Walk over a loaded leg. Sink into a pair of legs at a trot.
    var settle := weight*lerpf(.019,-.025,fast)
    var front_lift := settle*cos(2.*load)
    var rear_lift := 1.32*settle*cos(2.*rear_load)
    var landing := smoothstep(.128,.269,bow)
    var bend := clampf(turn_rate/maxf(speed,.94),-1.,1.)*weight*.117
    var press := .132*dip
    var chest := Vector3(-.016*shoulder_swing+.026*bend,breath+front_lift-.993*bow-.064*dip,press+.082*lock_on-.46*sit_back)
    var pelvis := Vector3(-.023*hip_swing+.153*wag,.007*sin(2.38*t-.41)+rear_lift-.421*bow-sit_back,press*.287)
    var arch := .009*weight*sin(2.*cycle+.361)+.057*landing+.006*sin(2.38*t-.365)
    if jumping:
        var body := jump.trunk.at(leap_age)
        var mix_in := beat(leap_age,-jump.prep,-jump.push,flight+.31,flight+jump.SETTLE)
        chest.y=lerpf(chest.y,body[0],mix_in)
        pelvis.y=lerpf(pelvis.y,body[1],mix_in)
        chest.x+=.119*bank
        pelvis.x-=.089*bank
        arch=lerpf(arch,body[3],mix_in)
        var drive := .145*beat(leap_age,-jump.push,.0,.0,.34*flight)
        chest.z=lerpf(chest.z,drive-.38*body[2],mix_in)
        pelvis.z=lerpf(pelvis.z,drive+.62*body[2],mix_in)
    # Pitch about the middle of the back. The reach comes from the legs,
    # so lifting the shoulders never stretches the belly between them.
    var across := Vector2(chest.x-pelvis.x,chest.y-pelvis.y)
    var excess := 1.05+chest.z-pelvis.z-sqrt(maxf(.0,1.075*1.075-across.length_squared()))
    chest.z-=.5*maxf(.0,excess)
    pelvis.z+=.5*maxf(.0,excess)
    var waist := Vector3(.018*weight*sin(cycle+.957)-bend-.053*wag,arch,-.006*weight*sin(2.*cycle))
    var shoulder_roll := -.023*shoulder_swing+.095*bank
    var hip_roll := -.022*hip_swing+.056*wag-.066*bank
    var slide := -.035*weight*cos(cycle-.126)
    var trail := -.04*weight*cos(rear_cycle-.126)
    var saddle := Vector4(shoulder_roll,hip_roll,slide,trail)
    var steering := mode==0 and manual and not jumping and (dt>0. or not prints.is_empty())
    if steering and prints.is_empty():
        for foot in foot_positions: prints.append(Vector2(foot.x,foot.y))
        swing_start=prints.duplicate()
        swinging=PackedFloat32Array([-1.,-1.,-1.,-1.])
        inherited=PackedFloat32Array([0.,0.,0.,0.])
        for i in 4:
            # Retain the fraction of the patrol swing already completed.
            var step := entry[4*i+1]
            if step.z>step.w:
                swinging[i]=(step.z-step.w)/(1.-step.w)
                inherited[i]=swinging[i]
    for i in 4: _step(i,steering,dt)
    if mode==0 and manual and not jumping:
        if steering: _pass()
        else: _clearance()
    for i in 4:
        var side := 1. if i%2 else -1.
        var joint := chest+Vector3(0.,shoulder_roll,slide)*side if i<2 else pelvis+Vector3(.0,hip_roll,trail)*side
        # A blade glides over the rib cage. Its lower end swings with
        # the reaching paw and rides high when it takes the load.
        if i<2:
            joint.z+=clampf((gait[i*4].z-chest.z)*.19,-.112,.128)
            joint.y+=-.021*side*shoulder_swing+.042*absorb
            joint.z-=side*.47*bend
        else:
            joint.z+=side*.64*bend
        _limb(i,joint)
    # The base stays at the sacrum. The tip follows the change of balance
    # late and the flag streams back when Charlie picks up speed.
    var happy := 1. if mode==1 else 0.
    var wave := (2.73+happy*1.46)*t+.42*sin(1.84*t)+.15*hip_swing
    var swing := .254+.146*weight+.183*happy+.372*energy*air
    var stream := minf(1.,curl)
    var low := (1.-smoothstep(3.207,3.754,t))*stream if mode==2 else .0
    var tail_root := Basis.from_euler(Vector3(-.103-.521*stream,.44*swing*sin(wave)-bend,-.09*wag))
    var tail_mid := _tail_arc(wave-.63,swing,-.267-1.094*stream-.243*low,bend+.2*bank)
    var tail_tip := _tail_arc(wave-1.41,swing*1.34,-.253-1.183*stream-.457*low+.11*sin(4.8*t)+.19*happy,bend+.38*bank)
    # The neck absorbs most of the stride. Aim after positioning the head
    # so the eyes also compensate for takeoff and the height of the crate.
    var head_motion := chest+Vector3(.011*shoulder_swing+.89*bend,-front_lift-.066*weight+.014*weight*cos(2.*(cycle+.817)),.097*weight+.009*weight*sin(2.*cycle-1.4))
    face.position=neutral[face].origin+head_motion+Vector3(0.,nod-(.292 if mode==1 else .443)*dip,.047*dip+.115*lunge)
    face.rotation=Vector3(-.18+chin+.665*dip+.348*bow+.55*spring-.021*weight*cos(2.*cycle+.63),yaw+3.8*bend,tilt+.025*shoulder_swing)
    if lock_on>0.: _aim()
    face.position.z+=.054*smoothstep(.78,1.221,absf(face.rotation.y))
    var band: Node3D=pieces.CatBandWalk
    var rest: Transform3D=neutral[band]
    var neck := chest.lerp(face.position-neutral[face].origin,.55)
    var bend_neck := Basis(Vector3.RIGHT,.485*dip+.146*lock_on+.165*spring)
    band.transform=Transform3D(bend_neck*rest.basis,rest.origin+neck)
    var charm: Node3D=pieces.CatCharmWalk
    charm.position=band.transform*(rest.affine_inverse()*neutral[charm].origin)
    charm.rotation=Vector3(-.176+.051*weight*sin(2.*cycle-1.62)-.232*air,.116*sin(t*2.23)+.451*face.rotation.y,-.092+.148*weight*sin(cycle-.924)+.526*spring)
    var left := _brush_cheek(-1.,chest)
    var right := _brush_cheek(1.,chest)
    for mat: ShaderMaterial in lab.posing.CatMaskWalk:
        mat.set_shader_parameter("cheek_l",left)
        mat.set_shader_parameter("cheek_r",right)
    for mat: ShaderMaterial in lab.posing.CatRibs:
        mat.set_shader_parameter("chest",chest)
        mat.set_shader_parameter("pelvis",pelvis)
        mat.set_shader_parameter("lumbar",waist)
        mat.set_shader_parameter("saddle",saddle)
        mat.set_shader_parameter("gait",gait)
        mat.set_shader_parameter("bind_point",legs.bind_point)
        mat.set_shader_parameter("bone_rotation",legs.rotation)
        mat.set_shader_parameter("tail_base",flag.position)
        mat.set_shader_parameter("tail_root",tail_root)
        mat.set_shader_parameter("tail_mid",tail_mid)
        mat.set_shader_parameter("tail_tip",tail_tip)
        mat.set_shader_parameter("throat",rest.origin)
        mat.set_shader_parameter("neck_turn",bend_neck)
        mat.set_shader_parameter("neck_shift",neck)
    for j in 2:
        var ear: Node3D = pieces.CatEarRWalk if j else pieces.CatEarLWalk
        ear.rotation.y-=.18*face.rotation.y
        ear.rotation.z+=(.23*air+.116*bow+.137*absf(nod))*(1. if j else -1.)
        var mat: ShaderMaterial=lab.irises[j]
        var crossed := beat(t,5.18,5.721,6.221,6.736) if mode==2 else 0.
        mat.set_shader_parameter("gaze",eyes+Vector2(-.207 if j else .207,-.303)*crossed)
        mat.set_shader_parameter("open",clampf((opening+.023*(1 if j else -1))*(1.-wink),.0,1.))
        mat.set_shader_parameter("dilation",pupils+.121*absf(lab.looks[lab.active].evening))
    pieces.CatTongueWalk.visible=lick>.02
    pieces.CatTongueWalk.rotation.x=-1.19*(1.-dip)
    pieces.CatTongueWalk.scale=Vector3(.935,1.18*lick,1.395*lick)
    floor_mat.set_shader_parameter("charlie",place)
    floor_mat.set_shader_parameter("body_shadow",Vector3(sin(heading),cos(heading),.924/(1.+1.76*rise)))
    floor_mat.set_shader_parameter("feet",foot_positions)
    if mode==3:
        deck.set_shader_parameter("feet",foot_positions)
        deck.set_shader_parameter("charlie",place)
        deck.set_shader_parameter("cat_height",rise)

func _tail_arc(phase: float, amplitude: float, angle: float, bend: float) -> Basis:
    var sweep := amplitude*(sin(phase)+.19*sin(phase*1.76-.43))
    return Basis(Vector3.RIGHT,angle)*Basis(Vector3.BACK,sweep)*Basis(Vector3.UP,-bend)

func _aim() -> void:
    var to := rig.to_local(target)-face.position
    var down := atan2(-to.y,Vector2(to.x,to.z).length())
    var across := atan2(to.x,to.z)
    var look := clampf(down*.72-.055,-.31,.56)
    var turn := clampf(across*.68-.107*signf(heading),-.52,.52)
    if mode==3: turn-=.172*beat(time,.094,.541,.742,1.246)
    face.rotation.x=lerpf(face.rotation.x,look,lock_on)
    face.rotation.y=lerpf(face.rotation.y,turn,lock_on)
    eyes=eyes.lerp(Vector2(clampf((across-turn)*1.22,-.4,.4),clampf((look-down)*1.34,-.414,.38)),lock_on)

func _brush_cheek(side: float, chest: Vector3) -> Vector3:
    var tip := face.transform*Vector3(side*.567,-.197,.013)
    var shoulder := chest+Vector3(0.,1.016,.51)
    var delta := tip-shoulder
    var distance := (delta/Vector3(.439,.485,.54)).length()
    var pressure := 1.-smoothstep(.78,1.29,distance)
    return face.basis.inverse()*(Vector3(.124*side,.126,.013)*pressure)

func _stance(front: bool) -> float:
    return lerpf(.61 if front else .59,.5,fast)

func _step(index: int, steering: bool, dt: float) -> void:
    if jumping and mode!=3:
        var pad := entry[index*4] if mode==0 else Vector4.ZERO
        var heel := entry[index*4+1].x if mode==0 else 0.
        jump.step(leap_age,index,Vector3(pad.x,pad.y,pad.z),heel,pad.w,gait)
        return
    var front := index<2
    var side := 1. if index%2 else -1.
    var limb: Node3D=pieces[LIMBS[index]]
    var duty := _stance(front)
    var stride := lerpf(WALK_STRIDE,TROT_STRIDE,fast)
    var phase := fposmod(steps+.5*(index%2)+(0. if front else lerpf(REAR_LEAD,.5,fast)),1.)
    var rest := Vector2(limb.position.x,limb.position.z+.057)
    var spread := (1. if front else -1.)*fast*(.129+.189*(1.-fast))
    if steering:
        _steer(index,rest,phase,duty,dt)
        phase=duty+(1.-duty)*swinging[index] if swinging[index]>=0. else minf(phase,duty)
    var swing := clampf((phase-duty)/(1.-duty),0.,1.)
    # In stance the paw cancels the travel of the body. On release, the
    # carpus folds early, then straightens before the pads come down.
    var exponent := .87 if front else 1.04
    var progress := smoothstep(0.,1.,pow(swing,exponent))
    var size := 1. if jumping else weight
    var narrow := .038*size
    var travel := (duty*.5-phase+progress)*stride*size
    var planted := Vector2.ZERO
    if steering:
        var at := (prints[index]-place).rotated(heading)-rest
        if swinging[index]>=0.:
            var from := (swing_start[index]-place).rotated(heading)-rest
            if inherited[index]>0.:
                # Only the remaining arc carries the paw to the new mark.
                var done := smoothstep(0.,1.,pow(inherited[index],exponent))
                progress=(progress-done)/maxf(1.-done,.00001)
            at=from.lerp(at,progress)
            size=1. if inherited[index]>0. else clampf(swing_start[index].distance_to(prints[index])/(.45*stride),.30,1.)
        planted=at
    if mode in [1,2]:
        var mid := steps-phase+duty*.5
        var first := _walk_in(mid)
        var next := _walk_in(mid+1.)
        travel=lerpf(first,next,progress)-_walk_in(steps)
        size=minf(1.,(next-first)/(.45*stride))
        narrow=.038*lerpf(minf(1.,(walk_span-first)/.5),minf(1.,(walk_span-next)/.5),progress)
    var carry := sin(PI*pow(swing,.84))*size
    var peel := smoothstep(.70*duty,duty,phase)*(1.-smoothstep(0.,.42,swing))
    var flexion := beat(swing,0.,.35 if front else .48,.38 if front else .5,.91)
    var tuck := size*(.19*peel+(.93+.14*fast if front else .13)*flexion)
    var height := (.172 if front else .139)+fast*(.051 if front else .071)
    var toe := Vector3(side*(.028*carry-narrow),carry*height,travel+spread*size)
    if steering:
        toe.x=planted.x+side*.04*carry*_swing_fade(index)
        toe.z=planted.y
    elif mode==0 and not manual:
        rest.x-=.038*side
        var mid := steps-phase+duty*.5
        var print_pos := _print_at(mid,rest)
        if swing>0.:
            print_pos=print_pos.lerp(_print_at(mid+1.,rest),progress)
        var offset := (print_pos-place).rotated(heading)-rest
        toe.x+=offset.x
        toe.z=offset.y
    elif mode==0 and absf(turn_rate)>.001:
        # Locate the footprint at mid-stance on the curved path, then
        # express that fixed point in the moving body frame. Both tracks
        # now follow the same turn center, at different radii.
        var advance := maxf(speed,.407*absf(turn_rate))
        var a := clampf(toe.z*turn_rate/maxf(.42,advance),-.662,.662)
        var radius := speed/turn_rate-(limb.position.x+toe.x)
        var length := limb.position.z+.057
        toe.x+=clampf(length*sin(a)+radius*(1.-cos(a)),-.212,.212)
        toe.z=radius*sin(a)+length*(cos(a)-1.)
    var heel_roll := size*((.97 if front else .81)*beat(swing,0.,.27,.31,.73)-.20*beat(swing,.67,.86,.88,1.))
    if jumping:
        jump.step(leap_age,index,toe,tuck,heel_roll,gait)
        return
    gait[index*4]=Vector4(toe.x,toe.y,toe.z,heel_roll)
    gait[index*4+1]=Vector4(tuck,carry,phase,duty)

# Under live steering the next bend is unknown. Keep a print in alley
# coordinates until lift-off, then aim for the middle of the next stance.
func _steer(i: int, rest: Vector2, phase: float, duty: float, dt: float) -> void:
    if dt<=0.: return
    var offset := (prints[i]-place).rotated(heading)-rest
    var rate := Vector2(speed,.72*turn_rate).length()/lerpf(WALK_STRIDE,TROT_STRIDE,fast)
    var going := rate>.12
    var busy := 0
    for s in swinging: busy+=int(s>=0.)
    if swinging[i]<0.:
        var strain := Vector2(1.7*offset.x,offset.y).length()
        var lift := phase>=duty or strain>lerpf(.28,.61,smoothstep(.2,1.2,speed))
        if not going: lift=busy==0 and strain>.045
        if not lift or busy>=2 or swinging[i^1]>=0.: return
        swinging[i]=0.
        swing_start[i]=prints[i]
    var s := swinging[i]
    var pace := 4.4
    if going:
        pace=clampf((1.-s)*rate/maxf(1.-phase,.02),2.5,6.2) if phase>=duty else maxf(3.4,2.*rate)
    s=minf(1.,s+dt*pace)
    var wait := minf(.7,((1.-s)*(1.-duty)+.5*duty)/maxf(.3,rate))*smoothstep(.08,.46,rate)
    var turn := clampf(turn_rate*wait,-.66,.66)
    var target := rest-Vector2(signf(rest.x)*.038*weight,0.)
    target.y+=(1. if i<2 else -1.)*.129*fast
    target=target.rotated(-turn)+Vector2(0.,speed*wait).rotated(-.5*turn)
    var limit := Vector2(.16,lerpf(.46,.59,fast))
    target=rest+(target-rest).clamp(-limit,limit)
    # When pivoting in place, the next print must clear the foot on
    # the inside of the bend before that foot can lift.
    var side := signf(rest.x)
    var fore := signf(rest.y)
    var opposite := foot_positions[i^1]
    var partner := foot_positions[i^2]
    var across := (Vector2(opposite.x,opposite.y)-place).rotated(heading)
    var along := (Vector2(partner.x,partner.y)-place).rotated(heading)
    var gap := .26*(1.-smoothstep(.12,.37,absf(target.y-across.y)))
    target.x=side*maxf(side*target.x,minf(.39,side*across.x+gap))
    var crossing := smoothstep(.53,.94,s)
    target.y=fore*maxf(fore*target.y,minf(.71,fore*along.y+.34)*crossing)
    prints[i]=place+target.rotated(-heading)
    if inherited[i]>.65:
        # Very late in a step there is little time to redirect the paw.
        prints[i]=prints[i].lerp(swing_start[i],smoothstep(.65,1.,inherited[i]))
    swinging[i]=-1. if s>=1. else s
    if s>=1.: inherited[i]=0.

func _swing_fade(i: int) -> float:
    return smoothstep(0.,.3,swinging[i]-inherited[i]) if inherited[i]>0. else 1.

func _pass() -> void:
    # Around a planted foot, widen only the moving arc. Ease the detour
    # away at both ends so contact never pulls the paw across the ground.
    for i in 4:
        if swinging[i]<0.: continue
        var other := i^1
        var a: Vector3=pieces[LIMBS[i]].position+Vector3(gait[4*i].x,0.,gait[4*i].z)
        var b: Vector3=pieces[LIMBS[other]].position+Vector3(gait[4*other].x,0.,gait[4*other].z)
        var side := 1. if i%2 else -1.
        var near := 1.-smoothstep(.12,.43,absf(a.z-b.z))
        gait[4*i].x+=side*clampf(.27-side*(a.x-b.x),0.,.21)*near*sin(PI*swinging[i])*_swing_fade(i)

func _clearance() -> void:
    # The outside track gets longer on a tight corner. Keep enough space
    # for each pad, favoring the planted paw when the other passes it.
    for i in [0,2]:
        var opposite: int=i+1
        var a := gait[i*4]
        var b := gait[opposite*4]
        var share := (a.y+.007)/(a.y+b.y+.014)
        var span: float=pieces[LIMBS[opposite]].position.x-pieces[LIMBS[i]].position.x
        var dx := maxf(0.,.293-(span+b.x-a.x))
        a.x-=share*dx
        b.x+=(1.-share)*dx
        gait[i*4]=a
        gait[opposite*4]=b
    for i in 2:
        var a := gait[i*4]
        var b := gait[i*4+8]
        var share := (a.y+.007)/(a.y+b.y+.014)
        var dz := maxf(.0,.383-(1.05+a.z-b.z))
        a.z+=share*dz
        b.z-=(1.-share)*dz
        gait[i*4]=a
        gait[i*4+8]=b

func _limb(index: int, joint: Vector3) -> void:
    var limb: Node3D=pieces[LIMBS[index]]
    var step_pose := gait[index*4]
    var toe := Vector3(step_pose.x,step_pose.y,step_pose.z)
    var data := gait[index*4+1]
    var tuck := data.x
    if mode==0 and not jumping:
        entry[index*4]=step_pose
        entry[index*4+1]=data
    var paw := rig.to_global(limb.position+toe+Vector3(0,0,.057))
    if mode==0:
        var rim := Vector2(paw.x-2.702,paw.z-2.47).length()
        var grate := maxf(absf(paw.x+3.68)-.757,absf(paw.z-2.407)-.458)
        toe.y+=.043*(1.-smoothstep(.797,.94,rim))+.071*(1.-smoothstep(-.031,.074,grate))
    legs.solve(index,joint,toe,step_pose.w,tuck,gait)
    var solved := gait[index*4]
    paw=rig.to_global(limb.position+Vector3(solved.x,solved.y,solved.z+.057))
    var support := .939 if mode==3 and paw.x>3.064 else .0
    foot_positions[index]=Vector3(paw.x,paw.z,.741*maxf(0.,1.-3.16*absf(paw.y-support)))

func _milk_props(t: float) -> void:
    var ripple := fposmod((t-2.767)*2.546,1.)
    pieces.MilkRing.visible= t>2.791 and t<4.711 and ripple<.956
    pieces.MilkRing.scale=Vector3.ONE*(.126+1.234*ripple)
    pieces.CreamDrops.global_transform=face.global_transform
    pieces.CreamDrops.visible= t>4.378 and t<5.398

func _flutter(t: float) -> Vector3:
    var retreat := smoothstep(3.407,4.528,t)
    var p := Vector3(1.296+.189*sin(t*3.232),.321+.127*sin(5.03*t),3.661+.117*cos(t*3.56))
    return p+Vector3(1.054,1.401,.378)*retreat+Vector3(.365,.004,.19)*sin(PI*retreat)

func _butterfly(t: float) -> void:
    var through := smoothstep(4.532,5.615,t)
    var hover := beat(t,5.182,5.763,6.207,6.536)
    var leave := smoothstep(6.237,7.244,t)
    var nose := face.to_global(Vector3(.082,-.098,.566))
    var p := _flutter(t).lerp(nose,through)
    p+=Vector3(.318,.345,-.074)*sin(PI*through)
    bug.position=p+Vector3(-1.834,1.516,.126)*leave
    bug.scale=Vector3.ONE*(1.334-.542*hover)
    bug.rotation=Vector3(-1.132-.22*hover,.323+.358*sin(t*4.),.196*sin(t*3.)-.44*hover)
    var flap := .543+(.592-.413*hover)*sin(t*26.)-.151*hover
    pieces.WingL.rotation.z=-flap
    pieces.WingR.rotation.z=flap

func _sardine(t: float) -> void:
    var watch := smoothstep(1.88,2.962,t)
    lab.ralph.position.x-=.71*watch
    lab.ralph.position.y+=watch*.093+.223*beat(t,4.161,4.456,4.719,5.201)
    lab.ralph.rotation.z+=.229*beat(t,4.329,4.846,6.111,6.983)
    var mouth := face.to_global(Vector3(-.026,-.284,.557))
    fish.transform=neutral[fish]
    fish.global_position=fish.global_position.lerp(mouth,held)
    fish.global_rotation=Vector3(.089*held,lerp_angle(.172,face.global_rotation.y,held),held*(-.177+.107*sin(t*5.493)))
