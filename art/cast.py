"""Build the roster as a Blender lineup and a Godot portrait kit. See docs/cast.md."""
from pathlib import Path

# Use the same brushes, painted vertex layer and sculpted paws as Charlie.
model = Path(__file__).with_name('build_alley.py')
exec(compile(model.read_bytes(), str(model), 'exec'))
finish()
for collection in list(scene.collection.children):
    bpy.data.collections.remove(collection)
bpy.data.orphans_purge(do_recursive=True)
base = mat()
scene.name = 'The rooftop club'
rnd(524)

CREAM, GOLD, PINK, INK = 'ffe7bc', 'ffbc46', 'ed837c', '241a31'
sides = (-1, 1)


def actor(name, angle=0):
    global who, body
    who = name
    col(name)
    body = group(name, rot=(0, 0, angle), empty=True)
    return body


def part(name, p=O, parent=None, rot=O, empty=False):
    return group(who + name, p, rot, parent or body, empty)


def side(s):
    return 'L' if s < 0 else 'R'


def dot(p, r, c):
    egg(p, (r, r, r), c, n=14, m=8)


def ring(p, x, z, r, c):
    tube([(p[0]+x*cos(a), p[1], p[2]+z*sin(a)) for a in np.linspace(0, tau, 41)], r, c)


def stripe(points, widths, colors, n=16, sub=4):
    tube(points, widths, [c for c in colors[:-1] for _ in range(n*sub)] + [colors[-1]]*n, n, sub)


def tuft(p, dx, dz, r, c):
    x, y, z = p
    tube([p, (x+.55*dx, y-.02, z+.68*dz), (x+dx, y+.015, z+dz)], [r, .61*r, .004], c, 12, 5)


def flower(p, r, color, middle=GOLD):
    for i in range(5):
        a = i*tau/5
        egg((p[0]+r*.58*sin(a), p[1], p[2]+r*.58*cos(a)),
            (.31*r, .27*r, .56*r), color, (0, a, 0), 12, 8)
    dot((p[0], p[1]-.17*r, p[2]), .42*r, middle)


for chapter in ('faces', 'friends', 'birds', 'specialists', 'roof'):
    source = model.parent / 'cast' / (chapter + '.py')
    exec(compile(source.read_bytes(), str(source), 'exec'))
finish()
bpy.context.view_layer.update()
bpy.ops.export_scene.gltf(filepath=str(root/'game'/'models'/'Cast.glb'), export_format='GLB',
    export_vertex_color='ACTIVE', export_materials='NONE', export_yup=True, export_cameras=False,
    export_lights=False, use_visible=False)

# Spread the actors out for inspection in Blender. Each Godot root stands at the origin.
for i, name in enumerate([c.name for c in scene.collection.children if c.name != 'Roof']):
    bpy.data.objects[name].location = (3.1*(i%4-1.5), -3.6*(i//4-1.5), 0)
bpy.data.objects['Roof'].hide_set(True)
for area in bpy.context.screen.areas:
    if area.type == 'VIEW_3D':
        view = area.spaces.active
        view.shading.color_type = 'VERTEX'
        view.overlay.show_overlays = False
        view.region_3d.view_rotation = Euler((1.05, 0, .42)).to_quaternion()
        view.region_3d.view_distance = 17
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(model.parent/'Cast.blend'), compress=True)
