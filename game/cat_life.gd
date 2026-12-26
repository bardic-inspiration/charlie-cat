extends RefCounted
## Timing shared by every scene, and the things a cat never quite stops doing.
const Pose = preload("res://cat_pose.gd")

## Ease in between a and b, hold, ease out between c and d.
static func beat(t: float, a: float, b: float, c: float, d: float) -> float:
    return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

## An ordinary blink. Lids drop about ten times faster than they come back.
static func blink(t: float) -> float: return beat(t,0.,.05,.08,.32)

## The slow blink of a cat who trusts you: two half blinks, then shut.
static func slow_blink(t: float) -> float:
    return maxf(maxf(.45*beat(t,0.,.18,.22,.46),.55*beat(t,.42,.62,.66,.92)),beat(t,.90,1.25,1.85,2.65))

static func flick(t: float) -> float:
    return sin(17.*t)*exp(-6.5*t) if t>0. else 0.

## Breath, ears, the end of the tail and the odd blink. Returns the blink.
static func alive(p: Pose, t: float, busy := 0.) -> float:
    var breath := sin(2.2*t)
    p.chest.y+=.005*breath*(1.-.6*busy)
    p.pouch.y-=.010*breath
    p.tail_side+=Vector4(.02,.05,.11,.24)*sin(1.31*t+.6*sin(.73*t))
    p.tail_lift.w+=.16*sin(1.9*t+1.)
    p.ears[1].x+=.55*flick(fposmod(t,5.31)-2.2)
    p.ears[0].x+=.45*flick(fposmod(t,7.9)-6.1)
    # Ears hold their bearing while the head turns under them.
    p.ears[0].x+=.18*p.head_turn.y
    p.ears[1].x-=.18*p.head_turn.y
    return blink(fposmod(t,6.78)-.65)
