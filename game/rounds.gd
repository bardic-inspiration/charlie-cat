extends RefCounted
## Charlie on his rounds: where he goes, what he looks at and when. The body
## itself lives in cat_gait, cat_leap and cat_poses. Alley floor points are X, Z.
## Apart from player steering, any moment can be sampled without its past.
const Pose = preload("res://cat_pose.gd")
const Poses = preload("res://cat_poses.gd")
const Gait = preload("res://cat_gait.gd")
const Leap = preload("res://cat_leap.gd")
const Life = preload("res://cat_life.gd")
const REST = Leap.REST
const TITLES = ["Walk","Milk run","Butterfly","Fresh fish"]
const MILK = Vector2(-3.015,1.316)
const GARDEN = Vector2(-1.17,2.677)
const DOCK = Vector2(4.097,1.913)
const COUNTER = .939
const WALK_STRIDE = Gait.WALK_STRIDE
const TROT_STRIDE = Gait.TROT_STRIDE
const WALK_SPEED = 1.516
const RUN_SPEED = 3.47
const CAN = Vector2(1.34,.12)
const HOME = Vector2(-1.427,1.485)
const TRACK = .055                      # how far each paw steps in under him
const ARM = .72                         # turning by one radian costs this much walking
const SPIN = 3.4                        # radians a second, about as fast as four legs can follow

var lab
var charlie
var rig: Node3D
var bug: Node3D
var fish: Node3D
var pieces := {}
var neutral := {}
var floor_mat: ShaderMaterial
var deck: ShaderMaterial
var canopy: Node3D
var preset_time := 0.
var mode := -1
var time := 0.

# Travel
var place := HOME
var heading := .976
var rise := 0.
var steps := 0.
var weight := 0.
var fast := 0.
var speed := 0.
var turn_rate := 0.
var moving := Vector2.ZERO              # metres a second under player control
var strain := 0.                        # how far the furthest planted paw has been left behind
var turning := 0.                       # what the player is asking of his heading
var bend := 0.                          # curvature of his path, + to his left
var manual := false
var seeking := false
var goal := HOME
var route: Array[Vector2] = []
var loop: Array[Vector4] = []           # steps, x, z, heading
var course := Callable()                # steps to x, z, heading. Studies set their own
var cadence := 1.

# Paws under player control. A planted paw keeps its spot until it is lifted.
var spots: Array[Vector3] = []          # x, z, heading
var lifted: Array[Vector3] = []
var swing := PackedFloat32Array([-1.,-1.,-1.,-1.])
var paws: Array[Vector3] = []           # all four in the alley, any mode
var foot_positions := PackedVector3Array()

# Jumps
var jump: Leap
var leap_active := false
var leap_start := 0.
var leap_age := 0.
var flight := 0.
var energy := 0.
var approach_speed := 0.
var release_point := Vector2.ZERO
var contact_point := Vector2.ZERO
var entry_steps := 0.
var entry_weight := 0.
var entry_fast := 0.

# Acting
var pose := Pose.new()
var wink := 0.
var lap := 0.
var held := 0.
var target := Vector3.ZERO

# Camera
var angle := 0
var camera_side := 1.
var focus := Vector3.ZERO
var pitch := 24.
var pan := -9.
var width := 9.

func _init(host) -> void:
    lab=host
    charlie=lab.charlie
    rig=charlie.root
    canopy=lab.block.find_child("Canopy",true,false)
    var art: Node3D = preload("res://models/Rounds.glb").instantiate()
    lab.block.add_child(art)
    for item: Node3D in art.find_children("*","Node3D",true,false):
        pieces[str(item.name)] = item
        neutral[item] = item.transform
    bug=pieces.Monarch
    fish=pieces.Sardine
    foot_positions.resize(4)
    for i in 4:
        spots.append(Vector3.ZERO)
        lifted.append(Vector3.ZERO)
        paws.append(REST[i])
    _survey()
    for n in [pieces.MilkBar,pieces.Garden,pieces.FishStand]: n.visible=false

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
    pieces.MilkBar.visible=which==1
    pieces.Garden.visible=which==2
    pieces.FishStand.visible=which==3
    floor_mat=lab.paints["pavement"]
    deck=lab.paints["deck"]
    floor_mat.set_shader_parameter("vignette",maxi(0,which))
    if which==2: _plan_pounce()
    if which==3: _plan_heist()
    if which>=0:
        lab.resting=false
        lab.groom=-1.
        lab.gag=-1.
        lab.shot=0
        lab.frozen=false
        manual=false
        seeking=false
        course=Callable()
        cadence=1.
        fast=0.
        speed=0.
        weight=0.
        turn_rate=0.
        bend=0.
        steps=0.
        rise=0.
        camera_side=1.
        sample(0.,0.)
    if lab.monitor: lab.monitor.queue_redraw()

# --- getting about ----------------------------------------------------------
func direct(p: Vector2) -> void:
    if leap_active: return
    _take_over()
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

