extends SceneTree
## Contact sheets of Charlie alone, through the game's own paint and ink.
##   godot --path game --script res://model_sheet.gd -- --out=<folder> --only=turn,flex
## Orthographic at a fixed scale with a floor line, for judging form, silhouette
## and spacing without the alley helping.
const Actor = preload("res://cat_actor.gd")
const Pose = preload("res://cat_pose.gd")
const Poses = preload("res://cat_poses.gd")
const Gait = preload("res://cat_gait.gd")
const Leap = preload("res://cat_leap.gd")
var cell := Vector2i(640,520)
var stage: SubViewport
var camera: Camera3D
var sun: DirectionalLight3D
var charlie
var paints := {}
var folder := ""
var floor_line: MeshInstance3D

func _initialize() -> void:
    run.call_deferred()

func _arg(key: String, fallback: String) -> String:
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--"+key+"="): return a.get_slice("=",1)
    return fallback

func run() -> void:
    folder=_arg("out",ProjectSettings.globalize_path("res://../studies/sheets"))
    var only := _arg("only","").split(",",false)
    DirAccess.make_dir_recursive_absolute(folder)
    stage=SubViewport.new()
    stage.size=cell
    stage.msaa_3d=Viewport.MSAA_8X
    stage.own_world_3d=true
    stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    root.add_child(stage)
    var air := WorldEnvironment.new()
    air.environment=Environment.new()
    air.environment.background_mode=Environment.BG_COLOR
    air.environment.background_color=Color("d8cdb6")
    stage.add_child(air)
    sun=DirectionalLight3D.new()
    stage.add_child(sun)
    sun.shadow_enabled=true
    camera=Camera3D.new()
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    stage.add_child(camera)
    floor_line=MeshInstance3D.new()
    var slab := BoxMesh.new()
    slab.size=Vector3(40.,.012,.012)
    floor_line.mesh=slab
    var ink := StandardMaterial3D.new()
    ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    ink.albedo_color=Color("a08f77")
    floor_line.material_override=ink
    stage.add_child(floor_line)
    charlie=Actor.new(stage)
    paints=charlie.dress()
    for sheet in _sheets():
        if only.is_empty() or sheet in only: await call("_"+sheet)
    quit()

func _sheets() -> Array:
    return ["turn","flex","poses","walk","trot","hop","bound"]

func view(pan: float, pitch: float, width: float, at: Vector3) -> void:
    var dir := Vector3(0,0,1).rotated(Vector3.RIGHT,-deg_to_rad(pitch)).rotated(Vector3.UP,deg_to_rad(pan))
    camera.size=width/float(cell.x)*cell.y
    camera.position=at+dir*20.
    camera.look_at(at,Vector3.UP if absf(pitch)<88. else Vector3.FORWARD)
    # The alley's key light, kept over the camera's left shoulder.
    sun.look_at_from_position(Vector3(-.83,1.16,.62).rotated(Vector3.UP,deg_to_rad(pan)),Vector3.ZERO)
    floor_line.visible=absf(pitch)<12.
    floor_line.rotation.y=deg_to_rad(pan)
    floor_line.position=Vector3(0,-.012,0)-dir*Vector3(1,0,1)*(0. if pitch==0. else 6.)-Vector3.UP*tan(deg_to_rad(pitch))*6.

func shoot() -> Image:
    for i in 2: await RenderingServer.frame_post_draw
    return stage.get_texture().get_image()

func tile(name_: String, cells: Array[Image], columns: int) -> void:
    var rows := ceili(cells.size()/float(columns))
    var sheet := Image.create(cell.x*columns,cell.y*rows,false,Image.FORMAT_RGB8)
    for i in cells.size():
        cells[i].convert(Image.FORMAT_RGB8)
        sheet.blit_rect(cells[i],Rect2i(Vector2i.ZERO,cell),Vector2i(i%columns,floori(i/float(columns)))*cell)
    print(name_," ",sheet.save_png(folder.path_join(name_+".png")))

## Standing pose from six sides.
func _turn() -> void:
    charlie.pose=Pose.new()
    charlie.apply()
    var cells: Array[Image]=[]
    for v in [[90.,3.,3.9,Vector3(0,1.1,-.35)],[0.,3.,2.9,Vector3(0,1.1,0)],[180.,3.,2.9,Vector3(0,1.1,0)],
            [90.,89.,3.9,Vector3(0,1.,-.35)],[38.,16.,3.1,Vector3(0,1.02,.0)],[145.,24.,3.3,Vector3(0,1.,-.2)],
            [0.,2.,1.45,Vector3(0,1.5,1.)],[42.,8.,1.45,Vector3(.05,1.5,1.)],[90.,2.,1.45,Vector3(0,1.48,1.)]]:
        view(v[0],v[1],v[2],v[3])
        cells.append(await shoot())
    tile("turn",cells,3)

