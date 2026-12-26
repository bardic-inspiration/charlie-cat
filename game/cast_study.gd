extends SceneTree
## Pose each member of the Cast.glb lineup in the same pool of rooftop sunlight.
const SET := preload("res://shaders/rooftop.gdshader")
const PAINT := preload("res://shaders/pigment.gdshader")
const INK := preload("res://shaders/ink.gdshader")
const EYES := preload("res://shaders/cast_eyes.gdshader")
const PAPER := preload("res://models/Paper.png")
const FPS := 24
const LENGTH := 4
# Window size, horizontal framing, camera target height and poster frame.
const SHOTS := {
    "Cass":[2.684,-.121,1.066,18], "Tabs":[2.513,-.226,.955,12],
    "Hugo":[2.149,.0,.558,47], "Esther":[2.889,.037,1.16,18],
    "Gino":[2.724,.0,1.105,17], "Hector":[3.081,.025,1.26,0],
    "Ralph":[2.751,-.065,1.026,57], "Steve":[2.41,.056,.952,23],
    "Lina":[2.286,-.124,.896,29], "Meena":[2.27,.017,.881,0],
    "Tina":[2.304,.038,.926,37], "Theophilus":[2.374,-.017,.929,6],
    "Flops":[2.958,.0,1.175,32], "Greta":[2.532,.084,.998,0],
    "Cameo":[2.881,-.218,1.114,8], "Salazar":[2.246,-.06,.807,46],
}
var camera := Camera3D.new()
var kit: Node3D
var actor: Node3D
var pieces := {}
var rest := {}
var eyes: Array[ShaderMaterial] = []
var floor_paint := ShaderMaterial.new()
var sky := ShaderMaterial.new()
var paint := ShaderMaterial.new()
var accent := ShaderMaterial.new()

func _initialize() -> void:
    run.call_deferred()

func stage() -> void:
    kit = load("res://models/Cast.glb").instantiate()
    var cel := SubViewport.new()
    cel.size = root.size
    cel.msaa_3d = Viewport.MSAA_4X
    cel.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    root.add_child(cel)
    cel.add_child(kit)
    cel.add_child(camera)
    var screen := TextureRect.new()
    var tape := ShaderMaterial.new()
    tape.shader = preload("res://shaders/broadcast.gdshader")
    tape.set_shader_parameter("tape",.74)
    tape.set_shader_parameter("contour",.92)
    screen.texture = cel.get_texture()
    screen.material = tape
    screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    root.add_child(screen)
    screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    camera.projection = Camera3D.PROJECTION_ORTHOGONAL
    camera.current = true
    var lamp := DirectionalLight3D.new()
    cel.add_child(lamp)
    lamp.shadow_enabled = true
    lamp.directional_shadow_max_distance = 16.
    lamp.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
    lamp.shadow_normal_bias = .36
    lamp.shadow_bias = .023
    lamp.look_at(Vector3(.83,-1.26,-.66))
    for mat in [floor_paint,sky]:
        mat.shader = SET
        mat.set_shader_parameter("paper",PAPER)
    floor_paint.set_shader_parameter("ledge",true)
    for mat in [paint,accent]:
        mat.shader = PAINT
        mat.set_shader_parameter("actor",true)
        mat.set_shader_parameter("steps",.89)
    accent.set_shader_parameter("detail", true)
    paint.next_pass = ShaderMaterial.new()
    paint.next_pass.shader = INK
    paint.next_pass.set_shader_parameter("weight",1.06)
    for child in kit.get_children():
        child.visible = child.name == "Roof"
    kit.get_node("Roof/RoofSky").material_override = sky
    kit.get_node("Roof/RoofSky").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    kit.get_node("Roof/RoofLedge").material_override = floor_paint