## His beat: two straights and two easy turns, measured in strides. A turn
## costs him extra, because the outside legs have further to go.
func _survey() -> void:
    const N = 480
    const HALF = 2.36
    const R = 1.02
    var side := 2.*HALF
    var total := 2.*side+TAU*R
    var raw: Array[Vector2] = []
    for i in N:
        var s := total*i/N
        if s<side: raw.append(Vector2(s-HALF,-R))
        elif s<side+PI*R:
            var a := (s-side)/R-PI*.5
            raw.append(Vector2(HALF+R*cos(a),R*sin(a)))
        elif s<2.*side+PI*R: raw.append(Vector2(HALF-(s-side-PI*R),R))
        else:
            var a := (s-2.*side-PI*R)/R+PI*.5
            raw.append(Vector2(-HALF+R*cos(a),R*sin(a)))
    # Ease in and out of the turns.
    for pass_ in 3:
        var copy := raw.duplicate()
        for i in N:
            var sum := Vector2.ZERO
            for k in range(-14,15): sum+=copy[posmod(i+k,N)]
            raw[i]=sum/29.
    var walked := 0.
    var facing := 0.
    for i in N+1:
        var p := raw[i%N]
        var ahead := raw[(i+1)%N]-raw[posmod(i-1,N)]
        var h := atan2(ahead.x,ahead.y)
        if i>0:
            h=facing+angle_difference(facing,h)
            walked+=sqrt(p.distance_squared_to(raw[i-1])+pow(ARM*(h-facing),2.))/WALK_STRIDE
        facing=h
        loop.append(Vector4(walked,p.x,2.502+p.y,h))

func _patrol(step: float) -> Vector3:
    var whole := loop[-1].x
    var d := fposmod(step+.86,whole)
    var lo := 0
    var hi := loop.size()-1
    while hi-lo>1:
        var m := (lo+hi)>>1
        if loop[m].x<=d: lo=m
        else: hi=m
    var u := inverse_lerp(loop[lo].x,loop[hi].x,d)
    var p := loop[lo].lerp(loop[hi],u)
    return Vector3(p.y,p.z,p.w+(loop[-1].w-loop[0].w)*floorf((step+.86)/whole))

## Hand him to the player without moving a paw.
func _take_over() -> void:
    if manual: return
    manual=true
    moving=Vector2(sin(heading),cos(heading))*speed
    turning=0.
    for i in 4:
        var ph := Gait.phase(steps,i,fast)
        var d := Gait.duty(fast,i)
        var at := Vector3(paws[i].x,paws[i].z,heading)
        spots[i]=at
        lifted[i]=at
        swing[i]=(ph-d)/(1.-d) if weight>.1 and ph>d else -1.
        if swing[i]>0.:
            # Work back to where this swing would have started.
            var land := _landing(i,swing[i])
            var s := Gait.carry(swing[i],fast,i)
            if s<.9: lifted[i]=(at-land*s)/(1.-s)
            else: swing[i]=-1.

## Stand him somewhere, squarely.
func stand_at(p: Vector2, facing: float) -> void:
    manual=true
    seeking=false
    place=p
    heading=facing
    speed=0.
    strain=0.
    moving=Vector2.ZERO
    weight=0.
    turn_rate=0.
    bend=0.
    for i in 4:
        spots[i]=_under(i,place,heading)
        swing[i]=-1.

## A paw's place under its own shoulder or hip. On a curve those follow the
## path he walks: shoulders already round it, hips still to come. `k` is the
## curvature there, + to his left.
func _beneath(i: int, at: Vector3, k: float, track: float) -> Vector3:
    var z: float=REST[i].z+Gait.spread(i,fast)
    var x: float=REST[i].x-signf(REST[i].x)*track
    var a := k*z
    var aside := .5*k*z*z
    if absf(k)>.02:
        aside=(1.-cos(a))/k
        z=sin(a)/k
    var p := Vector3(aside,0,z).rotated(Vector3.UP,at.z)+Vector3(x,0,0).rotated(Vector3.UP,at.z+a)
    return Vector3(at.x+p.x,at.y+p.z,at.z+a)

func _under(i: int, at: Vector2, facing: float) -> Vector3:
    return _beneath(i,Vector3(at.x,at.y,facing),clampf(bend,-1.1,1.1)*weight,TRACK*weight)

## Where a paw in the air is going to land, if he keeps doing what he does now.
func _landing(i: int, s: float) -> Vector3:
    if weight<.05: return _under(i,place,heading)
    var d := Gait.duty(fast,i)
    var rate := maxf(speed,ARM*absf(turn_rate))/Gait.stride(fast)
    var wait := minf(((1.-s)*(1.-d)+d*.5)/maxf(rate,.3),.9)
    var twist := clampf(turn_rate*wait,-1.1,1.1)
    # Along an edge he moves a little sideways, so go by where he is going.
    var to := _under(i,place+moving.rotated(-twist*.5)*wait,heading+twist)
    # Legs swing further to the front than to the side.
    var home := _under(i,place,heading)
    var off := Vector2(to.x-home.x,to.y-home.y).rotated(heading)
    var far := lerpf(.50,.60,fast)
    off=Vector2(clampf(off.x,-.24,.24),clampf(off.y,-far,far)).rotated(-heading)
    return Vector3(home.x+off.x,home.y+off.y,to.z)

