extends Node3D
## A tour of the neighborhood's places, painted with the alley's shaders and looks.
##
## -- --place=ditch        starts there
## -- --shoot=<folder>     saves every shot of every place, or of the one named, and quits
## -- --raw                reads the models straight from disk, without importing them first
const Place = preload("res://places/place.gd")
const Look = preload("res://look.gd")
const PAINT = preload("res://shaders/pigment.gdshader")
const INK = preload("res://shaders/ink.gdshader")
const EYES = preload("res://shaders/eyes.gdshader")
const TAPE = preload("res://shaders/broadcast.gdshader")
const PAPER = preload("res://models/Paper.png")
const STOPS = ["vacant_lot","mechanics_shop","backyards","subway","ditch","woods"]
const BENDS = {"CatReach":1,"CatTail":2}
const TIMES = ["Dawn","Day","Dusk"]
const SKIES = [Color("d9a5a0"),Color("e8b587"),Color("2f2a55")]
var looks: Array[Look] = [preload("res://looks/saturday.tres"),preload("res://looks/gouache.tres"),preload("res://looks/blue_hour.tres")]

var stop := 0
var place: Place
var model: Node3D
var charlie: Node3D
var parts := {}
var rest := {}
var paints := {}
var bent := {}
var nib := ShaderMaterial.new()
var irises := [ShaderMaterial.new(),ShaderMaterial.new()]
var broadcast := ShaderMaterial.new()
var canvas := SubViewport.new()
var output := TextureRect.new()
var memories: Array[SubViewport] = []
var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var air: Node2D = preload("res://places/air.gd").new()
var strip: Control = preload("res://places/strip.gd").new()
var active := 0
var hour := 1
var evening := 0.
## The hour and the look together: -1 at dawn, 1 at night.
var late := 0.
var shot := 0
## The shot to go back to when the mischief is over.
var before := -1
var zoom := 1.
var view := [Vector3(0,1.05,0),34.,-22.5,12.6]
var phase := 0.
var action := -1.
var frame := 0
var frozen := false
var directed := false
var moving: Tween
var dimming: Tween
var raw := false

func _ready() -> void:
    raw="--raw" in OS.get_cmdline_user_args()
    _build_screen()
    _bring_charlie()
    var folder := ""
    var only := -1
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--place="):
            only=STOPS.find(a.get_slice("=",1))
            if only<0:
                push_error("No such place: "+a.get_slice("=",1)+". There are "+", ".join(STOPS))
                strip.free()
                get_tree().quit(1)
                return
        if a.begins_with("--shoot="): folder=a.get_slice("=",1)
    if folder.is_empty():
        strip.host=self
        add_child(strip)
        go(maxi(only,0))
    else:
        directed=true
        strip.free()
        await _shoot(folder,range(STOPS.size()) if only<0 else [only])
        get_tree().quit()

func _build_screen() -> void:
    canvas.msaa_3d=Viewport.MSAA_4X
    canvas.render_target_update_mode=SubViewport.UPDATE_ALWAYS
    add_child(canvas)
    camera.projection=Camera3D.PROJECTION_ORTHOGONAL
    camera.near=.5
    camera.far=70.
    canvas.add_child(camera)
    camera.current=true
    sun.shadow_enabled=true
    sun.shadow_bias=.024
    sun.shadow_normal_bias=.55
    sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
    sun.directional_shadow_max_distance=42.
    canvas.add_child(sun)
    canvas.add_child(air)
    # Each frame reads one small copy of the last frame and writes the other.
    for i in 2:
        var memory := SubViewport.new()
        memory.disable_3d=true
        memory.render_target_update_mode=SubViewport.UPDATE_DISABLED
        add_child(memory)
        var copy := TextureRect.new()
        copy.texture=canvas.get_texture()
        copy.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
        memory.add_child(copy)
        copy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
        memories.append(memory)
    broadcast.shader=TAPE
    output.texture=canvas.get_texture()
    output.material=broadcast
    output.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
    output.mouse_filter=Control.MOUSE_FILTER_IGNORE
    add_child(output)
    output.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    get_viewport().size_changed.connect(_resize)
    _resize()

