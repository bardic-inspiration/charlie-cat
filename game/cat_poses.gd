extends RefCounted
## Charlie's pose library. Each one is a whole pose measured from the standing
## model, so any two can be mixed. Scenes add breath, gaze and props on top.
const Pose = preload("res://cat_pose.gd")

## Four square, tail up with a soft hook, the way he comes over to say hello.
static func stand() -> Pose:
    var p := Pose.new()
    p.head=Vector3(0,.03,.02)
    p.head_turn.x=-.07
    p.tail_lift=Vector4(1.02,1.42,1.50,.86)
    return p

## Walking keeps the head lower and further out than standing does.
static func stroll() -> Pose:
    var p := stand()
    p.head=Vector3(0,-.045,.055)
    p.head_turn.x=-.10
    p.tail_lift=Vector4(1.00,1.46,1.56,.80)
    return p

static func trot() -> Pose:
    var p := stand()
    p.head=Vector3(0,.0,.075)
    p.head_turn.x=-.03
    p.chest.y=-.02
    p.hips.y=-.03
    p.tail_lift=Vector4(.60,.78,.52,.10)
    p.ears.assign([Vector2(.10,.05),Vector2(.10,.05)])
    return p

## Belly low, head level with the back, knees and hocks deep. The blades stand
## up over the spine because the elbows cannot get out of the way.
static func stalk() -> Pose:
    var p := Pose.new()
    p.hips=Vector3(0,-.33,.02)
    p.hips_turn.x=-.02
    p.chest=Vector3(0,-.36,.0)
    p.chest_turn.x=.02
    p.head=Vector3(0,-.13,.11)
    p.head_turn.x=-.06
    p.blade.assign([Vector2(0,.045),Vector2(0,.045)])
    p.elbow=.16
    p.knee=.10
    p.tail_lift=Vector4(-.42,-.22,.04,.16)
    p.ears.assign([Vector2(-.10,.04),Vector2(-.10,.04)])
    p.whiskers=.55
    p.lids=.70
    return p

## Haunches gathered under him, chest close to the ground.
static func coil() -> Pose:
    var p := stalk()
    p.hips=Vector3(0,-.40,.15)
    p.hips_turn.x=.10
    p.chest=Vector3(0,-.45,-.03)
    p.chest_turn.x=-.04
    p.head=Vector3(0,-.07,.05)
    p.knee=.22
    p.elbow=.22
    return p

## Upright on his haunches, forelegs straight. The tail lies out to his right
## and hooks up at the end, as it does in the photographs.
static func sit() -> Pose:
    var p := Pose.new()
    p.hips=Vector3(0,-.690,.235)
    p.hips_turn.x=.92
    p.chest=Vector3(0,.045,-.075)
    p.chest_turn.x=.44
    p.head=Vector3(0,.13,.035)
    p.head_turn.x=-.03
    p.paw.assign([Vector3(.055,0,-.09),Vector3(-.055,0,-.075),Vector3(-.140,0,.50),Vector3(.140,0,.50)])
    p.turn=PackedFloat32Array([-.10,.10,-.44,.44])
    p.flat=PackedFloat32Array([0.,0.,1.,1.])
    p.knee=1.15
    p.tail_lift=Vector4(-.35,-.10,.30,1.55)
    p.tail_side=Vector4(-.28,-1.02,-1.62,-1.95)
    p.pouch=Vector3(0,.04,.03)
    return p

## Down on the elbows and haunches to eat or drink. The neck does the rest.
static func feed() -> Pose:
    var p := Pose.new()
    p.hips=Vector3(0,-.30,.05)
    p.hips_turn.x=-.10
    p.chest=Vector3(0,-.475,-.02)
    p.chest_turn.x=-.20
    p.head=Vector3(0,-.18,.10)
    p.head_turn.x=-.80
    p.blade.assign([Vector2(0,.07),Vector2(0,.07)])
    p.elbow=.30
    p.knee=.12
    p.tail_lift=Vector4(-.10,-.12,.10,.42)
    p.ears.assign([Vector2(.22,.06),Vector2(.22,.06)])
    p.pouch=Vector3(0,.03,0)
    return p

## A loaf in the box. One foreleg is folded away, the other lies out in front.
static func loaf() -> Pose:
    var p := Pose.new()
    p.hips=Vector3(.03,-.660,.13)
    p.hips_turn=Vector3(.06,-.10,.05)
    p.chest=Vector3(0,-.590,-.02)
    p.chest_turn=Vector3(.04,.04,0)
    p.bend=.06
    p.head=Vector3(0,.02,-.03)
    p.head_turn=Vector3(-.06,0,0)
    p.paw.assign([Vector3(.12,.050,-.12),Vector3(.10,.0,.30),Vector3(-.10,0,.32),Vector3(.10,0,.32)])
    p.heel=PackedFloat32Array([1.05,0.,0.,0.])
    p.toe=PackedFloat32Array([1.10,0.,0.,0.])
    p.turn=PackedFloat32Array([.5,.10,-.20,.20])
    p.flat=PackedFloat32Array([0.,.86,1.,1.])
    p.knee=.55
    p.elbow=.35
    p.blade.assign([Vector2(0,.05),Vector2(0,.05)])
    p.tail_lift=Vector4(-.62,-.30,-.05,0)
    p.tail_side=Vector4(.45,1.25,2.30,3.00)
    p.pouch=Vector3(0,.07,0)
    return p
