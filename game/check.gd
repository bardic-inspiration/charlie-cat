extends SceneTree
## Run locally using --script res://check.gd -- --check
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

func check_stride(r) -> void:
    r.manual=true
    r.heading=PI*.5
    r.turn_rate=0.
    r.speed=1.516
    r.weight=1.
    r.fast=0.
    r.place=Vector2(-1.,1.9)
    r.steps=0.
    r.sample(0.,0.)
    var first: Vector3=r.foot_positions[0]
    var print_at := Vector2(first.x,first.y)
    r.steps=.3
    r.place.x=-1.+r.steps*r.WALK_STRIDE
    r.sample(.3,0.)
    var planted: Vector3=r.foot_positions[0]
    check(print_at.distance_to(Vector2(planted.x,planted.y))<.001,"Planted forepaw stays put")
    var ribs: ShaderMaterial=lab.posing.CatRibs[0]
    var roll: Vector4=ribs.get_shader_parameter("saddle")
    var chest: Vector3=ribs.get_shader_parameter("chest")
    var hips: Vector3=ribs.get_shader_parameter("pelvis")
    check(absf(chest.y-hips.y)>.012 and roll.x<-.017,"Independent shoulder and hip lift")
    r.steps=1.-r.REAR_LEAD
    r.place.x=-1.+r.steps*r.WALK_STRIDE
    r.sample(.7,0.)
    var hind: Vector3=r.foot_positions[2]
    check(print_at.distance_to(Vector2(hind.x,hind.y))<.025,"Hind paw meets same-side front print")
    r.steps=.81
    r.sample(.74,0.)
    var other: Vector4=ribs.get_shader_parameter("saddle")
    check(other.x>.017 and lab.posing.CatRibs[1].get_shader_parameter("saddle")==other,"Shoulders follow the supporting foreleg in color and ink")
    var coat: PackedVector4Array=ribs.get_shader_parameter("gait")
    check(coat==lab.posing.CatRibs[1].get_shader_parameter("gait") and coat.size()==16,"One continuous pose for coat and outline")
    check(coat[0].y>.13 and coat[0].y<.18 and coat[0].w>.2,"Low, folded wrist clears the ground")
    r.fast=1.
    r.speed=3.47
    r.steps=.726
    r.sample(1.,0.)
    var diagonal := true
    for i in 4:
        var toe: Vector4=r.gait[4*i]
        diagonal=diagonal and (toe.y>.18 if i==0 or i==3 else absf(toe.y)<.001)
    check(diagonal,"Trot alternates diagonal pairs")
    var steady := true
    var clear := true
    var centered := true
    for pace in [0.,.5,1.]:
        r.fast=pace
        r.speed=lerpf(1.516,3.47,pace)
        for turn in [0.,2.,-2.]:
            r.turn_rate=turn
            for k in 64:
                r.steps=k/64.
                r.sample(r.steps*r.WALK_STRIDE/r.speed,0.)
                var spine: Vector4=ribs.get_shader_parameter("saddle")
                var rib: Vector3=ribs.get_shader_parameter("chest")
                steady=steady and absf(spine.x)<=.024 and absf(rib.y)<.03 and absf(rib.x)<.021
                for side in 2:
                    var fore: Vector4=r.gait[4*side]
                    var rear: Vector4=r.gait[8+4*side]
                    clear=clear and 1.05+fore.z-rear.z>.382
                for i in [0,8]:
                    var track: float=r.gait[i+5].w+r.gait[i+4].x-r.gait[i+1].w-r.gait[i].x
                    centered=centered and track>.292
    check(steady,"Restrained lift, roll and sway throughout walk and trot")
    check(clear and centered,"Room for the paw pads through turns and changes of gait")
    r.turn_rate=0.

func check_patrol(r) -> void:
    r.choose(0)
    var prints := {}
    var last := {}
    var max_drift := 0.
    var max_speed := 0.
    var gap := INF
    # Sample faster than the reel to catch a jump on the first or last
    # frame of support. The third component of a print is shadow strength.
    for frame in 1202:
        r.sample(frame/120.,0.)
        for i in 4:
            var foot: Vector3=r.foot_positions[i]
            var pos := Vector2(foot.x,foot.y)
            var phase := fposmod(r.steps+.5*(i%2)+(r.REAR_LEAD if i>=2 else 0.),1.)
            if phase>r._stance(i<2): prints.erase(i)
            elif not prints.has(i): prints[i]=pos
            else: max_drift=maxf(max_drift,pos.distance_to(prints[i]))
            if last.has(i): max_speed=maxf(max_speed,120.*pos.distance_to(last[i]))
            last[i]=pos
            for j in i: gap=minf(gap,pos.distance_to(last[j]))
    check(max_drift<.001,"All four paws hold their prints through both patrol turns")
    check(max_speed<8. and gap>.29,"Paws clear each other without snapping into stance")

