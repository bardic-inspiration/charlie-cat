extends RefCounted
## Four-footed character direction. Coordinates on the paving are X, Z.
## Vignettes can be sampled at any time without simulating the previous frames.
const TITLES = ["Walk","Milk run","Butterfly","Fresh fish"]
const LIMBS = ["CatFrontL","CatFrontR","CatRearL","CatRearR"]
const MILK = Vector2(-3.015,1.316)
const GARDEN = Vector2(-1.17,2.677)
const DOCK = Vector2(4.097,1.913)
const WALK_STRIDE = 1.31
const CAN = Vector2(1.34,.12)
const HOME = Vector2(-1.427,1.485)

var lab
var rig: Node3D
var face: Node3D
var body: Node3D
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
var canopy: Node3D
var preset_time := 0.
var deck: ShaderMaterial
var camera_side := 1.
var patrol_last := 0.
var manual := false
var goal := HOME
var route: Array[Vector2] = []
var turn_rate := 0.
var seeking := false
var angle := 0
var foot_positions := PackedVector3Array()
var reach := Vector2.ZERO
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
    body=pieces.CatRibs
    flag=pieces.CatFlag
    bug=pieces.Monarch
    fish=pieces.Sardine
    foot_positions.resize(4)
    for n in [rig,pieces.MilkBar,pieces.Garden,pieces.FishStand]: n.visible=false

func choose(which: int) -> void:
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
        patrol_last=0.
        camera_side=1.
    if lab.monitor: lab.monitor.queue_redraw()

func direct(p: Vector2) -> void:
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
        var q := Vector2(3.34*cos(u),2.502+1.017*sin(u))
        var tangent := Vector2(-3.34*sin(u),1.017*cos(u))
        var pace := tangent.length()*.628
        var facing := atan2(tangent.x,tangent.y)
        if time<patrol_last: steps=0.
        if time>patrol_last:
            var ticks := ceili((time-patrol_last)*60.)
            for j in ticks:
                var a := lerpf(patrol_last,time,(j+.5)/ticks)*.628-1.901
                steps+=.628*(time-patrol_last)*Vector2(-3.34*sin(a),1.017*cos(a)).length()/(ticks*WALK_STRIDE)
        patrol_last=time
        turn_rate=-.628*3.34*1.017/tangent.length_squared()
        heading=facing
        place=q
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
        heading=rotate_toward(heading,desired,dt*5.85)
        var alignment := cos(angle_difference(heading,desired))
        target_speed=(3.47 if Input.is_key_pressed(KEY_SHIFT) else 1.516)*smoothstep(.2,.961,alignment)
        if seeking: target_speed=minf(target_speed,route[0].distance_to(place)*4.789)
    speed=move_toward(speed,target_speed,dt*8.8)
    var wanted := place+Vector2(sin(heading),cos(heading))*speed*dt
    var bounded := limit_point(wanted)
    if bounded.y-wanted.y>speed*dt*.9:
        bounded=limit_point(Vector2(place.x,wanted.y))
    var next := place.move_toward(bounded,speed*dt)
    turn_rate=lerpf(turn_rate,angle_difference(last_heading,heading)/dt,minf(1.,dt*15.))
    var distance := next.distance_to(place)
    fast=move_toward(fast,smoothstep(1.83,3.2,speed),dt*4.8)
    var motion := maxf(distance,absf(turn_rate)*dt*.407)
    steps+=motion/lerpf(WALK_STRIDE,1.735,fast)
    weight=move_toward(weight,smoothstep(.02,.58,motion/dt),dt*6.)
    place=next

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
    held=0.
    reach=Vector2.ZERO
    wink=beat(fposmod(t,6.78),.652,.737,.754,.851)
    opening=.82
    pupils=.969
    eyes=Vector2(.031,.04)
    var scale_factor: float = float(lab.canvas.size.x)/lab.canvas.size.y
    match mode:
        0:
            if dt>0. or not manual: _travel(dt)
            _stroll()
        1: _breakfast(t)
        2: _hunt(t)
        3: _heist(t)
    _pose(t)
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
        focus=rig.position+Vector3(0,.963,0)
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
    chin=-.096-.116*glance+.058*fast
    eyes=Vector2(.37*yaw,.119*glance)
    tilt+=.092*glance
    wink=maxf(wink,happy)
    curl=.335*fast
    focus=Vector3(place.x*.906,.782,place.y*.807+.212)
    width=8.29
    pan=4.
    pitch=26.

