extends Node2D
## Flat drawings on twos over the 3D action, before the broadcast pass.
var camera: Camera3D
var tick := -1
var night := 0.
var clock := 0.
var falling := -1.

func pose(cam: Camera3D, time: float, gag: float, evening: float) -> void:
    camera = cam
    clock = time
    night = evening
    falling = floorf(gag*12.)/12. if gag>0. else -1.
    queue_redraw()

func _star(center: Vector2, radius: float, angle: float, spikes: int, color: Color) -> void:
    var shape := PackedVector2Array()
    for i in range(2*spikes):
        var v := Vector2.from_angle(angle+PI*i/spikes)
        shape.append(center+v*radius*(1. if i%2==0 else .39))
    draw_colored_polygon(shape,color)

func _draw() -> void:
    if not camera: return
    var unit := get_viewport_rect().size.y/camera.size
    # Flecks in the sun and gnats around the lights at night.
    for i in 35:
        var n := float(i)
        var a := sin(n*614.)*5.5+cos(n+clock*.42)*.26
        var b := cos(n*141.)*3.+sin(n+clock*.31)*.28
        var glow := pow(maxf(0.,sin(clock*1.83+n*96.)),3.)
        var pt := camera.unproject_position(Vector3(a,1.36+sin(clock*.7+n*47.)*.81,b))
        var r := (.012+.012*night)*unit
        draw_circle(pt,r*2.6,Color(1.,.85,.33,.16*glow*night))
        draw_circle(pt,r,Color(1.,.924,.621,glow*(.384+.55*night)))
    for i in 2:
        var t := (falling-(.36 if i==0 else .81))/.51
        if t<0. or t>=1.: continue
        var mid := camera.unproject_position(Vector3(-.75,.129,.87) if i==0 else Vector3(2.68,.144,.384))
        for k in range(7):
            var ang := k*.468+.147
            var center := mid+Vector2(cos(ang),-sin(ang)*.407)*unit*(.174+.673*t)
            var size := (.112+.051*sin(float(k)))*unit*pow(1.-t,.65)
            draw_circle(center,size,Color("ffedc2"))
            draw_circle(center+Vector2(0,-.044*unit),size*.55,Color("fff4d9"))
    var t := (falling-.812)/.834
    if t<0. or t>=1.: return
    var center := camera.unproject_position(Vector3(2.47,.774,.344))
    for i in 6:
        var ang := -.5-i*.473
        var pt := center+Vector2(cos(ang),sin(ang))*unit*(.307+.78*t)
        var r := (.104+.061*sin(i*14.))*unit*pow(1.-t,.53)
        _star(pt,r*1.24,t*3.+i,5,Color("ac523a"))
        _star(pt,r,t*3.+i,5,Color("ffdc52"))

