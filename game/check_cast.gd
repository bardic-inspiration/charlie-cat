extends "res://cast_study.gd"
## Exercise the same poses as the capture. Test mesh vertices near the edge
## because the empty corners of a rotated bounding box can cross the frame.

func in_frame(mesh: MeshInstance3D, view: Transform3D, edge: float) -> bool:
    var to_camera := view*mesh.global_transform
    var bounds := to_camera*mesh.get_aabb()
    if bounds.position.x > -edge and bounds.position.y > -edge and bounds.end.x < edge and bounds.end.y < edge:
        return true
    for surface in mesh.mesh.get_surface_count():
        var points: PackedVector3Array = mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
        for p in to_camera*points:
            if absf(p.x) > edge or absf(p.y) > edge: return false
    return true

func check_loop() -> String:
    pose(0.)
    var start := {}
    for key in pieces: start[key] = pieces[key].transform
    var view := camera.global_transform.affine_inverse()
    var moved := false
    for frame in range(1, FPS*LENGTH+1):
        pose(float(frame)/FPS)
        for key in pieces:
            var node: Node3D = pieces[key]
            if not node.transform.is_finite(): return "%s invalid at %d" % [key,frame]
            if not node.transform.is_equal_approx(start[key]):
                if frame == FPS*LENGTH: return "%s does not loop" % key
                moved = true
            if node is MeshInstance3D and node.visible and not in_frame(node,view,camera.size*.5):
                return "%s out of frame at %d" % [key,frame]
    return "" if moved else "no motion"

func run() -> void:
    stage()
    var failures := 0
    for who: String in SHOTS:
        portrait(who)
        var problem := check_loop()
        if problem.is_empty():
            print("ok   ",who," stays in frame and loops")
        else:
            print("FAIL ",who," ",problem)
            failures += 1
    print("Checks failed ",failures)
    quit(failures)
