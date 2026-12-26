extends SceneTree
## Run locally using --script res://check.gd -- --check
## Add --only=desk,walk,leaps to run some of the sections; they do not depend
## on each other, so they can run side by side. Paws, joints and bones are
## measured on the solved skeleton, not on what the animation asked for.
const Gait = preload("res://cat_gait.gd")
const Idle = preload("res://cat_idle.gd")
const Poses = preload("res://cat_poses.gd")
const SECTIONS = ["desk","rounds","walk","patrol","acting","leaps"]
var lab
var failures := 0

func _initialize() -> void:
    run.call_deferred()

func check(ok: bool, label: String) -> void:
    if not ok: failures+=1
    print("ok   " if ok else "FAIL ", label)

func tap(p: Vector2) -> void:
    for down in [true,false]:
        var event := InputEventMouseButton.new()
        event.button_index = MOUSE_BUTTON_LEFT
        event.position = p
        event.global_position = p
        event.pressed = down
        root.push_input(event,true)

func tap_at(point: Vector3) -> void:
    tap(lab.camera.unproject_position(point)/Vector2(lab.canvas.size)*root.get_visible_rect().size)

func main_key(code: Key) -> void:
    var event := InputEventKey.new()
    event.keycode=code
    event.pressed=true
    root.push_input(event,true)

func hold(key: Key, down: bool) -> void:
    var event := InputEventKey.new()
    event.keycode=key
    event.pressed=down
    Input.parse_input_event(event)
    Input.flush_buffered_events()

# --- measuring him ---------------------------------------------------------------
func joint(bone: String) -> Vector3:
    return lab.charlie.at(bone,lab.charlie.rig.joint[bone])

func sole(i: int) -> Vector3: return lab.charlie.sole(i)

## The knuckle a paw rolls over. It must not move while the paw is down.
func knuckle(i: int) -> Vector3:
    return joint(("Fingers" if i<2 else "Toes")+[".R",".L"][i%2])

const LIMBS = [["Humerus","Radius","Carpus"],["Femur","Tibia","Metatarsus"]]
var lengths := {}
var stretch := 0.
var tightest := PackedFloat32Array([PI,PI])
var widest := PackedFloat32Array([0.,0.])

## Bone lengths against the rest pose, and the elbow and stifle angles.
func feel_limbs() -> void:
    for k in 2:
        for side in [".R",".L"]:
            var pts: Array[Vector3]=[]
            for n: String in LIMBS[k]: pts.append(joint(n+side))
            for j in 2:
                var key: String=LIMBS[k][j]+side
                if not lengths.has(key):
                    lengths[key]=lab.charlie.rig.joint[key].distance_to(lab.charlie.rig.joint[LIMBS[k][j+1]+side])
                stretch=maxf(stretch,absf(pts[j].distance_to(pts[j+1])-lengths[key]))
            var a := (pts[0]-pts[1]).angle_to(pts[2]-pts[1])
            tightest[k]=minf(tightest[k],a)
            widest[k]=maxf(widest[k],a)

## Every bone of the solved pose, to compare two moments.
func frame() -> Array[Transform3D]:
    var all: Array[Transform3D]=[lab.charlie.root.transform]
    all.append_array(lab.charlie.rig.world)
    return all

func same(a: Array[Transform3D], b: Array[Transform3D]) -> bool:
    for i in a.size():
        if not a[i].is_equal_approx(b[i]): return false
    return true

## Put him on a straight line at a steady pace.
func on_line(r, fast: float) -> void:
    r.choose(0)
    r.manual=false
    r.fast=fast
    var step: float=Gait.stride(fast)
    r.cadence=lerpf(r.WALK_SPEED,r.RUN_SPEED,fast)/step
    r.course=func(s: float) -> Vector3: return Vector3(-1.+s*step,2.9,PI*.5)

