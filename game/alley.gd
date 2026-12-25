@tool
extends Node3D
## Look development rig. The Blender scene is a single instanced GLB. All lighting,
## broadcast treatment, acting and camera moves are live.
const EYES = preload("res://shaders/eyes.gdshader")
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
const TITLES = ["Alley", "Bird's-eye", "Charlie", "Ralph", "Box", "Portrait"]
const STILLS = ["Saturday","Gouache","Blue-Hour"]
const FIELDS = ["ink","brush","steps","shade","evening","tape","wash"]

@onready var camera: Camera3D = $Camera
@onready var block: Node3D = $Block
@onready var sun: DirectionalLight3D = $Sun
@onready var cat: Node3D = block.find_child("Charlie", true, false)
@onready var head: Node3D = block.find_child("CatHead", true, false)
@onready var moon: Node3D = block.find_child("CatCharmSit",true,false)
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
var irises := [ShaderMaterial.new(),ShaderMaterial.new()]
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
const BENDS = {"CatReach":1,"CatTail":2,"CatSwitch":3,"CatKnead":4,"CatMaskWalk":5,"CatRibs":7}
var posing := {}
var rounds
var touring := false
var ears := []
var tags := []
var tongues := []
var kicks := []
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
    if Engine.is_editor_hint():
        set_process(false)
        set_process_unhandled_input(false)
        loaf.visible = false
        nap.visible = false
        _dress_block()
        _apply_look(0)
        return
    touring="--rounds" in OS.get_cmdline_user_args() or "--tour" in OS.get_cmdline_user_args()
    capture=capture or touring
    rounds=preload("res://rounds.gd").new(self)
    canvas = SubViewport.new()
    output = TextureRect.new()
    if not recording and not "--tour" in OS.get_cmdline_user_args(): monitor = preload("res://monitor.gd").new()
    puffs = preload("res://puffs.gd").new()
    for rig in [cat,head,tail,can,lid,ralph,prize,box_head,nap_head,shade_paw,stretch,switch_tail,nap]:
        base[rig] = rig.transform
    ears = block.find_children("CatEar*","MeshInstance3D",true,false)
    tags = block.find_children("CatCharm*","MeshInstance3D",true,false)
    kicks = [block.find_child("CatKick",true,false),block.find_child("CatHind",true,false)]
    for rig in ears+tags+kicks:
        base[rig] = rig.transform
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
    for i in 2:
        irises[i].shader = EYES
        irises[i].set_shader_parameter("side",1. if i else -1.)
    for node: MeshInstance3D in block.find_children("*","MeshInstance3D",true,false):
        if node.name.begins_with("CatEye"):
            node.material_override = irises[int(node.name.begins_with("CatEyeR"))]
            node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
            continue
        var family := "alley"
        if node.name.begins_with("CatTongue"):
            node.visible = false
            tongues.append(node)
        if node.name.begins_with("Cat") or node.name.begins_with("Bandit"):
            family = "detail" if (node.name.begins_with("CatTongue") or node.name.begins_with("CatCharm") or node.name.begins_with("CatBand") or node.name.begins_with("CatFace") or node.name=="BanditFace") else "actor"
        if node.name in ["Sardine","SmallFry0","SmallFry1","WingL","WingR","Thorax","CreamDrops","MilkRing"]: family = "detail"
        if node.name in ["PassThrough","Stoop"]: family = "lit_glass"
        if node.name=="FishCase": family = "deck"
        if node.name in ["PackingCase","BoxFlap"]: family = "carton"
        if node.name in ["Canopy","Hedges"]: family = "leaves"
        if node.name in ["Pavement","Runoff","CityWorks","Grate","SummerChalk"]: family = "pavement"
        var bend: int = BENDS.get(str(node.name),0)
        if bend: family = str(node.name)
        if not paints.has(family):
            var mat := ShaderMaterial.new()
            mat.shader = PAINT
            mat.set_shader_parameter("paper",PAPER)
            mat.set_shader_parameter("contacts",CONTACTS)
            if bend:
                mat.set_shader_parameter("actor",true)
                mat.next_pass = nib.duplicate()
                mat.set_shader_parameter("motion",bend)
                mat.next_pass.set_shader_parameter("motion",bend)
                posing[family] = [mat,mat.next_pass]
                node.extra_cull_margin = 2.
            elif family != "alley": mat.set_shader_parameter(family,true)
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
    for parts in posing.values(): parts[1].set_shader_parameter("weight",look.ink)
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
            if groom > 2.91: groom = -1.
        if gag >= 0.:
            gag += minf(delta,.05)
            if gag > 3.84: gag = -1.
    _acting()
    if rounds.mode>=0:
        cat.visible=false
        var dt := .0 if frozen or capture else minf(delta,.05)
        rounds.sample(rounds.time+dt,dt)
    puffs.walking_to=rounds.mode==0 and rounds.seeking
    puffs.target=rounds.goal
    puffs.mode=rounds.mode
    puffs.story_time=rounds.time
    puffs.leaping=rounds.leap_active or rounds.mode==3
    puffs.takeoff=rounds.release_point
    puffs.landing=rounds.contact_point
    puffs.leap_age=rounds.leap_age
    puffs.flight=rounds.flight
    puffs.energy=rounds.energy
    puffs.pose(camera,phase,gag,maxf(0.,looks[active].evening))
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
        for test in [["Glance",2.4,-1.],["Blink",5.45,-1.],["Lick",7.237,-1.],["Rub",8.255,-1.],["Ready",.1,.315],["Tap",.1,.561],["Return",.6,.937],["Proud",.1,2.285]]:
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

