extends RefCounted
## One stop on the tour. A place names its shots, where Charlie sits and its lamps, and moves
## its own parts. Times are in seconds and every pose is a pure function of them, so any
## moment can be captured or replayed. Positions are Godot's: Blender's (x, y, z) is (x, z, -y).

## Shown on the strip, and what the mischief button says.
var title := ""
var mischief := ""
## Seconds the mischief takes. It starts and ends in the resting pose.
var length := 4.
## Camera moves as [focus, pitch, pan, width]. The first is the wide shot. "Close" frames the mischief.
var shots := {"Wide": [Vector3(0,1.05,0),34.,-22.5,12.6]}
## Where Charlie sits, and the way he faces in degrees. Zero looks at the camera's side of the set.
var spot := Vector3.ZERO
var facing := -14.
## Lamps as Vector4(x, y, z, reach), six at most. They come up as the evening does.
var lamps: Array[Vector4] = []
## How much leaf shade drifts over the ground, and the evening that dawn, day and dusk map to.
var dapple := 1.
var evenings := Vector3(-1,0,1)

var parts := {}
var rest := {}

## A part of the model, by name.
func part(name_: String) -> Node3D:
    return parts[name_]

## Remembers every part and its resting pose.
func enter(model: Node3D) -> void:
    for node: Node in model.find_children("*","Node3D",true,false):
        parts[str(node.name)]=node
        rest[node]=node.transform

func pose(time: float, action: float) -> void:
    for node: Node3D in rest: node.transform=rest[node]
    idle(time)
    if action>=0.: act(action)

## Small movements that never stop. Starts from the resting pose every frame.
func idle(_time: float) -> void: pass

## The mischief, on top of idle, for 0 <= t < length.
func act(_t: float) -> void: pass

## Where Charlie looks during the mischief, worked out without moving any part: yaw to his left and pitch down, in radians.
func gaze(_t: float) -> Vector2: return Vector2.ZERO

## Dust from impacts, as [place, seconds since]. Ages outside 0 to .44 draw nothing.
func dust(_t: float) -> Array: return []

## Rises over a..b, holds, and falls over c..d.
static func beat(t: float, a: float, b: float, c: float, d: float) -> float:
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

## A ringing wobble that starts at `at` and dies away.
static func ring(t: float, at: float, speed := 16., fade := 4.) -> float:
    return sin((t-at)*speed)*exp(-(t-at)*fade) if t>at else 0.

## A ball's height after it lands at `at`, bouncing lower each time.
static func bounce(t: float, at: float, height: float, speed := 9., fade := 3.) -> float:
    return absf(sin((t-at)*speed))*exp(-(t-at)*fade)*height if t>at else 0.
