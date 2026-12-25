extends Control
## A single tape-label strip. Drawn in canvas units so the type stays crisp
## when the broadcast pass softens the 3D view.
const INK = Color("272136")
const SOFT = Color("453c52")
const TYPE = Color("fff1d3")
const DIM = Color("c8bbba")
const SUN = Color("ffc260")
const PEACH = Color("ff8260")
const COOL = Color("79ccbf")
const CARDS = [SUN,COOL,Color("b1bbff")]
const NAMES = ["Outline","Brush texture","Cel shading","Tree shade","Dawn to dusk","Tape mix","Paper wash"]
const W = 764.
const H = 58.
const P = Vector2(333.,456.)
var host
var row := Vector2.ZERO
const SCENES = ["Walk", "Milk run", "Butterfly", "Fresh fish", "Portrait"]
const EDGES = [0,99,219,346,480,595]
var heavy := FontVariation.new()
var panel := false
var clean := false
var drag := -1
var hover := ""
var left := Vector2.ZERO
var top := Vector2.ZERO

func _ready() -> void:
    heavy.base_font = ThemeDB.fallback_font
    heavy.variation_embolden = .72
    host = get_parent()
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    resized.connect(layout)
    layout()

func layout() -> void:
    row = Vector2(roundf((size.x-595.)*.5),20.)
    left = Vector2(roundf((size.x-W)*.5),size.y-H-25.)
    top = Vector2(size.x-P.x-28.,left.y-P.y-13.)
    queue_redraw()

func _has_point(point: Vector2) -> bool:
    if clean: return false
    if _leap_button().has_point(point): return true
    if Rect2(row,Vector2(595,50)).has_point(point): return true
    return Rect2(left,Vector2(W,H)).has_point(point) or (panel and Rect2(top,P).has_point(point))

func _box(p: Vector2, s: Vector2, color: Color, radius := 8, shadow := false) -> void:
    var b := StyleBoxFlat.new()
    b.bg_color = color
    b.set_corner_radius_all(radius)
    if shadow:
        b.set_border_width_all(1)
        b.border_color = Color("fff0cd5f")
        b.shadow_offset = Vector2(0,4)
        b.shadow_color = Color("1d182975")
        b.shadow_size = 8
    draw_style_box(b,Rect2(p,s))