# --- walk and trot ------------------------------------------------------------------
func check_walk(r) -> void:
    check(Gait.phase(0.,2)>.2 and Gait.phase(0.,2)<.3,"A forepaw lands a quarter of a stride after the hind paw on its side")
    on_line(r,0.)
    var prints := {}
    var drift := 0.
    var sunk := 0.
    var least := 4
    var most := 0
    var blades := Vector2(INF,-INF)
    var hips := Vector2(INF,-INF)
    var lifted := PackedFloat32Array([0.,0.,0.,0.])
    var reach := 0.
    var met := 0.
    for k in 241:
        r.sample(k/120.*Gait.WALK_STRIDE/r.WALK_SPEED,0.)
        var down := 0
        for i in 4:
            var ph: float=Gait.phase(r.steps,i)
            var d: float=Gait.duty(0.,i)
            var at := knuckle(i)
            if ph<d: down+=1
            lifted[i]=maxf(lifted[i],sole(i).y)
            sunk=minf(sunk,sole(i).y)
            if ph<.7*d:
                var n := floori(r.steps+.5*(i%2)+(0. if i<2 else Gait.REAR_LEAD)+.0001)
                var key := Vector2i(i,n)
                if not prints.has(key): prints[key]=at
                drift=maxf(drift,at.distance_to(prints[key]))
        least=mini(least,down)
        most=maxi(most,down)
        var ride: float=joint("Scapula.R").y-joint("Scapula.L").y
        if absf(Gait.phase(r.steps,0)-.315)<.02: blades.x=minf(blades.x,ride)
        if absf(Gait.phase(r.steps,1)-.315)<.02: blades.y=maxf(blades.y,ride)
        hips.x=minf(hips.x,joint("Pelvis").y)
        hips.y=maxf(hips.y,joint("Pelvis").y)
        reach=maxf(reach,lab.charlie.rig.overreach)
        feel_limbs()
    for key: Vector2i in prints:
        if key.x<2: continue
        # Half a body behind, one stance later: the same patch of paving.
        var best := INF
        for other: Vector2i in prints:
            if other.x==key.x-2: best=minf(best,Vector2(prints[key].x-prints[other].x,prints[key].z-prints[other].z).length())
        if prints[key].x>-.7: met=maxf(met,best)
    check(drift<.004,"Planted paws stay put (%.4f)"%drift)
    check(met<.09,"Hind paws land in the front prints (%.3f)"%met)
    check(least>=2 and most<=3,"Two or three paws carry him at any time in a walk")
    check(blades.x>.05 and blades.y<-.05,"The blade over the loaded foreleg rides up (%.3f, %.3f)"%[blades.x,blades.y])
    check(hips.y-hips.x>.015 and hips.y-hips.x<.09,"Hips rise and fall without bouncing (%.3f)"%(hips.y-hips.x))
    check(sunk>-.012,"Pads stay above the paving (%.4f)"%sunk)
    check(minf(minf(lifted[0],lifted[1]),minf(lifted[2],lifted[3]))>.07,"Every paw clears the ground in its swing")
    on_line(r,1.)
    var diagonal := true
    var bent := PI
    for k in 121:
        r.fast=1.
        r.sample(k/60.*Gait.TROT_STRIDE/r.RUN_SPEED,0.)
        for pair in [[0,3],[1,2]]:
            var a: float=Gait.phase(r.steps,pair[0],1.)
            var b: float=Gait.phase(r.steps,pair[1],1.)
            diagonal=diagonal and absf(angle_difference(a*TAU,b*TAU))<.15
            if a>.7 and a<.8: diagonal=diagonal and sole(pair[0]).y>.05 and sole(pair[1]).y>.05
        bent=minf(bent,tightest[0])
        reach=maxf(reach,lab.charlie.rig.overreach)
        feel_limbs()
    check(diagonal,"A trot swings diagonal pairs")
    check(reach<.004,"No leg is asked to reach further than it can (%.4f)"%reach)
    # Turns, at every pace between.
    var gap := INF
    var abreast := INF
    for pace: float in [0.,.5,1.]:
        for turn: float in [0.,.85,-.85]:
            on_line(r,pace)
            var stride: float=Gait.stride(pace)
            if turn!=0.: r.course=func(s: float) -> Vector3:
                var a := s*stride*turn
                return Vector3(sin(a)/turn,2.4+(1.-cos(a))/-turn,PI*.5+a)
            for k in 64:
                r.fast=pace
                r.sample(k/64./r.cadence,0.)
                for i in 2:
                    gap=minf(gap,sole(i).distance_to(sole(i+2)))
                    abreast=minf(abreast,sole(2*i).distance_to(sole(2*i+1)))
    check(gap>.10 and abreast>.17,"Paws pass without touching, on any curve and at any pace (%.3f, %.3f)"%[gap,abreast])

