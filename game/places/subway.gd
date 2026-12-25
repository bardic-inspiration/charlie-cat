extends "res://places/place.gd"
## 39th Ave station. The express doesn't stop here, but it's worth waiting for.
const ENTERS = 2.1
const SPEED = 12.5
const RUN = 31.8
const LEAVES = ENTERS+RUN/SPEED
## When each lamp dips before the train, as [lamp, start, end].
const DIPS = [[1,.55,.68],[0,.8,.9],[2,.86,1.02],[0,1.,1.12],[1,1.3,1.38],[0,1.55,1.75],[2,1.62,1.7]]
## How each sheet flies: when it lifts and lands, how high, how far along and how far back, and its turns.
const FLIGHTS = [
    [2.5,6.2,2.7,-1.1,1.1,2.],
    [3.,5.7,1.2,-1.6,-.3,-1.],
    [2.9,6.,1.9,-.15,1.,1.],
    [2.35,5.8,2.1,-1.7,.9,-2.],
]

func _init() -> void:
    title="39th Ave Station"
    mischief="Wait for the train"
    length=8.
    dapple=0.
    evenings=Vector3(.35,.45,.9)
    # Three hanging lamps, the pair over the name, the one over the poster, and the train's headlight.
    lamps=[Vector4(.47,1.9,-.3,3.5),Vector4(-4.7,2.1,-.7,2.7),Vector4(4.7,1.9,-.4,2.9),Vector4(-.1,1.9,-3.9,2.),Vector4(3.2,1.5,-3.9,1.3),Vector4(9.,.5,-3.2,.01)]
    shots={
        "Wide":[Vector3(0,1.2,0),34.,-22.5,12.6],
        "Bird's-eye":[Vector3(0,.8,-.3),47.,-30.,15.3],
        "Close":[Vector3(.8,1.3,-.8),33.,-22.5,11.2],
        "Pump hatch":[Vector3(-2.95,.95,.5),30.,-20.,7.6],
    }

func enter(model: Node3D) -> void:
    super(model)
    part("Skylight").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
    # A lamp throws no shadow on its own pool of light.
    for i in 3:
        part("LampShade%d"%i).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        part("LampGlow%d"%i).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func idle(time: float) -> void:
    for i in 3:
        part("ActLamp%d"%i).rotation.z+=.012*sin(time*.9+i*2.1)
        part("LampGlow%d"%i).visible=true
    for name_ in ["ActTrain","ActTunnelGlow","ActGlintGlow0","ActGlintGlow1","ActGlintGlow2"]: part(name_).visible=false
    part("ActSnack").visible=true
    # The valve swells a drop, lets it go, and starts another.
    var u := fposmod(time,3.1)
    var drip := part("ActDrip")
    var fall := maxf(0.,u-1.6)
    drip.position.y-=4.9*fall*fall
    drip.scale=Vector3.ONE*maxf(.01,smoothstep(0.,1.5,u))
    drip.visible=fall<.8
    _shine(lamps)

func act(t: float) -> void:
    _wind_up(t)
    _rush(t)
    _papers(t)
    _snack(t)

func _shine(lights: Array[Vector4]) -> void:
    for name_ in ["FarWall","PlatformGround","TrainGlow"]:
        (part(name_) as MeshInstance3D).material_override.set_shader_parameter("lamps",lights)

func _wind_up(t: float) -> void:
    var lights := lamps.duplicate()
    for dip in DIPS:
        if t>dip[1] and t<dip[2]:
            lights[dip[0]].w*=.45
            part("LampGlow%d"%dip[0]).visible=false
    # The headlight reaches down the tunnel first, then runs along the wall with the nose.
    var nose := 7.-SPEED*(t-ENTERS)
    var glow := smoothstep(.5,ENTERS+.1,t)
    lights[5]=Vector4(clampf(nose,-9.,6.6-1.2*glow),.5,-3.3,maxf(.01,3.*glow*(1.-smoothstep(LEAVES-1.4,LEAVES-.5,t))))
    _shine(lights)
    var beam := part("ActTunnelGlow")
    beam.visible=t>.3 and t<ENTERS+.6
    if beam.visible: beam.position.x-=1.55*smoothstep(.3,1.9,t)
    for i in 3:
        var u := (t-.55-i*.42)/.85
        var glint := part("ActGlintGlow%d"%i)
        if u<=0. or u>=1.: continue
        glint.visible=true
        glint.position.x-=u*10.5
        glint.scale=Vector3(maxf(.01,1.6*sin(u*PI)),1.,maxf(.01,sin(u*PI)))

