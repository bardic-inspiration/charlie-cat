"""Build one of the neighborhood's places. Run in factory Blender, with the place's name:

blender -b --factory-startup --python-exit-code 1 -P art/places.py -- vacant_lot

Writes game/models/places/VacantLot.glb and VacantLotFootprints.png. Add --blend to also
save art/places/VacantLot.blend, and --look=<file.png> for a quick picture of the model.
"""
import sys
from pathlib import Path
arguments=sys.argv[sys.argv.index('--')+1:]
place=next(a for a in arguments if not a.startswith('--'))
# The alley's script is also where the brushes are. Build it, then keep only those.
model=Path(__file__).with_name("build_alley.py")
exec(compile(model.read_bytes(),str(model),"exec"))
finish()
for c in list(scene.collection.children):
    for o in list(c.objects): bpy.data.objects.remove(o)
    bpy.data.collections.remove(c)
bpy.data.orphans_purge(do_recursive=True)
base=mat()
title=''.join(w.capitalize() for w in place.split('_'))
scene.name=title
rnd(524)
for part in ('common',place):
    source=model.parent/'places'/(part+'.py')
    exec(compile(source.read_bytes(),str(source),"exec"))
finish()
bpy.context.view_layer.update()

out=root/'game'/'models'/'places'
out.mkdir(parents=True,exist_ok=True)
def lineage(o):
    while o:
        yield o.name
        o=o.parent
exec(model.with_name('paper.py').read_bytes())
data_texture('places/'+title+'Footprints',contact(lambda o:'Ground' in o.name or any(n.startswith('Act') for n in lineage(o))))
bpy.ops.export_scene.gltf(filepath=str(out/(title+'.glb')),export_format='GLB',export_vertex_color='ACTIVE',export_materials='NONE',export_yup=True,export_cameras=False,export_lights=False)
print('Built',title,sum(len(o.data.vertices) for o in scene.objects if o.type=='MESH'),'vertices in',len(scene.objects),'objects')

camera=bpy.data.cameras.new("Tour")
cam=bpy.data.objects.new("Tour",camera)
scene.collection.objects.link(cam)
cam.location=(-6.98,-16.85,13.36)
cam.rotation_euler=(V((0,0,1.0))-cam.location).to_track_quat('-Z','Y').to_euler()
camera.type='ORTHO'
camera.ortho_scale=12.6
camera.clip_end=120
scene.camera=cam
scene.render.resolution_x,scene.render.resolution_y=1600,900
bpy.context.preferences.filepaths.save_version=0
for a in arguments:
    if a.startswith('--look='):
        scene.render.engine='BLENDER_WORKBENCH'
        scene.display.shading.color_type='VERTEX'
        scene.display.shading.light='STUDIO'
        scene.view_settings.view_transform='Standard'
        scene.render.filepath=a[7:]
        bpy.ops.render.render(write_still=True)
if '--blend' in arguments:
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                v=area.spaces.active
                v.shading.color_type='VERTEX'
                v.overlay.show_overlays=False
                v.region_3d.view_perspective='CAMERA'
    bpy.ops.wm.save_as_mainfile(filepath=str(model.parent/'places'/(title+'.blend')),compress=True)