func portrait(who: String) -> void:
    if actor: actor.visible = false
    actor = kit.get_node(who)
    actor.visible = true
    pieces = {"Root":actor}
    rest = {"Root":actor.transform}
    eyes.clear()
    for node: Node3D in actor.find_children("*","Node3D",true,false):
        var key := str(node.name).trim_prefix(who)
        pieces[key] = node
        rest[key] = node.transform
        if not node is MeshInstance3D: continue
        if key in ["EyeL","EyeR"]:
            var mat := ShaderMaterial.new()
            mat.shader = EYES
            mat.set_shader_parameter("side",-1. if key == "EyeL" else 1.)
            node.material_override = mat
            node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        elif key in ["Face","Laugh","Bridge","Print","BrowL","BrowR","Shades","Bracelet","Cord","Tag","Whistle","Tongue"]:
            node.material_override = accent
        else:
            node.material_override = paint
    eyes = [pieces.EyeL.material_override,pieces.EyeR.material_override]
    var paper := Vector3(.993,.914,.745)
    var cant := .081
    var pupil := Vector2(.322,.491)
    if who in ["Cass","Tabs","Gino","Salazar"]:
        paper = Vector3(.945,.841,.498)
    if who in ["Tabs","Theophilus","Salazar","Gino"]: cant = -.043
    if who in ["Flops","Esther","Steve"]: cant = -.171
    if who in ["Ralph","Hector"]: cant = .163
    if who in ["Cass","Cameo","Tina","Greta"]: cant = -.091
    if who in ["Hugo","Greta","Meena"]: pupil = Vector2(.278,.463)
    if who in ["Esther","Flops","Steve"]: pupil = Vector2(.361,.483)
    if who == "Salazar": pupil = Vector2(.19,.594)
    for mat in eyes:
        mat.set_shader_parameter("paper",paper)
        mat.set_shader_parameter("cant",cant)
        mat.set_shader_parameter("pupil",pupil)
    var shot: Array = SHOTS[who]
    camera.size = shot[0]
    var target := Vector3(shot[1],shot[2],0.)
    camera.position = target + Vector3(0,1.51,8)
    camera.look_at(target)
    kit.get_node("Roof/RoofSky").position.x = sin(float(SHOTS.keys().find(who))*2.4)*1.36
    var tint := Vector3(1.,1.,1.)
    var dusk := who in ["Gino","Theophilus"]
    if who in ["Tabs","Hector","Meena","Salazar"]: tint = Vector3(.89,.98,1.09)
    if dusk: tint = Vector3(.51,.567,.916)
    if who in ["Ralph","Flops","Steve","Cameo"]: tint = Vector3(1.041,.91,.916)
    sky.set_shader_parameter("dusk",1. if dusk else .0)
    paint.set_shader_parameter("evening",.36 if dusk else .0)
    for mat in [floor_paint,sky]: mat.set_shader_parameter("tint",tint)
    floor_paint.set_shader_parameter("span",.82 if who == "Hugo" else .55)

# Return to the authored pose before sampling. All events start and end inside
# the four-second loop, while breathing and follow-through use whole cycles.
func beat(t: float, a: float, b: float, c: float, d: float) -> float:
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

func blink(t: float, at: float) -> float:
    return beat(t,at-.084,at,at+.039,at+.173)

func spring(t: float, start: float, duration: float) -> float:
    var u := clampf((t-start)/duration,0.,1.)
    return 4.*u*(1.-u)

func wings(spread: float) -> void:
    pieces.WingL.rotation.z -= spread
    pieces.WingR.rotation.z += spread

