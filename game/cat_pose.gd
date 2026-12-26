extends RefCounted
## One complete pose for Charlie, in his own space: +Z ahead, +Y up, +X his left.
## Everything is an offset from the standing rest pose, so a new pose is neutral
## and two poses can be mixed field by field. Angles are radians.
##
## Turns are (pitch, yaw, roll): nose up, toward his left, left side up.
## Paws run front right, front left, hind right, hind left.

var hips := Vector3.ZERO        # pelvis, measured at the hip joints
var hips_turn := Vector3.ZERO
var chest := Vector3.ZERO       # rib cage, measured between the shoulders
var chest_turn := Vector3.ZERO
var arch := 1.                  # which way a shortened back bows: 1 up, -1 down
var bend := 0.                  # sideways bow of the spine, + toward his left
var head := Vector3.ZERO        # added after the head has ridden the rib cage
var head_turn := Vector3.ZERO   # absolute, so the gaze holds while the body works
var paw: Array[Vector3] = [Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var heel := PackedFloat32Array([0.,0.,0.,0.])   # wrist or hock tipped forward over the toes
var toe := PackedFloat32Array([0.,0.,0.,0.])    # toes pointing down (+) or lifted (-)
var turn := PackedFloat32Array([0.,0.,0.,0.])   # paw turned about the vertical
var flat := PackedFloat32Array([0.,0.,0.,0.])   # 1 rests the whole hind foot or forearm down
var blade: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]  # shoulder blade: swing ahead, rise
var knee := 0.                  # stifles spread, for sitting and crouching
var elbow := 0.                 # elbows spread
var tail_lift := Vector4(.5,.9,1.2,.9)  # elevation at root, lower, upper, tip. 0 trails, PI/2 is up
var tail_side := Vector4.ZERO
var ears: Array[Vector2] = [Vector2.ZERO,Vector2.ZERO]   # swivel back, flatten
var jaw := 0.
var tongue := 0.
var whiskers := 0.
var pouch := Vector3.ZERO
var charm := Vector3.ZERO
var gaze := Vector2.ZERO
var lids := .76
var pupil := .80
var squint := 0.                # one eye narrower than the other
var ground := 0.                # height of whatever he stands on. The tail rests on it

const FIELDS = ["hips","hips_turn","chest","chest_turn","arch","bend","head","head_turn","paw","heel","toe","turn","flat",
    "blade","knee","elbow","tail_lift","tail_side","ears","jaw","tongue","whiskers","pouch","charm","gaze","lids","pupil","squint","ground"]

## The whole pose as one row of numbers, for blending and for key frames.
func pack() -> PackedFloat32Array:
    var a := PackedFloat32Array()
    for f: String in FIELDS: _put(a,get(f))
    return a

static func _put(a: PackedFloat32Array, v) -> void:
    match typeof(v):
        TYPE_FLOAT: a.append(v)
        TYPE_VECTOR2: for i in 2: a.append(v[i])
        TYPE_VECTOR3: for i in 3: a.append(v[i])
        TYPE_VECTOR4: for i in 4: a.append(v[i])
        TYPE_PACKED_FLOAT32_ARRAY: a.append_array(v)
        TYPE_ARRAY: for item in v: _put(a,item)

func unpack(a: PackedFloat32Array):
    var k := 0
    for f: String in FIELDS:
        var v = get(f)
        match typeof(v):
            TYPE_FLOAT:
                set(f,a[k])
                k+=1
            TYPE_VECTOR2:
                set(f,Vector2(a[k],a[k+1]))
                k+=2
            TYPE_VECTOR3:
                set(f,Vector3(a[k],a[k+1],a[k+2]))
                k+=3
            TYPE_VECTOR4:
                set(f,Vector4(a[k],a[k+1],a[k+2],a[k+3]))
                k+=4
            TYPE_PACKED_FLOAT32_ARRAY:
                set(f,a.slice(k,k+v.size()))
                k+=v.size()
            TYPE_ARRAY:
                for i in v.size():
                    if v[i] is Vector3:
                        v[i]=Vector3(a[k],a[k+1],a[k+2])
                        k+=3
                    else:
                        v[i]=Vector2(a[k],a[k+1])
                        k+=2
    return self

func copy():
    return get_script().new().unpack(pack())

## Move this pose toward another one.
func mix(o, w: float):
    if w<=0.: return self
    var a := pack()
    var b: PackedFloat32Array=o.pack()
    w=minf(w,1.)
    for i in a.size(): a[i]+=(b[i]-a[i])*w
    return unpack(a)