func check_patrol(r) -> void:
    r.choose(0)
    var prints := {}
    var last := {}
    var drift := 0.
    var quickest := 0.
    var gap := INF
    var reach := 0.
    # Sample faster than the reel to catch a jump on the first or last frame
    # of support.
    for k in 1202:
        r.sample(k/120.,0.)
        reach=maxf(reach,lab.charlie.rig.overreach)
        for i in 4:
            var at := knuckle(i)
            var ph: float=Gait.phase(r.steps,i)
            if ph>.68*Gait.duty(0.,i): prints.erase(i)
            elif not prints.has(i): prints[i]=at
            else: drift=maxf(drift,at.distance_to(prints[i]))
            if last.has(i): quickest=maxf(quickest,120.*at.distance_to(last[i]))
            last[i]=at
            for j in i: gap=minf(gap,at.distance_to(last[j]))
    check(drift<.006,"All four paws hold their prints through both patrol turns (%.4f)"%drift)
    check(quickest<9. and gap>.12,"Paws clear each other without snapping into stance (%.2f, %.3f)"%[quickest,gap])
    check(reach<.01,"Legs reach every print on the beat (%.4f)"%reach)
    r.sample(3.31,0.)
    var before := frame()
    r.sample(7.9,0.)
    r.sample(3.31,0.)
    check(same(before,frame()),"The same moment always looks the same")

# --- performances --------------------------------------------------------------------
func check_acting(r) -> void:
    var charlie=lab.charlie
    r.choose(0)
    r.stand_at(Vector2(-1.,2.8),PI*.5)
    r.sample(0.,0.)
    var tall := joint("Chest").y
    var hip := joint("Pelvis").y
    r.choose(1)
    r.sample(1.0,0.)
    check(r.pose.head_turn.x<-.2 and r.pose.gaze.y<0.,"Look down at the milk during the approach")
    var tail := Vector2(INF,-INF)
    var lapped := false
    var closest := INF
    for k in 40:
        r.sample(2.9+k/30.,0.)
        lapped=lapped or r.lap>.9
        var tip := joint("Tail8").dot(charlie.root.global_basis.x)
        tail=Vector2(minf(tail.x,tip),maxf(tail.y,tip))
        closest=minf(closest,charlie.on_head(charlie.MOUTH).distance_to(r.pieces.MilkRing.global_position))
    check(lapped and closest<.16 and joint("Chest").y<tall-.16,"Elbows down, chin at the milk (%.3f, %.3f)"%[closest,tall-joint("Chest").y])
    check(tail.y-tail.x>.08,"The tail keeps moving while he drinks (%.3f)"%(tail.y-tail.x))
    r.sample(5.40,0.)
    check(charlie.parts.CatTongue.visible,"One last lick")
    r.sample(5.83,0.)
    check(r.wink>.97,"Then a contented blink")
    r.choose(2)
    r.sample(.4,0.)
    check(joint("Chest").y<tall*.86 and joint("Head").y<tall+.12 and r.pose.gaze.y<.05,"Stalk low from the first step (%.2f of %.2f)"%[joint("Chest").y,tall])
    r.sample(3.0,0.)
    check(joint("Pelvis").y<hip*.78,"Sink over the hind feet before the pounce (%.2f of %.2f)"%[joint("Pelvis").y,hip])
    var side := Vector2(INF,-INF)
    var across: Vector3=lab.charlie.root.global_basis.x
    for k in 24:
        r.sample(2.3+k/34.,0.)
        var x := joint("Pelvis").dot(across)
        side=Vector2(minf(side.x,x),maxf(side.y,x))
    check(side.y-side.x>.05,"Wiggle (%.3f)"%(side.y-side.x))
    r.sample(r.POUNCE+r.flight*.12,0.)
    var long := sole(0).distance_to(sole(2))
    r.sample(r.POUNCE-r.jump.push,0.)
    check(long>1.45 and long>sole(0).distance_to(sole(2))+.3,"Gather, then stretch out in flight (%.2f)"%long)
    r.sample(5.95,0.)
    check(r.bug.global_position.distance_to(charlie.on_head(charlie.NOSE))<.06 and charlie.cross>.2,"Cross-eyed at the monarch on his nose")
    r.choose(3)
    r.sample(3.1,0.)
    check(r.pose.head_turn.x<-.35,"Sniff the fish")
    r.sample(6.2,0.)
    check(r.wink>.95 and r.held==1.,"Keep the slow blink after the catch")
    var reach := 0.
    var low := 0.
    var tail_low := INF
    for which: int in [1,2,3]:
        r.choose(which)
        for k in 176:
            r.sample(k/24.,0.)
            reach=maxf(reach,charlie.rig.overreach)
            feel_limbs()
            for i in 4: low=minf(low,sole(i).y-(r.COUNTER if which==3 and k/24.>r.TAKEOFF+r.flight else 0.))
            tail_low=minf(tail_low,joint("Tail8").y)
    check(reach<.02,"No scene pulls a leg off its mark (%.4f)"%reach)
    check(low>-.02 and tail_low>.0,"Paws and tail stay above what he stands on (%.3f, %.3f)"%[low,tail_low])
    r.choose(-1)
    # Off duty.
    lab._set_shot(2,true)
    var eye: Vector3=lab.camera.global_position
    var idle=lab.idle
    var can: Vector3=lab.base[lab.can].origin
    var friend: Vector3=lab.ralph.global_position
    var spread := 0.
    var floor_ := 0.
    var home: Array[Vector3]=[]
    for k in 200:
        idle.seat(k*.1,-1.,-1.,can,friend,eye)
        spread=maxf(spread,charlie.rig.overreach)
        feel_limbs()
        for i in 4:
            if home.size()<4: home.append(knuckle(i))
            elif i!=1: floor_=maxf(floor_,home[i].distance_to(knuckle(i)))
    check(floor_<.004 and spread<.03,"Three paws stay planted through the whole portrait (%.4f, %.4f)"%[floor_,spread])
    idle.seat(0.,2.95,-1.,can,friend,eye)
    var skull: Vector3=charlie.on_head(Vector3(.262,.200,.250))
    check(sole(1).distance_to(skull)<.30,"The damp paw goes over his ear and cheek (%.3f)"%sole(1).distance_to(skull))
    idle.seat(0.,-1.,Idle.WINDUP+.05,can,friend,eye)
    var rim := Vector2(sole(0).x-can.x,sole(0).z-can.z).length()
    check(rim<.75 and sole(0).y>.6,"The tap reaches the can (%.3f, %.2f)"%[rim,sole(0).y])
    var buried := INF
    var deepest := ""
    for k in 52:
        idle.nap(k*.2,eye)
        feel_limbs()
        for n in ["Pelvis","Chest","Head","Carpus.R","Metatarsus.R","Tail5","Tail8"]:
            if joint(n).y<buried: deepest=n+" at %.1f"%(k*.2)
            buried=minf(buried,joint(n).y)
    check(charlie.root.basis.y.y<-.5 and buried>.02,"Rolled over in the sun and lying on the paving, not in it (%.3f, %s)"%[buried,deepest])

