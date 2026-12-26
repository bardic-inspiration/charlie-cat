extends SceneTree
## Strips of any scene in the alley, for looking at timing on one page.
## --only=milk,wash  --close uses the near camera  --out=folder
## --from= --to= --frames= narrow a strip down.
## `bound` is a jump from a run and `about` sends him back the way he came. Both
## are steered, so those strips are played through from the start.
const SCENES = {
    "walk":[0,0.,3.0], "milk":[1,0.,7.0], "hunt":[2,0.,7.4], "fish":[3,0.,7.2], "fishrun":[3,0.,7.2],
    "bound":[0,.0,1.5], "about":[0,.0,2.2],
    "seat":["seat",.6,6.6], "wash":["wash",.1,4.3], "swat":["swat",.0,4.4], "box":["box",.5,8.6], "nap":["nap",.2,10.2],
}
var lab

func _initialize() -> void: run.call_deferred()

func option(key: String, fallback: String) -> String:
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--"+key+"="): return a.get_slice("=",1)
    return fallback

## Under player control the past matters. Start him moving, then keep his clock.
var clock := 0.
func steer(what: String) -> void:
    var r=lab.rounds
    clock=0.
    r.stand_at(Vector2(-2.1,2.75),PI*.5)
    if what=="bound":
        r.speed=r.RUN_SPEED
        r.fast=1.
        r.weight=1.
        r.sample(0.,0.)
        r.leap()
    else:
        r.direct(Vector2(.6,2.75))
        for k in 60: r.sample(k/120.,1./120.)
        clock=.5
        r.direct(Vector2(-3.4,2.9))

func play(t: float) -> void:
    var from := .5 if lab.rounds.jump==null or not lab.rounds.leap_active else 0.
    while clock<t+from:
        clock+=1./120.
        lab.rounds.sample(clock,1./120.)
    lab.rounds.time=clock

func run() -> void:
    lab=load("res://alley.tscn").instantiate()
    root.add_child(lab)
    lab.set_process(false)
    lab.capture=true
    lab.monitor.clean=true
    lab.monitor.queue_redraw()
    var folder := option("out",ProjectSettings.globalize_path("res://../studies/sheets"))
    DirAccess.make_dir_recursive_absolute(folder)
    var close := "--close" in OS.get_cmdline_user_args()
    for name_ in option("only","walk,milk,hunt,fish,seat,wash,swat,box,nap").split(","):
        var row: Array=SCENES[name_]
        var from := float(option("from",str(row[1])))
        var to := float(option("to",str(row[2])))
        var count := int(option("frames","12"))
        var story: bool=row[0] is int
        if story:
            lab.rounds.choose(row[0],lab.rounds.RUN_SPEED if name_=="fishrun" else -1.)
            if close: lab.rounds.angle=2
            if name_ in ["bound","about"]: steer(name_)
        else:
            lab._set_shot({"box":4,"nap":2}.get(row[0],5),true)
            lab.resting=row[0]=="nap"
        lab._apply_look(0)
        var cells: Array[Image]=[]
        for i in range(-3,count):
            var t := lerpf(from,to,maxf(i,0.)/maxf(count-1.,1.))
            lab.phase=t
            lab.groom=t if name_=="wash" else -1.
            lab.gag=t if name_=="swat" else -1.
            if name_ in ["bound","about"]: play(t)
            elif story: lab.rounds.time=t
            lab._process(0.)
            await RenderingServer.frame_post_draw
            if i>=0: cells.append(root.get_texture().get_image())
        var size := cells[0].get_size()
        var cols := 4 if count>6 else count
        var sheet := Image.create(size.x*cols,size.y*ceili(count/float(cols)),false,cells[0].get_format())
        for i in cells.size(): sheet.blit_rect(cells[i],Rect2i(Vector2i.ZERO,size),Vector2i(i%cols*size.x,i/cols*size.y))
        print(name_," ",sheet.save_png(folder+"/"+name_+".png"))
    quit()