func _resize() -> void:
    var s := Vector2(get_window().size)
    s*=minf(1.,1920./maxf(1.,maxf(s.x,s.y)))
    canvas.size=Vector2i(s).max(Vector2i(4,4))
    for m in memories: m.size=canvas.size/2
    frame=0

## Borrows the seated Charlie from the alley's model, so the two always match.
func _bring_charlie() -> void:
    var alley: Node3D=preload("res://models/Alley.glb").instantiate()
    charlie=alley.find_child("Charlie",true,false)
    charlie.owner=null
    charlie.get_parent().remove_child(charlie)
    alley.free()
    canvas.add_child(charlie)
    nib.shader=INK
    for i in 2:
        irises[i].shader=EYES
        irises[i].set_shader_parameter("side",1. if i else -1.)
    for node: Node3D in charlie.find_children("*","Node3D",true,false):
        node.owner=null
        parts[str(node.name)]=node
        rest[node]=node.transform
        if not node is MeshInstance3D: continue
        var part: String=node.name
        if part.begins_with("CatEye"):
            node.material_override=irises[int(part=="CatEyeR")]
            node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        elif part=="CatTongue": node.visible=false
        else:
            var fine := part.begins_with("CatCharm") or part.begins_with("CatBand") or part.begins_with("CatFace")
            node.material_override=_paint(part if part in BENDS else "detail" if fine else "actor")

func _paint(family: String) -> ShaderMaterial:
    if paints.has(family): return paints[family]
    var mat := ShaderMaterial.new()
    mat.shader=PAINT
    mat.set_shader_parameter("paper",PAPER)
    mat.set_shader_parameter("kitchen",false)
    mat.set_shader_parameter("tin",Vector2(-50,-50))
    if family in BENDS:
        mat.set_shader_parameter("actor",true)
        mat.set_shader_parameter("motion",BENDS[family])
        mat.next_pass=nib.duplicate()
        mat.next_pass.set_shader_parameter("motion",BENDS[family])
        bent[family]=[mat,mat.next_pass]
    elif family in ["actor","detail"]:
        mat.set_shader_parameter("actor",true)
        mat.set_shader_parameter("detail",family=="detail")
        if family=="actor": mat.next_pass=nib
    elif family!="plain": mat.set_shader_parameter(family,true)
    paints[family]=mat
    return mat

## Names say how a mesh is painted: Ground lies flat, Leaves sway and Glow lights up.
static func family(name_: String) -> String:
    if name_.contains("Ground"): return "pavement"
    if name_.contains("Leaves"): return "leaves"
    if name_.contains("Glow"): return "lantern"
    return "plain"

static func title_of(name_: String) -> String:
    return name_.to_pascal_case()

func _load_model(name_: String) -> Node3D:
    var path := "res://models/places/"+title_of(name_)+".glb"
    if not raw: return load(path).instantiate()
    var file := GLTFDocument.new()
    var state := GLTFState.new()
    file.append_from_file(ProjectSettings.globalize_path(path),state)
    return file.generate_scene(state)

func _load_contacts(name_: String) -> Texture2D:
    var path := "res://models/places/"+title_of(name_)+"Footprints.png"
    if not raw: return load(path)
    return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(path)))

func go(index: int) -> void:
    stop=posmod(index,STOPS.size())
    if model: model.free()
    model=_load_model(STOPS[stop])
    canvas.add_child(model)
    place=load("res://places/"+STOPS[stop]+".gd").new()
    place.enter(model)
    for node: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
        node.material_override=_paint(family(node.name))
    var ground := _paint("pavement")
    ground.set_shader_parameter("contacts",_load_contacts(STOPS[stop]))
    ground.set_shader_parameter("charlie",Vector2(place.spot.x,place.spot.z))
    var lights := place.lamps.duplicate()
    lights.resize(6)
    for name_ in paints:
        paints[name_].set_shader_parameter("lamp_count",place.lamps.size())
        paints[name_].set_shader_parameter("lamps",lights)
        paints[name_].set_shader_parameter("dapple",place.dapple)
    charlie.position=place.spot
    charlie.rotation_degrees=Vector3(0,place.facing,0)
    rest[charlie]=charlie.transform
    action=-1.
    if dimming: dimming.kill()
    evening=_hour_light()
    apply_look(active)
    set_shot(0,true)