func beat(t: float, a: float,b: float,c: float,d: float) -> float:
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func _approach(start: Vector2, end: Vector2, duration: float) -> void:
    var a := clampf(time/duration,0.,1.)
    # Cruise at constant speed until the last quarter of the walk.
    var stop := maxf(0.,a-.71)
    var p := (a-stop*stop/.58)/.855
    place=start.lerp(end,p)
    heading=atan2(end.x-start.x,end.y-start.y)
    steps=p*start.distance_to(end)/WALK_STRIDE+.078
    weight=1.-smoothstep(.814,1.,a)
    fast=0.

func _breakfast(t: float) -> void:
    _approach(Vector2(-.55,.575),MILK,2.12)
    var drink := beat(t,2.124,2.836,4.375,5.049)
    var satisfied := smoothstep(4.551,5.272,t)
    var laps := sin((t-2.8)*16.)
    dip=drink
    bow=.264*drink
    nod=.026*laps*drink
    lick=drink*maxf(.0,laps)+beat(t,5.131,5.301,5.466,5.72)
    wink=maxf(wink,maxf(beat(t,2.67,3.07,4.317,4.878),beat(t,5.186,5.513,5.792,6.321)))
    yaw=.244+.201*beat(t,.08,.44,.978,1.442)+.613*satisfied-.201*drink
    chin=.046-.177*satisfied
    eyes=Vector2(.223*satisfied,-.23+.34*satisfied)
    tilt+=.124*satisfied
    curl=.29*drink
    var push := smoothstep(.624,3.58,t)
    focus=Vector3(place.x-.477-.047*push,.981-.078*drink,place.y+.165)
    width=6.55-push*.979
    pan=-19.-5.*push
    pitch=20.+2.*drink

func _hunt(t: float) -> void:
    _approach(Vector2(-2.601,2.082),GARDEN,2.264)
    var coil := beat(t,.375,2.05,3.117,3.342)
    var jump := clampf((t-3.178)/.669,0.,1.)
    var land := beat(t,3.642,3.907,4.25,4.949)
    var surprise := smoothstep(4.144,5.17,t)
    var track := beat(t,3.943,4.303,4.856,5.452)
    var departure := smoothstep(6.264,7.138,t)
    place+=Vector2(1.872,.78)*jump
    bow=.294*coil+.281*land
    air=sin(jump*PI)
    lunge=air
    rise=.578*4.*jump*(1.-jump)
    spring=air*(2.*jump-1.)*.376
    wag=sin(19.*t)*beat(t,2.078,2.28,3.039,3.234)
    curl=.727*coil+.974*air+.51*land
    reach=Vector2(.374*land,.09*coil)
    yaw=-.185-.733*surprise-.317*departure
    tilt-=.172*beat(t,4.61,5.17,6.43,6.932)
    chin=.263*coil-.155*surprise+.357*air+.242*land-.327*track-.193*departure
    eyes=Vector2(.106-.164*surprise+.178*track-.208*departure,-.145+.167*surprise-.097*coil-.273*air+.362*track+.27*departure)
    opening+=.181*surprise-.181*coil
    pupils+=.29*coil+.176*surprise
    wink=maxf(wink,maxf(beat(t,3.794,3.87,3.937,4.057),beat(t,6.036,6.132,6.287,6.494)))
    focus=Vector3(place.x+.526,1.016+.469*rise-.187*coil,place.y+.17)
    width=6.72+.274*air-.962*surprise
    pan=14.-11.*surprise
    pitch=17.+7.*coil-3.*surprise

