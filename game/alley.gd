@tool
extends Node3D
## Look development rig. The Blender scene is a single instanced GLB. All lighting,
## broadcast treatment, acting and camera moves are live.
const PAINT = preload("res://shaders/pigment.gdshader")
const INK = preload("res://shaders/ink.gdshader")
const TAPE = preload("res://shaders/broadcast.gdshader")
const PAPER = preload("res://models/Paper.png")
const CONTACTS = preload("res://models/Footprints.png")
const Look = preload("res://look.gd")
const CatActor = preload("res://cat_actor.gd")
const CatIdle = preload("res://cat_idle.gd")
@export var presets: Array[Look] = [
    preload("res://looks/saturday.tres"),
    preload("res://looks/gouache.tres"),
    preload("res://looks/blue_hour.tres")
]
const TITLES = ["Alley", "Bird's-eye", "Charlie", "Ralph", "Box", "Portrait"]
const STILLS = ["Saturday","Gouache","Blue-Hour"]
const FIELDS = ["ink","brush","steps","shade","evening","tape","wash"]

@onready var camera: Camera3D = $Camera
@onready var block: Node3D = $Block
@onready var sun: DirectionalLight3D = $Sun
@onready var can: Node3D = block.find_child("TrashCan", true, false)
@onready var lid: Node3D = block.find_child("Lid", true, false)
@onready var ralph: Node3D = block.find_child("Ralph", true, false)
@onready var prize: Node3D = block.find_child("Jackpot", true, false)
@onready var clubhouse: Node3D = block.find_child("Clubhouse",true,false)
var charlie: CatActor
var idle: CatIdle
var resting := false
var paints: Dictionary = {}
var nib := ShaderMaterial.new()
var broadcast := ShaderMaterial.new()
var looks: Array[Look] = []
var active := 0
var shot := 0
var phase := 0.
var reduced := false
var frozen := false
var capture := false
var base := {}
var canvas: SubViewport
var output: TextureRect
var memories: Array[SubViewport] = []
var frame := 0
var monitor: Control
var gag := -1.
var puffs: Node2D
var rounds
var touring := false
var groom := -1.
var focus := Vector3(0,1,0)
var pitch := 34.
var pan := -22.5
var width := 12.6
var zoom := 1.
var cam_move: Tween

func _ready() -> void:
    var recording := "--reel" in OS.get_cmdline_user_args()
    capture = recording or "--study" in OS.get_cmdline_user_args()
    for preset in presets:
        looks.append(preset.duplicate())
    charlie=CatActor.new(block)
    idle=CatIdle.new(charlie)
    if Engine.is_editor_hint():
        set_process(false)
        set_process_unhandled_input(false)
        _dress_block()
        _apply_look(0)
        idle.seat(0.,-1.,-1.,can.position,ralph.global_position,camera.global_position)
        return
    touring="--rounds" in OS.get_cmdline_user_args() or "--tour" in OS.get_cmdline_user_args()
    capture=capture or touring
    rounds=preload("res://rounds.gd").new(self)
    canvas = SubViewport.new()
    output = TextureRect.new()
    if not recording and not "--tour" in OS.get_cmdline_user_args(): monitor = preload("res://monitor.gd").new()
    puffs = preload("res://puffs.gd").new()
    for prop in [can,lid,ralph,prize]:
        base[prop] = prop.transform
    if not capture and not "--check" in OS.get_cmdline_user_args(): _load_dials()
    _make_monitor()
    _dress_block()
    get_viewport().size_changed.connect(_resize)
    _resize()
    _set_shot(5 if "--portrait" in OS.get_cmdline_user_args() else 0, true)
    _apply_look(0)
    if touring:
        _capture_rounds()
    elif recording:
        _record()
    elif capture:
        _study()
    else:
        add_child(monitor)
        if not "--check" in OS.get_cmdline_user_args() and not "--portrait" in OS.get_cmdline_user_args():
            rounds.choose(0)