func check_weight_transfer(r) -> void:
    r.choose(0)
    r.manual=true
    r.heading=PI*.5
    r.speed=r.WALK_SPEED
    r.weight=1.
    var support := 0
    var blade := 0.
    var late_wrist := 0.
    var early_wrist := 0.
    for frame in 100:
        r.steps=frame*.01
        r.place=Vector2(-2.+r.steps*r.WALK_STRIDE,2.82)
        r.sample(r.steps*r.WALK_STRIDE/r.speed,0.)
        var feet := 0
        for i in 4:
            if r.gait[4*i].y<.001: feet+=1
        if feet==3: support+=1
        var joints: PackedVector3Array=r.legs.pose
        if frame==30: blade=joints[3].y-joints[7].y
        var wrist := (joints[1]-joints[0]).angle_to(joints[2]-joints[1])
        if frame==75: early_wrist=wrist
        if frame==94: late_wrist=wrist
    check(support>=35 and support<=55,"Three paws support the walk for part of each step (%d%%)"%support)
    check(blade>.065,"Loaded shoulder blade rises above its partner (%.3f)"%blade)
    check(early_wrist>late_wrist+.55,"Wrist folds in early swing and opens before contact")

func check_steering(r) -> void:
    var handoff := 0.
    var jump_cut := 0.
    for frame in 100:
        r.choose(0)
        r.sample(.1*frame,0.)
        var before: PackedVector3Array=r.legs.pose.duplicate()
        r.direct(Vector2(2.,2.5))
        r.sample(.1*frame+.001,.001)
        for i in 4:
            handoff=maxf(handoff,before[4*i].distance_to(r.legs.pose[4*i]))
        r.choose(0)
        r.manual=true
        r.heading=PI*.5
        r.place=Vector2(-2.,2.6)
        r.speed=r.RUN_SPEED
        r.weight=1.
        r.fast=1.
        r.steps=frame*.01
        r.sample(.2,0.)
        before=r.legs.pose.duplicate()
        r.leap()
        r.sample(.2,0.)
        for i in 16:
            jump_cut=maxf(jump_cut,before[i].distance_to(r.legs.pose[i]))
    check(handoff<.025,"Taking over the patrol keeps each paw in mid-step (%.4f)"%handoff)
    check(jump_cut<.001,"Jump inherits the trotting leg pose at every phase (%.4f)"%jump_cut)
    r.choose(0)
    r.sample(.75,0.)
    var planted := {}
    var drift := 0.
    var gap := INF
    var last: PackedVector3Array=r.foot_positions.duplicate()
    var quickest := 0.
    for goal in [Vector2(3.,3.6),Vector2(-1.,2.),Vector2(-4.,2.55),Vector2(1.,3.)]:
        r.direct(goal)
        for frame in 360:
            r.sample(r.time+1./60.,1./60.)
            for i in 4:
                var foot: Vector3=r.foot_positions[i]
                var at := Vector2(foot.x,foot.y)
                if r.swinging[i]>=0.: planted.erase(i)
                elif not planted.has(i): planted[i]=at
                else: drift=maxf(drift,at.distance_to(planted[i]))
                quickest=maxf(quickest,60.*at.distance_to(Vector2(last[i].x,last[i].y)))
                last[i]=foot
                for j in i: gap=minf(gap,at.distance_to(Vector2(last[j].x,last[j].y)))
    check(drift<.004,"Steered paws hold their prints across reversals (%.4f)"%drift)
    check(gap>.19 and quickest<12.,"Paws step around each other through a pivot (%.3f, %.2f)"%[gap,quickest])

