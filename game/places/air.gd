extends Node2D
## Flat drawings over the places, on twos: flecks in the sun, fireflies at night, dust from impacts.
var camera: Camera3D
var clock := 0.
var night := 0.
var bursts := []

func pose(cam: Camera3D, time: float, evening: float, dust: Array) -> void:
    camera=cam
    clock=time
    night=evening
    bursts=dust
    queue_redraw()

func _draw() -> void:
    if not camera: return
    var unit := get_viewport_rect().size.y/camera.size
    for i in 30:
        var n := float(i)
        var at := Vector3(sin(n*614.)*5.5+cos(n+clock*.42)*.26,1.36+sin(clock*.7+n*47.)*.81,cos(n*141.)*3.+sin(n+clock*.31)*.28)
        var glow := pow(maxf(0.,sin(clock*1.83+n*96.)),3.)
        var p := camera.unproject_position(at)
        var r := (.012+.012*night)*unit
        draw_circle(p,r*2.6,Color(1.,.85,.33,.16*glow*night))
        draw_circle(p,r,Color(1.,.924,.621,glow*(.384+.55*night)))
    for burst in bursts: _puff(burst[0],burst[1],unit)

func _puff(at: Vector3, age: float, unit: float) -> void:
    if age<0. or age>.436: return
    var u := floorf(age*12.)/5.263
    var base := camera.unproject_position(at)
    var fade := pow(1.-u,1.3)
    var dark := Color(.72,.53,.44,.72*fade).lerp(Color(.3,.25,.42,.72*fade),night)
    var light := Color(.95,.79,.6,.8*fade).lerp(Color(.5,.42,.56,.8*fade),night)
    # One cloud rolls out to each side and a small one rises between them.
    for side in [-1.,0.,1.]:
        var middle := base+Vector2(side*(.3+.3*sqrt(u)),(-.26 if side==0. else 0.)-.14*u)*unit
        var size := (.12 if side==0. else .19)*(1.+.4*u)*unit
        _cloud(middle,size,side,dark)
        _cloud(middle-Vector2(.12,.16)*size,size*.76,side,light)

func _cloud(middle: Vector2, size: float, turn: float, color: Color) -> void:
    var edge := PackedVector2Array()
    for i in 40:
        var a := i*TAU/40.
        edge.append(middle+Vector2(cos(a),sin(a)*.74)*size*(.8+.24*absf(sin(a*2.5+turn*1.9))))
    draw_colored_polygon(edge,color)
