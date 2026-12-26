extends RefCounted
## Turns a CatPose into bone transforms. No history and no springs, so any
## frame of a performance can be sampled on its own.
##
## What makes it a cat, see docs/charlie-anatomy.md:
## - the back nearly keeps its length. Bring hips and shoulders together and it
##   bows, with a little squash so the belly has somewhere to go.
## - the shoulder blades are only held by muscle. They swing and ride up.
## - stifle and hock open and close together, tied by the calf.
## - the head is aimed in the world. The neck makes up the difference.
const CatPose = preload("res://cat_pose.gd")
const SPINE = ["Lumbar1","Lumbar2","Thorax1","Chest"]
const FORE = ["Scapula","Humerus","Radius","Carpus","Fingers"]
const HIND = ["Femur","Tibia","Metatarsus","Toes"]
const SUFFIX = [".R",".L"]
const TAIL = 9
const SQUASH = .40
## How the skin under the strap is shared out. Printed by art/charlie.py.
const COLLAR = {"Neck1":.15,"Neck2":.47,"Head":.38}

## The front of the chest at heights .60 to 1.10. Printed by art/charlie.py.
const BRISKET = [.494,.768,.860,.898,.932,.990]

var skeleton: Skeleton3D
var id := {}
var names: Array[String] = []
var parent := PackedInt32Array()
var rest: Array[Transform3D] = []       # skeleton space
var inner: Array[Transform3D] = []      # relative to the parent
var world: Array[Transform3D] = []      # the solved pose, skeleton space
var joint := {}                         # rest positions by bone name
var overreach := 0.                     # furthest a paw missed its mark in this pose
var bow := 0.                           # current rise of the back
var up := Vector3.UP                    # the alley's up, in his space. It turns when he rolls over

func _init(from: Skeleton3D) -> void:
    skeleton=from
    for i in skeleton.get_bone_count():
        # The importer swaps the dots in bone names on some versions.
        var n := skeleton.get_bone_name(i).replace("_",".")
        id[n]=i
        names.append(n)
        parent.append(skeleton.get_bone_parent(i))
        inner.append(skeleton.get_bone_rest(i))
        rest.append(rest[parent[i]]*inner[i] if parent[i]>=0 else inner[i])
        world.append(rest[i])
        joint[n]=rest[i].origin

# --- small tools -------------------------------------------------------
static func turned(v: Vector3) -> Basis:
    return Basis(Vector3.UP,v.y)*Basis(Vector3.RIGHT,-v.x)*Basis(Vector3.BACK,v.z)

static func facing(ahead: Vector3, up: Vector3) -> Basis:
    var z := ahead.normalized()
    var x := up.cross(z).normalized()
    return Basis(x,z.cross(x),z)

static func swing(from: Vector3, to: Vector3) -> Basis:
    return Basis(Quaternion(from.normalized(),to.normalized()))

func _put(bone: String, delta: Basis, at: Vector3) -> void:
    var i: int=id[bone]
    world[i]=Transform3D(delta*rest[i].basis,at)

## Where the rest pose point p ends up when it is carried by a bone.
func carried(bone: String, p: Vector3) -> Vector3:
    var i: int=id[bone]
    return world[i]*(rest[i].affine_inverse()*p)

func delta_of(bone: String) -> Basis:
    var i: int=id[bone]
    return world[i].basis*rest[i].basis.inverse()