func wash_paw() -> void:
    if rounds.mode>=0: _set_shot(5,true)
    if shot in [3,4]: _set_shot(0)
    frozen=false
    gag=-1.
    resting=false
    groom=0.

# Smoothly attack, hold, release. The beats are irregular, with room to settle.
func beat(t: float, a: float,b: float,c: float,d: float) -> float:
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func flick(t: float, at: float) -> float:
    var m := clampf(t-at,0.,.55)
    return sin(16.8*m)*exp(-6.7*m)*(1.-smoothstep(.39,.55,m)) if m>0. else 0.

func _acting() -> void:
    for rig in base: rig.transform = base[rig]
    var u := fposmod(phase,17.94)
    var t := gag
    var breath := sin(phase*2.18+.2*sin(phase*.89))
    var alert := beat(u,1.31,1.424,2.97,3.26)
    var glance := beat(u,1.47,1.88,3.17,3.7)
    var follow := beat(u,9.48,9.77,11.53,12.01)
    var slow := beat(u,4.81,5.31,5.58,6.36)
    var blink := maxf(beat(u,3.32,3.41,3.438,3.571),beat(u,12.69,12.78,12.83,13.04))
    blink=maxf(blink,beat(u,13.141,13.23,13.261,13.36)*.75)
    var twitch := flick(u,1.12)+flick(u,7.436)+flick(u,7.84)+flick(u,15.92)
    var twitch_l := flick(u,4.22)+flick(u,9.287)+flick(u,13.18)
    var stretch_tip := beat(u,2.086,2.54,2.768,3.39)+beat(u,11.36,11.6,11.725,12.321)
    var gaze := Vector2(.105+.22*alert-.33*follow,.036-.125*alert+.16*follow)
    var aperture := .805+.092*alert-.214*beat(u,4.2,4.92,6.36,7.02)
    var pupil := .975+.123*alert+.101*follow
    var lift := 0.
    var wrist := Vector3(.166,.184,.41)
    var knuckle := Vector3(.204,.484,.302)
    var elbow := Vector3(.228,.627,.245)
    var swing := .045*sin(phase*2.18-.26)+.084*flick(u,1.783)
    var tail_beat := .15*sin(phase*1.21)+.28*stretch_tip
    var lap := 0.
    var left := .0
    var right := .0
    var eye_bias := .032
    cat.visible = not resting and shot!=4
    loaf.visible = shot==4
    nap.visible = resting and shot!=4
    head.position.y += .014*breath-.046*slow
    head.rotation.y += .048*sin(phase*.69)+.271*glance-.294*follow
    head.rotation.z += .027*sin(phase*1.239)+.146*glance-.058*slow
    head.rotation.x += .019*breath+.105*glance+.084*slow-.119*follow
    tail.rotation.y += .09*sin(phase*1.72)+.154*glance
    tail.rotation.z -= .028*sin(phase*1.62)
    ralph.position.y += .018*sin(phase*3.)
    ralph.rotation.z += .065*sin(phase*1.66)
    var knead := Vector3.ZERO
    if shot==4:
        var b := fposmod(phase,8.27)
        var reach := beat(b,.95,1.88,2.65,3.64)+.61*beat(b,3.91,4.39,4.71,5.36)
        knead = Vector3(.052*reach,.028*reach,.218*reach)
        box_head.rotation.z += .053*sin(phase*1.21)-.145*reach
        box_head.rotation.y += .088*sin(phase*.64)-.148*reach
        box_head.position.y += .01*breath-.051*reach
        pupil += .123
        gaze.y -= .15*reach
        blink = maxf(blink,.96*beat(b,2.31,2.67,2.78,3.13))
    if resting:
        # The forepaw shades his eyes, hangs there, then folds away after a peek.
        var sec := fposmod(phase,9.49)
        var cover := beat(sec,.196,.985,3.42,4.71)+.62*beat(sec,6.52,7.05,7.253,8.038)
        var roll := beat(sec,.551,1.426,3.73,5.451)-.44*beat(sec,6.41,7.364,7.916,8.914)
        nap.rotation.x += .274*roll-.105
        nap_head.rotation.y += .074*sin(phase*1.4)
        nap_head.rotation.z += .18*cover
        nap_head.position.y += .009*breath
        shade_paw.rotation.z += 1.239*(1.-cover)+.166*beat(sec,1.,1.49,1.728,2.412)
        stretch.rotation.y -= .422*(1.-cover)
        stretch.rotation.x += .201*roll
        kicks[0].rotation.y += .387*beat(sec,1.032,1.764,2.831,4.097)
        # Keep the ball of each hind foot above the paving as the spine rolls.
        for j in 2:
            var leg: Node3D = kicks[j]
            var foot := leg.to_global(Vector3(.946,-.222,-.479 if j==0 else .479))
            var height := .138+.12*beat(sec,1.11,1.911,2.434,3.519) if j==0 else .129+.052*beat(sec,4.221,4.73,4.99,5.47)
            leg.rotation.z += clampf((height-foot.y)/.97,-.34,.34)
        switch_tail.rotation.y -= .104*sin(phase*1.759)
        blink = maxf(blink,beat(sec,.049,.694,3.729,4.562))
        aperture = .785-.43*cover
        gaze.y = -.091
        left = -.083*roll
    var bath := groom if groom>=0. else u-6.451
    if t<0. and cat.visible and bath>=0. and bath<2.9:
        # Paw up, two licks, wash the cheek, hold and put the paw down.
        lift = beat(bath,.201,.627,2.274,2.721)
        lap = beat(bath,.663,.774,.868,1.006)+beat(bath,1.058,1.174,1.223,1.349)
        var rub := beat(bath,1.352,1.774,1.886,2.242)
        var dip := beat(bath,.296,.626,1.26,1.63)
        wrist = Vector3(.038,.811,.766).lerp(Vector3(.191,1.376,.819),rub)
        knuckle = wrist+Vector3(.159,-.233,-.133)
        elbow = Vector3(.421,.347,.297)
        head.rotation.y += .134*dip-.216*rub
        head.rotation.z += .196*rub
        head.rotation.x += .416*dip+.06*lap+.161*rub
        head.position.y -= .177*dip+.052*lap+.062*rub
        head.position.z += .114*dip
        cat.rotation.z += .079*lift
        gaze = gaze.lerp(Vector2(.085,-.271),lift)
        blink = maxf(blink,maxf(.581*dip+.41*lap,rub))
        right += .374*rub
        swing -= .18*lift
    prize.visible = t>.65 and t<3.62
    if t>=0.:
        # Look, coil, feint and bat the can. The haunches stay down.
        var coil := beat(t,.054,.292,.345,.513)
        var bat := beat(t,.342,.55,.589,.827)
        var reach := beat(t,.153,.364,.761,1.155)
        var count := beat(t,.952,1.351,2.041,2.432)
        var proud := beat(t,1.88,2.341,2.976,3.436)
        var track := beat(t,.013,.245,1.458,1.948)
        lift = reach
        wrist = Vector3(.268,.546,.492).lerp(Vector3(.819,.732,.293),bat)
        knuckle = wrist + Vector3(.036,-.183,-.026).lerp(Vector3(-.181,-.102,.013),bat)
        elbow = Vector3(.279,.283,.148).lerp(Vector3(.431,.657,.15),bat)
        cat.position += Vector3(.196*bat,0.,-.081*bat)
        cat.scale.y = 1.-.116*coil+.031*bat
        cat.rotation.z += .037*coil-.084*bat-.014*proud
        cat.position.x += .07*bat
        cat.position.y += .03*bat
        cat.rotation.y += .212*bat
        head.rotation.y += (.518-head.rotation.y)*track-.06*proud
        head.rotation.x += .156*coil+.146*bat+.416*count-.064*proud
        head.rotation.z += .1*coil-.08*bat-.117*proud
        head.position.y += -.046*coil+.041*bat-.053*count
        blink = .81*beat(t,.566,.632,.666,.742)+beat(t,2.473,2.69,2.81,3.141)
        pupil = .96+.208*coil+.172*count
        aperture = .821-.33*coil+.166*bat-.165*proud
        gaze = Vector2(.083+.247*track-.23*proud,-.096*coil-.329*count)
        left = -.127*coil
        right = .094*bat
        eye_bias = .079*proud
        tail_beat += -.32*coil+.381*bat
        swing += -.173*coil+.436*bat+flick(t,.76)*.591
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
    for i in 2:
        var m: ShaderMaterial = irises[i]
        m.set_shader_parameter("gaze",gaze)
        m.set_shader_parameter("open",clampf((aperture+eye_bias*(1 if i==1 else -1))*(1.-maxf(slow,blink)),0.,1.))
        m.set_shader_parameter("dilation",pupil+.143*absf(looks[active].evening))
        m.set_shader_parameter("dusk",maxf(0.,looks[active].evening))
    for ear: Node3D in ears:
        var r := ear.name.begins_with("CatEarR")
        ear.rotation.z += (right-.463*twitch-.104*glance) if r else (left+.514*twitch_l+.039*glance)
        ear.rotation.y += (.24*twitch if r else -.218*twitch_l)
    for tongue: Node3D in tongues:
        tongue.visible = lap>.01
        tongue.scale = Vector3(.821,1.05*lap,.43+.562*lap)
    for tag: Node3D in tags:
        tag.rotation.z += swing
        tag.rotation.y += .104*sin(phase*2.18-.1)
    for m: ShaderMaterial in posing["CatReach"]:
        m.set_shader_parameter("lift",lift)
        m.set_shader_parameter("wrist",wrist)
        m.set_shader_parameter("knuckle",knuckle)
        m.set_shader_parameter("elbow",elbow)
    for m: ShaderMaterial in posing["CatKnead"]:
        m.set_shader_parameter("knuckle",knead)
    for m: ShaderMaterial in posing["CatTail"]:
        m.set_shader_parameter("curl",Vector2(tail_beat,.204*sin(phase*1.74-.45)+.16*glance))
    for m: ShaderMaterial in posing["CatSwitch"]:
        m.set_shader_parameter("curl",Vector2(.187*sin(phase*1.35),.068+.063*sin(phase*1.73)))

    var floor_mat: ShaderMaterial = paints["pavement"]
    floor_mat.set_shader_parameter("charlie",Vector2(cat.position.x,cat.position.z) if cat.visible else Vector2(-50,-50))
    floor_mat.set_shader_parameter("napping",nap.visible)
    floor_mat.set_shader_parameter("tin",Vector2(can.position.x,can.position.z))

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
            elif pt.distance_to(camera.unproject_position(loaf.position+Vector3.UP*.743+Vector3.BACK*.65))<1.044*unit:
                _set_shot(0 if shot==4 else 4)
            elif pt.distance_to(camera.unproject_position(can.position+Vector3.UP*.68))<.85*unit:
                mischief()
            elif cat.visible and pt.distance_to(camera.unproject_position(moon.to_global(Vector3.DOWN*.15)))<.282*unit:
                wash_paw()
            elif pt.distance_to(camera.unproject_position(nap.position if resting else cat.position+Vector3.UP))<1.32*unit:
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
        for row in [["Stride",0,1.139,0.],["Stoop",1,1.564,-.846],["Milk",1,3.293,-.846],["Cream",1,4.98,-.846],["LipLick",1,5.51,-.846],["Wiggle",2,2.737,0.],["Spring",2,3.52,0.],["Butterfly",2,5.786,0.],["Leap",3,2.132,.744],["Snatch",3,4.19,.744],["Fish",3,5.34,.744]]:
            rounds.choose(row[1])
            phase=row[2]
            rounds.time=phase
            looks[0].evening=row[3]
            _apply_look(0)
            await _save(row[0])
        rounds.choose(0)
        rounds.time=1.139
        phase=1.139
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
        [5,-.97,81,.24,1.02,.97,false],
        [5,0.,78,6.332,1.,.933,false],
        [0,0.,74,.15,.802,.872,true],
        [4,.11,54,.448,1.055,.964,false],
        [2,.21,114,.13,1.036,.982,false],
        [5,.98,68,4.041,1.,1.045,false],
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