func check_performances(r) -> void:
    var coat: ShaderMaterial=lab.posing.CatRibs[0]
    r.choose(1)
    r.sample(1.25,0.)
    check(r.face.rotation.x>.26 and r.eyes.y<-.2,"Look down at the milk during the approach")
    r.sample(3.25,0.)
    var tail: Basis=coat.get_shader_parameter("tail_tip")
    var hips: Vector3=coat.get_shader_parameter("pelvis")
    r.sample(3.69,0.)
    var swing: Basis=coat.get_shader_parameter("tail_tip")
    check(hips.y<-.21 and tail.y.distance_to(swing.y)>.25,"Settle and wag while drinking")
    r.sample(5.583,0.)
    check(r.lick>.2 and r.wink>.97,"Last lick during the contented blink")
    r.choose(2)
    r.sample(.125,0.)
    var early: float=r.opening
    check(r.face.position.y<1.14 and r.face.rotation.x>0. and r.eyes.y<0.,"Stalk low from the first step")
    r.sample(1.917,0.)
    check(r.opening>early+.29 and r.pupils>1.3 and r.curl>.9,"Eyes widen and tail drops before the windup")
    r.sample(3.08,0.)
    var loaded: Vector3=coat.get_shader_parameter("pelvis")
    r.sample(3.5,0.)
    check(loaded.y<-.43 and r.gait[0].z-r.gait[8].z>2.,"Compress, then reach forward in flight")
    r.sample(7.083,0.)
    var brush: Vector3=lab.posing.CatMaskWalk[0].get_shader_parameter("cheek_l")
    check(brush.length()>.04 and brush==lab.posing.CatMaskWalk[1].get_shader_parameter("cheek_l"),"Cheek brushes the shoulder in both passes")
    r.choose(3)
    r.sample(2.375,0.)
    check(r.face.rotation.x>.4 and r.eyes.y<-.3,"Follow the fish on the descent")
    r.sample(4.,0.)
    var throat: Vector3=coat.get_shader_parameter("throat")
    var shift: Vector3=coat.get_shader_parameter("neck_shift")
    check((throat+shift).is_equal_approx(r.pieces.CatBandWalk.position),"Coat follows the collar through the bite")
    r.sample(6.208,0.)
    check(r.wink>.95 and r.held==1.,"Keep the slow blink after the catch")
    r.choose(0)

func check_leaps(r) -> void:
    var previous_range := 0.
    var previous_height := 0.
    var start := Vector2(-2.,2.82)
    var worst := 0.
    var min_angle := PI
    var rotations_ok := true
    var contacts_ok := true
    var span := 0.
    var landing_drift := 0.
    var land_in_order := true
    for shot in [0,1,2,3]:
        for pace in [r.WALK_SPEED,2.49,r.RUN_SPEED]:
            if shot in [1,2] and pace!=r.WALK_SPEED: continue
            r.choose(shot,pace)
            var peak := 0.
            var twist := 0.
            if shot==0:
                r.manual=true
                r.place=start
                r.heading=PI*.5
                r.speed=pace
                r.fast=r.energy
                r.weight=1.
                r.steps=.42
                r.sample(0.,0.)
                main_key(KEY_J)
                check(r.leap_active and not r.leap(),"Jump commits once at speed %.2f"%pace)
            var last := PackedVector4Array()
            var landed := {}
            for frame in (181 if shot==0 else 884):
                r.sample(frame/120.,0.)
                peak=maxf(peak,r.rise)
                twist=maxf(twist,absf(r.bank))
                var joints: PackedVector3Array=r.legs.pose
                var turns: PackedVector4Array=r.legs.rotation
                var skin: ShaderMaterial=lab.posing.CatRibs[0]
                var shoulder: Vector3=skin.get_shader_parameter("chest")
                var hip: Vector3=skin.get_shader_parameter("pelvis")
                span=maxf(span,(Vector3(0.,0.,1.05)+shoulder-hip).length())
                if shot in [0,2,3] and r.leap_age>=r.flight:
                    for i in 4:
                        var pad: Vector3=r.rig.to_global(joints[4*i])
                        if pad.y>.121+r.jump.height: continue
                        if not landed.has(i):
                            landed[i]=pad
                            if i>=2:
                                var delay: float=r.leap_age-r.flight
                                land_in_order=land_in_order and landed.has(0) and landed.has(1) and delay>.09 and delay<.18
                        landing_drift=maxf(landing_drift,pad.distance_to(landed[i]))
                for i in 16:
                    if i%4!=0:
                        var measured := joints[i].distance_to(joints[i-1])
                        worst=maxf(worst,absf(measured-r.legs.length[i]))
                    if i%4 in [1,2]:
                        min_angle=minf(min_angle,(joints[i-1]-joints[i]).angle_to(joints[i+1]-joints[i]))
                    if i%4==0:
                        contacts_ok=contacts_ok and joints[i].y+r.rise>=.119
                    rotations_ok=rotations_ok and turns[i].is_normalized() and joints[i].is_finite()
                    if frame>0: rotations_ok=rotations_ok and absf(turns[i].dot(last[i]))>.988
                last=turns.duplicate()
            if shot in [0,2,3]:
                check(landed.size()==4,"All four paws finish the landing")
            if shot==0:
                var distance := start.distance_to(r.place)
                check(distance>previous_range and peak>previous_height and not r.leap_active and r.rise==0.,"Increasing range and height with grounded recovery")
                previous_range=distance
                previous_height=peak
            if shot==3:
                check(r.place.is_equal_approx(r.DOCK) and r.held==1.,"Same counter landing and catch at %.2f"%pace)
            if shot in [0,3]:
                check(twist<.01 if pace==r.WALK_SPEED else twist>.22,"Shoulder counter-rotation follows approach speed")
    check(worst<.00001 and min_angle>deg_to_rad(31.),"Fixed bone lengths and clearance at maximum flexion")
    check(rotations_ok and contacts_ok,"Continuous bone rotations and pads above the paving")
    check(span<1.13,"Back keeps its length through a reach (%.3f)"%span)
    check(land_in_order,"Forelegs take the landing before the hips")
    check(landing_drift<.004,"Landed paws stay on their marks (%.4f)"%landing_drift)
    check(lab.posing.CatRibs[0].get_shader_parameter("bone_rotation")==lab.posing.CatRibs[1].get_shader_parameter("bone_rotation"),"Same bone rotations in ink and paint")
    r.choose(0)
    r.manual=true
    r.place=Vector2(5.1,2.82)
    r.heading=PI*.5
    check(not r.leap(),"Block an unsafe landing at the alley edge")
    r.place=start
    r.speed=r.RUN_SPEED
    main_key(KEY_7)
    check(r.mode==3 and r.energy>.99,"Carry player approach speed into Fresh fish")
    tap(lab.monitor.row+Vector2(647,26))
    check(r.mode==3 and r.energy==0.,"Replay Fresh fish with a walking approach")
    r.choose(0)