# Each frame reads one small previous-frame buffer and writes the other.
# No CPU readback. Reduced mode bypasses both history buffers and the shader.
func _make_monitor() -> void:
    canvas.msaa_3d = Viewport.MSAA_4X
    canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    add_child(canvas)
    for child in [camera,block,sun]: child.reparent(canvas)
    camera.current = true
    canvas.add_child(puffs)
    for i in 2:
        var memory := SubViewport.new()
        memory.disable_3d = true
        memory.render_target_update_mode = SubViewport.UPDATE_DISABLED
        add_child(memory)
        var copy := TextureRect.new()
        copy.texture = canvas.get_texture()
        copy.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        memory.add_child(copy)
        copy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        memories.append(memory)
    broadcast.shader = TAPE
    output.texture = canvas.get_texture()
    output.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    output.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(output)
    output.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _resize() -> void:
    var s := Vector2(get_viewport().get_texture().get_size())
    s *= minf(1.,1920. / maxf(s.x,s.y))
    canvas.size = Vector2i(s).max(Vector2i(4,4))
    for m in memories: m.size = canvas.size / 2
    frame = 0
    _compose()

func _dress_block() -> void:
    nib.shader = INK
    paints.merge(charlie.dress(nib))
    for node: MeshInstance3D in block.find_children("*","MeshInstance3D",true,false):
        if charlie.root.is_ancestor_of(node): continue
        var family := "alley"
        if node.name.begins_with("Bandit"): family = "detail" if node.name=="BanditFace" else "actor"
        if node.name in ["Sardine","SmallFry0","SmallFry1","WingL","WingR","Thorax","CreamDrops","MilkRing"]: family = "detail"
        if node.name in ["PassThrough","Stoop"]: family = "lit_glass"
        if node.name=="FishCase": family = "deck"
        if node.name in ["PackingCase","BoxFlap"]: family = "carton"
        if node.name in ["Canopy","Hedges"]: family = "leaves"
        if node.name in ["Pavement","Runoff","CityWorks","Grate","SummerChalk"]: family = "pavement"
        if not paints.has(family):
            var mat := ShaderMaterial.new()
            mat.shader = PAINT
            mat.set_shader_parameter("paper",PAPER)
            mat.set_shader_parameter("contacts",CONTACTS)
            if family != "alley": mat.set_shader_parameter(family,true)
            if family == "detail": mat.set_shader_parameter("actor",true)
            if family == "actor": mat.next_pass = nib
            paints[family] = mat
        node.material_override = paints[family]

func _apply_look(index: int) -> void:
    active = posmod(index, looks.size())
    var look := looks[active]
    var dawn := maxf(0.,-look.evening)
    for p: ShaderMaterial in paints.values():
        p.set_shader_parameter("dawn",dawn)
        p.set_shader_parameter("evening",maxf(look.evening,0.))
        for field in ["brush","steps","shade","wash"]:
            p.set_shader_parameter(field,look.get(field))
    nib.set_shader_parameter("weight",look.ink)
    var daylight := Vector3(.83,-1.16,-.62).lerp(Vector3(-.48,-1.4,-.74),look.wash)
    daylight = daylight.lerp(Vector3(-1.22,-.845,-.497),dawn)
    sun.look_at(sun.global_position+daylight.lerp(Vector3(-.87,-.86,.72),maxf(0.,look.evening)))
    if Engine.is_editor_hint(): return
    broadcast.set_shader_parameter("tape",look.tape)
    broadcast.set_shader_parameter("contour",look.ink)
    output.material = null if reduced or look.tape <= .001 else broadcast
    canvas.msaa_3d = Viewport.MSAA_2X if reduced else Viewport.MSAA_4X
    frame = 0

func _compose() -> void:
    var aspect := float(canvas.size.x)/canvas.size.y
    camera.size = width * zoom / clampf(aspect,1.12,1.93)
    var dir := Vector3(0,0,1).rotated(Vector3.RIGHT,-deg_to_rad(pitch)).rotated(Vector3.UP,deg_to_rad(pan))
    var target := focus
    if shot==2 and resting: target += Vector3(-.19,-.341,.237)
    if shot==5 and resting: target += Vector3(.069,-.284,.381)
    camera.position = target + dir*22.
    camera.look_at(target)

