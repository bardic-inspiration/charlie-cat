"""Assemble the Godot portrait sequences with Blender's video sequencer."""
import bpy
import sys
from pathlib import Path

if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError('Start in factory background mode.')
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.view_settings.view_transform = 'Standard'
scene.frame_start, scene.frame_end = 1, 96
render = scene.render
render.resolution_x = render.resolution_y = 720
render.resolution_percentage = 100
render.fps = 24
render.fps_base = 1
render.use_sequencer = True
render.image_settings.media_type = 'VIDEO'
render.image_settings.file_format = 'FFMPEG'
render.ffmpeg.format = 'MPEG4'
render.ffmpeg.codec = 'H264'
render.ffmpeg.constant_rate_factor = 'PERC_LOSSLESS'
render.ffmpeg.audio_codec = 'NONE'
dest = Path(__file__).resolve().parent.parent/'studies'
frames = dest/'.frames'/'cast'
names = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
if not names:
    names = sorted(folder.name for folder in frames.iterdir() if folder.is_dir())
if not names:
    raise RuntimeError('Run cast_study.gd to capture the frames first.')
for name in names:
    files = [frames/name/f'frame_{i:03d}.jpg' for i in range(scene.frame_end)]
    if not all(file.is_file() for file in files):
        raise RuntimeError(f'Incomplete capture for {name}.')
    vse = scene.sequence_editor_create()
    strip = vse.strips.new_image(name, str(files[0]), 1, 1)
    if (strip.elements[0].orig_width, strip.elements[0].orig_height) != (720,720):
        raise RuntimeError('Capture at 720x720.')
    for file in files[1:]:
        strip.elements.append(file.name)
    strip.frame_final_duration = len(files)
    render.filepath = str(dest/'cast'/(name.lower()+'.mp4'))
    bpy.ops.render.render(animation=True)
    scene.sequence_editor_clear()