func _travel(dt: float) -> void:
    var stick := Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
    if stick.length()>.1:
        _take_over()
        seeking=false
        stick=stick.normalized().rotated(-deg_to_rad(pan))
    if not manual:
        steps=time*cadence
        var here := _course(steps)
        var next := _course(steps+.02)
        var back := _course(steps-.02)
        place=Vector2(here.x,here.y)
        heading=here.z
        var span := Vector2(next.x-back.x,next.y-back.y).length()
        bend=angle_difference(back.z,next.z)/maxf(span,.01)
        speed=span/.04*cadence
        turn_rate=bend*speed
        weight=1.
        return
    if dt<=0.: return
    if seeking:
        var to := goal-place
        while route.size()>0 and place.distance_to(route[0])<(.164 if route.size()>1 else .067):
            route.pop_front()
        if route.is_empty(): seeking=false
        else:
            to=route[0]-place
            stick=to.normalized()
    # The body waits for a foot that is about to be left behind.
    var give := 1.-.7*smoothstep(.58+.10*fast,.80+.10*fast,strain)
    var target_speed := 0.
    var last_heading := heading
    if stick.length_squared()<=.01: turning=0.
    if stick.length_squared()>.01:
        var desired := atan2(stick.x,stick.y)
        # Lean into the turn, then ease out of it. He slows down to go round.
        var left := angle_difference(heading,desired)
        var spin := lerpf(.80,1.,smoothstep(.1,1.,speed))*SPIN
        turning=move_toward(turning,clampf(left*5.2,-spin,spin),dt*24.)
        heading+=turning*give*dt
        var alignment := cos(angle_difference(heading,desired))
        target_speed=(RUN_SPEED if Input.is_key_pressed(KEY_SHIFT) else WALK_SPEED)*smoothstep(.2,.985,alignment)
        if seeking: target_speed=minf(target_speed,route[0].distance_to(place)*4.789)
    speed=move_toward(speed,target_speed,dt*8.8)
    var wanted := place+Vector2(sin(heading),cos(heading))*speed*give*dt
    var bounded := limit_point(wanted)
    if bounded.y-wanted.y>speed*dt*.9:
        bounded=limit_point(Vector2(place.x,wanted.y))
    var next_place := place.move_toward(bounded,speed*dt)
    turn_rate=lerpf(turn_rate,angle_difference(last_heading,heading)/dt,minf(1.,dt*15.))
    var distance := next_place.distance_to(place)
    speed=minf(speed,distance/dt)
    moving=(next_place-place)/dt
    fast=move_toward(fast,smoothstep(1.83,3.2,speed),dt*4.8)
    var motion := sqrt(distance*distance+pow(turn_rate*dt*ARM,2.))
    steps+=motion/lerpf(WALK_STRIDE,TROT_STRIDE,fast)
    weight=move_toward(weight,smoothstep(.02,.58,motion/dt),dt*6.)
    # Turning on the spot he stays straighter, so his feet can keep up.
    var most := lerpf(.40,1.1,smoothstep(.2,1.2,speed))
    bend=lerpf(bend,clampf(turn_rate/maxf(speed,.9),-most,most),minf(1.,dt*9.))
    place=next_place
    _march(dt,motion/dt/Gait.stride(fast))

## Lift, carry and plant each paw. Nothing on the ground is ever moved.
func _march(dt: float, rate: float) -> void:
    var going := rate>.12
    strain=0.
    # How far each planted paw has been left behind. Sideways counts for more.
    var off := PackedFloat32Array([0.,0.,0.,0.])
    for i in 4:
        if swing[i]>=0.: continue
        var home := _under(i,place,heading)
        var away := Vector2(spots[i].x-home.x,spots[i].y-home.y).rotated(heading)
        off[i]=Vector2(away.x*1.7,away.y).length()
        strain=maxf(strain,off[i])
    for i in 4:
        var ph := Gait.phase(steps,i,fast)
        var d := Gait.duty(fast,i)
        if swing[i]<0.:
            var busy := 0
            for k in 4: busy+=int(swing[k]>=0.)
            var other := i^1
            var turned := absf(angle_difference(spots[i].z,heading))
            var lift := busy==0 and (off[i]>.045 or turned>.24)
            if going:
                # On the beat, unless the other one of the pair needs it more.
                # A leg running out of reach steps early, as they all do when
                # he turns on the spot.
                lift=ph>=d and (busy<2 or fast>.5) and (swing[other]>=0. or off[other]<.45 or off[other]<off[i])
                lift=lift or (off[i]>lerpf(.24,.60,smoothstep(.2,1.2,speed)) and busy<2 and swing[other]<0.)
            if lift:
                swing[i]=0.
                lifted[i]=spots[i]
        if swing[i]>=0.:
            # Come down on the beat. A foot lifted early hurries, and so does
            # one that keeps another waiting.
            var pace := 4.4
            if going:
                pace=(1.-swing[i])*rate/maxf(1.-ph,.02) if ph>=d else maxf(3.4,2.*rate)
                pace=maxf(pace,7.*smoothstep(.50,.66,strain-.10*fast))
            swing[i]=minf(1.,swing[i]+dt*pace)
            if swing[i]>=1.:
                spots[i]=_landing(i,1.)
                swing[i]=-1.

func _course(step: float) -> Vector3:
    return course.call(step) if course.is_valid() else _patrol(step)

# --- paws ----------------------------------------------------------------------
func _to_body(p: Vector3) -> Vector3:
    return (p-Vector3(place.x,rise,place.y)).rotated(Vector3.UP,-heading)

## Things on the paving he has to step onto.
func _ground(x: float, z: float) -> float:
    var rim := Vector2(x-2.702,z-2.47).length()
    var grate := maxf(absf(x+3.68)-.757,absf(z-2.407)-.458)
    return .043*(1.-smoothstep(.797,.94,rim))+.071*(1.-smoothstep(-.031,.074,grate))

func _put_paw(p: Pose, i: int, at: Vector3, ph: float, size: float) -> void:
    var y := _ground(at.x,at.y) if mode==0 else 0.
    paws[i]=Vector3(at.x,y+REST[i].y,at.y)
    p.paw[i]=_to_body(paws[i])-REST[i]
    p.turn[i]=angle_difference(heading,at.z)
    Gait.paw(p,i,ph,fast,size)