func _hour_light() -> float: return place.evenings[hour]

func apply_look(index: int) -> void:
    active=posmod(index,looks.size())
    _light()
    frame=0

func set_hour(index: int) -> void:
    hour=posmod(index,3)
    if dimming: dimming.kill()
    if directed:
        evening=_hour_light()
        _light()
    else:
        dimming=create_tween()
        dimming.tween_method(func(v: float) -> void:
            evening=v
            _light(),evening,_hour_light(),.9)

func _light() -> void:
    var look := looks[active]
    late=maxf(look.evening,evening) if evening>=0. else lerpf(look.evening,-1.,-evening)
    var dawn := maxf(0.,-late)
    var dusk := maxf(0.,late)
    for p: ShaderMaterial in paints.values():
        p.set_shader_parameter("dawn",dawn)
        p.set_shader_parameter("evening",dusk)
        for field in ["brush","steps","shade","wash"]: p.set_shader_parameter(field,look.get(field))
    nib.set_shader_parameter("weight",look.ink)
    for pair in bent.values(): pair[1].set_shader_parameter("weight",look.ink)
    var daylight := Vector3(.83,-1.16,-.62).lerp(Vector3(-.48,-1.4,-.74),look.wash)
    daylight=daylight.lerp(Vector3(-1.22,-.845,-.497),dawn).lerp(Vector3(-.87,-.86,.72),dusk)
    sun.look_at_from_position(Vector3(0,6,0),Vector3(0,6,0)+daylight)
    RenderingServer.set_default_clear_color(SKIES[1].lerp(SKIES[0],dawn).lerp(SKIES[2],dusk))
    broadcast.set_shader_parameter("tape",look.tape)
    broadcast.set_shader_parameter("contour",look.ink)
    for i in 2: irises[i].set_shader_parameter("dusk",dusk)

func set_shot(index: int, snap := false) -> void:
    shot=posmod(index,place.shots.size())
    before=-1
    var to: Array=place.shots.values()[shot]
    if moving: moving.kill()
    zoom=1.
    if snap:
        view=to.duplicate()
        return
    var from := view.duplicate()
    moving=create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
    moving.tween_method(func(k: float) -> void:
        for i in 4: view[i]=lerp(from[i],to[i],k),0.,1.,.7)

## Mischief happens up close, and the camera goes back where it was afterwards.
func play() -> void:
    frozen=false
    if action>=0.: return
    action=0.
    var close: int=place.shots.keys().find("Close")
    if shot==close: return
    var from := shot
    set_shot(close)
    before=from
    strip.queue_redraw()

func _process(delta: float) -> void:
    if not place: return
    if not frozen and not directed:
        phase+=minf(delta,.05)
        if action>=0.:
            action+=minf(delta,.05)
            if action>=place.length:
                action=-1.
                if before>=0: set_shot(before)
                strip.queue_redraw()
    draw_pose()

func draw_pose() -> void:
    var aspect := float(canvas.size.x)/canvas.size.y
    camera.size=view[3]*zoom/clampf(aspect,1.12,1.93)
    var away := Vector3(0,0,1).rotated(Vector3.RIGHT,-deg_to_rad(view[1])).rotated(Vector3.UP,deg_to_rad(view[2]))
    camera.look_at_from_position(view[0]+away*26.,view[0])
    place.pose(phase,action)
    _act_charlie()
    air.pose(camera,phase,maxf(0.,late),place.dust(action) if action>=0. else [])
    for p: ShaderMaterial in paints.values(): p.set_shader_parameter("phase",phase)
    broadcast.set_shader_parameter("phase",phase)
    var last := frame%2
    broadcast.set_shader_parameter("history",memories[last].get_texture())
    broadcast.set_shader_parameter("has_history",frame>1)
    memories[last].render_target_update_mode=SubViewport.UPDATE_DISABLED
    memories[1-last].render_target_update_mode=SubViewport.UPDATE_ONCE
    frame+=1

