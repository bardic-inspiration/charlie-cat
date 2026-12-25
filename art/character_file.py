"""Extract the model for sculpting and a neutral static GLB for review."""
import bpy
from pathlib import Path
from mathutils import Vector, Matrix

folder=Path(__file__).resolve().parent
if not bpy.app.background or Path(bpy.data.filepath).resolve()!=(folder/'Giovannis.blend').resolve():
    raise RuntimeError("Run with the saved alley blend in a background process.")
scene=bpy.context.scene
scene.name="Charlie | Saturday cel"
# This operates in memory on a newly opened scene and saves to a different file.
for col in list(scene.collection.children):
    if not col.name.startswith(('01 ','10 ','11 ')):
        bpy.data.collections.remove(col)
bpy.data.orphans_purge(do_recursive=True)
actor=bpy.data.objects['Charlie']
actor.location=(0,0,0)
actor.rotation_euler=(0,0,0)
for n in ('Loaf','Sunbath'):
    o=bpy.data.objects[n]
    o.location.x=o.location.y=0.
    o.rotation_euler.z=0.
camera=scene.camera
camera.location=(-2.99,-6.77,3.192)
camera.rotation_euler=(Vector((-.344,0,1.017))-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.ortho_scale=4.72
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D': continue
        space=area.spaces.active
        space.shading.light='FLAT'
        space.shading.show_cavity=False
        space.shading.show_object_outline=False
        space.region_3d.view_location=(0.,0.,1.)
        space.region_3d.view_distance=4.
        space.region_3d.view_camera_zoom=10
        space.region_3d.view_perspective='CAMERA'
bpy.context.view_layer.update()
bpy.ops.object.select_all(action='DESELECT')
for o in (actor,*actor.children_recursive):
    if not o.name.startswith('CatTongue'): o.select_set(True)
bpy.context.view_layer.objects.active=actor
bpy.ops.export_scene.gltf(filepath=str(folder/'Charlie.glb'),use_selection=True,export_vertex_color='ACTIVE',export_materials='NONE')
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active=bpy.data.objects['CatMask']
bpy.context.preferences.filepaths.save_version=0
print("Objects", len(scene.objects),[c.name for c in scene.collection.children])
bpy.ops.wm.save_as_mainfile(filepath=str(folder/'Charlie.blend'),compress=True)