func _set_shot(index: int, snap := false) -> void:
    if rounds.mode>=0: rounds.choose(-1)
    shot = posmod(index,TITLES.size())
    if shot==4:
        groom = -1.
        gag = -1.
        resting = false
    var shots := [
        [Vector3(0,1.058,0),34.,-22.5,12.6],
        [Vector3(.0,.87,-.29),47.,-30.,15.32],
        [Vector3(.055,1.11,.511),22.,-15.,5.65],
        [Vector3(4.52,1.32,-1.17),18.,-22.,5.8],
        [Vector3(-3.753,.769,-.229),17.,-15.,4.029],
        [Vector3(-.55,.938,.716),18.,-17.,4.943]
    ]
    if cam_move: cam_move.kill()
    var props := ["focus","pitch","pan","width","zoom"]
    var values: Array = shots[shot]+[1.]
    if snap:
        for i in props.size(): set(props[i],values[i])
        _compose()
    else:
        cam_move = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
        for i in props.size(): cam_move.tween_property(self,props[i],values[i],.69)

func _process(delta: float) -> void:
    if Engine.is_editor_hint(): return
    _compose()
    if not frozen and not capture:
        phase += minf(delta,.05)
        if groom >= 0.:
            groom += minf(delta,.05)
            if groom > CatIdle.WASH: groom = -1.
        if gag >= 0.:
            gag += minf(delta,.05)
            if gag > CatIdle.SWAT: gag = -1.
    _props()
    if rounds.mode<0: _rest()
    else:
        var dt := .0 if frozen or capture else minf(delta,.05)
        rounds.sample(rounds.time+dt,dt)
    puffs.walking_to=rounds.mode==0 and rounds.seeking
    puffs.target=rounds.goal
    puffs.mode=rounds.mode
    puffs.story_time=rounds.time
    puffs.leaping=rounds.leap_active or rounds.mode in [2,3]
    puffs.takeoff=rounds.release_point
    puffs.landing=rounds.contact_point
    puffs.leap_age=rounds.leap_age
    puffs.flight=rounds.flight
    puffs.energy=rounds.energy
    puffs.pose(camera,phase,gag-CatIdle.WINDUP+.52,maxf(0.,looks[active].evening))
    for p: ShaderMaterial in paints.values():
        p.set_shader_parameter("phase",phase)
    broadcast.set_shader_parameter("phase",phase)
    var prev := frame%2
    var on := output.material != null
    broadcast.set_shader_parameter("history",memories[prev].get_texture())
    broadcast.set_shader_parameter("has_history",frame>1)
    memories[prev].render_target_update_mode = SubViewport.UPDATE_DISABLED
    memories[1-prev].render_target_update_mode = SubViewport.UPDATE_ONCE if on else SubViewport.UPDATE_DISABLED
    frame += 1

func _save(name_: String) -> void:
    for i in 5: await RenderingServer.frame_post_draw
    var img := get_viewport().get_texture().get_image()
    var path := ProjectSettings.globalize_path("res://../studies/"+name_+".png")
    print("Snapshot ",name_," ",img.get_size()," ",img.save_png(path))

func _study() -> void:
    if "--motion" in OS.get_cmdline_user_args():
        _set_shot(2,true)
        for test in [["Glance",2.5,-1.],["Blink",5.25,-1.],["Lick",CatIdle.WASH_AT+1.24,-1.],["Rub",CatIdle.WASH_AT+2.95,-1.],["Ready",.1,.40],["Tap",.1,CatIdle.WINDUP+.05],["Return",.6,CatIdle.WINDUP+.62],["Proud",.1,CatIdle.WINDUP+2.2]]:
            phase = test[1]
            gag = test[2]
            await _save(test[0])
        monitor.free()
        get_tree().quit()
        return
    _set_shot(5,true)
    await _save("Charlie")
    for i in [-1.,1.]:
        looks[0].evening = i
        _apply_look(0)
        await _save("Dawn" if i<0 else "Dusk")
    looks[0].evening = 0.
    _set_shot(0,true)
    for i in 3:
        _apply_look(i)
        await _save(STILLS[i])
    _apply_look(0)
    for i in range(1,4):
        _set_shot(i,true)
        await _save("Shot"+str(i))
    _set_shot(4,true)
    await _save("Cats-Only")
    _set_shot(2,true)
    resting = true
    phase = 5.6
    await _save("Sunbath")
    phase = 2.2
    await _save("Stretch")
    resting = false
    phase = 0.
    _set_shot(0,true)
    gag = CatIdle.WINDUP+.62
    await _save("Raid")
    gag = -1.
    add_child(monitor)
    monitor.panel = true
    await _save("Tuning")
    get_tree().quit()

