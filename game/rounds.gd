extends RefCounted
## Four-footed character direction. Coordinates on the paving are X, Z.
## Vignettes can be sampled at any time without simulating the previous frames.
const TITLES = ["Walk","Milk run","Butterfly","Fresh fish"]
const LIMBS = ["CatFrontL","CatFrontR","CatRearL","CatRearR"]
const MILK = Vector2(-3.015,1.316)
const GARDEN = Vector2(-1.17,2.677)
const DOCK = Vector2(4.097,1.913)
const WALK_STRIDE = 1.382
const TROT_STRIDE = 1.81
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
var gait := PackedVector4Array()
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

    flag=pieces.CatFlag
    bug=pieces.Monarch
    fish=pieces.Sardine
    foot_positions.resize(4)
    gait.resize(16)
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
    steps+=motion/lerpf(WALK_STRIDE,TROT_STRIDE,fast)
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
    focus=Vector3(place.x-.477-.047*push,1.124-.134*drink,place.y+.165)
    width=6.65-push*.724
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
    focus=Vector3(place.x+.526,1.155+.469*rise-.212*coil,place.y+.17)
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
    focus=Vector3(place.x+.616-.379*push,1.083+rise*.916-.145*push,place.y+.115)
    width=7.344+.941*air-.397*push
    pan=11.-15.*push
    pitch=16.+8.*snatch+2.*push


func _pose(t: float) -> void:
    rig.position=Vector3(place.x,rise,place.y)
    rig.rotation.y=heading
    # Use the same phase for the loaded foreleg and its moving shoulder.
    # A walking rear foot leads by just under a quarter-cycle. At a trot
    # diagonal partners carry the load and compress together.
    var cycle := TAU*steps
    var rear_cycle := cycle+TAU*lerpf(REAR_LEAD,.5,fast)
    var shoulder_swing := weight*sin(cycle-.137)
    var hip_swing := weight*sin(rear_cycle-.137)
    var breath := (.014-.009*weight)*sin(2.38*t)
    var settle := weight*lerpf(.011,-.023,fast)
    var front_lift := -settle*cos(2.*cycle-.562+fast*.548)
    var rear_lift := -settle*cos(2.*rear_cycle-.682+fast*.533)
    var landing := smoothstep(.128,.269,bow)
    var bend := clampf(turn_rate*.059,-.117,.117)*weight
    # Tuck the pelvis under before pushing off. The chest goes first,
    # then the hindquarters extend and gather again just after touchdown.
    var launch := .0
    var catch_up := .0
    if mode==2 or mode==3:
        var a := t-(3.178 if mode==2 else 1.734)
        var b := t-(3.847 if mode==2 else 2.535)
        launch=beat(a,-.247,-.042,.01,.224)
        catch_up=beat(b,-.082,.074,.141,.412)
    var gather := launch+.81*catch_up
    var stretch_z := .172*lunge-.066*landing-.079*gather
    var press := .132*dip+.152*reach.x
    var chest := Vector3(-.016*shoulder_swing+.026*bend,breath+front_lift-.993*bow-.064*dip-.565*spring,press+stretch_z)
    var pelvis := Vector3(-.023*hip_swing+.153*wag,.007*sin(2.38*t-.41)+rear_lift-.421*bow+.543*spring,press*.287-stretch_z)
    pelvis.y-=.163*gather+.041*air
    pelvis.z+=.113*gather
    chest.y+=.069*launch-.074*catch_up+.057*air
    var arch := .009*weight*sin(2.*cycle+.361)+.057*landing-.036*air+.006*sin(2.38*t-.365)+.116*gather
    var waist := Vector3(.018*weight*sin(cycle+.957)-bend-.053*wag,arch,-.006*weight*sin(2.*cycle))
    var shoulder_roll := -.023*shoulder_swing
    var hip_roll := -.021*hip_swing+.056*wag
    var slide := -.043*weight*cos(cycle-.184)
    var trail := -.033*weight*cos(rear_cycle-.156)
    var saddle := Vector4(shoulder_roll,hip_roll,slide,trail)
    for i in 4: _step(i)
    if mode==0: _clearance()
    for i in 4:
        var side := 1. if i%2 else -1.
        var joint := chest+Vector3(0.,shoulder_roll,slide)*side if i<2 else pelvis+Vector3(.0,hip_roll,trail)*side
        _limb(i,joint)
    # The base stays at the sacrum. The tip follows the change of balance
    # late and the flag streams back when Charlie picks up speed.
    var tail := Basis.from_euler(Vector3(-.267-.937*curl-.068*sin(t*1.918)-.029*hip_swing,.234*sin(t*1.983)+.055*hip_swing-bend,-.131*sin(t*1.564)-.17*wag+.047*hip_swing))
    for mat: ShaderMaterial in lab.posing.CatRibs:
        mat.set_shader_parameter("chest",chest)
        mat.set_shader_parameter("pelvis",pelvis)
        mat.set_shader_parameter("lumbar",waist)
        mat.set_shader_parameter("saddle",saddle)
        mat.set_shader_parameter("gait",gait)
        mat.set_shader_parameter("tail_base",flag.position)
        mat.set_shader_parameter("tail_rotation",tail)
        mat.set_shader_parameter("curl",Vector2(.321*sin(t*2.417-.473)+.321*wag+.065*weight*sin(rear_cycle-.682),.034*sin(t*3.41)))
    # The neck absorbs most of the stride. Let the chin lead and the
    # pendant follow the chest, especially in the trot.
    var neck := chest+Vector3(.008*shoulder_swing,-.108*dip,.028*dip)
    pieces.CatBandWalk.position=neutral[pieces.CatBandWalk].origin+neck
    pieces.CatCharmWalk.position=neutral[pieces.CatCharmWalk].origin+neck
    pieces.CatCharmWalk.rotation=Vector3(-.176+.051*weight*sin(2.*cycle-1.62)-.232*air,.116*sin(t*2.23)+.451*yaw,-.092+.148*weight*sin(cycle-.924)+.526*spring)
    var head_motion := chest+Vector3(.011*shoulder_swing+.237*bend,-.68*front_lift-.066*weight+.003*weight*sin(2.*cycle+.81),.097*weight+.007*weight*sin(2.*cycle-1.4))
    face.position=neutral[face].origin+head_motion+Vector3(0.,nod-(.292 if mode==1 else .443)*dip,.047*dip)
    face.rotation=Vector3(-.18+chin+.665*dip+.348*bow+.55*spring+.008*weight*sin(2.*cycle+.67),yaw+1.846*bend,tilt+.009*shoulder_swing)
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