## How dark the contact map is over a patch of ground, read where the pavement shader reads it.
func shadow_over(map: Image, patch: Rect2) -> float:
    var total := 0.
    for i in 81:
        var p := patch.position+patch.size*Vector2(i%9+.5,i/9+.5)/9.
        total+=map.get_pixelv(Vector2i((p*.05+Vector2(.5,.5))*Vector2(map.get_size()))).r
    return total/81.

## The map is easy to save upside down, which puts every shadow across the alley from its prop.
func check_contacts() -> void:
    var map: Image=lab.CONTACTS.get_image()
    for prop in [["GreenBox","dumpster"],["BoxOne","pizza boxes"],["Oranges","crate of oranges"],["Salvage","crate by the fence"]]:
        var node: MeshInstance3D=lab.block.find_child(prop[0],true,false)
        var box: AABB=node.global_transform*node.get_aabb()
        var under := Rect2(box.position.x,box.position.z,box.size.x,box.size.z)
        var across := Rect2(under.position.x,-under.end.y,under.size.x,under.size.y)
        var here := shadow_over(map,under)
        var there := shadow_over(map,across)
        check(here>.4 and there<.2,"Contact shadow under the %s: %.2f, and %.2f across the alley"%[prop[1],here,there])

func run() -> void:
    lab=load("res://alley.tscn").instantiate()
    root.add_child(lab)
    for i in 8: await process_frame
    var strip: Vector2 = lab.monitor.left+Vector2(0,28)
    var panel: Vector2 = lab.monitor.top
    check(lab.canvas.size.x > 100,"Viewport")
    check(lab.canvas.size==root.size,"Canvas %s matches the window %s"%[lab.canvas.size,root.size])
    check_contacts()
    check(lab.cat.visible and not lab.loaf.visible and not lab.nap.visible,"One Charlie")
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
    check(lab.resting and lab.nap.visible,"Sunbathe")
    main_key(KEY_B)
    await process_frame
    check(lab.shot==4 and lab.loaf.visible,"Box")
    main_key(KEY_B)
    lab._set_shot(0,true)
    await process_frame
    tap(lab.camera.unproject_position(lab.can.position+Vector3.UP*.75)/Vector2(lab.canvas.size)*root.get_visible_rect().size)
    check(lab.gag>=0.,"Can hit area")
    lab.gag=1.41
    await process_frame
    check(lab.prize.visible and lab.can.rotation.z < -1.2,"Pizza reveal")
    lab.gag=3.84
    for i in 3: await process_frame
    check(lab.gag<0. and not lab.prize.visible and lab.can.transform==lab.base[lab.can],"Reset after raid")
    main_key(KEY_V)
    check(lab.shot==5,"Portrait")
    lab._set_shot(5,true)
    await process_frame
    tap(lab.camera.unproject_position(lab.moon.to_global(Vector3.DOWN*.15))/Vector2(lab.canvas.size)*root.get_visible_rect().size)
    check(lab.groom>=0.,"Moon charm")
    lab.groom=.785
    lab.frozen=true
    await process_frame
    check(lab.tongues[0].visible and lab.posing["CatReach"][0].get_shader_parameter("lift")>.9,"Wash paw")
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
    var r=lab.rounds
    var row: Vector2=lab.monitor.row+Vector2(0,25)
    tap(row+Vector2(36,0))
    for j in 3: await process_frame
    check(r.mode==0 and r.rig.visible and not lab.cat.visible and lab.gag<0.,"Walk resets the can")
    check(r.steps>0.,"Patrol cycle")
    main_key(KEY_C)
    check(r.angle==1,"Overhead while walking")
    var target := Vector3(.408,0,2.855)
    tap(lab.camera.unproject_position(target)/Vector2(lab.canvas.size)*root.get_visible_rect().size)
    check(r.seeking and r.manual and r.goal.distance_to(Vector2(target.x,target.z))<.075,"Tap a destination")
    for j in 330: r._travel(1./60.)
    check(not r.seeking and r.place.distance_to(r.goal)<.097,"Stop on the mark")
    var clear := true
    var arrived := true
    for to in [Vector2(-4.1,2.59),Vector2(4.89,1.13),Vector2(-.673,-.24),Vector2(3.484,1.125),Vector2(1.34,.14),Vector2(-3.722,2.421)]:
        r.direct(to)
        for j in 456:
            r._travel(1./60.)
            if r.place.distance_to(r.CAN)<1.266: clear=false
        if r.seeking or r.place.distance_to(r.goal)>.134:
            print("Missed mark ",r.place," wanted ",r.goal)
            arrived=false
    check(clear and arrived,"Walk through alley and route around can")
    r.place=Vector2(-2.041,2.632)
    r.heading=PI*.5
    r.pan=0.
    hold(KEY_D,true)
    for j in 30: r._travel(1./60.)
    check(r.place.x> -1.57 and r.fast<.01,"Keyboard walk")
    hold(KEY_SHIFT,true)
    for j in 36: r._travel(1./60.)
    check(r.speed>3. and r.fast>.94,"Shift into trot")
    hold(KEY_SHIFT,false)
    hold(KEY_D,false)
    for j in 60: r._travel(1./60.)
    check(r.speed==0. and r.weight<.001,"Return to standing")
    check_stride(r)
    check_patrol(r)
    check_weight_transfer(r)
    check_steering(r)
    check_performances(r)
    check_leaps(r)
    var original: float=lab.looks[0].evening
    tap(row+Vector2(158,0))
    lab.frozen=true
    r.time=3.293
    for j in 2: await process_frame
    check(r.mode==1 and r.pieces.MilkBar.visible and r.pieces.CatTongueWalk.visible and lab.looks[0].evening<-.8,"Breakfast")
    check(is_equal_approx(r.time,3.293),"Freeze scene")
    tap(row+Vector2(273,0))
    lab.frozen=true
    r.time=3.52
    for j in 2: await process_frame
    check(r.mode==2 and r.rise>.52 and r.bug.is_visible_in_tree() and not r.pieces.MilkBar.visible,"Spring up")
    r.time=5.79
    for j in 2: await process_frame
    check(r.bug.global_position.distance_to(r.face.to_global(Vector3(.082,-.098,.566)))<.009,"Monarch on nose")
    tap(row+Vector2(405,0))
    lab.frozen=true
    r.time=2.132
    for j in 2: await process_frame
    check(r.mode==3 and r.rise>1.305 and not r.bug.is_visible_in_tree(),"Crate leap")
    r.time=5.338
    for j in 2: await process_frame
    check(is_equal_approx(r.rise,.939) and r.fish.global_position.distance_to(r.face.to_global(Vector3(-.026,-.284,.557)))<.008,"Fish held at mouth")
    tap(row+Vector2(412,0))
    check(r.time==0 and not lab.frozen,"Replay from strip")
    tap(row+Vector2(542,0))
    for j in 2: await process_frame
    check(r.mode<0 and not r.rig.visible and not r.pieces.FishStand.visible and lab.cat.visible and lab.shot==5,"Return to portrait")
    check(is_equal_approx(lab.looks[0].evening,original),"Original light settings preserved")
    main_key(KEY_6)
    check(r.mode==2,"Scene shortcut")
    main_key(KEY_SPACE)
    check(r.mode<0 and lab.gag>=0.,"Return to mischief")
    print("Checks failed ",failures)
    quit(failures)