## Stress poses for the skin weights and the solver, not acting.
func _flex() -> void:
    var cells: Array[Image]=[]
    var tests: Array = []
    var p = Pose.new()                              # crouch
    p.hips=Vector3(0,-.46,.02); p.chest=Vector3(0,-.40,-.02); p.head=Vector3(0,.10,.06); p.tail_lift=Vector4(-.35,-.1,.0,.2)
    tests.append(p)
    p=Pose.new()                                    # gather
    p.hips=Vector3(0,-.42,.26); p.hips_turn.x=.42; p.chest=Vector3(0,-.16,-.10); p.chest_turn.x=-.16; p.head=Vector3(0,.0,.05)
    p.paw[2].z=.18; p.paw[3].z=.18
    tests.append(p)
    p=Pose.new()                                    # full extension
    p.hips=Vector3(0,.10,-.06); p.chest=Vector3(0,.22,.10); p.hips_turn.x=.15; p.chest_turn.x=.10
    p.paw.assign([Vector3(0,.55,.62),Vector3(0,.62,.72),Vector3(0,.18,-.62),Vector3(0,.12,-.56)])
    p.heel=PackedFloat32Array([-.6,-.6,.9,.9]); p.toe=PackedFloat32Array([-.5,-.5,1.3,1.3])
    p.tail_lift=Vector4(.1,.1,.2,.3)
    tests.append(p)
    p=Pose.new()                                    # wrist and hock folded in swing
    p.paw[0]=Vector3(0,.20,-.05); p.heel[0]=1.6; p.toe[0]=1.9
    p.paw[3]=Vector3(0,.18,.10); p.heel[3]=.3; p.toe[3]=.9
    tests.append(p)
    for q in tests:
        charlie.pose=q
        charlie.apply()
        print("overreach ",snappedf(charlie.rig.overreach,.001)," bow ",snappedf(charlie.rig.bow,.001))
        view(90.,4.,3.9,Vector3(0,1.05,-.2))
        cells.append(await shoot())
        view(40.,14.,3.5,Vector3(0,1.,0))
        cells.append(await shoot())
    tile("flex",cells,4)

## The pose library, each from his left side and from the front quarter.
func _poses() -> void:
    var cells: Array[Image]=[]
    for n in ["stand","stalk","coil","feed","sit","loaf"]:
        charlie.pose=Poses.new().call(n)
        charlie.apply()
        print(n," overreach ",snappedf(charlie.rig.overreach,.001)," bow ",snappedf(charlie.rig.bow,.001))
        view(90.,4.,3.9,Vector3(0,1.05,-.2))
        cells.append(await shoot())
        view(38.,16.,3.4,Vector3(0,.95,0))
        cells.append(await shoot())
    tile("poses",cells,4)

func _walk() -> void: await _cycle("walk",0.)
func _trot() -> void: await _cycle("trot",1.)

## One stride on the spot in twelve frames, from the side and the front.
func _cycle(name_: String, fast: float) -> void:
    var cells: Array[Image]=[]
    for row in 2:
        for k in 12:
            var steps := k/12.
            var p = Poses.stroll().mix(Poses.trot(),fast)
            Gait.body(p,steps,1.,fast,0.)
            for i in 4:
                var ph := Gait.phase(steps,i,fast)
                var d := Gait.duty(fast,i)
                var s := clampf((ph-d)/(1.-d),0.,1.)
                p.paw[i].z+=(d*.5-ph+smoothstep(0.,1.,s))*Gait.stride(fast)
                p.paw[i].x-=(1. if i%2 else -1.)*.055
                Gait.paw(p,i,ph,fast,1.)
            charlie.pose=p
            charlie.apply()
            if row==0: view(90.,4.,3.9,Vector3(0,1.05,-.2))
            else: view(0.,6.,3.0,Vector3(0,1.1,0))
            cells.append(await shoot())
    tile(name_,cells,6)

func _hop() -> void: await _jump("hop",0.)
func _bound() -> void: await _jump("bound",1.)

## A jump past a fixed camera, twelve frames from the gather to standing.
func _jump(name_: String, e: float) -> void:
    var leap := Leap.new()
    leap.prep=lerpf(.52,.36,e)
    leap.push=lerpf(.22,.20,e)
    leap.flight=lerpf(.42,.50,e)
    leap.climb=lerpf(3.4,4.3,e)
    for i in 4: leap.entry[i]=Leap.REST[i]
    leap.setup(Vector2.ZERO,Vector2(0,lerpf(2.2,3.9,e)),0.,e)
    print(name_," pace ",snappedf(leap.pace,.01)," apex ",snappedf(leap.apex(),.01)," fall ",snappedf(leap.fall,.1))
    var cells: Array[Image]=[]
    var ages := [-leap.push-.08,-leap.push,-leap.push*.5,-.001,.12*leap.flight,.3*leap.flight,.5*leap.flight,.75*leap.flight,
        leap.flight,leap.flight+.08,leap.flight+.17,leap.flight+.32]
    for age: float in ages:
        var p := leap.trunk(age)
        leap.step(p,age)
        charlie.pose=p
        charlie.root.position=Vector3(0,leap.rise(age),leap.travel(age))
        charlie.apply()
        if charlie.rig.overreach>.001: print("  overreach ",snappedf(charlie.rig.overreach,.001)," at ",snappedf(age,.01))
        view(90.,3.,4.6,Vector3(0,1.35,leap.travel(age)-.15))
        cells.append(await shoot())
    charlie.root.position=Vector3.ZERO
    tile(name_,cells,4)
