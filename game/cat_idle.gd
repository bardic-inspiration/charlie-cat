extends RefCounted
## Charlie between adventures: sitting for his portrait, washing, batting the
## can, loafing in the box and lying in the sun. Every pose follows from the
## clocks passed in, so a held frame or a capture shows the same thing twice.
const Pose = preload("res://cat_pose.gd")
const Poses = preload("res://cat_poses.gd")
const Life = preload("res://cat_life.gd")
const REST = preload("res://cat_leap.gd").REST
const SEAT = Vector3(-.463,0,.712)
const SEAT_YAW = .146
const LOOP = 19.2                   # the portrait repeats after this long
const WASH_AT = 6.9                 # when he washes in that loop
const WASH = 4.35                   # how long a wash takes
const WINDUP = .46                  # from the idea to the can moving
const SWAT = 4.45                   # the whole can business
const NAP = 10.4                    # the sunbath repeats after this long
const SIDE = 2.42                   # how far he has rolled over. PI is flat on his back

var charlie
var pose := Pose.new()
var wink := 0.

func _init(actor) -> void:
    charlie=actor

func finish() -> void:
    pose.lids*=1.-wink
    charlie.pose=pose
    charlie.apply()

func _local(p: Vector3) -> Vector3: return charlie.root.transform.affine_inverse()*p

func _paw_to(i: int, at: Vector3) -> void: pose.paw[i]=at-REST[i]

# --- on the paving ---------------------------------------------------------------
## `can` and `friend` are alley positions, `viewer` is the camera.
func seat(t: float, wash: float, swat: float, can: Vector3, friend: Vector3, viewer: Vector3) -> void:
    charlie.root.transform=Transform3D(Basis(Vector3.UP,SEAT_YAW),SEAT)
    var u := fposmod(t,LOOP)
    pose=Poses.sit()
    wink=maxf(Life.blink(u-3.32),Life.blink(u-14.45))
    wink=maxf(wink,.8*Life.blink(u-14.93))
    # Eyes go first and the head follows. That goes for coming back as well.
    var alert := Life.beat(u,1.42,1.90,3.17,3.72)
    var peek := Life.beat(u,1.24,1.36,3.02,3.24)
    var follow := Life.beat(u,11.80,12.30,14.0,14.6)
    var spot := Life.beat(u,11.62,11.74,13.85,14.05)
    var fond := Life.slow_blink(u-4.55)
    charlie.look(pose,_local(viewer),1.,.80)
    var home := pose.head_turn
    var eyes := pose.gaze
    charlie.look(pose,_local(can+Vector3(0,.95,0)),1.)
    var to_can := pose.head_turn
    charlie.look(pose,_local(friend),1.)
    var to_friend := pose.head_turn
    pose.head_turn=home.lerp(to_can,.62*alert).lerp(to_friend,.72*follow)
    pose.gaze=eyes+Vector2(.26,.02)*(peek-.55*alert)+Vector2(.24,.10)*(spot-.45*follow)
    pose.head_turn.z+=.05*sin(t*.62)+.13*alert-.10*follow
    pose.head_turn.x-=.10*fond
    pose.head.y-=.02*fond
    pose.lids=.80+.12*maxf(peek,spot)-.10*Life.beat(u,3.9,4.6,7.2,7.8)
    pose.pupil=.92+.10*peek
    pose.ears[1].x-=.22*peek
    pose.ears[0].x-=.18*spot
    pose.chest.x+=.010*sin(t*.41)
    wink=maxf(wink,fond)
    var bath := wash if wash>=0. else u-WASH_AT
    if swat<0. and bath>=0. and bath<WASH: _wash(bath)
    if swat>=0.: _swat(swat-WINDUP,can,viewer)
    Life.alive(pose,t)               # his blinks here are timed above
    # The tip of the tail keeps time by itself.
    pose.tail_lift.w+=.34*Life.beat(u,2.0,2.3,2.5,3.1)+.28*Life.beat(u,15.7,15.95,16.1,16.7)
    finish()