func _rush(t: float) -> void:
    if t>ENTERS and t<LEAVES:
        var train := part("ActTrain")
        train.visible=true
        train.position.x-=SPEED*(t-ENTERS)
        train.position.y+=.018*sin(t*31.)
    for i in 3:
        var at: float=ENTERS+.2+[.35,.75,.05][i]
        part("ActLamp%d"%i).rotation.z-=(.26*ring(t,at,5.2,.75)+.03*ring(t,at,19.,1.6))*(1.-smoothstep(6.4,7.8,t))
    part("ActCaseLid").rotation.x+=(.09*ring(t,2.6,13.,1.)-.1*beat(t,2.5,2.9,4.2,5.))*(1.-smoothstep(5.,6.5,t))

func _papers(t: float) -> void:
    var stir := beat(t,.9,2.,2.3,2.7)
    for i in FLIGHTS.size():
        var f: Array=FLIGHTS[i]
        var sheet := part("ActPaper%d"%i)
        sheet.rotation.x+=.1*stir*absf(sin(t*17.+i))
        sheet.position.y+=.05*stir*absf(sin(t*17.+i))
        var u := clampf((t-f[0])/(f[1]-f[0]),0.,1.)
        # Up at once, then down from side to side like a leaf.
        var up := smoothstep(0.,.22,u)*(1.-smoothstep(.2,1.,u))
        var rock := sin((t-f[0])*4.2+i)*up
        sheet.position+=Vector3(f[3]*sin(u*PI)*(1.-.35*u)+.45*rock,f[2]*up,-f[4]*sin(u*PI))
        sheet.rotation.x+=TAU*f[5]*smoothstep(.02,.5,u)+.35*rock
        sheet.rotation.z+=.6*rock
        sheet.rotation.y+=TAU*signf(f[5])*smoothstep(0.,1.,u)*float(i%2)
    # A crumpled page rolls off and rolls back, and so does the cup, which lies on its side
    # and so turns around its narrow end.
    var ball := part("ActPaperBall")
    var away := smoothstep(2.6,3.7,t)*(1.-smoothstep(4.1,6.2,t))
    ball.position+=Vector3(-1.9*away,bounce(t,2.6,.42,8.,1.3)*(1.-smoothstep(4.,4.6,t))+.03*stir*absf(sin(t*13.)),-.25*sin(away*PI))
    ball.rotate_z(1.9*away/.16)
    var roll := .12*stir*sin(t*9.)-1.5*smoothstep(2.4,3.3,t)*(1.-smoothstep(3.9,5.8,t))+.14*ring(t,5.6,7.,2.2)
    part("ActCup").rotation.y+=roll
    part("ActCupRoll").rotate_object_local(Vector3.UP,-roll*7.5)

## The train shakes a snack loose. It takes its time, drops, and the next one shuffles up.
func _snack(t: float) -> void:
    var bag := part("ActSnack")
    if t<5.9:
        bag.rotation.z+=.16*beat(t,2.3,2.6,4.4,4.9)*sin(t*24.)-.34*smoothstep(4.9,5.4,t)
        bag.position.y-=4.9*pow(maxf(0.,t-5.55),2.)
    else:
        bag.visible=t>6.5
        bag.scale=Vector3.ONE*maxf(.01,smoothstep(6.5,6.8,t)+.14*ring(t,6.75,14.,5.))
    part("ActFlap").rotation.x-=.8*absf(ring(t,5.88,9.,3.2))*(1.-smoothstep(7.,7.8,t))

func gaze(t: float) -> Vector2:
    var tunnel := beat(t,.7,1.3,2.2,2.6)
    var chase := beat(t,2.3,2.6,4.3,4.9)
    var side := lerpf(.55,-.6,smoothstep(2.4,3.3,t))
    var clunk := beat(t,5.7,6.,6.9,7.6)
    return Vector2(.55*tunnel*(1.-chase)+side*chase+.5*clunk,-.12*maxf(tunnel,chase)-.05*clunk)
