extends RefCounted
## Charlie on stage: the model, its paints and the face. One instance is used
## everywhere, from the walk to the portrait, the box and the sunbath.
const CatRig = preload("res://cat_rig.gd")
const CatPose = preload("res://cat_pose.gd")
const MODEL = preload("res://models/Charlie.glb")

var root: Node3D
var rig: CatRig
var skeleton: Skeleton3D
var parts := {}
var irises: Array[ShaderMaterial] = []   # his left eye, then his right
var pose := CatPose.new()
var cross := 0.                          # eyes turned in toward his own nose

func _init(parent: Node) -> void:
    root=MODEL.instantiate()
    root.name="Charlie"
    parent.add_child(root)
    skeleton=root.find_children("*","Skeleton3D",true,false)[0]
    rig=CatRig.new(skeleton)
    for node: MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
        parts[str(node.name)]=node
        # He reaches well outside the box around his standing pose.
        node.extra_cull_margin=2.
    for i in 2: irises.append(ShaderMaterial.new())

## Fur with its ink line, a plain finish for nose, whiskers and collar, and the
## two eyes. Returns the paints so the caller can apply a look to them.
func dress(nib: ShaderMaterial = null) -> Dictionary:
    var fur := ShaderMaterial.new()
    fur.shader=preload("res://shaders/pigment.gdshader")
    fur.set_shader_parameter("actor",true)
    var trim: ShaderMaterial=fur.duplicate()
    if nib==null: nib=ShaderMaterial.new()
    nib.shader=preload("res://shaders/ink.gdshader")
    fur.next_pass=nib
    trim.set_shader_parameter("detail",true)
    for n: String in parts: parts[n].material_override=fur if n=="CatCoat" else trim
    for i in 2:
        irises[i].shader=preload("res://shaders/eyes.gdshader")
        irises[i].set_shader_parameter("side",-1. if i else 1.)
        var eye: MeshInstance3D=parts["CatEyeR" if i else "CatEyeL"]
        eye.material_override=irises[i]
        eye.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    return {"charlie":fur,"trim":trim,"eye_l":irises[0],"eye_r":irises[1]}

func apply() -> void:
    rig.up=root.basis.inverse()*Vector3.UP
    rig.solve(pose)
    parts.CatTongue.visible=pose.tongue>.03
    for i in 2:
        irises[i].set_shader_parameter("gaze",pose.gaze+Vector2(-cross if i==0 else cross,0.))
        irises[i].set_shader_parameter("open",clampf(pose.lids+(pose.squint if i==0 else -pose.squint),0.,1.))
        irises[i].set_shader_parameter("dilation",pose.pupil)

# --- aiming, worked out before the pose is solved --------------------------------
const SADDLE = Vector3(0,1.015,.435)     # the rib cage turns about this point
const EYES = Vector3(0,.13,.46)          # from the head joint, between the eyes
const MOUTH = Vector3(0,-.085,.590)
const NOSE = Vector3(0,.030,.672)

## Where a point on the head will be in his own space.
func head_point(p: CatPose, from_joint: Vector3) -> Vector3:
    var ribs := CatRig.turned(p.chest_turn)
    var neck: Vector3=SADDLE+p.chest+ribs*(rig.joint.Head-SADDLE)+p.head
    return neck+CatRig.turned(p.head_turn)*from_joint

## Look at a point in his own space. The head takes most of the angle and the
## eyes lead with the rest.
func look(p: CatPose, target: Vector3, w: float, share := .74) -> void:
    if w<=0.: return
    var to := target-head_point(p,EYES)
    var yaw := atan2(to.x,maxf(.05,to.z))
    var pitch := atan2(to.y,Vector2(to.x,to.z).length())
    var head := Vector2(clampf(yaw*share,-1.1,1.1),clampf(pitch*share,-.95,.62))
    p.head_turn.y=lerpf(p.head_turn.y,head.x,w)
    p.head_turn.x=lerpf(p.head_turn.x,head.y,w)
    p.gaze=p.gaze.lerp(Vector2(clampf((yaw-head.x)*1.15,-.36,.36),clampf((pitch-head.y)*1.25,-.36,.34)),w)

## Bring his mouth to a point by moving the neck. Lower the chest first.
func reach_mouth(p: CatPose, target: Vector3, w: float) -> void:
    p.head+=(target-head_point(p,MOUTH))*w

## Soft contact shadows. `body` is the middle of him on the ground, `along`
## the way he lies, `size` half his length and width.
func shade(floor_mat: ShaderMaterial, body: Vector2, along: Vector2, size: Vector2, strength: float, feet: PackedVector3Array) -> void:
    floor_mat.set_shader_parameter("charlie",body)
    floor_mat.set_shader_parameter("body_shadow",Vector3(along.x,along.y,strength))
    floor_mat.set_shader_parameter("body_size",size)
    floor_mat.set_shader_parameter("feet",feet)

## Where each paw is and how close it is to what it stands on.
func contacts(height := 0.) -> PackedVector3Array:
    var feet := PackedVector3Array()
    for i in 4:
        var p := sole(i)
        feet.append(Vector3(p.x,p.z,.741*maxf(0.,1.-3.16*absf(p.y-height))))
    return feet

# --- where things are, in the alley ------------------------------------------
func at(bone_name: String, p: Vector3) -> Vector3:
    return skeleton.global_transform*rig.carried(bone_name,p)

func on_head(from_joint: Vector3) -> Vector3:
    return at("Head",rig.joint.Head+from_joint)

## The bottom of a paw, from the solved pose.
func sole(i: int) -> Vector3:
    var n: String=("Fingers" if i<2 else "Toes")+CatRig.SUFFIX[i%2]
    return at(n,rig.joint[n]*Vector3(1,0,1)+Vector3(0,.004,0))
