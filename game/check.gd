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
    await lab._save("Phone")
    main_key(KEY_H)
    tap(strip+Vector2(322,0))
    check(lab.shot==1,"Camera strip")
    tap(strip+Vector2(472,0))
    check(lab.gag>=0.,"Mischief button")
    print("Checks failed ",failures)
    quit(failures)