## Walk along a path. `root` gives x, z and heading for a count of strides, so
## every print can be worked out from the moment he stands over it.
func _tread(p: Pose, root: Callable, track := TRACK) -> void:
    for i in 4:
        var ph := Gait.phase(steps,i,fast)
        var d := Gait.duty(fast,i)
        var mid := steps-ph+d*.5
        var at := _print(root,i,mid,track)
        var size := 1.
        var s := clampf((ph-d)/(1.-d),0.,1.)
        if ph>d*.7:
            var next := _print(root,i,mid+1.,track)
            size=minf(1.,Vector2(next.x-at.x,next.y-at.y).length()/(.45*WALK_STRIDE))
            var u := Gait.carry(s,fast,i)
            at=Vector3(lerpf(at.x,next.x,u),lerpf(at.y,next.y,u),lerp_angle(at.z,next.z,u))
        _put_paw(p,i,at,ph,size)
        # On a curve each paw swings wide of the one it passes.
        p.paw[i].x+=(1. if i%2 else -1.)*.10*minf(1.,absf(bend))*sin(PI*s)

func _print(root: Callable, i: int, mid: float, track: float) -> Vector3:
    var a: Vector3=root.call(mid-.03)
    var b: Vector3=root.call(mid+.03)
    var span := Vector2(b.x-a.x,b.y-a.y).length()
    var k := angle_difference(a.z,b.z)/span if span>.004 else 0.
    return _beneath(i,root.call(mid),clampf(k,-1.1,1.1),track)

func _tread_free(p: Pose) -> void:
    for i in 4:
        var d := Gait.duty(fast,i)
        if swing[i]<0.:
            var ph := Gait.phase(steps,i,fast)
            _put_paw(p,i,spots[i],minf(ph,d) if weight>.5 else d*.4,weight)
        else:
            var s := swing[i]
            var to := _landing(i,s)
            var u := Gait.carry(s,fast,i)
            var at := Vector3(lerpf(lifted[i].x,to.x,u),lerpf(lifted[i].y,to.y,u),lerp_angle(lifted[i].z,to.z,u))
            var size := clampf(Vector2(to.x-lifted[i].x,to.y-lifted[i].y).length()/(.45*WALK_STRIDE),.30,1.)
            _put_paw(p,i,at,d+s*(1.-d),size)
    _clearance(p)

## On a tight corner the inside legs would cross. The paw in the air goes
## round. One that is standing is never moved.
func _clearance(p: Pose) -> void:
    for i in 4:
        if swing[i]<0.: continue
        var other := i^1
        var a: Vector3=p.paw[i]+REST[i]
        var b: Vector3=p.paw[other]+REST[other]
        var side := 1. if i%2 else -1.
        var near := 1.-smoothstep(.12,.42,absf(a.z-b.z))
        p.paw[i].x+=side*clampf(.24-side*(a.x-b.x),0.,.20)*near*sin(PI*swing[i])

# --- pose layers ---------------------------------------------------------------
func beat(t: float, a: float,b: float,c: float,d: float) -> float: return Life.beat(t,a,b,c,d)
func _blink(t: float) -> float: return Life.blink(t)
func _alive(p: Pose, t: float) -> void: wink=maxf(wink,Life.alive(p,t,weight))

## The path bends, so he does. Shoulders and hips lean into it from the middle
## and the head is already looking round the corner.
func _lean(p: Pose) -> void:
    var k := clampf(bend,-1.1,1.1)*weight
    # Shoulders and hips each sit on the path, square to it.
    p.hips.x+=.18*k
    p.chest.x+=.10*k
    p.hips_turn.y-=.60*k
    p.chest_turn.y+=.44*k
    p.hips_turn.z-=.05*k
    p.chest_turn.z-=.06*k
    p.head_turn.y+=.58*k
    p.head.x+=.05*k
    p.tail_side+=Vector4(.05,.16,.30,.42)*k

func sample(at: float, dt: float) -> void:
    time=at
    charlie.cross=0.
    var t := time
    wink=0.
    lap=0.
    held=0.
    rise=0.
    leap_age=-1.                        # no jump, no dust
    match mode:
        0:
            if leap_active: _bound(t)
            else:
                _travel(dt)
                _stroll(t)
        1: _breakfast(t)
        2: _hunt(t)
        3: _heist(t)
    pose.lids*=1.-wink
    pose.pupil+=.121*absf(lab.looks[lab.active].evening)
    rig.position=Vector3(place.x,rise,place.y)
    rig.rotation=Vector3(0.,heading,0.)
    rig.scale=Vector3.ONE
    charlie.pose=pose
    charlie.apply()
    _shadows()
    if mode==1: _milk_props(t)
    if mode==2: _butterfly(t)
    if mode==3: _sardine(t)
    _camera()

func _shadows() -> void:
    for i in 4:
        var paw: Vector3=charlie.sole(i)
        var support := COUNTER if mode==3 and paw.x>3.064 else _ground(paw.x,paw.z)
        foot_positions[i]=Vector3(paw.x,paw.z,.741*maxf(0.,1.-3.16*absf(paw.y-support)))
    charlie.shade(floor_mat,place,Vector2(sin(heading),cos(heading)),Vector2(.912,.385),.924/(1.+1.76*rise),foot_positions)
    if mode==3:
        deck.set_shader_parameter("feet",foot_positions)
        deck.set_shader_parameter("charlie",place)
        deck.set_shader_parameter("cat_height",rise)

func _camera() -> void:
    var scale_factor: float = float(lab.canvas.size.x)/lab.canvas.size.y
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

# --- the walk ------------------------------------------------------------------
func _stroll(t: float) -> void:
    _walking(t)
    if manual: _tread_free(pose)
    else: _tread(pose,_course)
    _walk_camera()