## A lick is a stroke of the whole head. Then the damp paw goes behind the ear
## and is drawn forward over the cheek, with the head pressing into it.
func _wash(b: float) -> void:
    var up := Life.beat(b,.06,.58,3.62,4.22)
    var licking := Life.beat(b,.45,.70,2.32,2.52)
    var beats := (b-.62)*1.6*TAU
    var stroke := licking*(.5-.5*cos(beats))
    var rub := Life.beat(b,2.40,2.72,3.52,3.86)
    # Two passes. The second starts further back.
    var pass_ := clampf((b-2.72)/.40,0.,1.) if b<3.14 else 1.-smoothstep(3.14,3.22,b)+smoothstep(3.22,3.58,b)
    pass_=smoothstep(0.,1.,clampf(pass_,0.,1.))
    # Three legs carry him now.
    pose.chest+=Vector3(-.055,-.012,.0)*up
    pose.chest_turn.z+=.07*up
    pose.chest_turn.y-=.05*up
    pose.head_turn=pose.head_turn.lerp(Vector3(-.30-.10*stroke,.20,.10),up)
    pose.head+=Vector3(.02,-.10,.03)*up
    pose.head.y-=.020*stroke
    pose.head_turn=pose.head_turn.lerp(Vector3(-.36-.10*pass_,-.10+.10*pass_,.40),rub)
    pose.gaze=pose.gaze.lerp(Vector2(.10,-.26),up)
    var skull := charlie.CatRig.turned(pose.head_turn) as Basis
    var mouth: Vector3=charlie.head_point(pose,charlie.MOUTH+Vector3(.015,-.030-.05*stroke,.085))
    var ear: Vector3=charlie.head_point(pose,Vector3(.262,.330,.150))
    var brow: Vector3=charlie.head_point(pose,Vector3(.330,.170,.330))
    var cheek: Vector3=charlie.head_point(pose,Vector3(.235,-.020,.520))
    var path := ear.lerp(brow,minf(1.,pass_*2.)).lerp(cheek,maxf(0.,pass_*2.-1.))
    var goal := mouth.lerp(path,rub)
    var from: Vector3=REST[1]+pose.paw[1]
    var lift := smoothstep(0.,1.,up)
    # Up along the chest instead of straight through it.
    _paw_to(1,from.lerp(goal,lift)+Vector3(.05,0,.16)*sin(PI*lift))
    pose.heel[1]=lerpf(pose.heel[1],-1.15-.35*rub,lift)
    pose.toe[1]=lerpf(pose.toe[1],-1.15+.5*rub,lift)
    pose.turn[1]=lerpf(pose.turn[1],-.55-.35*rub,lift)
    pose.elbow=.35*up
    pose.jaw=.17*licking
    pose.tongue=licking*(.25+.75*(1.-absf(2.*fposmod(beats/TAU,1.)-1.)))
    pose.ears[1]+=Vector2(.25,.50*(1.-pass_))*rub
    pose.whiskers=.3*rub
    wink=maxf(wink,maxf(.42*licking,rub))
    pose.tail_lift.w-=.3*up

## Notice, shift, wind up, tap. Then he counts the slices and looks at you.
## Zero is the moment the can starts to tip.
func _swat(t: float, can: Vector3, viewer: Vector3) -> void:
    var turn := Life.beat(t,-.44,-.12,2.95,3.62)
    var cock := Life.beat(t,-.26,-.06,-.03,.05)
    var hit := Life.beat(t,-.04,.035,.09,.36)
    var raised := Life.beat(t,-.30,-.10,.12,.52)
    var count := Life.beat(t,.50,.92,1.55,1.98)
    var proud := Life.beat(t,1.72,2.10,3.05,3.5)
    # Haunches stay put. The shoulders swing round over them and the forepaws
    # step across to follow.
    var yaw := .42*turn
    const ARM = .72
    pose.hips_turn.y+=.12*turn
    pose.chest_turn.y+=yaw+.16*hit-.10*cock
    pose.chest+=Vector3(ARM*sin(yaw),-.03*cock-.02*hit,-ARM*(1.-cos(yaw)))
    pose.chest+=Vector3(.16*turn+.12*hit,-.02*turn,-.02*hit)
    pose.hips.x+=.05*turn
    pose.chest_turn.z+=.10*raised
    pose.chest_turn.x-=.10*hit
    var saddle: Vector3=charlie.SADDLE+pose.chest
    var ahead := Vector3(sin(yaw),0,cos(yaw))
    var left := Vector3(cos(yaw),0,-sin(yaw))
    for i in 2:
        var a: Vector3=REST[i]+pose.paw[i]
        var b := saddle+(ahead*.02+left*(.13 if i else -.13))
        b.y=REST[i].y
        var go := clampf((t+.40)/.24,0.,1.) if i==1 else smoothstep(-.3,-.1,t)
        var back := clampf((t-3.24+.22*i)/.34,0.,1.)
        var s := smoothstep(0.,1.,go)*(1.-smoothstep(0.,1.,back))
        var air := sin(PI*go)*float(i==1)+sin(PI*back)
        _paw_to(i,a.lerp(b,s)+Vector3(0,.10*air,0))
        pose.heel[i]+=.6*air
        pose.toe[i]+=.6*air
        pose.turn[i]=lerpf(pose.turn[i],yaw*.9,s)
    # The tap: cocked by the shoulder, out flat, and through. He uses the
    # foreleg on the viewer's side, so his head never hides it.
    var target := _local(can+Vector3(0,.86,0))
    var side := Vector3(.52,0,-.85)
    var wound := saddle+ahead*.42-left*.20+Vector3(0,-.10,0)
    var touch := target-side*.52
    touch.y=.84
    var at := wound.lerp(touch+side*.10*smoothstep(.02,.09,t),hit)
    var foot: Vector3=REST[0]+pose.paw[0]
    _paw_to(0,foot.lerp(at,raised))
    pose.heel[0]=lerpf(pose.heel[0],lerpf(.55,-.62,hit),raised)
    pose.toe[0]=lerpf(pose.toe[0],lerpf(.9,-.25,hit),raised)
    pose.turn[0]=lerpf(pose.turn[0],atan2(side.x,side.z)-.2*cock,raised)
    pose.elbow+=.5*raised
    # Watch the can, then the pizza, then the witness.
    var see := Life.beat(t,-.44,-.18,1.75,2.15)
    var snack := _local(Vector3(.746,.05,.99))
    charlie.look(pose,target+Vector3(-.2,-.10*hit,.2),see*(1.-count),.72)
    charlie.look(pose,snack,count,.80)
    charlie.look(pose,_local(viewer),proud,.84)
    pose.head_turn.z+=.08*cock-.10*hit-.14*proud
    # Eyes and whiskers stay out of the way of whatever he is hitting.
    pose.head+=Vector3(-.12*raised,.05*raised-.03*cock+.02*hit-.05*count,-.10*raised)
    pose.lids=lerpf(pose.lids,.84-.22*cock+.12*hit-.10*proud,turn)
    pose.pupil=lerpf(pose.pupil,.92+.22*cock+.14*count,turn)
    pose.squint=.05*proud
    pose.ears[1]=pose.ears[1].lerp(Vector2(-.12,.02),see)
    pose.ears[0]=pose.ears[0].lerp(Vector2(-.12,.02),see)
    pose.tail_side.w-=.9*cock-1.1*hit
    pose.tail_side.z-=.4*cock-.5*hit
    pose.tail_lift.w+=.5*hit
    wink=maxf(wink*(1.-turn),maxf(Life.blink(t-.06),Life.beat(t,2.30,2.52,2.72,3.05)))

