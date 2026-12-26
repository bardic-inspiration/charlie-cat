extends RefCounted
## Three links per leg plus the rigid pad. Joint order runs from the
## paw to the shoulder/hip, in the walking mesh's local coordinates.
var bind_point := PackedVector3Array()
var rotation := PackedVector4Array()
var length := PackedFloat64Array()
var pose := PackedVector3Array()
var hind_fold: float

func _init(markers: Dictionary, names: Array) -> void:
    for name: String in names:
        var base: Vector3=markers[name].position
        for j in 4:
            var point: Vector3=markers[name.trim_prefix("Cat")+"Joint"+str(j)].position
            bind_point.append(base+point)
            length.append(bind_point[-1].distance_to(bind_point[-2]) if j else 0.)
    rotation.resize(16)
    pose.resize(16)
    var knee := (bind_point[11]-bind_point[10]).angle_to(bind_point[9]-bind_point[10])
    var hock := (bind_point[10]-bind_point[9]).angle_to(bind_point[8]-bind_point[9])
    hind_fold=hock-knee

# In the leg's plane the knee and hock open together. Find the angle
# of the rear foot that keeps their difference close to the standing one.
func _hock(reach: float, foot: float, shin: float, thigh: float, limit: float) -> float:
    var lo := -minf(limit,1.32)
    var hi := 0.
    for j in 10:
        var a := (hi+lo)*.5
        var d := sqrt(reach*reach+foot*foot-2.*reach*foot*cos(a))
        var knee := acos(clampf((shin*shin+thigh*thigh-d*d)/(2.*shin*thigh),-1.,1.))
        var bend := acos(clampf((d*d+shin*shin-thigh*thigh)/(2.*d*shin),-1.,1.))
        var hock := PI+a-atan2(-foot*sin(a),reach-foot*cos(a))-bend
        if hock-knee>hind_fold: hi=a
        else: lo=a
    return (lo+hi)*.5

func solve(i: int, socket_motion: Vector3, toe: Vector3, roll: float, tuck: float, gait: PackedVector4Array) -> void:
    var k := 4*i
    var front := i<2
    var distal := length[k+1]
    var lower := length[k+2]
    var upper := length[k+3]
    var socket := bind_point[k+3]+socket_motion
    var pad := bind_point[k]+toe
    var axis := (socket-pad).normalized()
    var reach := socket.distance_to(pad)
    # Leave a little flex at full extension. Slide the scapula over the
    # chest for a long step. In flight keep the paw in anatomical range.
    var limit := upper+lower+distal-.009
    if reach>limit:
        var glide := minf(reach-limit,.112 if front else .053)
        socket-=axis*glide
        pad=socket-axis*limit
        reach=limit
    var forward := Vector3.RIGHT.cross(axis).normalized()
    var flex := smoothstep(.02,.42,limit-reach)
    # Bound the metapodial angle by the remaining two links' reach.
    var span := upper+lower-.005
    var max_angle := acos(clampf((reach*reach+distal*distal-span*span)/(2.*reach*distal),-1.,1.))
    # On the way forward the wrist folds independently of the pad.
    # Leave some flex in a loaded forearm even after the toes open.
    var angle := -.17-.38*atan2(axis.z,axis.y)+tuck
    if not front:
        angle=_hock(reach,distal,lower,upper,max_angle)+tuck
        # In a deep gather the lifted heel can run into the thigh. Lower
        # it just enough to leave space for the folded knee.
        var folded := upper*upper+lower*lower-2.*upper*lower*cos(deg_to_rad(37.))
        var min_angle := acos(clampf((reach*reach+distal*distal-folded)/(2.*reach*distal),-1.,1.))
        angle=minf(angle,-min_angle)
    angle=clampf(angle,-max_angle,max_angle)
    var ankle := pad+distal*(axis*cos(angle)+forward*sin(angle))
    var line := socket-ankle
    var d := line.length()
    var along := (lower*lower-upper*upper+d*d)/(2.*d)
    var out := sqrt(maxf(0.,lower*lower-along*along))
    var pole := Vector3.RIGHT.cross(line).normalized()*(-1. if front else 1.)
    # Open the elbow or stifle slightly away from the ribs in a crouch.
    pole=pole.rotated(line/d,(-1. if i%2 else 1.)*(1. if front else -1.)*.21*flex)
    pose[k]=pad
    pose[k+1]=ankle
    pose[k+2]=ankle+line*(along/d)+pole*out
    pose[k+3]=socket
    for j in 4:
        var n := k+j
        var q := Quaternion(Vector3.RIGHT,roll)
        if j>0:
            var rest_axis := (bind_point[n]-bind_point[n-1]).normalized()
            q=Quaternion(rest_axis,(pose[n]-pose[n-1]).normalized())
        rotation[n]=Vector4(q.x,q.y,q.z,q.w)
        var shift := pose[n]-bind_point[n]
        var info := roll if j==0 else (bind_point[k].x if j==1 else bind_point[k].z)
        gait[n]=Vector4(shift.x,shift.y,shift.z,info)