func _walk_camera() -> void:
    focus=Vector3(place.x*.906,.973,place.y*.807+.212)
    width=8.29
    pan=4.
    pitch=26.

func _walking(t: float) -> void:
    pose=Poses.stand().mix(Poses.stroll().mix(Poses.trot(),fast),weight)
    Gait.body(pose,steps,weight,fast,0.)
    _lean(pose)
    var glance := beat(fposmod(t,7.32),.381,.941,2.021,2.711)
    var happy := beat(fposmod(t,9.89),4.21,4.62,4.726,5.31)
    # He keeps half an eye on whoever is watching, when it is comfortable.
    var viewer := clampf(angle_difference(heading,0.),-1.05,1.05)*smoothstep(-1.,-.38,cos(heading))*(1.-.45*fast)
    pose.head_turn.y+=viewer*(.62+.22*glance)
    pose.head_turn.x+=.10*glance
    pose.head_turn.z+=.07*glance*signf(viewer)
    pose.gaze=Vector2(.26*viewer,.02+.10*glance)
    wink=maxf(wink,happy)
    _alive(pose,t)

# --- jumps ---------------------------------------------------------------------
func _set_approach(pace: float) -> void:
    approach_speed=clampf(pace,0.,RUN_SPEED)
    energy=smoothstep(WALK_SPEED,RUN_SPEED,approach_speed)

func leap() -> bool:
    if mode!=0 or leap_active or lab.frozen: return false
    _set_approach(speed)
    var forward := Vector2(sin(heading),cos(heading))
    var distance := lerpf(2.15,3.75,energy)
    # Restrict the whole sweep, including the braking step, to the same
    # clear lane as a walk. Refuse a jump facing directly into a wall.
    var free := 0.
    for i in range(1,49):
        var test := place+forward*distance*i/48.
        if test.distance_to(limit_point(test))>.001: break
        free=distance*i/48.
    if free<1.25: return false
    jump=Leap.new()
    jump.prep=lerpf(.46,.33,energy)
    jump.push=lerpf(.21,.19,energy)
    jump.flight=lerpf(.42,.50,energy)
    jump.climb=lerpf(3.4,4.4,energy)
    for i in 4: jump.entry[i]=paws[i]
    jump.enter_from(pose)
    jump.setup(place,place+forward*free,speed,energy)
    entry_steps=steps
    entry_weight=weight
    entry_fast=fast
    leap_active=true
    manual=true
    seeking=false
    route.clear()
    leap_start=time
    _announce()
    return true

## Tell the dust where and when.
func _announce() -> void:
    flight=jump.flight
    var a := jump.plant(3)
    var b := jump.landing(1)
    release_point=Vector2(a.x,a.z)
    contact_point=Vector2(b.x,b.z)

## The whole body during a jump, coming out of whatever pose he was in.
func _spring(age: float, from: Pose) -> void:
    leap_age=age
    place=jump.place(age)
    rise=jump.rise(age)
    var w := smoothstep(-jump.prep,-jump.push-.02,age)
    pose=from.copy().mix(jump.trunk(age),w)
    # Standing again, he goes back to whatever he was looking at.
    if mode==0: _body_mix(pose,from,smoothstep(flight+.40*jump.settle,flight+jump.settle,age))
    jump.step(pose,age)
    for i in 4:
        paws[i]=(pose.paw[i]+REST[i]).rotated(Vector3.UP,heading)+Vector3(place.x,rise,place.y)
        if mode==0: pose.paw[i].y+=_ground(paws[i].x,paws[i].z)*clampf(1.-paws[i].y*4.,0.,1.)

func _bound(t: float) -> void:
    var age := t-leap_start-jump.prep
    var u := smoothstep(-jump.prep,-jump.push,age)
    weight=entry_weight*(1.-u)
    fast=entry_fast
    steps=entry_steps+jump.travel(age)*(1.-u)/Gait.stride(fast)
    bend*=1.-u
    _walking(t)
    _spring(age,pose)
    speed=jump.speed(age)
    var mark := jump.landing(1)
    charlie.look(pose,_to_body(mark+Vector3(0,.10,0)+Vector3(sin(heading),0,cos(heading))*1.1),.8*beat(age,-jump.prep,-jump.push,flight*.8,flight+.3))
    wink*=1.-beat(age,-jump.prep,-jump.push,flight,flight+.2)
    _walk_camera()
    focus.y+=.50*rise
    if age>=jump.flight+jump.settle:
        leap_active=false
        energy=0.
        rise=0.
        fast=0.
        stand_at(jump.place(age),heading)

# --- vignettes -------------------------------------------------------------------
var walk_from := Vector2.ZERO
var walk_to := Vector2.ONE
var walk_time := 1.
var walk_offset := 0.

## Root path of a walk that eases to a stop, by strides taken. Later strides
## land on the same spot, which is what brings each paw home in its turn.
func _walk_in(step: float) -> Vector3:
    var total := walk_from.distance_to(walk_to)
    var brake := .28*walk_time
    var v := total/(walk_time-.5*brake)
    var t := (step-walk_offset)*WALK_STRIDE/v
    var stop := clampf(t-(walk_time-brake),0.,brake)
    var d := v*minf(t,walk_time-brake)+v*(stop-stop*stop/(2.*brake))
    var at := walk_from.lerp(walk_to,d/total)
    var way := walk_to-walk_from
    return Vector3(at.x,at.y,atan2(way.x,way.y))