func _text(p: Vector2, value: String, color := TYPE, px := 17, bold := true) -> void:
    draw_string(heavy if bold else ThemeDB.fallback_font,p,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _seg(x: float,y: float,xx: float,yy: float,c := TYPE,w := 2.) -> void:
    draw_line(Vector2(x,y),Vector2(xx,yy),c,w,true)

func _leap_button() -> Rect2:
    if host.rounds.mode in [0,3]: return Rect2(row+Vector2(605,0),Vector2(98,50))
    return Rect2()

func _draw() -> void:
    if clean: return
    var l = host.looks[host.active]
    var dye: Color = CARDS[host.active]
    draw_set_transform(row)
    _box(Vector2.ZERO,Vector2(595,50),INK,10,true)
    var selected: int=host.rounds.mode
    if selected<0 and host.shot==5: selected=4
    for i in 5:
        var x: float=EDGES[i]+5
        var span: float=EDGES[i+1]-EDGES[i]-10
        var on := selected==i
        if on or hover=="pick"+str(i):
            _box(Vector2(x,5),Vector2(span,40),dye if on else SOFT,6)
        var paper := INK if on else TYPE
        var accent := INK if on else PEACH
        if i==0:
            draw_circle(Vector2(x+20,28),4.9,accent,true,-1,true)
            for j in 3:
                draw_circle(Vector2(x+13+7*j,21 if j!=1 else 18),2.6,accent,true,-1,true)
        elif i==4:
            draw_circle(Vector2(x+19,25),7,accent,true,-1,true)
            draw_circle(Vector2(x+22,22),6,dye if on else SOFT if hover=="pick4" else INK,true,-1,true)
        elif on:
            draw_arc(Vector2(x+20,25),6.1,-1.,4.59,30,accent,1.9,true)
            _seg(x+19,15,x+24,19,accent)
            _seg(x+24,19,x+19,22,accent)
        else:
            draw_colored_polygon(PackedVector2Array([Vector2(x+16,18),Vector2(x+26,25),Vector2(x+16,32)]),accent)
        _text(Vector2(x+35,31),SCENES[i],paper,16)
    if selected in [0,3]:
        _box(Vector2(605,0),Vector2(98,50),SOFT if hover=="leap" else INK,10,true)
        var label := "Leap   J" if selected==0 else ("Run up" if host.rounds.energy<.5 else "Walk up")
        _text(Vector2(621,31),label,dye,16)
    draw_set_transform(left)
    _box(Vector2.ZERO,Vector2(W,H),INK,12,true)
    for entry in [["prev",5,46],["next",211,44],["angle",264,134],["play",410,129],["tune",551,95],["rest",657,101]]:
        if hover==entry[0] or (entry[0]=="tune" and panel):
            _box(Vector2(entry[1],6),Vector2(entry[2],46),SOFT)
    for i in range(2):
        var x := 26.+208.*i
        var d := 6. if i==0 else -6.
        _seg(x+d,21,x-d*.33,29,TYPE,2.8)
        _seg(x-d*.33,29,x+d,37,TYPE,2.8)
    _box(Vector2(54,8),Vector2(155,42),dye,5)
    for i in 3:
        var u := 68.+i*5
        _seg(u+4.,20,u-1.,38,INK,2.7)
    _text(Vector2(91,35),l.title,INK,16)
    for x in [259,404,545,652]: _seg(x,14,x,44,SOFT,1.)
    _box(Vector2(276,21),Vector2(24,17),TYPE,4)
    draw_rect(Rect2(281,18,10,6),TYPE)
    draw_circle(Vector2(288,29),6,INK,true,-1,true)
    draw_circle(Vector2(288,29),3.5,COOL,true,-1,true)
    var view_name: String=host.TITLES[host.shot]
    if host.rounds.mode>=0: view_name=["Follow","Bird's-eye","Close"][host.rounds.angle]
    _text(Vector2(311,35),view_name,TYPE,16)
    draw_colored_polygon(PackedVector2Array([Vector2(426,20),Vector2(441,29),Vector2(426,38)]),PEACH)
    _text(Vector2(451,35),"Mischief",TYPE,16)
    for i in 3:
        var y := 22.+7.*i
        _seg(563,y,584,y)
        draw_circle(Vector2(569+9*(i%2),y),3.,SUN,true,-1,true)
    _text(Vector2(593,35),"Tune",TYPE,16)
    draw_circle(Vector2(675,29),7.,SUN,true,-1,true)
    draw_circle(Vector2(678,26),6.,SOFT if hover=="rest" else INK,true,-1,true)
    _text(Vector2(690,35),"Get up" if host.resting else "Lounge",TYPE,15)
    if not panel: return
    draw_set_transform(top)
    _box(Vector2.ZERO,P,INK,13,true)
    _text(Vector2(23,37),"Picture",TYPE,23)
    _text(Vector2(117,36),l.title,dye,16)
    _seg(296,21,310,35)
    _seg(296,35,310,21)
    for j in NAMES.size():
        var y := 73.+40.*j
        var zero: float = l.get(host.FIELDS[j])
        var f := (zero+1.)*.5 if j==4 else zero/(2. if j<2 else 1.)
        _text(Vector2(23,y+6),NAMES[j],TYPE,15,false)
        _seg(144,y,270,y,SOFT,6.)
        _seg(144,y,144+126*f,y,dye,6.)
        draw_circle(Vector2(144+126*f,y),8. if drag==j else 6.7,TYPE,true,-1,true)
        var label := ("AM" if zero<-.16 else "PM" if zero>.16 else "Day") if j==4 else "%3d"%roundi(zero*100.)
        _text(Vector2(283,y+5),label,DIM,13,false)
    _seg(22,338,310,338,SOFT,1.)
    _text(Vector2(23,369),"Reduced effects",TYPE,16)
    _box(Vector2(265,350),Vector2(45,24),COOL if host.reduced else SOFT,12)
    draw_circle(Vector2(298 if host.reduced else 277,362),9.,INK if host.reduced else TYPE,true,-1,true)
    _box(Vector2(20,391),Vector2(144,44),COOL if host.frozen else SOFT,6)
    _text(Vector2(45,419),"Resume" if host.frozen else "Hold frame",INK if host.frozen else TYPE,15)
    _box(Vector2(174,391),Vector2(138,44),SOFT,6)
    _text(Vector2(202,419),"Reset look",TYPE,15)

func _dial(x: float) -> void:
    var val := clampf((x-top.x-144.)/126.,0.,1.)*(2. if drag<2 else 1.)
    if drag==4: val=val*2.-1.
    host.looks[host.active].set(host.FIELDS[drag],snappedf(val,.01))
    host._apply_look(host.active)
    queue_redraw()

func _target(pos: Vector2) -> String:
    if _leap_button().has_point(pos): return "leap"
    if Rect2(row,Vector2(595,50)).has_point(pos):
        for j in 5:
            if pos.x-row.x<EDGES[j+1]: return "pick"+str(j)
    if Rect2(left,Vector2(W,H)).has_point(pos):
        var x := pos.x-left.x
        if x<53: return "prev"
        if x<259: return "next"
        if x<404: return "angle"
        if x<545: return "play"
        if x<652: return "tune"
        return "rest"
    return ""

func _gui_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion:
        hover = _target(event.position)
        if drag>=0: _dial(event.position.x)
        queue_redraw()
    if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT: return
    accept_event()
    if not event.pressed:
        if drag>=0: host.store_dials()
        drag = -1
        queue_redraw()
        return
    var p: Vector2 = event.position-top
    match _target(event.position):
        "leap":
            if host.rounds.mode==0: host.rounds.leap()
            else: host.rounds.choose(3,host.rounds.RUN_SPEED if host.rounds.energy<.5 else host.rounds.WALK_SPEED)
        "prev": host._apply_look(host.active-1)
        "next": host._apply_look(host.active+1)
        "pick0","pick1","pick2","pick3":
            host.rounds.choose(int(_target(event.position).right(1)))
        "pick4":
            host._set_shot(0 if host.shot==5 else 5,true)
        "angle": host.change_angle()
        "play": host.mischief()
        "rest": host.toggle_rest()
        "tune": panel = not panel
        _:
            if not panel: return
            if p.y<49 and p.x>277: panel=false
            elif p.y>=53 and p.y<333 and p.x>=119:
                drag = int((p.y-53.)/40.)
                _dial(event.position.x)
            elif p.y>=340 and p.y<388: host.toggle_reduced()
            elif p.y>=391 and p.y<440:
                if p.x<169: host.frozen=not host.frozen
                else: host.reset_look()
    queue_redraw()