func _act_charlie() -> void:
    for node: Node3D in rest: node.transform=rest[node]
    var u := fposmod(phase,9.7)
    var look: Vector2=place.gaze(action) if action>=0. else Vector2.ZERO
    var blink := maxf(Place.beat(u,3.32,3.41,3.44,3.57),Place.beat(u,7.1,7.2,7.24,7.4))
    var head: Node3D=parts.CatHead
    head.rotation.y+=.05*sin(phase*.69)+look.x
    head.rotation.x+=.02*sin(phase*2.18)+look.y
    head.rotation.z+=.03*sin(phase*1.24)
    head.position.y+=.012*sin(phase*2.18)
    parts.CatEarR.rotation.z-=.46*Place.ring(u,1.12,16.8,6.7)
    parts.CatEarL.rotation.z+=.5*Place.ring(u,4.2,16.8,6.7)
    parts.CatCharmSit.rotation.z+=.045*sin(phase*2.18-.3)
    for mat: ShaderMaterial in bent.CatTail:
        mat.set_shader_parameter("curl",Vector2(.15*sin(phase*1.21),.2*sin(phase*1.74-.45)))
    for i in 2:
        irises[i].set_shader_parameter("open",clampf(.82*(1.-blink),0.,1.))
        irises[i].set_shader_parameter("gaze",Vector2(.05+.2*clampf(look.x*2.,-1.,1.),.03-.2*clampf(look.y*2.,-1.,1.)))
        irises[i].set_shader_parameter("dilation",.98+.1*maxf(0.,late))

func _unhandled_input(event: InputEvent) -> void:
    if directed: return
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_LEFT: go(stop-1)
            KEY_RIGHT: go(stop+1)
            KEY_1,KEY_2,KEY_3: apply_look(event.keycode-KEY_1)
            KEY_C: set_shot(shot+1)
            KEY_E: set_hour(hour+1)
            KEY_SPACE: play()
            KEY_P: frozen=not frozen
            KEY_H: strip.visible=not strip.visible
            KEY_ESCAPE: get_tree().quit()
        strip.queue_redraw()
    if event is InputEventMouseButton and event.pressed:
        if event.button_index==MOUSE_BUTTON_WHEEL_UP: zoom=maxf(.7,zoom-.06)
        elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom=minf(1.1,zoom+.06)
        elif event.button_index==MOUSE_BUTTON_LEFT: play()

## Saves <Place>-<shot>.jpg by day, the wide shot at dawn, dusk and in gouache, and an
## eight-frame sheet of the mischief.
func _shoot(folder: String, stops: Array) -> void:
    DirAccess.make_dir_recursive_absolute(folder)
    for index in stops:
        var name_ := title_of(STOPS[index])
        hour=1
        active=0
        go(index)
        phase=1.7
        for i in place.shots.size():
            set_shot(i,true)
            await _save(folder,name_+"-"+place.shots.keys()[i])
        set_shot(0,true)
        for i in [0,2]:
            set_hour(i)
            await _save(folder,name_+"-"+TIMES[i])
        set_hour(1)
        apply_look(1)
        await _save(folder,name_+"-Gouache")
        apply_look(0)
        set_shot(place.shots.keys().find("Close"),true)
        var size_ := Vector2i(canvas.size.x/2,canvas.size.y/2)
        var sheet := Image.create(size_.x*4,size_.y*2,false,Image.FORMAT_RGB8)
        for i in 8:
            action=(i+.5)/8.*place.length
            phase=1.7+action
            var image := await _grab()
            image.resize(size_.x,size_.y,Image.INTERPOLATE_LANCZOS)
            image.convert(Image.FORMAT_RGB8)
            sheet.blit_rect(image,Rect2i(Vector2i.ZERO,size_),Vector2i(i%4,i/4)*size_)
        action=-1.
        sheet.save_jpg(folder.path_join(name_+"-Mischief.jpg"),.93)
        print("Shot ",name_)

func _grab() -> Image:
    for i in 4: await RenderingServer.frame_post_draw
    return get_viewport().get_texture().get_image()

func _save(folder: String, name_: String) -> void:
    var image := await _grab()
    if image.save_jpg(folder.path_join(name_+".jpg"),.93)!=OK: push_error("Could not save "+name_)
