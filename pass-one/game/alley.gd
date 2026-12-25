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
@export var presets: Array[Look] = [
    preload("res://looks/saturday.tres"),
    preload("res://looks/gouache.tres"),
    preload("res://looks/blue_hour.tres")
]
const TITLES = ["Alley", "Bird's-eye", "Charlie", "Ralph", "Box"]
const STILLS = ["Saturday","Gouache","Blue-Hour"]
const FIELDS = ["ink","brush","steps","shade","evening","tape","wash"]

@onready var camera: Camera3D = $Camera
@onready var block: Node3D = $Block
@onready var sun: DirectionalLight3D = $Sun
@onready var cat: Node3D = block.find_child("Charlie", true, false)
@onready var head: Node3D = block.find_child("CatHead", true, false)
@onready var can: Node3D = block.find_child("TrashCan", true, false)
@onready var lid: Node3D = block.find_child("Lid", true, false)
@onready var tail: Node3D = block.find_child("CatTail", true, false)
@onready var ralph: Node3D = block.find_child("Ralph", true, false)
@onready var prize: Node3D = block.find_child("Jackpot", true, false)
@onready var loaf: Node3D = block.find_child("Loaf",true,false)
@onready var nap: Node3D = block.find_child("Sunbath",true,false)
@onready var box_head: Node3D = block.find_child("BoxHead",true,false)
@onready var nap_head: Node3D = block.find_child("NapHead",true,false)
@onready var shade_paw: Node3D = block.find_child("CatShade",true,false)
@onready var stretch: Node3D = block.find_child("CatStretch",true,false)
@onready var switch_tail: Node3D = block.find_child("CatSwitch",true,false)
@onready var closed: Node3D = block.find_child("CatBlink",true,false)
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
@onready var eyes := [block.find_child("CatEyeL",true,false), block.find_child("CatEyeR",true,false)]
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
    if Engine.is_editor_hint():
        set_process(false)
        set_process_unhandled_input(false)
        loaf.visible = false
        nap.visible = false
        _dress_block()
        _apply_look(0)
        return
    canvas = SubViewport.new()
    output = TextureRect.new()
    if not recording: monitor = preload("res://monitor.gd").new()
    puffs = preload("res://puffs.gd").new()
    for rig in [cat,head,tail,can,lid,ralph,prize,box_head,nap_head,shade_paw,stretch,switch_tail,nap]:
        base[rig] = rig.transform
    eyes = block.find_children("CatEye*","MeshInstance3D",true,false)
    if not capture and not "--check" in OS.get_cmdline_user_args(): _load_dials()
    _make_monitor()
    _dress_block()
    get_viewport().size_changed.connect(_resize)
    _resize()
    _set_shot(0, true)
    _apply_look(0)
    if recording:
        _record()
    elif capture:
        _study()
    else:
        add_child(monitor)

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
    for node: MeshInstance3D in block.find_children("*","MeshInstance3D",true,false):
        var family := "alley"
        if node.name.begins_with("Cat") or node.name.begins_with("Bandit"):
            family = "detail" if (node.name.begins_with("CatEye") or node.name.begins_with("CatBrow") or node.name=="CatBlink" or node.name.begins_with("CatFace") or node.name=="BanditFace") else "actor"
        if node.name in ["PassThrough","Stoop"]: family = "lit_glass"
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
    for p: ShaderMaterial in paints.values():
        for field in ["brush","steps","shade","evening","wash"]:
            p.set_shader_parameter(field,look.get(field))
    nib.set_shader_parameter("weight",look.ink)
    var daylight := Vector3(.83,-1.16,-.62).lerp(Vector3(-.48,-1.4,-.74),look.wash)
    sun.look_at(sun.global_position+daylight.lerp(Vector3(-.87,-.86,.72),look.evening))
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
    if shot==2 and resting: target += Vector3(-.332,-.236,.237)
    camera.position = target + dir*22.
    camera.look_at(target)

