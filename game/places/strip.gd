extends Control
## One tape label along the bottom: where Charlie is, and what there is to do.
const TAPE = Color("272136")
const SOFT = Color("453c52")
const TYPE = Color("fff1d3")
const SUN = Color("ffc260")
const HEIGHT = 58.
const WIDTHS = [58.,226.,58.,190.,130.,86.]
const SIZES = [18,18,18,17,16,16]
## The least a finger can hit, in the window's own pixels.
const FINGER = 44.
var host
var bold := FontVariation.new()

func _ready() -> void:
    bold.base_font=ThemeDB.fallback_font
    bold.variation_embolden=.72
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    resized.connect(queue_redraw)
    get_viewport().size_changed.connect(queue_redraw)

func _span(text: String, px: int) -> float:
    return bold.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x

## Whether a label leaves a margin in its cell. The yellow button is 12 narrower than its own.
func fits(cell: int, text: String) -> bool:
    return _span(text,SIZES[cell])<=WIDTHS[cell]-(24. if cell==3 else 12.)

## How much the strip grows on a small window, as far as there is room.
func _unit() -> float:
    var total := 0.
    for w in WIDTHS: total+=w
    var pixels := get_window().size.y/size.y
    return minf(maxf(1.,FINGER/(HEIGHT*pixels)),size.x*.98/total)

func _cells() -> Array[Rect2]:
    var unit := _unit()
    var total := 0.
    for w in WIDTHS: total+=w*unit
    var at := Vector2((size.x-total)*.5,size.y-(HEIGHT+22.)*unit)
    var cells: Array[Rect2]=[]
    for w in WIDTHS:
        cells.append(Rect2(at,Vector2(w,HEIGHT)*unit))
        at.x+=w*unit
    return cells

func _has_point(point: Vector2) -> bool:
    return visible and _cells().any(func(c: Rect2) -> bool: return c.has_point(point))

func _gui_input(event: InputEvent) -> void:
    if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
    match _cells().find_custom(func(c: Rect2) -> bool: return c.has_point(event.position)):
        0: host.go(host.stop-1)
        1,2: host.go(host.stop+1)
        3: host.play()
        4: host.set_shot(host.shot+1)
        5: host.set_hour(host.hour+1)
    queue_redraw()
    accept_event()

func _draw() -> void:
    if not host or not host.place: return
    var unit := _unit()
    var cells := _cells()
    var card := StyleBoxFlat.new()
    card.bg_color=TAPE
    card.set_corner_radius_all(roundi(10*unit))
    draw_style_box(card,cells[0].merge(cells[-1]))
    card.bg_color=SUN
    card.set_corner_radius_all(roundi(8*unit))
    draw_style_box(card,cells[3].grow_individual(-6*unit,-8*unit,-6*unit,-8*unit))
    for c in [cells[1],cells[4],cells[5]]:
        draw_line(Vector2(c.position.x,c.position.y+14*unit),Vector2(c.position.x,c.end.y-14*unit),SOFT,2.*unit)
    var words := ["◀",host.place.title,"▶",host.place.mischief,host.place.shots.keys()[host.shot],host.TIMES[host.hour]]
    for i in words.size():
        var px := roundi(SIZES[i]*unit)
        var at := cells[i].get_center()+Vector2(-_span(words[i],px)*.5,px*.36)
        draw_string(bold,at,words[i],HORIZONTAL_ALIGNMENT_LEFT,-1,px,TAPE if i==3 else TYPE)