func wash_paw() -> void:
    if rounds.mode>=0: _set_shot(5,true)
    if shot in [3,4]: _set_shot(0)
    frozen=false
    gag=-1.
    resting=false
    groom=0.

## Charlie while he is not on his rounds.
func _rest() -> void:
    var floor_mat: ShaderMaterial = paints["pavement"]
    var from := camera.global_position
    if shot==4:
        idle.box(phase,clubhouse.global_transform,from)
        charlie.shade(floor_mat,Vector2(-50,-50),Vector2.RIGHT,Vector2.ONE,0.,charlie.contacts(-9.))
    elif resting:
        idle.nap(phase,from)
        var a := charlie.at("Pelvis",charlie.rig.joint.Pelvis)
        var b := charlie.at("Chest",charlie.rig.joint.Chest)
        var line := Vector2(b.x-a.x,b.z-a.z)
        charlie.shade(floor_mat,Vector2(a.x+b.x,a.z+b.z)*.5+Vector2(0,.10),line.normalized(),Vector2(.98,.46),1.,charlie.contacts())
    else:
        idle.seat(phase,groom,gag,base[can].origin,ralph.global_position,from)
        var hips := charlie.at("Pelvis",charlie.rig.joint.Pelvis)
        charlie.shade(floor_mat,Vector2(hips.x+.06,hips.z+.16),Vector2(0,1),Vector2(.52,.46),.95,charlie.contacts())

func moon() -> Vector3:
    return charlie.at("Charm",charlie.rig.joint.Charm+Vector3.DOWN*.15)

## Ralph, and what becomes of the trash can.
func _props() -> void:
    for prop in base: prop.transform = base[prop]
    ralph.position.y += .018*sin(phase*3.)
    ralph.rotation.z += .065*sin(phase*1.66)
    paints["pavement"].set_shader_parameter("vignette",maxi(0,rounds.mode))
    # The can has its own clock. It starts when the paw arrives.
    var t := gag-CatIdle.WINDUP
    prize.visible = gag>=0. and t>.13 and t<3.10
    if gag>=0. and t>0.:
        var recovery := smoothstep(CatIdle.SWAT-CatIdle.WINDUP-.70,CatIdle.SWAT-CatIdle.WINDUP-.12,t)
        var roll := clampf(t/.34,0.,1.)
        var after := maxf(0.,t-.341)
        var bounce := absf(sin(after*16.8))*exp(-after*5.2)
        var tip := (roll*roll-.162*bounce)*(1.-recovery)
        can.rotation.z -= tip*PI*.5
        can.position.x += .51*tip+.126*bounce*(1.-recovery)
        can.position.y += .442*sin(tip*PI*.5)+.164*bounce*(1.-recovery)
        var throw_lid := clampf((t-.027)/.725,0.,1.)*(1.-recovery)
        if throw_lid>0.:
            var from: Vector3 = base[can].origin + Vector3.UP*1.19
            var to := Vector3(3.386,.073,1.056)
            lid.global_position = from.lerp(to,throw_lid) + Vector3.UP*(4.*throw_lid*(1.-throw_lid)*.832)
            lid.global_basis = Basis(Vector3.BACK,-TAU*throw_lid)*base[can].basis
        var toss := clampf((t-.113)/.669,0.,1.)
        prize.position = Vector3(1.673,1.2,.194).lerp(Vector3(.746,.016,.99),toss)
        prize.position.y += 4.*toss*(1.-toss)*.842
        prize.rotation = Vector3((1.-toss)*PI*.52,.62+TAU*toss,0.)
        prize.scale = Vector3.ONE*1.415*maxf(.01,1.-smoothstep(2.43,3.02,t))
        ralph.position.y += .144*(smoothstep(.09,.25,t)-smoothstep(.33,.90,t))
        ralph.rotation.z -= .174*(smoothstep(.28,.606,t)-smoothstep(1.02,2.16,t))
    paints["pavement"].set_shader_parameter("tin",Vector2(can.position.x,can.position.z))