# --- jumps ------------------------------------------------------------------------------
func check_leaps(r) -> void:
    var previous_range := 0.
    var previous_height := 0.
    var start := Vector2(-2.,2.82)
    var smooth := 0.
    var contacts := 0.
    var fore_first := true
    var held_still := 0.
    for shot: int in [0,2,3]:
        for pace: float in [r.WALK_SPEED,2.49,r.RUN_SPEED]:
            if shot==2 and pace!=r.WALK_SPEED: continue
            r.choose(shot,pace)
            var peak := 0.
            if shot==0:
                r.stand_at(start,PI*.5)
                r.speed=pace
                r.sample(0.,0.)
                main_key(KEY_J)
                check(r.leap_active and not r.leap(),"Jump commits once at speed %.2f"%pace)
            var last: Array[Basis]=[]
            var pins := {}
            var down := PackedFloat32Array([-1.,-1.,-1.,-1.])
            for k in (181 if shot==0 else 884):
                r.sample(k/120.,0.)
                peak=maxf(peak,r.rise)
                feel_limbs()
                var now: Array[Basis]=[]
                for w: Transform3D in lab.charlie.rig.world: now.append(w.basis.orthonormalized())
                if last.size()>0 and r.leap_age>-9.:
                    for i in now.size(): smooth=maxf(smooth,last[i].get_rotation_quaternion().angle_to(now[i].get_rotation_quaternion()))
                last=now
                if shot==0 and not r.leap_active: continue
                if r.leap_age<=-r.jump.prep: continue
                for i in 4:
                    var at := sole(i)
                    var support: float=r._ground(at.x,at.z) if shot==0 else (r.COUNTER if shot==3 and r.leap_age>.3 and at.x>3.09 else 0.)
                    contacts=minf(contacts,at.y-support)
                    if r.leap_age>0. and down[i]<0. and r.leap_age>=r.jump.touchdown(i): down[i]=r.leap_age
                    # From touchdown until he starts to walk or act again.
                    if shot!=2 and r.leap_age>r.jump.touchdown(i)+.09 and r.leap_age<r.jump.flight+.30:
                        if not pins.has(i): pins[i]=knuckle(i)
                        else: held_still=maxf(held_still,pins[i].distance_to(knuckle(i)))
            fore_first=fore_first and maxf(down[0],down[1])<minf(down[2],down[3])
            if shot==0:
                var distance := start.distance_to(r.place)
                check(distance>previous_range and peak>previous_height and not r.leap_active and r.rise==0.,"Longer and higher from %.2f, and back on his feet (%.2f, %.2f)"%[pace,distance,peak])
                previous_range=distance
                previous_height=peak
            if shot==3:
                check(r.place.is_equal_approx(r.DOCK) and r.held==1.,"Same counter landing and catch at %.2f"%pace)
    check(fore_first,"Forepaws take the landing before the hind paws arrive")
    check(held_still<.02,"Landed paws stay where they landed (%.4f)"%held_still)
    check(contacts>-.02,"Pads stay above the paving and the counter (%.4f)"%contacts)
    check(smooth<deg_to_rad(16.),"No bone snaps from one frame to the next (%.1f degrees in 1/120 s)"%rad_to_deg(smooth))
    r.choose(0)
    r.stand_at(Vector2(5.1,2.82),PI*.5)
    check(not r.leap(),"Block an unsafe landing at the alley edge")
    r.stand_at(start,PI*.5)
    r.speed=r.RUN_SPEED
    main_key(KEY_7)
    check(r.mode==3 and r.energy>.99,"Carry player approach speed into Fresh fish")
    tap(lab.monitor.row+Vector2(647,26))
    check(r.mode==3 and r.energy==0.,"Replay Fresh fish with a walking approach")
    r.choose(0)