func _come(from: Vector2, to: Vector2, duration: float, offset := .08) -> void:
    walk_from=from
    walk_to=to
    walk_time=duration
    walk_offset=offset
    var v := from.distance_to(to)/(.86*duration)
    # Once he has stopped, the feet still behind him close up quickly.
    steps=offset+time*v/WALK_STRIDE+2.3*maxf(0.,time-.95*duration)
    var here := _walk_in(steps)
    place=Vector2(here.x,here.y)
    heading=here.z
    speed=v*(1.-smoothstep(.72*duration,duration,time))
    weight=1.-smoothstep(.74*duration,duration+.12,time)
    fast=0.
    bend=0.

## Step from one stance to another, a paw at a time.
func _shuffle(p: Pose, to: Pose, u: float, order := [2,0,3,1]) -> void:
    for k in 4:
        var i: int=order[k]
        var s := clampf(u*2.2-k*.4,0.,1.)
        var a: Vector3=p.paw[i]
        var b: Vector3=to.paw[i]
        var size := minf(1.,a.distance_to(b)*2.5)
        p.paw[i]=a.lerp(b,smoothstep(0.,1.,s))+Vector3(0,.10*size*sin(PI*s),0)
        p.heel[i]=lerpf(p.heel[i],to.heel[i],s)+.5*size*sin(PI*s)
        p.toe[i]=lerpf(p.toe[i],to.toe[i],s)+.6*size*sin(PI*s)
        p.turn[i]=lerpf(p.turn[i],to.turn[i],s)
        p.flat[i]=lerpf(p.flat[i],to.flat[i],smoothstep(.2,1.,s))

## Mix everything but the paws.
func _body_mix(p: Pose, to: Pose, w: float) -> void:
    var a := [p.paw.duplicate(),p.heel.duplicate(),p.toe.duplicate(),p.turn.duplicate(),p.flat.duplicate()]
    p.mix(to,w)
    p.paw.assign(a[0])
    p.heel=a[1]
    p.toe=a[2]
    p.turn=a[3]
    p.flat=a[4]

func _breakfast(t: float) -> void:
    _come(Vector2(-.55,.575),MILK,2.12)
    pose=Poses.stand().mix(Poses.stroll(),weight)
    Gait.body(pose,steps,weight,0.,0.)
    _tread(pose,_walk_in)
    target=pieces.MilkRing.global_position
    var keen := beat(t,.27,1.11,2.10,2.60)
    var drink := beat(t,2.05,2.78,4.42,5.10)
    var satisfied := smoothstep(4.62,5.40,t)
    _body_mix(pose,Poses.feed(),drink)
    var saucer := _to_body(target)
    pose.head_turn.y+=.24+.20*beat(t,.08,.44,.978,1.442)-.20*drink
    pose.gaze=Vector2(.05,-.10)
    charlie.look(pose,saucer,keen)
    # Three and a half laps a second. The tongue does the work, the head nods.
    var beats := maxf(0.,t-2.72)*3.5*TAU
    var laps := beat(t,2.68,2.84,4.30,4.46)
    lap=laps*maxf(0.,sin(beats))
    pose.head_turn.y=lerpf(pose.head_turn.y,atan2(saucer.x,saucer.z),drink)
    charlie.reach_mouth(pose,saucer+Vector3(0,.030+.012*laps*sin(beats+.6),-.10),drink)
    pose.head_turn.x+=.020*laps*sin(beats)
    pose.jaw=.16*laps+.10*lap
    pose.tongue=lap
    # One long lick round the whiskers, then the slow blink of a full cat.
    var clean := beat(t,5.14,5.30,5.46,5.70)
    pose.tongue=maxf(pose.tongue,.9*clean)
    pose.jaw=maxf(pose.jaw,.20*clean)
    pose.head_turn+=Vector3(.10,.46,.13)*satisfied
    pose.head+=Vector3(0,.05,-.02)*satisfied
    pose.gaze=pose.gaze.lerp(Vector2(.16,.06),satisfied)
    pose.whiskers=.4*drink
    wink=maxf(wink,maxf(.72*beat(t,2.75,3.10,4.20,4.70),beat(t,5.35,5.70,5.95,6.60)))
    pose.tail_side+=Vector4(.04,.14,.30,.52)*sin(4.2*t)*(.3*drink+.7*satisfied)
    _alive(pose,t)
    var push := smoothstep(.624,3.58,t)
    focus=Vector3(place.x-.477-.047*push,1.124-.194*drink,place.y+.165)
    width=6.65-push*.724
    pan=-19.-5.*push
    pitch=20.+2.*drink

const POUNCE = 3.262                    # hind paws leave the ground
func _plan_pounce() -> void:
    jump=Leap.new()
    jump.prep=.40
    jump.push=.19
    jump.flight=.46
    jump.climb=3.55
    jump.settle=.62
    var run := Vector2(1.872,.78)
    walk_from=Vector2(-2.601,2.082)
    walk_to=GARDEN-run*.15
    for i in 4:
        var at := _under(i,walk_to,atan2(1.872,.78))
        jump.entry[i]=Vector3(at.x,REST[i].y,at.y)
    jump.enter_from(Poses.stalk())
    jump.setup(walk_to,GARDEN+run,0.,.35)
    _announce()