func _heist(t: float) -> void:
    var start := Vector2(1.574,1.522)
    _approach(Vector2(-.29,1.232),start,1.448)
    var coil := beat(t,1.242,1.622,1.702,1.871)
    var jump := clampf((t-1.734)/.801,0.,1.)
    var land := beat(t,2.38,2.611,2.675,3.179)
    var snatch := beat(t,3.381,4.05,4.263,4.94)
    var proud := smoothstep(4.287,5.23,t)
    place=start.lerp(DOCK,jump) if t>=1.734 else place
    air=sin(PI*jump)
    rise=.939*jump+.851*4.*jump*(1.-jump)
    spring=air*(-.41+.575*jump)
    bow=.235*coil+.227*land+.241*snatch
    dip=snatch
    lunge=.94*air
    curl=.32*coil+.96*air+.28*land
    held=smoothstep(4.059,4.207,t)
    chin=-.163*(1.-jump)+.138*land-.061*proud+.243*air
    yaw=-.151-1.04*proud+.126*snatch+.14*beat(t,2.68,2.92,3.05,3.376)
    tilt+=.138*proud
    wink=maxf(wink,maxf(beat(t,4.017,4.133,4.362,4.663),beat(t,5.5,5.928,6.134,6.617)))
    eyes=Vector2(-.066-.054*proud,.131*(1.-jump)-.234*land-.184*snatch-.195*air)
    var push := smoothstep(2.59,5.502,t)
    focus=Vector3(place.x+.616-.379*push,.947+rise*.916-.145*push,place.y+.115)
    width=7.344+.941*air-.741*push
    pan=11.-15.*push
    pitch=16.+8.*snatch+2.*push


func _pose(t: float) -> void:
    rig.position=Vector3(place.x,rise,place.y)
    rig.rotation.y=heading
    var cycle := TAU*steps
    var rock := weight*sin(cycle+.276)
    var bob := -(.032+.036*fast)*cos(2.*cycle-.71)*weight
    var breath := .012*sin(t*2.744)+bob
    var pitch_body := spring+.524*bow
    var shift := Vector3(.031*rock+.034*wag,breath-.845*bow,.126*dip+.231*reach.x)
    body.rotation=Vector3(pitch_body,-.21*wag,.058*rock)
    var center := Vector3(0,.812,0)
    body.scale=Vector3(1.+.134*bow,1.-.366*bow,1.+.138*lunge)
    body.position=center+shift-body.basis*center
    var shoulders: Vector3 = body.transform*Vector3(0,.872,.501)
    var rump: Vector3 = body.transform*Vector3(0,.846,-.552)
    for i in 4:
        _limb(i,shoulders if i<2 else rump)
    flag.position=body.transform*Vector3(0,.926,-.766)
    flag.rotation=Vector3(-.188-.922*curl-.091*sin(t*1.918),.413*sin(t*1.983)+.148*rock,-.184*sin(t*1.564)-.14*wag)
    for mat: ShaderMaterial in lab.posing.CatFlag:
        mat.set_shader_parameter("curl",Vector2(.339*sin(t*2.417-.473)+.321*wag,.068*sin(t*3.41)))
    var pull := shoulders-Vector3(0,.872,.501)
    var neck := pull+Vector3(0,-.11*dip,.022*dip)
    pieces.CatRuff.position=neutral[pieces.CatRuff].origin+neck
    pieces.CatBandWalk.position=neutral[pieces.CatBandWalk].origin+neck
    pieces.CatCharmWalk.position=neutral[pieces.CatCharmWalk].origin+neck
    pieces.CatCharmWalk.rotation=Vector3(-.193+.15*rock-.216*air,.116*sin(t*2.23)+.487*yaw,-.092+.266*rock+.526*spring)
    face.position=Vector3(-.04*rock,1.221-.55*bob-(.143 if mode==1 else .296)*dip+nod,.936+.048*weight+.053*dip)+pull
    face.rotation=Vector3(-.18+chin+.665*dip+.348*bow+.55*spring,yaw,tilt-.044*rock)
    for j in 2:
        var ear: Node3D = pieces.CatEarRWalk if j else pieces.CatEarLWalk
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

