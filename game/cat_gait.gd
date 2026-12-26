extends RefCounted
## Walk and trot. Everything here follows the phase of the four legs, so the
## body can be sampled at any point of any step. Where a paw lands is decided
## by the caller, in the alley. See docs/feline-motion.md for the sources.
##
## A leg's phase runs from 0 at touchdown, through lift-off at `duty`, to 1.
## Paws run front right, front left, hind right, hind left.
const CatPose = preload("res://cat_pose.gd")
const SPAN = 1.110                  # front pad to hind pad when he stands
const WALK_STRIDE = 1.50
const TROT_STRIDE = 2.05
# He puts a hind paw into the print the front paw on that side has just left.
# The print is one stride old less the length of his stance.
const REAR_LEAD = 1.-SPAN/WALK_STRIDE

## Share of the stride a paw spends on the ground. Front paws carry more and
## stay down a little longer.
static func duty(fast: float, i := 0) -> float: return lerpf(.63 if i<2 else .60,.50 if i<2 else .48,fast)
static func stride(fast: float) -> float: return lerpf(WALK_STRIDE,TROT_STRIDE,fast)
static func phase(steps: float, i: int, fast := 0.) -> float:
    return fposmod(steps+.5*(i%2)+(0. if i<2 else lerpf(REAR_LEAD,.5,fast)),1.)

## A trotting hind paw comes down just as the front paw ahead of it leaves, so
## he stands a little longer over the ground to keep them out of each other's way.
static func spread(i: int, fast: float) -> float: return (.045 if i<2 else -.075)*sin(PI*.5*clampf(fast*1.6,0.,1.))
## How far along its way a paw in the air has got. The front ones leave smartly.
static func carry(s: float, fast: float, i: int) -> float:
    return smoothstep(0.,1.,pow(clampf(s,0.,1.),lerpf(.90,.80,fast) if i<2 else lerpf(1.,1.06,fast)))

static func bell(x: float, a: float, b: float, c: float) -> float:
    return smoothstep(a,b,x)*(1.-smoothstep(b,c,x))

## What the trunk does while the legs carry it.
static func body(p: CatPose, steps: float, weight: float, fast: float, turn: float) -> void:
    if weight<=0.: return
    var d := duty(fast)
    var e := duty(fast,2)
    var fore := phase(steps,0,fast)
    var hind := phase(steps,2,fast)
    # +1 as the right leg stands upright under its load, -1 for the left leg.
    var fore_load := cos(TAU*(fore-d*.5))*weight
    var hind_load := cos(TAU*(hind-e*.5))*weight
    # +1 when the right leg reaches ahead.
    var fore_ahead := cos(TAU*(fore-.02))*weight
    var hind_ahead := cos(TAU*(hind-.02))*weight
    # A walk vaults over each straight leg. A trot sinks into it instead.
    var vault := lerpf(.019,-.034,fast)*weight
    var fore_rise := vault*cos(2.*TAU*(fore-d*.5))
    var hind_rise := vault*1.4*cos(2.*TAU*(hind-e*.5))
    p.chest+=Vector3(-.026*fore_load,fore_rise-.012*weight,0.)
    p.chest_turn+=Vector3(.012*weight*sin(2.*TAU*fore),.052*fore_ahead,-.060*fore_load)
    p.hips+=Vector3(-.034*hind_load,hind_rise-.016*weight,0.)
    p.hips_turn+=Vector3(-.014*weight*sin(2.*TAU*hind),.092*hind_ahead,-.075*hind_load)
    p.bend+=turn
    # The blade over a loaded leg is pushed up past the spine. The other one
    # drops and slides forward with the reach.
    for i in 2:
        var side := 1. if i==0 else -1.
        p.blade[i]+=Vector2(.05*side*fore_ahead,.050*side*fore_load+.012*weight)
    # The neck takes that out and puts a smaller, later nod in: two a stride,
    # highest as each front paw reaches for the ground.
    p.head+=Vector3(.45*.026*fore_load,.024*weight*cos(2.*TAU*(fore-.87))-fore_rise,.012*weight*sin(2.*TAU*(fore-.87)))
    p.head_turn+=Vector3(.024*weight*cos(2.*TAU*(fore-.95)),0.,.030*fore_load)
    # Soft things arrive late: belly, moon, and the tail from root to tip.
    var late := func(lag: float) -> float: return cos(TAU*(hind-e*.5-lag))*weight
    p.pouch+=Vector3(.038*late.call(.14),.020*weight*cos(2.*TAU*(hind-e*.5-.11)),0.)
    p.charm+=Vector3(.10*weight*sin(2.*TAU*(fore-.12)),0.,.17*weight*cos(TAU*(fore-d*.5-.16)))
    p.tail_side+=Vector4(.05*late.call(.06),.10*late.call(.14),.15*late.call(.24),.22*late.call(.36))

## Height, wrist and toes of a paw. s is progress through the swing, and size
## scales it down for the little steps he takes to stop.
static func paw(p: CatPose, i: int, ph: float, fast: float, size: float) -> void:
    var front := i<2
    var d := duty(fast,i)
    var s := clampf((ph-d)/(1.-d),0.,1.)
    # The heel peels before the toes leave. They push last.
    var peel := smoothstep(.70*d,d,ph)*(1.-smoothstep(.0,.42,s))
    if front:
        # Fold the wrist early to clear the ground, open it, and set the pads
        # down softly from just above.
        var fold := bell(s,.0,.36,.90)
        p.paw[i].y+=size*(.175+.045*fast)*sin(PI*pow(s,.80))
        p.heel[i]+=size*(.24*peel+(1.02+.22*fast)*fold)
        p.toe[i]+=size*(1.30*bell(s,.0,.27,.72)-.30*bell(s,.66,.88,1.))
    else:
        var fold := bell(s,.0,.50,.94)
        p.paw[i].y+=size*(.135+.075*fast)*sin(PI*pow(s,.78))
        p.heel[i]+=size*(.20*peel+.24*fold)
        p.toe[i]+=size*(1.05*bell(s,.0,.24,.66)-.22*bell(s,.68,.88,1.))