func _hunt(t: float) -> void:
    var age := t-POUNCE
    target=_flutter(t)
    if age<-jump.prep:
        _come(Vector2(-2.601,2.082),GARDEN-Vector2(1.872,.78)*.15,2.264)
        pose=Poses.stalk()
        Gait.body(pose,steps,.75*weight,0.,0.)
        _tread(pose,_walk_in,TRACK*weight)
    else:
        weight=0.
        speed=jump.speed(age)
        heading=jump.turn
        pose=Poses.stalk()
    # Sink, then settle the hind feet: the wiggle. It quickens as it builds.
    var sink := beat(t,1.75,2.35,9.,10.)
    var tension := clampf((t-2.26)/.74,0.,1.)
    var wag := sin(8.*tension+7.*tension*tension)*sin(PI*pow(tension,.7))
    _body_mix(pose,Poses.coil(),sink)
    pose.hips.x+=.060*wag
    pose.hips_turn+=Vector3(0.,.10*wag,.09*wag)
    pose.pouch.x+=.03*wag
    if age<-jump.prep:
        for i in [2,3]:
            var tread_ := maxf(0.,wag*(1. if i==2 else -1.))
            pose.paw[i].y+=.045*tread_
            pose.heel[i]+=.25*tread_
    pose.tail_side+=Vector4(0.,.05,.16,.55)*sin(9.4*t)*(1.-smoothstep(3.0,3.2,t))
    pose.head.x-=.05*wag
    if age>=-jump.prep:
        _spring(age,pose)
    # Down on the spot, paws together. Nothing under them. Where did it go?
    var landed := age-jump.flight
    var pin := beat(landed,-.12,.06,.62,.98)
    var peek := beat(t,4.17,4.40,4.56,4.82)
    if landed>-.12:
        _body_mix(pose,Poses.feed(),.62*pin*smoothstep(0.,.25,landed))
        for i in 2: pose.paw[i].x+=(.07 if i==0 else -.07)*pin
        pose.head_turn.x+=-.20*pin
        pose.paw[1]+=Vector3(.03,.15,.03)*peek
        pose.heel[1]+=.65*peek
        pose.toe[1]+=.35*peek
        pose.head+=Vector3(.05,-.02,.02)*peek
        pose.head_turn.z-=.24*peek
        # Then he sits down to think about it.
        var u := clampf((t-4.72)/.86,0.,1.)
        if u>0.:
            var sit := Poses.sit()
            _body_mix(pose,sit,smoothstep(.05,1.,u))
            _shuffle(pose,sit,u,[0,1,2,3])
    var surprise := smoothstep(4.62,5.25,t)
    var nose := beat(t,5.18,5.72,6.22,6.60)
    var gone := smoothstep(6.30,7.05,t)
    var fix := (1.-smoothstep(3.60,3.75,t))+.85*beat(t,4.60,5.05,5.35,5.65)+.9*gone
    charlie.look(pose,_to_body(_monarch_at(t,_nose())),clampf(fix,0.,1.),.66 if t<3.7 else .8)
    # Turned to the camera, so the crossed eyes can be seen.
    pose.head_turn=pose.head_turn.lerp(Vector3(.05,-.84,-.05),nose)
    pose.lids=lerpf(pose.lids,.93,maxf(beat(t,.45,1.91,3.49,3.79),surprise*(1.-gone)))
    pose.pupil=.80+.30*beat(t,1.2,2.6,3.6,4.1)+.22*surprise
    pose.gaze=pose.gaze.lerp(Vector2(0.,-.20),nose)
    charlie.cross=.26*nose
    wink=maxf(wink,maxf(_blink(t-3.80),_blink(t-4.95)))
    wink*=1.-maxf(beat(t,0.,.1,3.6,3.7),nose)
    _alive(pose,t)
    focus=Vector3(place.x+.526,1.155+.469*rise-.20*beat(t,.18,2.25,3.083,3.265),place.y+.17)
    width=6.72+.274*beat(age,0.,.15,.3,.5)-.75*surprise
    pan=14.-11.*surprise
    pitch=17.+7.*beat(t,.18,2.25,3.083,3.265)-3.*surprise

const TAKEOFF = 1.734
func _plan_heist() -> void:
    jump=Leap.new()
    jump.prep=lerpf(.56,.36,energy)
    jump.push=lerpf(.23,.20,energy)
    jump.flight=lerpf(.56,.52,energy)
    jump.settle=.60
    jump.climb=lerpf(5.0,5.4,energy)
    var way := Vector2(1.,.155).normalized()
    var pace := maxf(WALK_SPEED,approach_speed)
    var from := DOCK-way*(2.35+.60*energy)
    heading=atan2(way.x,way.y)
    fast=energy
    # He arrives at the mark with both hind paws ready to step up.
    var root := func(step: float) -> Vector3:
        var at := from+way*(step-.30)*Gait.stride(energy)
        return Vector3(at.x,at.y,atan2(way.x,way.y))
    course=root
    steps=.30
    place=from
    rise=0.
    var probe := Pose.new()
    _tread(probe,root)
    for i in 4: jump.entry[i]=(probe.paw[i]+REST[i]).rotated(Vector3.UP,heading)+Vector3(place.x,0.,place.y)
    jump.enter_from(probe)
    jump.setup(from,DOCK,pace,energy,COUNTER)
    _announce()