# --- the desk and the portrait ------------------------------------------------------------
func check_desk() -> void:
    var strip: Vector2 = lab.monitor.left+Vector2(0,28)
    var panel: Vector2 = lab.monitor.top
    var charlie=lab.charlie
    check(lab.canvas.size.x > 100,"Viewport")
    check(lab.find_children("*","Skeleton3D",true,false).size()==1 and charlie.root.is_visible_in_tree(),"One Charlie")
    check(charlie.parts.CatCoat.skin!=null and charlie.parts.CatCoat.material_override.next_pass!=null,"One skin carries both ink and paint")
    tap(strip+Vector2(218,0))
    check(lab.active==1,"Next look")
    tap(strip+Vector2(19,0))
    check(lab.active==0,"Previous look")
    tap(strip+Vector2(609,0))
    check(lab.monitor.panel,"Tune")
    tap(panel+Vector2(195,73))
    check(absf(lab.looks[0].ink-.81)<.013,"Dial movement")
    tap(panel+Vector2(144,233))
    check(lab.looks[0].evening==-1.,"Dawn")
    tap(panel+Vector2(270,233))
    check(lab.looks[0].evening==1.,"Dusk")
    tap(panel+Vector2(215,416))
    check(lab.looks[0].ink==lab.presets[0].ink,"Reset")
    tap(panel+Vector2(72,416))
    check(lab.frozen,"Hold")
    tap(panel+Vector2(265,364))
    check(lab.reduced and lab.output.material==null,"Bypass")
    tap(panel+Vector2(265,364))
    check(not lab.reduced and lab.output.material!=null,"Restore")
    tap(panel+Vector2(308,31))
    check(not lab.monitor.panel,"Close")
    tap(strip+Vector2(703,0))
    await process_frame
    check(lab.resting and charlie.root.basis.y.y<-.5,"Sunbathe")
    main_key(KEY_B)
    await process_frame
    check(lab.shot==4 and charlie.root.global_position.distance_to(lab.clubhouse.global_position)<.4,"Box")
    main_key(KEY_B)
    lab._set_shot(0,true)
    await process_frame
    tap_at(lab.can.position+Vector3.UP*.75)
    check(lab.gag>=0.,"Can hit area")
    lab.gag=1.41+Idle.WINDUP
    await process_frame
    check(lab.prize.visible and lab.can.rotation.z < -1.2,"Pizza reveal")
    lab.gag=Idle.SWAT-.01
    for i in 3: await process_frame
    check(lab.gag<0. and not lab.prize.visible and lab.can.transform==lab.base[lab.can],"Reset after raid")
    main_key(KEY_V)
    check(lab.shot==5,"Portrait")
    lab._set_shot(5,true)
    await process_frame
    tap_at(lab.moon())
    check(lab.groom>=0.,"Moon charm")
    lab.groom=1.24
    lab.frozen=true
    await process_frame
    var paw := sole(1).distance_to(charlie.on_head(charlie.MOUTH))
    check(charlie.parts.CatTongue.visible and paw<.22,"Wash paw (%.3f)"%paw)
    lab.groom=-1.
    lab.frozen=false
    lab._set_shot(0,true)
    main_key(KEY_3)
    check(lab.active==2,"Blue hour")
    main_key(KEY_H)
    check(lab.monitor.clean,"Clean view")
    main_key(KEY_1)
    if "--save-phone" in OS.get_cmdline_user_args(): await lab._save("Phone")
    main_key(KEY_H)
    tap(strip+Vector2(322,0))
    check(lab.shot==1,"Camera strip")
    tap(strip+Vector2(472,0))
    check(lab.gag>=0.,"Mischief button")