func toggle_rest() -> void:
    if rounds.mode>=0: _set_shot(2,true)
    if shot in [3,4]: _set_shot(0)
    gag = -1.
    groom = -1.
    resting = not resting
    frozen = false

func mischief() -> void:
    if rounds.mode>=0: _set_shot(0,true)
    frozen = false
    if shot in [3,4]: _set_shot(0)
    resting = false
    groom = -1.
    if shot==5: _set_shot(2)
    if gag<0.: gag=0.

func toggle_reduced() -> void:
    reduced = not reduced
    _apply_look(active)
    store_dials()

func reset_look() -> void:
    looks[active] = presets[active].duplicate()
    _apply_look(active)
    store_dials()

const DIALS = "user://picture.cfg"
func store_dials() -> void:
    if capture or "--check" in OS.get_cmdline_user_args(): return
    var cfg := ConfigFile.new()
    for look in looks:
        for f in FIELDS:
            var temp: bool = f=="evening" and look==looks[0] and rounds.mode>0
            cfg.set_value(look.title,f,rounds.preset_time if temp else look.get(f))
    cfg.set_value("Preferences","reduced",reduced)
    if cfg.save(DIALS)!=OK: push_warning("Unable to save picture settings.")

func _load_dials() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(DIALS)!=OK: return
    for look in looks:
        for f in FIELDS:
            look.set(f,clampf(cfg.get_value(look.title,f,look.get(f)),-1. if f=="evening" else 0.,2. if f in ["ink","brush"] else 1.))
    reduced = cfg.get_value("Preferences","reduced",false)

func _unhandled_input(event: InputEvent) -> void:
    if Engine.is_editor_hint() or capture: return
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_1,KEY_2,KEY_3: _apply_look(event.keycode-KEY_1)
            KEY_LEFT: _apply_look(active-1)
            KEY_RIGHT: _apply_look(active+1)
            KEY_C: change_angle()
            KEY_4,KEY_5,KEY_6: rounds.choose(event.keycode-KEY_4)
            KEY_7: rounds.choose(3,rounds.RUN_SPEED if event.shift_pressed else (rounds.WALK_SPEED if rounds.mode==3 else -1.))
            KEY_J: rounds.leap()
            KEY_W,KEY_A,KEY_D:
                if rounds.mode!=0: rounds.choose(0)
                frozen=false
            KEY_V: _set_shot(0 if shot==5 else 5)
            KEY_SPACE: mischief()
            KEY_R: reset_look()
            KEY_G: wash_paw()
            KEY_S:
                if rounds.mode!=0: toggle_rest()
                else: frozen=false
            KEY_B: _set_shot(0 if shot==4 else 4)
            KEY_P: frozen = not frozen
            KEY_T:
                monitor.clean = false
                monitor.panel = not monitor.panel
            KEY_H,KEY_TAB: monitor.clean = not monitor.clean
            KEY_F: toggle_reduced()
            KEY_ESCAPE:
                if monitor.clean or monitor.panel:
                    monitor.panel=false
                    monitor.clean=false
                else: get_tree().quit()
        monitor.queue_redraw()
    if event is InputEventMouseButton and event.pressed:
        if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
            var dir := -1. if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.
            zoom=clampf(zoom+.058*dir,.69,1.09)
        elif event.button_index==MOUSE_BUTTON_LEFT:
            var pt: Vector2 = event.position/get_viewport().get_visible_rect().size*Vector2(canvas.size)
            var unit := float(canvas.size.y)/camera.size
            if rounds.mode>=0:
                if monitor.panel: monitor.panel=false
                elif monitor.clean: monitor.clean=false
                elif rounds.mode==0:
                    var hit = Plane(Vector3.UP,0.).intersects_ray(camera.project_ray_origin(pt),camera.project_ray_normal(pt))
                    if hit!=null: rounds.direct(Vector2(hit.x,hit.z))
                else: rounds.choose(rounds.mode)
            elif pt.distance_to(camera.unproject_position(clubhouse.position+Vector3.UP*.743+Vector3.BACK*.65))<1.044*unit:
                _set_shot(0 if shot==4 else 4)
            elif pt.distance_to(camera.unproject_position(can.position+Vector3.UP*.68))<.85*unit:
                mischief()
            elif shot!=4 and not resting and pt.distance_to(camera.unproject_position(moon()))<.282*unit:
                wash_paw()
            elif pt.distance_to(camera.unproject_position(charlie.at("Chest",charlie.rig.joint.Chest)))<1.05*unit:
                toggle_rest()
            elif pt.distance_to(camera.unproject_position(ralph.global_position))<.81*unit:
                _set_shot(0 if shot==3 else 3)
            elif monitor.panel: monitor.panel = false
            else: monitor.clean = not monitor.clean
            monitor.queue_redraw()