func _limb(index: int, joint: Vector3) -> void:
    var front := index<2
    var side := 1. if index%2 else -1.
    var limb: Node3D=pieces[LIMBS[index]]
    var duty := lerpf(.632,.462,fast)
    var stride := lerpf(WALK_STRIDE,1.735,fast)
    var phase := fposmod(steps+.5*(index%2)+(0. if front else lerpf(.203,.482,fast)),1.)
    var swing := clampf((phase-duty)/(1.-duty),0.,1.)
    # During stance, local backward travel cancels the travel of the root.
    # During swing, the wrist folds and toes follow a low arc to the next print.
    var high := sin(PI*swing)
    var travel := (duty*.5-phase+smoothstep(0.,1.,swing))*stride
    var toe := Vector3(side*(.038*high*weight+.043*air),high*(.182+.067*fast)*weight,travel*weight)
    if mode==0:
        # On a turn the hind feet cut inside the front tracks. During an
        # in-place turn each pair steps across instead of skating sideways.
        var advance := maxf(speed,.407*absf(turn_rate))
        var ratio := turn_rate/maxf(.42,advance)
        var along := toe.z
        toe.x+=clampf(along*limb.position.z*ratio,-.219,.219)
        toe.z*=clampf(speed/maxf(.42,advance)-limb.position.x*ratio,-.52,1.273)
    var heel_roll := high*weight*(.54-.395*swing)
    var fore := 1. if front else -1.
    var stretch := (.749 if front else .614)*lunge
    toe.z+=fore*(stretch+.053*side*air)+(reach.x if front else -reach.y)
    toe.y+=air*(.414 if front else .198)+.107*side*air*air
    if not front: heel_roll+=.685*air
    if mode==3 and rise>.0: toe.y+=air*(.217 if front else -.042)
    var paw := rig.to_global(limb.position+toe+Vector3(0,0,.057))
    if mode==0:
        if Vector2(paw.x-2.702,paw.z-2.47).length()<.867: toe.y+=.043
        if absf(paw.x+3.68)<.757 and absf(paw.z-2.407)<.458: toe.y+=.071
    var support := .939 if mode==3 and paw.x>3.064 else .0
    foot_positions[index]=Vector3(paw.x,paw.z,.741*maxf(0.,1.-3.16*absf(paw.y-support)))
    var top := joint-Vector3(0,.872 if front else .846,limb.position.z)
    top.x+=side*.023*bow
    top.y+=side*.036*weight*cos(TAU*phase)*fore
    top.z+=.106*weight*cos(TAU*phase-.648)
    # The rear heel folds back below a forward knee. The front elbow tucks
    # in the other direction. Retain the bulk of the haunch above the knee.
    var hock := toe.lerp(top,.29)
    var elbow := toe.lerp(top,.672)
    var fold := maxf(.0,toe.y-top.y)
    hock.z-=fold*(.118 if front else .348)+.046*weight*high
    elbow.z+=fold*(-.423 if front else .353)+lunge*(.186 if front else -.162)
    hock.x+=side*.164*fold
    elbow.x+=side*.217*fold
    for mat: ShaderMaterial in lab.posing[LIMBS[index]]:
        mat.set_shader_parameter("toe",toe)
        mat.set_shader_parameter("paw_roll",heel_roll)
        mat.set_shader_parameter("ankle",hock)
        mat.set_shader_parameter("hinge",elbow)
        mat.set_shader_parameter("scapula",top)

func _milk_props(t: float) -> void:
    var ripple := fposmod((t-2.767)*2.546,1.)
    pieces.MilkRing.visible= t>2.791 and t<4.711 and ripple<.956
    pieces.MilkRing.scale=Vector3.ONE*(.126+1.234*ripple)
    pieces.CreamDrops.global_transform=face.global_transform
    pieces.CreamDrops.visible= t>4.378 and t<5.398

func _butterfly(t: float) -> void:
    var retreat := smoothstep(3.407,4.528,t)
    var through := smoothstep(4.532,5.615,t)
    var hover := beat(t,5.182,5.763,6.207,6.536)
    var leave := smoothstep(6.237,7.244,t)
    var nose := face.to_global(Vector3(.082,-.098,.566))
    var p := Vector3(1.296+.189*sin(t*3.232),.321+.127*sin(5.03*t),3.661+.117*cos(t*3.56))
    p+=Vector3(1.054*retreat,1.401*retreat,.378*retreat)+Vector3(.365,.004,.19)*sin(PI*retreat)
    p=p.lerp(nose,through)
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