# --- in the clubhouse --------------------------------------------------------------
func box(t: float, house: Transform3D, viewer: Vector3) -> void:
    var floor_ := house.orthonormalized()
    charlie.root.transform=floor_*Transform3D(Basis(),Vector3(-.06,.035,.13))
    pose=Poses.loaf()
    # Head down under the flap, tail wrapped tight against the cardboard.
    pose.head+=Vector3(0,-.165,.03)
    pose.tail_side=Vector4(1.05,1.95,2.75,3.05)
    var b := fposmod(t,8.6)
    # The free paw stretches, spreads, and treads twice before it settles.
    var reach := Life.beat(b,.95,1.80,2.65,3.60)
    var knead := Life.beat(b,3.9,4.2,5.9,6.4)
    var tread := knead*sin((b-3.9)*TAU*.95)
    pose.paw[1]+=Vector3(.015*reach,.030*maxf(0.,tread),.170*reach+.045*tread)
    pose.heel[1]+=.22*maxf(0.,tread)
    pose.toe[1]-=.34*reach-.20*tread
    pose.chest+=Vector3(.02*reach,.006*tread,.035*reach)
    pose.chest_turn+=Vector3(-.03*reach,.05*reach,-.02*tread)
    charlie.look(pose,_local(viewer),.86,.82)
    pose.head_turn+=Vector3(.05*reach,.05*sin(.64*t)-.06*reach,-.09+.05*sin(1.1*t)+.10*reach)
    pose.head+=Vector3(0,-.03*reach,.0)
    pose.gaze+=Vector2(.03*sin(.8*t),-.05*reach)
    pose.pupil=1.04
    pose.lids=.82-.14*knead
    wink=maxf(Life.beat(b,1.55,2.0,2.5,3.1),.62*knead)
    wink=maxf(wink,Life.alive(pose,t)*(1.-knead))
    finish()