func pose(t: float) -> void:
    for key in pieces: pieces[key].transform = rest[key]
    # Expose the drawings on twos. The ball and jumps keep their full speed samples.
    if actor.name not in ["Esther","Steve","Gino"]:
        t = floor(t*FPS*.5+.00001)*2./FPS
    var phase := TAU*t/LENGTH
    var offset := float(SHOTS.keys().find(actor.name))*.561
    var breath := sin(2.*phase+offset)
    var head: Node3D = pieces.Head
    head.position.y += .012*breath
    head.rotation.x += .021*sin(phase*2.+.38)
    if pieces.has("Coat"): pieces.Coat.scale.y *= 1.+.013*breath
    if pieces.has("Tail"): pieces.Tail.rotation.y += .112*sin(phase*2.-.45)
    var look := Vector2(0,.018)
    var lids := .781
    var left := 1.
    var right := 1.
    var close := blink(t,3.175+.435*absf(cos(offset)))
    var watch := beat(t,.36,.52,1.61,1.94)
    var turn := beat(t,.55,1.02,1.87,2.48)
    var nod := beat(t,2.36,2.61,2.673,3.07)
    var snap := sin(phase*6.)
    match actor.name:
        "Cass":
            var wave := beat(t,.536,.741,1.617,2.166)
            var laugh := beat(t,1.76,2.07,2.64,3.04)
            var talk := wave*(.5+.5*cos(phase*9.))
            pieces.Laugh.scale.y = .179+.342*talk+(.797+.216*snap)*laugh
            pieces.Wave.rotation.z += -.64+.849*wave+.194*wave*snap
            left = .994
            right = .89+.19*watch
            pieces.BrowL.position.y += .032*watch
            pieces.Wave.rotation.y += .126*wave*cos(phase*6.)
            pieces.Tail.rotation.z -= .126*wave
            head.rotation += Vector3(-.251*laugh+.064*laugh*snap,.274*turn,-.14*turn)
            head.position.y += laugh*(.022+.038*sin(phase*8.))
            pieces.EarR.rotation.z += .189*nod
            look.x = .493*watch-.214
            close = maxf(close,laugh)
        "Tabs":
            var listen := beat(t,1.618,2.31,2.954,3.591)
            var count_in := (1.-listen)*pow(.5-.5*cos(phase*6.),2.)
            head.rotation += Vector3(.147*count_in,.223*sin(phase),.235*listen)
            head.position.y -= .046*count_in
            pieces.Tail.rotation.z -= .071*count_in
            pieces.EarL.rotation.z -= .188*listen
            # Stretch the curved cable between the headphone cup and the fixed player.
            var cup := Vector3(.571,-.119,.137)
            var cord := Vector3(.302,-.891,.293)-cup
            var target := head.to_local(pieces.Player.to_global(Vector3(.113,.09,.012)))-cup
            var fit := Basis(Quaternion(cord.normalized(),target.normalized()))*(target.length()/cord.length())
            pieces.Cord.transform = Transform3D(fit,cup-fit*cup)
            lids = .497
            right = .867+.171*watch
            close = maxf(close,listen)
            look = Vector2(-.351+.332*watch,-.137)
        "Hugo":
            var sniff := beat(t,1.234,1.545,2.252,2.923)
            var peek := beat(t,1.626,1.897,2.33,2.772)
            var snore := (.5-.5*cos(phase*2.))*(1.-sniff)
            pieces.Belly.scale.y += .062*snore
            head.position.y += -.096+.041*snore+.173*sniff
            head.rotation.x += .172-.263*sniff+.049*sniff*sin(phase*12.)
            head.rotation.z -= .091*peek
            pieces.Jowl.scale.y += .31*snore
            pieces.EarL.rotation.z -= .254*peek
            left = .034
            right = .034+.669*peek
            look = Vector2(.218,.089)
        "Esther":
            var bounce := spring(t,.411,.815)+.581*spring(t,1.226,.62)+.247*spring(t,1.846,.437)
            var jump := spring(t,1.287,.58)
            var crouch := beat(t,1.002,1.246,1.287,1.39)+.71*beat(t,1.781,1.909,1.943,2.171)
            var ball: Node3D = pieces.Ball
            # The ball has its own world trajectory while the dog compresses and jumps.
            var start: Vector3 = ball.global_position
            actor.scale.y += .039*jump-.121*crouch
            actor.position += Vector3(.109*jump,.226*jump,0.)
            # Each forepaw comes up around its shoulder. The rear feet tuck under the hips.
            for s in [-1,1]:
                var leg: Node3D = pieces.LegL if s < 0 else pieces.LegR
                var shoulder := Vector3(.184*s,1.014,.161)
                leg.rotation.x -= (.509+.113*s)*jump
                leg.rotation.z += (.275+.163*s)*jump
                leg.position = shoulder-leg.basis*shoulder
                var rear: Node3D = pieces.HindL if s < 0 else pieces.HindR
                rear.position.y += .066*jump
                rear.rotation.x += .27*jump
            ball.global_position = start+Vector3(-.156*turn,1.214*bounce,0.)
            ball.rotation.x += TAU*turn
            head.rotation += Vector3(.262-.298*bounce,.244*turn,.172*turn)
            lids = .753+.229*bounce
            pieces.EarL.rotation.z -= .47*jump+.172*crouch
            pieces.EarR.rotation.z += .461*jump+.213*crouch
            pieces.Tongue.rotation.x += snap*.246
            pieces.Tail.rotation.y += .419*sin(phase*9.)
            look = Vector2(.318,.289*bounce-.298-.167*jump)
        "Gino":
            var roll := beat(t,.215,1.411,2.417,3.745)
            var dip := beat(t,1.19,1.557,2.61,3.158)
            actor.position.x += -.128+.269*roll
            head.rotation += Vector3(.129*dip,.209*turn,-.159*dip)
            pieces.Jacket.rotation.z += .113*roll
            pieces.Shades.position += Vector3(0.,-.157*dip,.184*sqrt(dip))
            pieces.Shades.rotation.x += .233*dip
            pieces.Hoop.rotation.z += .27*sin(phase*3.)
            pieces.Tail.rotation.z += .117*sin(phase)
            left = 1.-beat(t,1.764,1.911,2.126,2.419)
            lids = .659
            look.x = -.214*turn
        "Hector":
            var scan := beat(t,1.671,2.111,2.44,3.153)
            var proud := beat(t,2.34,2.778,3.273,3.837)
            head.rotation.y += .59*turn-.454*scan
            head.rotation.x -= .188*proud
            head.position.y += .087*proud
            pieces.EarR.rotation.z += .238*beat(t,1.18,1.329,1.481,1.966)
            pieces.Coat.scale += Vector3(.074,.072,.054)*proud
            pieces.Whistle.position += Vector3(.036*scan,.044*proud,.021+.042*proud)
            pieces.Band.scale += Vector3(.05,.0,.05)*proud
            look.x = .261*watch-.272*scan
            lids = .667+.151*proud
            left = .856+.144*proud
        "Ralph":
            var show := beat(t,1.559,1.918,2.77,3.388)
            var poise := beat(t,1.27,1.499,1.579,1.73)
            pieces.Arm.rotation.z += .514*show-.272*poise
            pieces.Wrench.rotation.z += .214*turn-.546*show
            pieces.Tail.rotation.z -= .128*show
            head.rotation += Vector3(.116*turn-.176*show,.549*turn,.11*show)
            head.position.x -= .091*show
            look = Vector2(.354*watch,.209*show-.218*watch)
            lids = .711-.188*watch+.126*show
            left = 1.-.294*show
            pieces.BrowR.position.y += .031*show
        "Steve":
            var hop := spring(t,.73,.588)+.637*spring(t,1.524,.486)
            var load := beat(t,.442,.676,.732,.861)+beat(t,1.254,1.393,1.51,1.587)+beat(t,1.938,2.077,2.126,2.39)
            actor.position.y += .257*hop
            actor.scale.y += -.112*load+.035*hop
            wings(.087+.92*hop+.276*hop*sin(phase*12.))
            head.rotation.x += -.174*hop+.154*load
            pieces.Treasure.rotation.z += .42*sin(phase*4.)*(.24+turn)
            look.y += .199*watch
            lids = .86+.112*hop
            right = .811+.189*hop
        "Lina":
            var whisper := beat(t,.635,1.007,2.374,2.91)
            var chatter := whisper*(.19+.156*sin(phase*8.))
            head.position += Vector3(-.111,-.073,.072)*whisper
            head.rotation += Vector3(.071*whisper,.259*whisper,.193*whisper)
            pieces.Chin.rotation.x += chatter
            pieces.WingL.rotation.z -= .438*whisper
            look.x = -.229*watch+.238*nod
            lids = .641-.158*whisper
            right = .891+.461*whisper
        "Meena":
            head.rotation += Vector3(.349*turn,.341*turn,-.254*turn)
            head.position.y -= .071*turn
            pieces.WingR.rotation.z += .216*nod
            pieces.Chin.rotation.x += .116*nod
            look = Vector2(.245*watch,-.34*watch)
            lids = .633-.106*turn
            left = 1.+.363*turn
        "Tina":
            var second := beat(t,1.179,1.341,2.42,3.032)
            var startle := beat(t,.454,.691,.784,1.051)
            head.rotation.y -= .601*startle+.849*second
            head.position.y += .077*second
            head.rotation.z += .208*second
            pieces.Chin.rotation.x += .286*second
            wings(second*(.612+.298*snap))
            look.x = -.337*watch
            lids = .712+.269*second
            close = maxf(close,blink(t,.989))
        "Theophilus":
            var listen := beat(t,.512,.897,2.187,2.773)
            lids = .626+.207*listen
            right = 1.-.211*listen
            var count_in := .5-.5*cos(phase*5.)
            head.rotation += Vector3(.081*count_in,-.875*listen,.151*listen)
            pieces.Record.rotation.z += .14*count_in
            pieces.Record.position.y += .035*count_in
            pieces.WingR.rotation.z += .19*count_in
            look.x = -.197*watch
            close = maxf(close,blink(t,2.35))
        "Flops":
            var hide := 1.-beat(t,.417,1.285,2.439,2.864)
            head.position.y += .05-.214*hide
            lids = .739-.218*hide
            head.rotation.z += .141*turn
            pieces.Book.position += Vector3(0.,-.058+.483*hide,.373+.047*hide)
            pieces.Book.rotation.z += .186*hide
            pieces.EarL.rotation.z += .19*hide
            pieces.EarR.rotation.z -= .138*nod
            look = Vector2(-.217*watch,-.031-.225*hide)
            close = maxf(close,blink(t,2.768))
        "Greta":
            var lift := beat(t,.434,.971,1.216,1.442)
            var plant := beat(t,1.313,1.483,1.552,1.842)
            pieces.Spade.position.y += .175*lift
            pieces.Grip.position.y += .175*lift
            head.position.y -= .071*plant+.064*nod
            head.rotation.x += .121*plant+.248*nod
            lids = .758+.109*plant
            head.rotation.y += .147*turn
            look = Vector2(.212*watch,-.251*watch)
            close = maxf(close,blink(t,2.607))
        "Cameo":
            var bow := beat(t,1.016,1.673,2.376,3.079)
            lids = .691
            right = 1.21-.37*turn
            pieces.BrowL.position.y += .032*watch
            var flourish := beat(t,.349,1.272,2.439,3.414)
            pieces.Tail.rotation.y += .511*flourish
            pieces.Tail.rotation.z -= .269*flourish
            head.position += Vector3(.094,-.27,.264)*bow
            head.rotation += Vector3(.525*bow,.285*turn,-.22*bow)
            pieces.Scarf.position.y -= .069*bow
            pieces.Coat.scale.y *= 1.-.108*bow
            pieces.DropL.rotation.z += .37*bow
            pieces.DropR.rotation.z += .37*bow
            close = maxf(close,bow)
            look.x = .159*watch
        "Salazar":
            var taste := beat(t,1.613,1.806,2.371,2.526)
            pieces.Neck.rotation.z += .213*turn
            pieces.Neck.rotation.y -= .224*turn
            pieces.Tail.rotation.x += .241*sin(phase*3.)
            head.rotation += Vector3(.142*taste,.462*turn,-.127*turn)
            pieces.Tongue.visible = taste>.018
            pieces.Tongue.scale *= .01+taste*(.883+.118*sin(phase*13.))
            pieces.Tongue.rotation.x += .227*sin(phase*13.)
            look.x = .357*watch-.191
            lids = .469+.191*taste
    for i in 2:
        eyes[i].set_shader_parameter("gaze",look)
        eyes[i].set_shader_parameter("open",lids*(left if i==0 else right)*(1.-close))
    floor_paint.set_shader_parameter("footprint",Vector2(actor.position.x,.129))

func run() -> void:
    stage()
    var args := OS.get_cmdline_user_args()
    var out := ProjectSettings.globalize_path("res://../studies/cast/")
    DirAccess.make_dir_recursive_absolute(out)
    for who: String in SHOTS:
        if args.has("--only") and not args.has(who): continue
        portrait(who)
        var folder := ProjectSettings.globalize_path("res://../studies/.frames/cast/"+who+"/")
        DirAccess.make_dir_recursive_absolute(folder)
        var poster: int = SHOTS[who][3]
        var stills := args.has("--stills")
        for i in range(-2,1 if stills else FPS*LENGTH):
            var frame := poster if stills else maxi(i,0)
            pose(float(frame)/FPS)
            await RenderingServer.frame_post_draw
            if i < 0: continue
            var image := root.get_texture().get_image()
            if frame == poster and image.save_jpg(out+who.to_lower()+".jpg",.967) != OK:
                quit(1)
                return
            if not stills and image.save_jpg(folder+"frame_%03d.jpg"%frame,.987) != OK:
                quit(1)
                return
        print("Captured ",who)
    quit()
