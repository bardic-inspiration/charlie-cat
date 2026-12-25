from pathlib import Path
model=Path(__file__).with_name("build_alley.py")
exec(compile(model.read_bytes(),str(model),"exec"))

finish()
bpy.context.view_layer.update()
exec(model.with_name('paper.py').read_bytes())
paper()
data_texture('Footprints',contact()[::-1])
for o in [*collection.objects, bpy.data.objects['CatTongue']]:
    o.hide_set(True)
    o.hide_render=True
scene.render.resolution_x,scene.render.resolution_y=1600,900
scene.render.resolution_percentage=100
col("11   Layout   /   afternoon")
camera=bpy.data.cameras.new("Alley master")
cam=bpy.data.objects.new("Storyboard",camera)
collection.objects.link(cam)
cam.location=(-7.66,-18.47,14.49)
cam.rotation_euler=(V((0,0,1.0))-cam.location).to_track_quat('-Z','Y').to_euler()
camera.type='ORTHO'
camera.ortho_scale=12.6
camera.clip_end=120
scene.camera=cam
world=bpy.data.worlds.new("High summer")
scene.world=world
world.use_nodes=True
bg=next(x for x in world.node_tree.nodes if x.type=='BACKGROUND')
bg.inputs[0].default_value=(.51,.44,.59,1)
sun=bpy.data.lights.new("Last light","SUN")
sun.energy=4
sun.angle=.19
sun.color=(1.,.829,.61)
lamp=bpy.data.objects.new("Last light",sun)
collection.objects.link(lamp)
lamp.location=(-3,-4,8)
lamp.rotation_euler=V((.9,.45,-1.11)).to_track_quat('-Z','Y').to_euler()
for s in bpy.data.screens:
    for a in s.areas:
        if a.type=='VIEW_3D':
            v=a.spaces.active
            v.shading.color_type='VERTEX'
            v.shading.light='STUDIO'
            v.shading.show_cavity=True
            v.shading.cavity_type='WORLD'
            v.overlay.show_overlays=False
            v.region_3d.view_perspective='CAMERA'
            v.region_3d.view_camera_zoom=14
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'art'/'Giovannis.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(root/'game'/'models'/'Alley.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_materials='NONE',export_yup=True,export_cameras=False,export_lights=False)
