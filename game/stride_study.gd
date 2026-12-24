extends SceneTree
## Matched camera, root path and pace on both sides of the gait study.
## Capture the old actor with --before on the baseline checkout.
var lab
var badge: Label

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    var before := "--before" in OS.get_cmdline_user_args()
    var proof := "--proof" in OS.get_cmdline_user_args()
    var version := "Before" if before else "After"
    var folder := ProjectSettings.globalize_path("res://../studies/.frames/"+version+"/")
    DirAccess.make_dir_recursive_absolute(folder)
    lab=load("res://alley.tscn").instantiate()
    root.add_child(lab)
    lab.set_process(false)
    lab.monitor.clean=true
    lab.monitor.queue_redraw()
    lab.capture=true
    badge=Label.new()
    badge.position=Vector2(39,30)
    badge.add_theme_color_override("font_color",Color("fff0cb") if before else Color("ffd269"))
    badge.add_theme_font_size_override("font_size",27)
    var swatch := StyleBoxFlat.new()
    swatch.bg_color=Color("251e34ee")
    swatch.set_corner_radius_all(11)
    swatch.content_margin_left=19
    swatch.content_margin_right=19
    swatch.content_margin_top=9
    swatch.content_margin_bottom=10
    badge.add_theme_stylebox_override("normal",swatch)
    root.add_child(badge)
    var r=lab.rounds
    var index := 0
    for shot in 4:
        r.choose(2 if shot==3 else 0)
        r.manual=true
        badge.text=("FIRST PASS" if before else "REVISED")+"    /    "+["WALK","TURN","TROT","POUNCE"][shot]
        var count: int=[96,84,84,84][shot]
        for i in range(-5,count):
            if proof and i>=0 and i%8!=0: continue
            var t := maxf(0.,i)/24.
            var start := Vector2(-2.81,2.227)
            var rate := .675 if shot!=2 else .478
            var velocity := 3.47 if shot==2 else 1.516
            var dist := t*rate*velocity
            var stride: float=1.735 if before else r.TROT_STRIDE
            if shot!=3:
                r.place=start+Vector2(dist,0.)
                r.heading=PI*.5
                r.fast=1. if shot==2 else .0
                r.speed=velocity
                r.turn_rate=0.
                r.weight=1.
                r.steps=.024+dist/(stride if shot==2 else r.WALK_STRIDE)
                if shot==1:
                    var a := 1.194-dist/1.547
                    r.place=Vector2(-.413,2.744)+Vector2(-sin(a),cos(a))*1.547
                    r.heading=PI*.5-a
                    r.turn_rate=velocity/1.547
            r.time=t*rate if shot!=3 else 2.612+t*.709
            lab.phase=r.time
            lab._process(0.)
            if shot!=3:
                lab.focus=r.rig.position+Vector3(0,1.254 if shot==1 else 1.133,0)
                lab.width=[5.095,5.814,5.392][shot]
                lab.pan=0.
                lab.pitch=11. if shot!=1 else 29.
                lab._compose()
            else:
                lab.focus.y+=.077 if before else -.062
                lab._compose()
            await RenderingServer.frame_post_draw
            if i>=0:
                var img := root.get_texture().get_image()
                if img.save_jpg(folder+"frame_%04d.jpg"%(index+i),.989)!=OK:
                    quit(1)
                    return
        index+=count
        print(version," cut ",index)
    quit()
