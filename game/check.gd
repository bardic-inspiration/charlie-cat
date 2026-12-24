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

func run() -> void:
    lab=load("res://alley.tscn").instantiate()
    root.add_child(lab)
    for i in 8: await process_frame
    var strip: Vector2 = lab.monitor.left+Vector2(0,28)
    var panel: Vector2 = lab.monitor.top
    check(lab.canvas.size.x > 100,"Viewport")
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