func _step(index: int) -> void:
    var front := index<2
    var side := 1. if index%2 else -1.
    var limb: Node3D=pieces[LIMBS[index]]
    var duty := lerpf(.546,.486,fast)
    var stride := lerpf(WALK_STRIDE,TROT_STRIDE,fast)
    var phase := fposmod(steps+.5*(index%2)+(0. if front else lerpf(REAR_LEAD,.5,fast)),1.)
    var swing := clampf((phase-duty)/(1.-duty),0.,1.)
    # In stance the paw cancels the travel of the body. On release, the
    # carpus folds early, then straightens before the pads come down.
    var high := sin(PI*swing)
    var carry := high*high*weight
    var tuck := carry*(1.34-.834*swing)
    var travel := (duty*.5-phase+smoothstep(0.,1.,swing))*stride
    var height := (.159 if front else .14)+fast*.065
    var toe := Vector3(side*(.024*carry+.043*air-.038*weight),carry*height*(1.22-.44*swing),travel*weight)
    if mode==0 and absf(turn_rate)>.001:
        # Locate the footprint at mid-stance on the curved path, then
        # express that fixed point in the moving body frame. Both tracks
        # now follow the same turn center, at different radii.
        var advance := maxf(speed,.407*absf(turn_rate))
        var a := clampf(toe.z*turn_rate/maxf(.42,advance),-.662,.662)
        var radius := speed/turn_rate-(limb.position.x+toe.x)
        var length := limb.position.z+.057
        toe.x+=clampf(length*sin(a)+radius*(1.-cos(a)),-.212,.212)
        toe.z=radius*sin(a)+length*(cos(a)-1.)
    var heel_roll := tuck*(.568 if front else .467)
    var fore := 1. if front else -1.
    # At a trot the diagonal partner is on the ground. Open a little
    # space between the tracks as the feet pass, including the transition.
    toe.z+=fore*weight*fast*(.129+.189*(1.-fast))
    var stretch := (.756 if front else .742)*lunge
    toe.z+=fore*(stretch+.053*side*air)+(reach.x if front else -reach.y)
    toe.y+=air*(.313 if front else .183)+.048*side*air*air
    if not front: heel_roll+=.563*air
    else: heel_roll-=.242*air
    if mode==3 and rise>.0: toe.y+=air*(.053 if front else -.016)
    gait[index*4]=Vector4(toe.x,toe.y,toe.z,heel_roll)
    gait[index*4+1]=Vector4(tuck,carry,phase,duty)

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
    var front := index<2
    var side := 1. if index%2 else -1.
    var limb: Node3D=pieces[LIMBS[index]]
    var step_pose := gait[index*4]
    var toe := Vector3(step_pose.x,step_pose.y,step_pose.z)
    var data := gait[index*4+1]
    var tuck := data.x
    var carry := data.y
    var phase := data.z
    var duty := data.w
    var paw := rig.to_global(limb.position+toe+Vector3(0,0,.057))
    if mode==0:
        var rim := Vector2(paw.x-2.702,paw.z-2.47).length()
        var grate := maxf(absf(paw.x+3.68)-.757,absf(paw.z-2.407)-.458)
        toe.y+=.043*(1.-smoothstep(.797,.94,rim))+.071*(1.-smoothstep(-.031,.074,grate))
    var support := .939 if mode==3 and paw.x>3.064 else .0
    foot_positions[index]=Vector3(paw.x,paw.z,.741*maxf(0.,1.-3.16*absf(paw.y-support)))
    # The elbow trails the paw while the forearm reaches. On the rear
    # leg the raised heel and the forward-swinging knee frame the thigh.
    var top := joint
    var compression := maxf(.0,toe.y-top.y)
    var hock := toe.lerp(top,.247 if front else .283)
    var elbow := toe.lerp(top,.613 if front else .649)
    var support_load := weight*smoothstep(.03,.225,phase)*(1.-smoothstep(.381,duty,phase))
    if front:
        hock.z+=.052*tuck-.068*compression+.029*support_load
        elbow.z+=-.31*compression+.098*support_load-.017*carry+.247*lunge
        hock.y+=.047*tuck
        elbow.y+=.049*tuck-.041*support_load
    else:
        hock.z+=.031*support_load-.186*compression+.074*carry+.028*lunge
        hock.y+=.038*carry
        elbow.z+=.203*compression+.019*carry-.25*lunge
        elbow.y+=.071*carry
    hock.x+=side*.142*compression
    elbow.x+=side*.11*compression
    gait[index*4]=Vector4(toe.x,toe.y,toe.z,step_pose.w)
    gait[index*4+1]=Vector4(hock.x,hock.y,hock.z,limb.position.x)
    gait[index*4+2]=Vector4(elbow.x,elbow.y,elbow.z,limb.position.z)
    gait[index*4+3]=Vector4(top.x,top.y,top.z,0.)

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