# --- in the sun ---------------------------------------------------------------------
## Rolled most of the way onto his back, head to the left of the picture. His
## own up is nearly the ground's down, so paws are placed in the alley instead:
## `ahead` runs up his spine, `near` is toward the viewer.
func nap(t: float, viewer: Vector3, at := Vector3(-.52,0,1.12)) -> void:
    var s := fposmod(t,NAP)
    # A foreleg over the eyes. It slides off, he checks on the world, and it
    # goes back where it was.
    var cover := maxf(1.-smoothstep(3.35,4.45,s),smoothstep(6.55,7.60,s))
    var stretch := Life.beat(s,.60,1.60,2.75,4.10)
    var roll := Life.beat(s,4.1,5.0,6.1,7.2)
    var yaw := -PI*.5-.12
    var frame := Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,SIDE-.22*roll+.05*stretch)
    charlie.root.transform=Transform3D(frame,at+Vector3(0,.33,0)-frame*Vector3(0,.86,-.02))
    var ahead := Vector3(sin(yaw),0,cos(yaw))
    var near := Vector3(-ahead.z,0,ahead.x)
    if near.z<0.: near=-near
    pose=Pose.new()
    pose.ground=-charlie.root.position.y
    # One long curve, from the chin to the far hind foot.
    pose.bend=.08+.05*stretch
    pose.hips_turn=Vector3(.10+.12*stretch,.24,-.06)
    pose.hips=Vector3(.06,0,-.05*stretch)
    pose.chest_turn=Vector3(-.06,-.22-.06*stretch,.08)
    pose.pouch=Vector3(0,.03,0)
    pose.knee=.20
    pose.elbow=.25
    # Spine on the ground from end to end.
    var root_: Transform3D=charlie.root.transform
    var rise := root_.basis.inverse()*Vector3.UP
    var hub: Vector3=charlie.rig.joint["Femur.L"]*Vector3(0,1,1)
    pose.hips+=rise*(.290-(root_*(hub+pose.hips)).y)
    pose.chest+=rise*(.300-(root_*(charlie.SADDLE+pose.chest)).y)
    # Cheek to the paving, crown to the left of the picture, face to whoever
    # is there. Asleep he lets it roll a little further back.
    var to_viewer := (viewer-at).normalized()
    var gaze_ := (to_viewer+Vector3(0,.22*(1.-roll),0)-ahead*.22*(1.-roll)).normalized()
    var crown := ahead+Vector3(0,-.16+.42*roll+.05*sin(.7*t),0)
    var aim := (root_.basis.inverse()*charlie.CatRig.facing(gaze_,crown) as Basis).get_euler(EULER_ORDER_YXZ)
    pose.head_turn=Vector3(-aim.x,aim.y,aim.z)
    pose.head=Vector3.ZERO
    pose.head+=rise*(.335+.015*roll-(root_*charlie.head_point(pose,Vector3(0,.10,.12))).y)-root_.basis.inverse()*(near*.02-ahead*.02)
    var chest: Vector3=root_*(charlie.SADDLE+pose.chest)
    var hips: Vector3=root_*(hub+pose.hips)
    # Far foreleg: over his eyes, or idle in the air while he looks.
    var over: Vector3=root_*charlie.head_point(pose,Vector3(-.05,.330,.520))
    var idle := chest+ahead*.08+near*.16+Vector3(0,.70+.03*sin(1.1*t),0)
    var arm := idle.lerp(over,cover)+(near*.16+Vector3(0,.10,0))*sin(PI*cover)
    _paw_to(1,_local(arm))
    pose.heel[1]=lerpf(.55,-.20,cover)
    pose.toe[1]=lerpf(.65,.10,cover)
    # Near foreleg: thrown out along the paving, clear of his face.
    _paw_to(0,_local(chest-ahead*(.20-.10*stretch)+near*(.66+.05*stretch)+Vector3(0,.150+.085*stretch-chest.y,0)))
    pose.heel[0]=.35-.2*stretch
    pose.toe[0]=.75-.5*stretch
    # Near hind leg long, the other one bent in the air.
    _paw_to(2,_local(hips-ahead*(.84+.08*stretch)+near*(.34-.05*stretch)+Vector3(0,.29-hips.y,0)))
    pose.heel[2]=.30+.30*stretch
    pose.toe[2]=1.10-.7*Life.beat(s,1.4,1.8,2.4,3.0)
    _paw_to(3,_local(hips-ahead*(.52+.26*stretch)+near*.06+Vector3(0,.50-.08*stretch+.02*sin(.9*t),0)))
    pose.heel[3]=.45+.25*stretch
    pose.toe[3]=1.05-.7*Life.beat(s,1.5,1.9,2.4,3.0)
    pose.tail_lift=Vector4(.30,.45,.30,.10)
    pose.tail_side=Vector4(.10,.25,.10,-.55)+Vector4(0,.04,.12,.34)*sin(1.2*t)
    pose.lids=.62+.18*roll
    pose.pupil=.80
    charlie.pose=pose
    wink=maxf(1.-roll,Life.blink(s-5.5))
    pose.ears[0].x+=.5*Life.flick(s-5.2)
    pose.ears[1].x+=.5*Life.flick(s-1.9)
    var breath := sin(2.0*t)
    pose.pouch.y-=.012*breath
    pose.chest.y+=.004*breath
    finish()
