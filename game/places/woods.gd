extends "res://places/place.gd"
## The woods. One knock on the oak shakes down leaves and an acorn, and Theophilus plays a record.

const THUMP = .4
const OPEN = 1.75
const SHUT = 5.75
const FALL = 14.
## Where the acorn lands: the tin roof, the ground, then in at Flops' door.
const HOPS = [[.5,Vector3(-2.95,5.9,-2.6)],[.98,Vector3(-2.95,4.31,-2.4)],[1.34,Vector3(-2.9,4.14,-1.9)],[1.58,Vector3(-2.8,4.01,-1.42)],
    [2.32,Vector3(-2.3,.17,-.8)],[2.62,Vector3(-2.1,.17,-1.1)],[2.82,Vector3(-1.95,.2,-1.4)],[3.06,Vector3(-1.72,.25,-2.05)]]

func _init() -> void:
    title="The woods"
    mischief="Request a record"
    length=7.
    facing=-26.
    dapple=.75
    lamps=[Vector4(-3.7,2.9,-1.6,1.7),Vector4(-2.9,.7,-1.4,1.6),Vector4(.4,2.2,-2.9,1.5),Vector4(2.3,2.1,-3.2,1.4),Vector4(2.9,.9,.8,1.5),Vector4(6.3,.9,-1.9,1.5)]
    shots={
        "Wide":[Vector3(0,1.3,0),34.,-22.5,13.2],
        "Bird's-eye":[Vector3(0,.8,-.3),47.,-25.,15.3],
        "Close":[Vector3(-1.8,1.95,-1.2),26.,-16.,8.4],
        "Nook":[Vector3(-3.3,1.1,-1.2),27.,-20.,5.8],
        "Crossing":[Vector3(3.4,.7,-.6),32.,-26.,7.4]}

## The birch's crown frames the shot, but its shade would put out the shutters.
func enter(model: Node3D) -> void:
    super(model)
    part("LeavesBirch").cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func idle(time: float) -> void:
    for i in 5: part("ActGlowJar%d"%i).rotation.z+=.07*sin(time*1.4+i*1.9)
    part("ActTorch").rotation.z+=.05*sin(time*1.1)
    part("ActLadder").rotation.x+=.015*sin(time*.9)
    part("ActEyes").visible=false
    part("ActAcorn").visible=false
    for i in 8: part("ActLeaf%d"%i).visible=false
    for i in 3:
        part("ActNote%d"%i).visible=false
        part("ActChip%d"%i).visible=false

func act(t: float) -> void:
    _knock(t)
    _shake(t)
    _acorn(t)
    # The shutters open a crack, think about it, then swing wide and later clap shut.
    for side in ["L","R"]:
        var late := 0. if side=="L" else .09
        var swing := .16*smoothstep(OPEN,OPEN+.2,t-late)+.84*smoothstep(OPEN+.5,OPEN+.95,t-late)+.05*ring(t,OPEN+.88+late,13.,4.)
        var closing := clampf((t-SHUT+.42-late)/.42,0.,1.)
        swing=swing*(1.-closing*closing)+bounce(t,SHUT+late,.07,14.,7.)+.03*absf(ring(t,THUMP,26.,4.))
        part("ActShutter"+side).rotation.y+=(-2.45 if side=="L" else 2.1)*swing
    part("ActRecord").rotation.y-=TAU*3.*smoothstep(OPEN+.3,SHUT,t)
    var loud := beat(t,OPEN+.7,OPEN+1.1,SHUT-.6,SHUT-.2)
    part("ActHorn").scale*=1.+.06*loud*absf(sin(t*7.))
    for i in 3:
        var u := (t-OPEN-.9-i*.75)/1.7
        var note := part("ActNote%d"%i)
        note.visible=u>0. and u<1.
        if not note.visible: continue
        note.position+=Vector3(1.6*u,.6*u+.13*sin(u*9.+i),.3*u)
        note.rotation.z+=.3*sin(u*8.+i)
        note.scale*=maxf(.01,1.9*minf(1.,sin(u*PI)*1.6))
    _eyes(t)