static func _bezier(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> Vector3:
    var s := 1.-t
    return s*s*s*a+3.*s*s*t*b+3.*s*t*t*c+t*t*t*d

## A curve of fixed length between two ends with given directions. Whatever
## length is left over bows it toward `up`.
func _curve(a: Vector3, d: Vector3, ta: Vector3, td: Vector3, up: Vector3, span: float) -> PackedVector3Array:
    var pts := PackedVector3Array()
    pts.resize(11)
    var lo := 0.
    var hi := span
    var handle := span*.33
    for k in 9:
        var b := 0. if k==0 else .5*(lo+hi)
        var length := 0.
        for i in 11:
            pts[i]=_bezier(a,a+ta*handle+up*b,d-td*handle+up*b,d,i*.1)
            if i: length+=pts[i].distance_to(pts[i-1])
        if k==0 and length>=span:
            bow=0.
            return pts
        if length<span: lo=b
        else: hi=b
        bow=b
    return pts

static func _along(pts: PackedVector3Array, f: float) -> Vector3:
    var total := 0.
    for i in range(1,pts.size()): total+=pts[i].distance_to(pts[i-1])
    var want := f*total
    for i in range(1,pts.size()):
        var d := pts[i].distance_to(pts[i-1])
        if want<=d or i==pts.size()-1: return pts[i-1].lerp(pts[i],minf(1.,want/maxf(d,1e-5)))
        want-=d
    return pts[-1]

# --- the whole cat --------------------------------------------------------
func solve(p) -> void:
    overreach=0.
    world[id.Root]=rest[id.Root]
    _trunk(p)
    _neck(p)
    for i in 2: _fore(p,i)
    for i in [2,3]: _hind(p,i)
    _tail(p)
    _small(p)
    for i in names.size():
        var q := parent[i]
        skeleton.set_bone_pose(i,world[q].affine_inverse()*world[i] if q>=0 else world[i])

func _trunk(p) -> void:
    # Rotate the pelvis about the hip joints and the ribs about the shoulders,
    # where the legs actually hold them.
    var hub: Vector3=joint["Femur.L"]*Vector3(0,1,1)
    var turn := turned(p.hips_turn)
    var hips := Transform3D(turn,hub+p.hips-turn*hub)
    _put("Pelvis",turn,hips*joint.Pelvis)
    var saddle: Vector3=joint["Humerus.L"]*Vector3(0,1,1)+Vector3(0,0,-.22)
    turn=turned(p.chest_turn)
    var ribs := Transform3D(turn,saddle+p.chest-turn*saddle)
    var a := hips*Vector3(joint.Lumbar1)
    var d := ribs*Vector3(joint.Chest)
    var full := 0.
    for i in 3: full+=joint[SPINE[i]].distance_to(joint[SPINE[i+1]])
    var up := (hips.basis.y+ribs.basis.y).normalized()
    if p.arch<0.: up=-up
    # An arc of this length over this chord leaves its ends at a known angle.
    # Leaning them that way first spreads the bend over every joint.
    # Close to straight, discs and muscle give a little, so the back rounds
    # gradually instead of popping into a bow.
    var chord := (d-a).normalized()
    # Part of a deep gather is squash. All bow would fold the belly in two.
    var short := .012*log(1.+exp(minf(40.,(1.-a.distance_to(d)/full)/.012)))
    short*=1.-SQUASH*smoothstep(.02,.12,short)
    var span := a.distance_to(d)/(1.-short)
    var slack := 2.45*sqrt(short)
    var ta := hips.basis.z.slerp((chord*cos(slack)+up*sin(slack)).normalized(),.62*minf(1.,slack*2.))
    var td := ribs.basis.z.slerp((chord*cos(slack)-up*sin(slack)).normalized(),.62*minf(1.,slack*2.))
    var pts := _curve(a,d,ta,td,up,span)
    if absf(p.bend)>.001:
        for i in 11: pts[i]+=ribs.basis.x*p.bend*sin(PI*i*.1)
    var at: Array[Vector3]=[a]
    var f := 0.
    for i in 2:
        f+=joint[SPINE[i]].distance_to(joint[SPINE[i+1]])/full
        at.append(_along(pts,f))
    at.append(d)
    for i in 3:
        var u := (i+.5)/3.
        var twist := hips.basis.y.slerp(ribs.basis.y,u)
        var home: Vector3=joint[SPINE[i+1]]-joint[SPINE[i]]
        _put(SPINE[i],facing(at[i+1]-at[i],twist)*facing(home,Vector3.UP).inverse(),at[i])
    _put("Chest",ribs.basis,d)

func _neck(p) -> void:
    var look := turned(p.head_turn)
    var base := carried("Chest",joint.Neck1)
    var at: Vector3=carried("Chest",joint.Head)+p.head
    var span: float=joint.Neck1.distance_to(joint.Neck2)+joint.Neck2.distance_to(joint.Head)
    var gap := at-base
    # Muscle and fur stretch a little past the bones, then the head comes along.
    if gap.length()>span*1.16: at=base+gap.normalized()*span*1.16
    if gap.length()<span*.55: at=base+gap.normalized()*span*.55
    var ta := delta_of("Chest")*Vector3(joint.Neck2-joint.Neck1).normalized()
    var td := (look*Vector3(joint.Head-joint.Neck2)).normalized().slerp((at-base).normalized(),.45)
    var keep := bow
    var pts := _curve(base,at,ta,td,delta_of("Chest").y,span)
    bow=keep
    var mid := _along(pts,joint.Neck1.distance_to(joint.Neck2)/span)
    var ribs := delta_of("Chest")
    _put("Neck1",facing(mid-base,ribs.y.slerp(look.y,.3))*facing(joint.Neck2-joint.Neck1,Vector3.UP).inverse(),base)
    _put("Neck2",facing(at-mid,ribs.y.slerp(look.y,.68))*facing(joint.Head-joint.Neck2,Vector3.UP).inverse(),mid)
    _put("Head",look,at)

## Bend of a two-bone limb. Returns the middle joint.
func _hinge(a: Vector3, c: Vector3, upper: float, lower: float, pole: Vector3) -> Vector3:
    var line := c-a
    var d := clampf(line.length(),absf(upper-lower)+.004,upper+lower-.0005)
    var ahead := line.normalized()
    var along := (upper*upper-lower*lower+d*d)/(2.*d)
    var out := sqrt(maxf(0.,upper*upper-along*along))
    return a+ahead*along+(pole-ahead*pole.dot(ahead)).normalized()*out

func _fore(p, i: int) -> void:
    var t: String=SUFFIX[i]
    var side := 1. if i else -1.
    var top: Vector3=joint["Scapula"+t]
    var shoulder: Vector3=joint["Humerus"+t]
    var elbow: Vector3=joint["Radius"+t]
    var wrist: Vector3=joint["Carpus"+t]
    var ball: Vector3=joint["Fingers"+t]
    var ribs := delta_of("Chest")
    var pad: Vector3=ball+p.paw[i]
    var upper := shoulder.distance_to(elbow)
    var lower := elbow.distance_to(wrist)
    # The blade follows the arm: it swings with the reach and rides up when
    # the leg takes weight or the elbow is pushed above it in a crouch.
    var local := ribs.inverse()*(pad-carried("Chest",ball))
    var reach: float=clampf(local.z*.50,-.40,.46)+p.blade[i].x
    var rise: float=p.blade[i].y+clampf(local.y*.24,-.03,.085)
    var hub := top.lerp(shoulder,.30)
    var arm := Basis(Vector3.RIGHT,-reach)
    var place := func(v: Vector3) -> Vector3:
        return carried("Chest",hub+arm*(v-hub)+Vector3(-side*.10*maxf(0.,rise),rise,0.))
    var s: Vector3=place.call(shoulder)
    var foot := Basis(Vector3.UP,p.turn[i])
    var tip := pad
    # Unloaded, the wrist lines up with the forearm. `heel` adds to that.
    var lean: float=atan2(s.z-pad.z,s.y-pad.y)*.62+p.heel[i]
    lean=lerpf(lean,-1.42,p.flat[i])
    var w := pad+foot*(Basis(Vector3.RIGHT,lean)*(wrist-ball))
    var far := s.distance_to(w)-(upper+lower)*.995
    if far>0.:
        var glide := (w-s).normalized()*minf(far,.075)
        s+=glide
        far=s.distance_to(w)-(upper+lower)*.995
        if far>0.:
            overreach=maxf(overreach,far)
            var back := (s-w).normalized()*far
            w+=back
            tip+=back
    var pole := ribs*Vector3(side*(.16+p.elbow),-.12,-1.)
    var e := _hinge(s,w,upper,lower,pole)
    var blade := ribs*arm
    _put("Scapula"+t,blade,place.call(top))
    var arm_turn := swing(blade*(elbow-shoulder),e-s)*blade
    _put("Humerus"+t,arm_turn,s)
    var ray := swing(arm_turn*(wrist-elbow),w-e)*arm_turn
    _put("Radius"+t,ray,e)
    _put("Carpus"+t,foot*Basis(Vector3.RIGHT,lean),w)
    _put("Fingers"+t,foot*Basis(Vector3.RIGHT,p.toe[i]),tip)

func _hind(p, i: int) -> void:
    var t: String=SUFFIX[i-2]
    var side := 1. if i==3 else -1.
    var hip: Vector3=joint["Femur"+t]
    var stifle: Vector3=joint["Tibia"+t]
    var hock: Vector3=joint["Metatarsus"+t]
    var ball: Vector3=joint["Toes"+t]
    var seat := delta_of("Pelvis")
    var s := carried("Pelvis",hip)
    var pad: Vector3=ball+p.paw[i]
    var thigh := hip.distance_to(stifle)
    var shin := stifle.distance_to(hock)
    var foot := Basis(Vector3.UP,p.turn[i])
    var shank := hock-ball
    var knee0 := (hip-stifle).angle_to(hock-stifle)
    var hock0 := (stifle-hock).angle_to(ball-hock)
    var pole := seat*Vector3(side*(.14+p.knee),.10,1.)
    # Find the foot angle at which stifle and hock have opened by the same
    # amount. The calf muscle crosses both joints, so neither moves alone.
    var lo := -1.38
    var hi := 1.15
    var lean := 0.
    for k in 11:
        lean=.5*(lo+hi)
        var h := pad+foot*(Basis(Vector3.RIGHT,lean)*shank)
        var d := minf(s.distance_to(h),thigh+shin-.001)
        var open := acos(clampf((thigh*thigh+shin*shin-d*d)/(2.*thigh*shin),-1.,1.))-knee0
        var n := _hinge(s,h,thigh,shin,pole)
        var bent := (n-h).angle_to(pad-h)-hock0
        if open*1.05>bent: lo=lean
        else: hi=lean
    lean=lerpf(lean+p.heel[i],-1.36,p.flat[i])
    var h := pad+foot*(Basis(Vector3.RIGHT,lean)*shank)
    var tip := pad
    var far := s.distance_to(h)-(thigh+shin)*.995
    if far>0.:
        overreach=maxf(overreach,far)
        var back := (s-h).normalized()*far
        h+=back
        tip+=back
    var n := _hinge(s,h,thigh,shin,pole)
    var femur := swing(seat*(stifle-hip),n-s)*seat
    _put("Femur"+t,femur,s)
    var tibia := swing(femur*(hock-stifle),h-n)*femur
    _put("Tibia"+t,tibia,n)
    _put("Metatarsus"+t,foot*Basis(Vector3.RIGHT,lean),h)
    _put("Toes"+t,foot*Basis(Vector3.RIGHT,p.toe[i]),tip)

static func _spread(v: Vector4, u: float) -> float:
    # Catmull-Rom through root, lower, upper and tip values.
    var x := clampf(u,0.,1.)*3.
    var i := mini(int(x),2)
    var t := x-i
    var a := v[maxi(0,i-1)]
    var b := v[i]
    var c := v[i+1]
    var d := v[mini(3,i+2)]
    return b+.5*t*((c-a)+t*((2.*a-5.*b+4.*c-d)+t*(3.*b-a-3.*c+d)))

func _tail(p) -> void:
    var seat := delta_of("Pelvis")
    # The root goes with the pelvis. Further out it finds its own level.
    var level := Basis(Vector3.UP,p.hips_turn.y)
    var at := carried("Pelvis",joint.Tail0)
    for i in TAIL:
        var u := i/(TAIL-1.)
        var frame := Basis(Quaternion(seat.orthonormalized()).slerp(Quaternion(level),smoothstep(0.,.5,u)))
        # Sideways is measured across the tail itself, so it curls around him
        # when it lies on the ground and leans when it stands up. Far round,
        # it is a compass bearing, so the tip can still hook upward.
        var lift := _spread(p.tail_lift,u)
        var round_ := _spread(p.tail_side,u)
        var across := Vector3(0.,cos(lift),sin(lift)).lerp(Vector3.UP,smoothstep(.6,1.25,absf(round_))).normalized()
        var delta := frame*Basis(across,-round_)*Basis(Vector3.RIGHT,lift)
        var n := "Tail%d"%i
        var next: Vector3=joint["Tail%d"%(i+1)] if i<TAIL-1 else joint[n]+Vector3(0,-.012,-.163)
        var link: Vector3=delta*(next-joint[n])
        # It lies along the ground instead of passing through it.
        var tall := link.dot(up)
        var low: float=p.ground+.088-.018*u-(at.dot(up)+tall)
        if low>0.:
            var y := clampf(tall+low,-.16,.16)
            var laid := (link-up*tall).normalized()*sqrt(maxf(0.,link.length_squared()-y*y))+up*y
            delta=swing(link,laid)*delta
            link=laid
        _put(n,delta,at)
        at+=link

## How far a point is inside the front of the chest.
func _depth(ribs: Transform3D, p: Vector3) -> float:
    var q := ribs.affine_inverse()*p
    var k := clampf((q.y-.60)*10.,0.,5.)
    var i := mini(int(k),4)
    return maxf(0.,lerpf(BRISKET[i],BRISKET[i+1],k-i)-q.z)

func _small(p) -> void:
    var skull := delta_of("Head")
    for i in 2:
        var t: String=SUFFIX[i]
        var side := 1. if i else -1.
        var e: Vector2=p.ears[i]
        _put("Ear"+t,skull*Basis(Vector3.UP,side*e.x)*Basis(Vector3.BACK,-side*e.y)*Basis(Vector3.RIGHT,-.35*e.y),carried("Head",joint["Ear"+t]))
        _put("Whisker"+t,skull*Basis(Vector3.UP,-side*.45*p.whiskers),carried("Head",joint["Whisker"+t]))
    var jaw := skull*Basis(Vector3.RIGHT,p.jaw)
    _put("Jaw",jaw,carried("Head",joint.Jaw))
    var tongue := jaw
    var i: int=id.Tongue
    world[i]=Transform3D(tongue*Basis(Vector3.RIGHT,.5*p.tongue)*rest[i].basis.scaled(Vector3.ONE*maxf(.02,minf(1.,p.tongue*1.4))),carried("Jaw",joint.Tongue))
    # The strap is stitched to whatever the skin beneath it is doing.
    var q := Quaternion(0,0,0,0)
    var at := Vector3.ZERO
    var skin := Basis(Vector3.ZERO,Vector3.ZERO,Vector3.ZERO)
    for b: String in COLLAR:
        var r := Quaternion(delta_of(b).orthonormalized())
        if q.dot(r)<0.: r=-r
        q+=r*COLLAR[b]
        at+=carried(b,joint.Collar)*COLLAR[b]
        for k in 3: skin[k]+=delta_of(b)[k]*COLLAR[b]
    var strap := Basis(q.normalized())
    # Tuck his chin and the chest would swallow strap and moon. Ride over it.
    var ribs: Transform3D=world[id.Chest]*rest[id.Chest].affine_inverse()
    var hook: Vector3=at+strap*(joint.Charm-joint.Collar)
    var buried := _depth(ribs,hook)
    at+=ribs.basis.z*minf(buried,.10)*.7
    hook+=ribs.basis.z*buried
    # Skin between bones that turn apart draws in. The strap has to follow.
    var home: Basis=rest[id.Collar].basis
    var fit := home.inverse()*(strap.inverse()*skin)*home
    _put("Collar",strap,at)
    world[id.Collar].basis=world[id.Collar].basis*Basis.from_scale(Vector3(fit.x.x,fit.y.y,fit.z.z).clampf(.55,1.))
    # The moon hangs. It keeps to gravity more than to the collar.
    var hang := Basis(strap.get_rotation_quaternion().slerp(Quaternion(Basis(Vector3.UP,p.chest_turn.y)),.72))
    hang*=Basis.from_euler(p.charm)
    buried=_depth(ribs,hook+hang*Vector3(0,-.20,-.03))
    hang=Basis(ribs.basis.x,-minf(1.5,buried*4.6))*hang
    _put("Charm",hang,hook)
    _put("Pouch",delta_of("Lumbar1").slerp(delta_of("Lumbar2"),.5),carried("Lumbar1",joint.Pouch)+p.pouch)
