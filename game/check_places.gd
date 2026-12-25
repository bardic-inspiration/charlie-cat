extends SceneTree
## Run locally using --script res://check_places.gd -- --check
## Add --place=ditch for one place, --controls for the strip and the keys, and --raw to
## read models that aren't imported.
const VERTICES = 160000
## The farthest any corner of a visible part may travel in one frame at 60 frames a second.
const STRIDE = .35
## Fingers need cells this big, in the window's own pixels.
const FINGER = 44.
var tour
var failures := 0

func _initialize() -> void:
    run.call_deferred()

func check(ok: bool, label: String) -> void:
    if not ok: failures+=1
    print("ok   " if ok else "FAIL ", label)

func run() -> void:
    tour=load("res://neighborhood.tscn").instantiate()
    root.add_child(tour)
    for i in 3: await process_frame
    tour.directed=true
    var only := ""
    var controls := "--controls" in OS.get_cmdline_user_args()
    for a in OS.get_cmdline_user_args():
        if a.begins_with("--place="): only=a.get_slice("=",1)
    for i in tour.STOPS.size():
        if (only.is_empty() and not controls) or tour.STOPS[i]==only:
            tour.go(i)
            check_place(tour.STOPS[i])
    if only.is_empty(): await check_controls()
    print("Checks failed ",failures)
    quit(failures)

func points(node: MeshInstance3D) -> PackedVector3Array:
    var all := PackedVector3Array()
    for s in node.mesh.get_surface_count():
        all.append_array(node.global_transform*(node.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array))
    return all

func acts(node: Node) -> bool:
    while node!=tour.model:
        if str(node.name).begins_with("Act"): return true
        node=node.get_parent()
    return false

func check_place(name_: String) -> void:
    var p=tour.place
    var wide := []
    for pair in [[1,p.title],[3,p.mischief]]+p.shots.keys().map(func(s): return [4,s]):
        if pair[1].is_empty() or not tour.strip.fits(pair[0],pair[1]): wide.append(pair[1])
    check(wide.is_empty(),name_+": labels fit the strip"+("" if wide.is_empty() else ", not "+", ".join(wide)))
    check(["Wide","Bird's-eye","Close"].all(func(s): return p.shots.has(s)),name_+": wide, bird's-eye and close shots")
    check(p.length>=2. and p.length<=8. and p.lamps.size()<=6,name_+": length and lamps in range")
    p.pose(0.,-1.)
    var count := 0
    var crowding := {}
    var footing := false
    for node: MeshInstance3D in tour.model.find_children("*","MeshInstance3D",true,false):
        var ground: bool=tour.family(node.name)=="pavement"
        var all := points(node)
        count+=all.size()
        for v in all:
            var d: Vector3=v-p.spot
            if ground: footing=footing or (Vector2(d.x,d.z).length()<1.8 and absf(d.y)<.03)
            if Vector2(d.x,d.z).length()<.72 and d.y>.12 and d.y<2.: crowding[str(node.name)]=true
    check(count<=VERTICES,name_+": %d vertices, %d at most"%[count,VERTICES])
    check(crowding.is_empty(),name_+": room for Charlie"+("" if crowding.is_empty() else ", in the way: "+", ".join(crowding.keys())))
    check(footing,name_+": ground under Charlie")
    check(tour._load_contacts(name_).get_size()==Vector2(768,768),name_+": contact map")
    check_mischief(name_,p)

func corners(node: MeshInstance3D) -> PackedVector3Array:
    var box := node.get_aabb()
    var all := PackedVector3Array()
    for i in 8: all.append(box.get_endpoint(i))
    return node.global_transform*all

func farthest(a: PackedVector3Array, b: PackedVector3Array) -> float:
    var most := 0.
    for i in a.size(): most=maxf(most,a[i].distance_to(b[i]))
    return most

## Names of the parts that differ from the resting pose, in place or in being shown.
func away(meshes: Array, resting: Array, shown: Array, slack: float) -> Array:
    var names := []
    for i in meshes.size():
        var seen: bool=meshes[i].is_visible_in_tree()
        if seen!=shown[i] or (seen and farthest(corners(meshes[i]),resting[i])>slack): names.append(str(meshes[i].name))
    return names

func none(names: Array, label: String) -> void:
    check(names.is_empty(),label+("" if names.is_empty() else ": "+", ".join(names)))