func change_angle() -> void:
    if rounds.mode<0: _set_shot(shot+1)
    else:
        rounds.angle=(rounds.angle+1)%3
        rounds.camera_side=1. if sin(rounds.heading)>=0. else -1.
        zoom=1.
        frame=0

func _capture_rounds() -> void:
    if "--tour" in OS.get_cmdline_user_args():
        await _record_rounds()
    else:
        for row in [["Stride",0,.82,0.],["Stoop",1,1.70,-.846],["Milk",1,3.293,-.846],["Cream",1,5.02,-.846],["LipLick",1,5.38,-.846],["Wiggle",2,2.70,0.],["Spring",2,rounds.POUNCE+.20,0.],["Butterfly",2,5.95,0.],["Leap",3,rounds.TAKEOFF+.20,.744],["Snatch",3,4.10,.744],["Fish",3,5.34,.744]]:
            rounds.choose(row[1])
            phase=row[2]
            rounds.time=phase
            looks[0].evening=row[3]
            _apply_look(0)
            await _save(row[0])
        rounds.choose(0)
        rounds.time=.82
        phase=.82
        looks[0].evening=0.
        _apply_look(0)
        add_child(monitor)
        await _save("Rounds")
    get_tree().quit()

func _record_rounds() -> void:
    var folder := ProjectSettings.globalize_path("res://../studies/.frames/Rounds/")
    DirAccess.make_dir_recursive_absolute(folder)
    var index := 0
    for cut in [[0,0.,94],[1,-.846,157],[2,0.,176],[3,.744,168]]:
        rounds.choose(cut[0])
        looks[0].evening = cut[1]
        _apply_look(0)
        for i in range(-5,cut[2]):
            phase=maxf(0.,i)/24.
            rounds.time=phase
            await RenderingServer.frame_post_draw
            if i>=0:
                var img := get_viewport().get_texture().get_image()
                if img.save_jpg(folder+"frame_%04d.jpg"%index,.982)!=OK:
                    push_error("Could not write frames")
                    get_tree().quit(1)
                    return
                index+=1
        print("Cut ",index)

# Capture clean camera cuts at 24 fps without a desktop recorder or an audio track.
func _record() -> void:
    var folder := ProjectSettings.globalize_path("res://../studies/.frames/Charlie/")
    DirAccess.make_dir_recursive_absolute(folder)
    var index := 0
    # camera, light, length, initial idle phase, start zoom, end zoom, can gag
    var sequence := [
        [5,-.97,81,.94,1.02,.97,false],
        [5,0.,78,7.60,1.,.933,false],
        [0,0.,74,.15,.802,.872,true],
        [4,.11,54,.90,1.055,.964,false],
        [2,.21,114,1.10,1.036,.982,false],
        [5,.98,68,3.95,1.,1.045,false],
        [0,1.,49,.3,.915,1.015,false]
    ]
    for cut in sequence:
        _set_shot(cut[0],true)
        looks[0].evening = cut[1]
        _apply_look(0)
        resting = cut[0]==2
        for i in range(-4,cut[2]):
            var tick := maxi(0,i)
            phase = cut[3]+tick/24.
            zoom = lerpf(cut[4],cut[5],smoothstep(0.,cut[2]-1.,tick))
            gag = tick/24. if cut[6] else -1.
            await RenderingServer.frame_post_draw
            if i>=0:
                var img := get_viewport().get_texture().get_image()
                if img.save_jpg(folder+"frame_%04d.jpg"%index,.982)!=OK:
                    push_error("Could not write frames")
                    get_tree().quit(1)
                    return
                index+=1
        print("Cut complete ",index)
    get_tree().quit()
