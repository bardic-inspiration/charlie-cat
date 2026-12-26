extends SceneTree
## Synchronize the two approaches at hind-paw release. The last cut
## samples the same pose clock at 40% speed for closer leg inspection.
## --walk or --run captures one side, so the two can render together.
var lab

func _initialize() -> void:
    run.call_deferred()

func run() -> void:
    lab=load("res://alley.tscn").instantiate()
    root.add_child(lab)
    lab.set_process(false)
    lab.capture=true
    lab.monitor.clean=true
    lab.monitor.queue_redraw()
    var tag := Label.new()
    tag.position=Vector2(25,22)
    tag.add_theme_font_size_override("font_size",22)
    var box := StyleBoxFlat.new()
    box.bg_color=Color("251e34ee")
    box.set_corner_radius_all(9)
    box.content_margin_left=16
    box.content_margin_right=16
    box.content_margin_top=8
    box.content_margin_bottom=9
    tag.add_theme_stylebox_override("normal",box)
    root.add_child(tag)
    var r=lab.rounds
    var args := OS.get_cmdline_user_args()
    for running in [false,true]:
        if ("--walk" if running else "--run") in args: continue
        var label := "Run" if running else "Walk"
        var pace: float=r.RUN_SPEED if running else r.WALK_SPEED
        var folder := ProjectSettings.globalize_path("res://../studies/.frames/"+label+"/")
        DirAccess.make_dir_recursive_absolute(folder)
        tag.add_theme_color_override("font_color",Color("ffd269") if running else Color("fff0cb"))
        var index := 0
        for shot in 3:
            var count: int=[120,168,216][shot]
            tag.text=label.to_upper()+"    /    "+["ALLEY","FRESH FISH","FRESH FISH    0.4×"][shot]
            r.choose(0 if shot==0 else 3,pace)
            var release := 1.29
            var press := release-(.33 if running else .46)
            if shot==0:
                # Up to the press he follows a line, in step with the other half.
                var stride: float=r.TROT_STRIDE if running else r.WALK_STRIDE
                r.fast=1. if running else .0
                r.cadence=pace/stride
                r.course=func(step: float) -> Vector3:
                    return Vector3(-.536-pace*press+step*stride,2.79,PI*.5)
            for i in range(-5,count):
                var t := maxf(i,0.)/48.
                if shot==2: t=1.027+.4*t
                if shot==0 and not r.manual and t>=press:
                    r.sample(press,0.)
                    r._take_over()
                    if not r.leap():
                        quit(1)
                        return
                r.time=t
                lab.phase=t
                lab._process(0.)
                if shot==0:
                    lab.focus=Vector3(r.place.x,1.239+.46*r.rise,r.place.y)
                    lab.pitch=13.
                    lab.pan=12.
                    lab.width=6.33
                    lab._compose()
                await RenderingServer.frame_post_draw
                if i>=0:
                    if root.get_texture().get_image().save_jpg(folder+"frame_%04d.jpg"%index,.985)!=OK:
                        quit(1)
                        return
                    index+=1
            print(label," cut ",index)
    quit()