func _heist(t: float) -> void:
    var age := t-TAKEOFF
    var pace := maxf(WALK_SPEED,approach_speed)
    var before := minf(0.,age+jump.prep)
    var root := func(step: float) -> Vector3:
        var at := jump.origin+jump.ahead*(step-.30)*Gait.stride(energy)
        return Vector3(at.x,at.y,jump.turn)
    fast=energy
    heading=jump.turn
    bend=0.
    steps=.30+pace*before/Gait.stride(energy)
    var here: Vector3=root.call(steps)
    place=Vector2(here.x,here.y)
    speed=pace
    weight=1.-smoothstep(-jump.prep,-jump.push,age)
    pose=Poses.stand().mix(Poses.stroll().mix(Poses.trot(),fast),weight)
    Gait.body(pose,steps,weight,fast,0.)
    if before<0.: _tread(pose,root)
    else:
        _spring(age,pose)
        speed=jump.speed(age)
    target=fish.get_parent_node_3d().to_global(neutral[fish].origin)
    var prize := _to_body(target)
    var aim := beat(t,-.26,.654,3.40,3.70)
    charlie.look(pose,prize,aim*(1.-.75*beat(age,-.05,.02,.30,.50)))
    # A sniff to be sure, then down on his elbows for it.
    var sniff := beat(t,2.72,3.02,3.20,3.46)
    var snatch := beat(t,3.36,3.98,4.20,4.86)
    var proud := smoothstep(4.34,5.16,t)
    held=smoothstep(4.02,4.16,t)
    _body_mix(pose,Poses.feed(),maxf(.34*sniff,snatch))
    pose.head+=Vector3(0,-.05,.10)*sniff
    pose.head_turn.y=lerpf(pose.head_turn.y,atan2(prize.x,prize.z),snatch*(1.-held))
    charlie.reach_mouth(pose,prize+Vector3(0,.10,-.06),snatch*(1.-smoothstep(4.16,4.60,t)))
    pose.jaw=.34*beat(t,3.66,3.92,4.04,4.16)+.10*held
    # Head up, chest out, and a slow blink for the owner.
    pose.head+=Vector3(0,.07,-.02)*proud
    pose.head_turn+=Vector3(.12,-.98,.10)*proud
    pose.chest_turn.y-=.10*proud
    pose.gaze=pose.gaze.lerp(Vector2(-.10,.02),proud)
    pose.whiskers=maxf(pose.whiskers,.5*sniff)
    pose.tail_side+=Vector4(.05,.14,.28,.50)*sin(3.1*t)*proud
    wink=maxf(wink,maxf(_blink(t-4.05),maxf(.40*beat(t,5.40,5.62,5.75,5.95),beat(t,5.80,6.10,6.42,6.95))))
    wink*=1.-beat(t,.0,.1,2.2,2.4)
    _alive(pose,t)
    pose.ground=0. if rise<=0. else (-rise if age<jump.flight else 0.)
    var push := smoothstep(2.59,5.502,t)
    focus=Vector3(place.x+.616-.379*push,1.083+rise*.916-.145*push,place.y+.115)
    width=7.344+.941*beat(age,-.05,.15,.35,.55)-.397*push
    pan=11.-15.*push
    pitch=16.+8.*snatch+2.*push

# --- props ------------------------------------------------------------------------
func _milk_props(t: float) -> void:
    var ripple := fposmod((t-2.72)*3.5,1.)
    pieces.MilkRing.visible= t>2.75 and t<4.46 and ripple<.956
    pieces.MilkRing.scale=Vector3.ONE*(.126+1.234*ripple)
    # Drops on the front of his chin.
    pieces.CreamDrops.global_transform=Transform3D(charlie.skeleton.global_basis*charlie.rig.delta_of("Head"),charlie.on_head(charlie.MOUTH+Vector3(0,.190,-.497)))
    pieces.CreamDrops.visible= t>4.378 and t<5.42

func _flutter(t: float) -> Vector3:
    var retreat := smoothstep(3.407,4.528,t)
    var p := Vector3(1.296+.189*sin(t*3.232),.321+.127*sin(5.03*t),3.661+.117*cos(t*3.56))
    return p+Vector3(1.054,1.401,.378)*retreat+Vector3(.365,.004,.19)*sin(PI*retreat)

## The tip of his nose in the pose so far, before it has been solved.
const PERCH = Vector3(0,.065,.692)
func _nose() -> Vector3:
    return Vector3(place.x,rise,place.y)+charlie.head_point(pose,PERCH).rotated(Vector3.UP,heading)

func _monarch_at(t: float, nose: Vector3) -> Vector3:
    var p := _flutter(t)
    if t>4.532:
        var through := smoothstep(4.532,5.615,t)
        p=p.lerp(nose,through)+Vector3(.318,.345,-.074)*sin(PI*through)
    return p+Vector3(-1.834,1.516,.126)*smoothstep(6.237,7.244,t)

func _butterfly(t: float) -> void:
    var hover := beat(t,5.182,5.763,6.207,6.536)
    bug.position=_monarch_at(t,charlie.on_head(PERCH))
    bug.scale=Vector3.ONE*(1.334-.542*hover)
    bug.rotation=Vector3(-1.132-.22*hover,.323+.358*sin(t*4.)*(1.-hover),.196*sin(t*3.)-.44*hover)
    var flap := .543+(.592-.413*hover)*sin(t*26.)-.151*hover
    pieces.WingL.rotation.z=-flap
    pieces.WingR.rotation.z=flap

func _sardine(t: float) -> void:
    var watch := smoothstep(1.88,2.962,t)
    lab.ralph.position.x-=.71*watch
    lab.ralph.position.y+=watch*.093+.223*beat(t,4.161,4.456,4.719,5.201)
    lab.ralph.rotation.z+=.229*beat(t,4.329,4.846,6.111,6.983)
    var mouth: Vector3=charlie.on_head(charlie.MOUTH+Vector3(0,-.005,.035))
    fish.transform=neutral[fish]
    fish.global_position=fish.global_position.lerp(mouth,held)
    # Crosswise in his jaws, so the head of the fish shows on one side.
    var turn: Vector3=(charlie.skeleton.global_basis*charlie.rig.delta_of("Head")).get_euler()
    fish.global_rotation=Vector3(.089*held,lerp_angle(.172,turn.y,held),held*(turn.z-.12+.10*sin(t*5.493)))