## The mischief leaves from the resting pose, moves without jumps, comes back and leaves no trace.
func check_mischief(name_: String, p) -> void:
    var meshes: Array=tour.model.find_children("*","MeshInstance3D",true,false)
    p.pose(2.,-1.)
    var resting := meshes.map(corners)
    var shown := meshes.map(func(m): return m.is_visible_in_tree())
    p.pose(2.,0.)
    none(away(meshes,resting,shown,.06),name_+": mischief starts at rest")
    var most := 0.
    var jumps := {}
    var strays := {}
    var last := []
    var seen := []
    for step in int(p.length*60.):
        p.pose(2.,step/60.)
        for i in meshes.size():
            var now := corners(meshes[i])
            var visible: bool=meshes[i].is_visible_in_tree()
            var moved := farthest(now,resting[i])
            if visible: most=maxf(most,moved)
            if (moved>.001 or visible!=shown[i]) and not acts(meshes[i]): strays[str(meshes[i].name)]=true
            if step==0:
                last.append(now)
                seen.append(visible)
                continue
            if visible and seen[i] and farthest(now,last[i])>STRIDE: jumps[str(meshes[i].name)]=true
            last[i]=now
            seen[i]=visible
    check(most>.3,name_+": mischief is big enough to see")
    none(jumps.keys(),name_+": no jumps")
    none(strays.keys(),name_+": only Act parts move")
    p.pose(2.,p.length-.001)
    none(away(meshes,resting,shown,.06),name_+": mischief ends at rest")
    p.pose(2.,-1.)
    none(away(meshes,resting,shown,.0001),name_+": mischief leaves no trace")

func press(key: Key) -> void:
    var event := InputEventKey.new()
    event.keycode=key
    event.pressed=true
    root.push_input(event,true)

func tap(at: Vector2) -> void:
    for down in [true,false]:
        var event := InputEventMouseButton.new()
        event.button_index=MOUSE_BUTTON_LEFT
        event.position=at
        event.global_position=at
        event.pressed=down
        root.push_input(event,true)

func check_controls() -> void:
    tour.directed=false
    tour.go(0)
    await process_frame
    var cells: Array[Rect2]=tour.strip._cells()
    var px: float=root.size.y/tour.strip.size.y
    check(cells[0].position.x>=0. and cells[-1].end.x<=tour.strip.size.x and cells[0].end.y<=tour.strip.size.y,"Strip fits the window")
    check(cells.all(func(c: Rect2) -> bool: return minf(c.size.x,c.size.y)*px>=FINGER-.5),"Strip is big enough to tap")
    check(tour.canvas.size==root.size,"Painted at the window's resolution")
    tap(cells[2].get_center())
    check(tour.stop==1,"Next place")
    tap(cells[0].get_center())
    check(tour.stop==0,"Previous place")
    press(KEY_LEFT)
    check(tour.stop==tour.STOPS.size()-1,"The tour goes round")
    tap(cells[4].get_center())
    check(tour.shot==1,"Next shot")
    tap(cells[5].get_center())
    check(tour.hour==2,"Later in the day")
    tap(cells[3].get_center())
    check(tour.action>=0.,"Mischief from the strip")
    check(tour.place.shots.keys()[tour.shot]=="Close","Mischief is framed up close")
    tour.action=tour.place.length-.001
    for i in 2: await process_frame
    check(tour.action<0. and tour.shot==1,"The shot goes back afterwards")
    tap(cells[3].get_center())
    press(KEY_C)
    var chosen: int=tour.shot
    tour.action=tour.place.length-.001
    for i in 2: await process_frame
    check(tour.shot==chosen,"A shot picked during the mischief stays")
    tap(cells[3].get_center())
    press(KEY_P)
    var held: float=tour.phase
    for i in 3: await process_frame
    check(tour.frozen and tour.phase==held,"Hold")
    press(KEY_P)
    press(KEY_3)
    check(tour.active==2,"Blue hour")
    press(KEY_RIGHT)
    check(tour.action<0.,"Moving on stops the mischief")
    tap(Vector2(tour.strip.size.x*.5,tour.strip.size.y*.4))
    check(tour.action>=0.,"Tap the scene for mischief")
    await check_light()

## A place always settles in its own light, however quickly the hour and the place change.
func check_light() -> void:
    tour.apply_look(0)
    tour.go(tour.STOPS.find("backyards"))
    tour.set_hour(0)
    press(KEY_RIGHT)
    await create_timer(1.2).timeout
    check(is_equal_approx(tour.evening,tour.place.evenings[0]),"A change of hour stays in its place")
    tour.set_hour(1)
    await create_timer(1.2).timeout
    tour.go(0)
    tour.apply_look(2)
    for i in 2: await process_frame
    check(tour.air.night>.9,"Fireflies come out in Blue hour")
    var night: float=tour.late
    tour.evening=-.02
    tour._light()
    check(absf(tour.late-night)<.1,"Blue hour turns to dawn without a jump")
    tour.apply_look(0)