func check_rounds(r) -> void:
    lab.gag=.2
    var row: Vector2=lab.monitor.row+Vector2(0,25)
    tap(row+Vector2(36,0))
    for j in 3: await process_frame
    check(r.mode==0 and lab.gag<0.,"Walk resets the can")
    check(r.steps>0.,"Patrol cycle")
    main_key(KEY_C)
    check(r.angle==1,"Overhead while walking")
    var target := Vector3(.408,0,2.855)
    # Wait for the overhead camera to be in place before tapping through it.
    await process_frame
    tap_at(target)
    check(r.seeking and r.manual and r.goal.distance_to(Vector2(target.x,target.z))<.075,"Tap a destination")
    for j in 330: r._travel(1./60.)
    check(not r.seeking and r.place.distance_to(r.goal)<.097,"Stop on the mark")
    var clear := true
    var arrived := true
    var slid := 0.
    var where := ""
    var slowest := INF
    var reach := 0.
    var clock := 0.
    for to: Vector2 in [Vector2(-4.1,2.59),Vector2(4.89,1.13),Vector2(-.673,-.24),Vector2(3.484,1.125),Vector2(1.34,.14),Vector2(-3.722,2.421)]:
        r.direct(to)
        var pins := {}
        var straight := 0
        for j in 456:
            clock+=1./60.
            r.sample(clock,1./60.)
            if r.place.distance_to(r.CAN)<1.266: clear=false
            # Once he is under way on a straight leg of the route he keeps going.
            straight=straight+1 if r.seeking and absf(r.turn_rate)<.2 and r.place.distance_to(r.route[0])>.6 else 0
            if straight>30: slowest=minf(slowest,r.speed)
            reach=maxf(reach,lab.charlie.rig.overreach)
            feel_limbs()
            for i in 4:
                var rolling: bool=r.weight>.02 and Gait.phase(r.steps,i,r.fast)>.68*Gait.duty(r.fast,i)
                if r.swing[i]>=0. or rolling: pins.erase(i)
                elif not pins.has(i): pins[i]=knuckle(i)
                else:
                    var miss := Vector2(pins[i].x-knuckle(i).x,pins[i].z-knuckle(i).z).length()
                    if miss>slid: where="paw %d at %s, %.2f s, speed %.2f, turn %.2f, weight %.2f"%[i,r.place,j/60.,r.speed,r.turn_rate,r.weight]
                    slid=maxf(slid,miss)
        if r.seeking or r.place.distance_to(r.goal)>.134:
            print("Missed mark ",r.place," wanted ",r.goal)
            arrived=false
    check(clear and arrived,"Walk through alley and route around can")
    check(slowest>r.WALK_SPEED*.93,"A straight walk keeps its pace (%.2f)"%slowest)
    check(slid<.03,"No paw skates while he is steered (%.4f, %s)"%[slid,where])
    check(reach<.10,"Steered legs keep up with the body (%.4f)"%reach)
    r.stand_at(Vector2(-2.041,2.632),PI*.5)
    r.pan=0.
    hold(KEY_D,true)
    for j in 30: r._travel(1./60.)
    check(r.place.x> -1.57 and r.fast<.01,"Keyboard walk")
    hold(KEY_SHIFT,true)
    for j in 36: r._travel(1./60.)
    check(r.speed>3. and r.fast>.94,"Shift into trot (%.2f, %.2f, %.2f)"%[r.speed,r.fast,r.strain])
    hold(KEY_SHIFT,false)
    hold(KEY_D,false)
    for j in 60: r._travel(1./60.)
    check(r.speed==0. and r.weight<.001,"Return to standing")
    var original: float=lab.looks[0].evening
    var charlie=lab.charlie
    tap(row+Vector2(158,0))
    lab.frozen=true
    r.time=3.293
    for j in 2: await process_frame
    check(r.mode==1 and r.pieces.MilkBar.visible and lab.looks[0].evening<-.8,"Breakfast")
    check(is_equal_approx(r.time,3.293),"Freeze scene")
    tap(row+Vector2(273,0))
    lab.frozen=true
    r.time=r.POUNCE+r.flight*.5
    for j in 2: await process_frame
    check(r.mode==2 and r.rise>.36 and r.bug.is_visible_in_tree() and not r.pieces.MilkBar.visible,"Spring up (%.2f)"%r.rise)
    r.time=5.95
    for j in 2: await process_frame
    check(r.bug.global_position.distance_to(charlie.on_head(charlie.NOSE))<.06,"Monarch on nose")
    tap(row+Vector2(405,0))
    lab.frozen=true
    r.time=r.TAKEOFF+r.flight*.7
    for j in 2: await process_frame
    check(r.mode==3 and r.rise>r.COUNTER+.2 and not r.bug.is_visible_in_tree(),"Crate leap (%.2f)"%r.rise)
    r.time=5.338
    for j in 2: await process_frame
    check(is_equal_approx(r.rise,r.COUNTER) and r.fish.global_position.distance_to(charlie.on_head(charlie.MOUTH))<.05,"Fish held at mouth")
    tap(row+Vector2(412,0))
    check(r.time==0 and not lab.frozen,"Replay from strip")
    tap(row+Vector2(542,0))
    for j in 2: await process_frame
    check(r.mode<0 and not r.pieces.FishStand.visible and lab.shot==5 and charlie.root.global_position.distance_to(Idle.SEAT)<.01,"Return to portrait")
    check(is_equal_approx(lab.looks[0].evening,original),"Original light settings preserved")
    main_key(KEY_6)
    check(r.mode==2,"Scene shortcut")
    main_key(KEY_SPACE)
    check(r.mode<0 and lab.gag>=0.,"Return to mischief")