## The mallet under the sign draws back, hits the block and knocks off a few chips of bark.
func _knock(t: float) -> void:
    var fall := clampf((t-.27)/(THUMP-.27),0.,1.)
    part("ActKnocker").rotation.z+=1.5*smoothstep(.03,.24,t)*(1.-fall*fall)+bounce(t,THUMP,.3,10.,5.)
    var u := t-THUMP
    for i in 3:
        var chip := part("ActChip%d"%i)
        chip.visible=u>0. and u<.62
        if not chip.visible: continue
        chip.position+=Vector3([-1.1,.3,1.3][i]*u,[2.1,3.1,2.5][i]*u-.5*FALL*u*u,(.5+.3*i)*u)
        chip.rotation+=Vector3(9.,0,7.+3.*i)*u
        chip.scale*=maxf(.01,1.-smoothstep(.5,.62,u))

## The crown leans in, takes the thump and lets a few leaves go.
func _shake(t: float) -> void:
    var lean := beat(t,.05,.3,.34,.46)
    for name_ in ["West","Mid","East"]:
        var crown := part("ActLeaves"+name_)
        crown.rotation.z+=.1*ring(t,THUMP,19.,2.6)-.05*lean
        crown.position.y-=.12*lean+.14*ring(t,THUMP,23.,3.)
    part("ActLeavesSide").rotation.z+=.09*ring(t,THUMP,17.,2.2)-.03*lean
    part("ActHouse").rotation.z+=.03*ring(t,THUMP,21.,3.5)
    part("ActTorch").rotation.z+=.3*ring(t,THUMP,6.5,.9)
    part("ActLadder").rotation.x-=.1*ring(t,THUMP,5.5,1.)
    for i in 5: part("ActGlowJar%d"%i).rotation.z+=.45*ring(t,THUMP+.04*i,8.,1.1)
    for i in 8:
        var u := (t-THUMP-.1-.17*i)/(2.6+.2*(i%3))
        var leaf := part("ActLeaf%d"%i)
        leaf.visible=u>0. and u<1.
        if not leaf.visible: continue
        var down := minf(1.,u*1.12)
        leaf.position+=Vector3(.45*sin(down*9.+i)+.3*down,-(leaf.position.y-.05)*down+.12*sin(down*18.+i)*(1.-down),0)
        leaf.rotation+=Vector3(.7*sin(down*11.+i),down*5.+i,.8*cos(down*9.+i))*(1.-.8*down)
        leaf.scale*=maxf(.01,smoothstep(0.,.06,u)*(1.-smoothstep(.93,1.,u)))

func _acorn(t: float) -> void:
    part("ActDoor").rotation.y-=.16*ring(t,HOPS[-1][0],11.,2.6)
    var acorn := part("ActAcorn")
    acorn.visible=t>HOPS[0][0] and t<HOPS[-1][0]
    if not acorn.visible: return
    var at: Vector3=HOPS[0][1]
    for i in HOPS.size()-1:
        if t>HOPS[i][0]:
            var span: float=HOPS[i+1][0]-HOPS[i][0]
            var u := minf(1.,(t-HOPS[i][0])/span)
            at=HOPS[i][1].lerp(HOPS[i+1][1],u)+Vector3.UP*.5*FALL*span*span*u*(1.-u)
    acorn.position=at
    acorn.rotation+=Vector3(5.*t,0,-4.*t)

## They look at the record, notice Charlie, blink once, nod along and go.
func _eyes(t: float) -> void:
    var wide := beat(t,3.05,3.2,5.,5.14)*(1.-beat(t,4.02,4.12,4.18,4.32))
    var eyes := part("ActEyes")
    eyes.visible=wide>.1
    if not eyes.visible: return
    eyes.position.y+=.012*sin(t*7.)-.05*beat(t,4.42,4.52,4.56,4.68)-.05*beat(t,4.68,4.78,4.82,4.94)
    var noticed := smoothstep(3.52,3.64,t)
    for side in ["L","R"]:
        part("ActEye"+side).scale*=Vector3(1.+.12*(1.-wide),wide*(1.+.1*ring(t,3.64,12.,4.)),1.)
        part("ActPupil"+side).position+=Vector3(lerpf(-.07,.075,noticed),lerpf(-.075,-.055,noticed),0)

func gaze(t: float) -> Vector2:
    var up := -.3*beat(t,.45,.7,1.5,2.)+.14*beat(t,1.6,2.1,2.6,2.95)-.28*beat(t,2.65,3.05,6.,6.6)
    return Vector2(-.58*beat(t,.08,.4,6.1,6.8),up)

func dust(t: float) -> Array:
    return [[Vector3(-1.13,1.16,-2.05),t-THUMP],[Vector3(-3.75,2.62,-1.55),t-SHUT]]