func _set_shot(index: int, snap := false) -> void:
    shot = posmod(index,TITLES.size())
    if shot==4:
        gag = -1.
        resting = false
    var shots := [
        [Vector3(0,1.058,0),34.,-22.5,12.6],
        [Vector3(.0,.87,-.29),47.,-30.,15.32],
        [Vector3(.25,.994,.5),23.,-15.,5.88],
        [Vector3(4.52,1.32,-1.17),18.,-22.,5.8],
        [Vector3(-3.753,.769,-.229),17.,-15.,4.029]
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
        if gag >= 0.:
            gag += minf(delta,.05)
            if gag > 3.84: gag = -1.
    _acting()
    puffs.pose(camera,phase,gag,looks[active].evening)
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
    phase = 1.72
    await _save("Sunbath")
    phase = 5.0
    await _save("Stretch")
    resting = false
    phase = 0.
    _set_shot(0,true)
    gag = 1.014
    await _save("Raid")
    gag = -1.
    add_child(monitor)
    monitor.panel = true
    await _save("Tuning")
    get_tree().quit()

func _acting() -> void:
    for rig in base:
        rig.transform = base[rig]
    var blink := minf(absf(fposmod(phase,5.85)-2.31),absf(fposmod(phase,5.85)-2.64))
    for eye: Node3D in eyes:
        eye.visible = true
        eye.scale.y = .04+.96*smoothstep(.015,.106,blink)
    var breath := sin(phase*2.41)
    head.position.y += .018*breath
    head.rotation.y += .105*sin(phase*.87)+.031*sin(phase*1.68)
    head.rotation.z += .048*sin(phase*1.23)
    tail.rotation.y += .22*sin(phase*1.9)
    tail.rotation.z -= .057*sin(phase*1.9)
    ralph.position.y += .018*sin(phase*3.)
    ralph.rotation.z += .065*sin(phase*1.66)
    cat.visible = not resting and shot!=4
    loaf.visible = shot==4
    nap.visible = resting and shot!=4
    if shot==4:
        box_head.rotation.z += .092*sin(phase*1.21)
        box_head.rotation.y += .116*sin(phase*.64)
        box_head.position.y += .011*breath
        for eye: Node3D in eyes:
            eye.scale.y *= .861+.074*sin(phase*1.68)
    if resting:
        var sway := sin(phase*.94)
        var cover := smoothstep(-.67,.93,sway)
        nap.rotation.x += .18*sway
        nap_head.rotation.y += .093*sin(phase*1.4)
        nap_head.rotation.z += .22*cover
        nap_head.position.y += .012*breath
        shade_paw.rotation.z += 1.268*(1.-cover)
        stretch.rotation.y -= .407*(1.-cover)
        switch_tail.rotation.y -= .17*sin(phase*1.926)
        closed.visible = cover>.74
        for eye: Node3D in eyes:
            eye.scale.y *= .865-.811*cover
            eye.visible = not closed.visible
    var t := gag
    prize.visible = t>.65 and t<3.62
    if t>=0.:
        var windup := smoothstep(0.,.259,t)-smoothstep(.295,.441,t)
        var leap := clampf((t-.314)/.546,0.,1.)
        var chase := smoothstep(.28,.547,t)-smoothstep(.572,.934,t)
        var hop := sin(PI*leap)
        var land := sin(PI*clampf((t-.848)/.204,0.,1.))
        cat.position += Vector3(-.093*windup+1.035*chase,.427*hop,-.339*chase)
        cat.scale = Vector3(1.+windup*.092+.086*land,1.-.186*windup+.106*hop-.156*land,1.)
        cat.rotation.z -= .243*chase
        head.rotation.y += .42*(smoothstep(.04,.318,t)-smoothstep(1.626,2.54,t))
        head.rotation.x += .32*(smoothstep(.977,1.428,t)-smoothstep(2.42,3.,t))
        tail.rotation.z += .26*windup-.26*hop
        var recovery := smoothstep(3.092,3.685,t)
        var roll := clampf((t-.521)/.34,0.,1.)
        var after := maxf(0.,t-.862)
        var bounce := absf(sin(after*16.8))*exp(-after*5.2)
        var tip := (roll*roll-.162*bounce)*(1.-recovery)
        can.rotation.z -= tip*PI*.5
        can.position.x += .51*tip+.126*bounce
        can.position.y += .442*sin(tip*PI*.5)+.164*bounce
        var throw_lid := clampf((t-.548)/.725,0.,1.)*(1.-recovery)
        if throw_lid>0.:
            var from: Vector3 = base[can].origin + Vector3.UP*1.19
            var to := Vector3(3.386,.073,1.056)
            lid.global_position = from.lerp(to,throw_lid) + Vector3.UP*(4.*throw_lid*(1.-throw_lid)*.832)
            lid.global_basis = Basis(Vector3.BACK,-TAU*throw_lid)*base[can].basis
        var toss := clampf((t-.634)/.669,0.,1.)
        prize.position = Vector3(1.673,1.2,.194).lerp(Vector3(.746,.016,.99),toss)
        prize.position.y += 4.*toss*(1.-toss)*.842
        prize.rotation = Vector3((1.-toss)*PI*.52,.62+TAU*toss,0.)
        prize.scale = Vector3.ONE*1.415*maxf(.01,1.-smoothstep(2.95,3.545,t))
        ralph.position.y += .144*(smoothstep(.61,.77,t)-smoothstep(.851,1.42,t))
        ralph.rotation.z -= .174*(smoothstep(.8,1.127,t)-smoothstep(1.54,2.68,t))
    var floor_mat: ShaderMaterial = paints["pavement"]
    floor_mat.set_shader_parameter("charlie",Vector2(cat.position.x,cat.position.z) if cat.visible else Vector2(-50,-50))
    floor_mat.set_shader_parameter("napping",nap.visible)
    floor_mat.set_shader_parameter("tin",Vector2(can.position.x,can.position.z))

func toggle_rest() -> void:
    if shot>=3: _set_shot(0)
    gag = -1.
    resting = not resting
    frozen = false

func mischief() -> void:
    frozen = false
    if shot>=3: _set_shot(0)
    resting = false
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
        for f in FIELDS: cfg.set_value(look.title,f,look.get(f))
    cfg.set_value("Preferences","reduced",reduced)
    if cfg.save(DIALS)!=OK: push_warning("Unable to save picture settings.")

func _load_dials() -> void:
    var cfg := ConfigFile.new()
    if cfg.load(DIALS)!=OK: return
    for look in looks:
        for f in FIELDS:
            look.set(f,clampf(cfg.get_value(look.title,f,look.get(f)),0.,2. if f in ["ink","brush"] else 1.))
    reduced = cfg.get_value("Preferences","reduced",false)

func _unhandled_input(event: InputEvent) -> void:
    if Engine.is_editor_hint() or capture: return
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_1,KEY_2,KEY_3: _apply_look(event.keycode-KEY_1)
            KEY_LEFT: _apply_look(active-1)
            KEY_RIGHT: _apply_look(active+1)
            KEY_C: _set_shot(shot+1)
            KEY_SPACE: mischief()
            KEY_R: reset_look()
            KEY_S: toggle_rest()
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
            if pt.distance_to(camera.unproject_position(loaf.position+Vector3.UP*.743+Vector3.BACK*.65))<1.044*unit:
                _set_shot(0 if shot==4 else 4)
            elif pt.distance_to(camera.unproject_position(can.position+Vector3.UP*.68))<.85*unit:
                mischief()
            elif pt.distance_to(camera.unproject_position(nap.position if resting else cat.position+Vector3.UP))<1.32*unit:
                toggle_rest()
            elif pt.distance_to(camera.unproject_position(ralph.global_position))<.81*unit:
                _set_shot(0 if shot==3 else 3)
            elif monitor.panel: monitor.panel = false
            else: monitor.clean = not monitor.clean
            monitor.queue_redraw()

# Capture clean camera cuts at 24 fps without a desktop recorder or an audio track.
func _record() -> void:
    var folder := ProjectSettings.globalize_path("res://../studies/.frames/")
    DirAccess.make_dir_recursive_absolute(folder)
    var index := 0
    # camera, look, length, initial idle phase, start zoom, end zoom, can gag
    var sequence := [
        [0,0,53,.42,1.03,.97,false],
        [0,0,65,2.8,.71,.745,true],
        [3,0,39,4.31,.905,.944,false],
        [4,1,60,1.05,1.07,.947,false],
        [2,1,94,.591,1.03,.941,false],
        [0,2,77,1.247,.924,1.015,false]
    ]
    for cut in sequence:
        _set_shot(cut[0],true)
        _apply_look(cut[1])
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