func run() -> void:
    var wanted := PackedStringArray(SECTIONS)
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--only="): wanted=arg.trim_prefix("--only=").split(",")
    lab=load("res://alley.tscn").instantiate()
    root.add_child(lab)
    for i in 8: await process_frame
    var r=lab.rounds
    if "desk" in wanted: await check_desk()
    if "rounds" in wanted: await check_rounds(r)
    # The rest samples him directly. Keep the picture from moving him between.
    if "walk" in wanted: check_walk(r)
    if "patrol" in wanted: check_patrol(r)
    if "acting" in wanted: check_acting(r)
    if "leaps" in wanted: check_leaps(r)
    if widest[0]>0.:
        check(stretch<.0001,"Bones keep their length (%.6f)"%stretch)
        check(tightest[0]>deg_to_rad(22.) and tightest[1]>deg_to_rad(24.),"Elbow and stifle never fold past a cat's own limits (%.0f, %.0f)"%[rad_to_deg(tightest[0]),rad_to_deg(tightest[1])])
        check(widest[0]<deg_to_rad(176.) and widest[1]<deg_to_rad(176.),"Elbow and stifle never lock or bend backwards (%.0f, %.0f)"%[rad_to_deg(widest[0]),rad_to_deg(widest[1])])
    print("Checks failed ",failures)
    quit(failures)
