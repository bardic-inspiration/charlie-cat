"""Optional assembly of the silent, real-time Godot captures using Blender VSE."""
import bpy, sys
from pathlib import Path
if not bpy.app.background or bpy.data.filepath: raise RuntimeError('Start fresh in background mode.')
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.name='Charlie • Saturday cel'
dest=Path(__file__).resolve().parent.parent/'studies'
tour = '--tour' in sys.argv
title, length = ('Rounds', 595) if tour else ('Charlie', 518)
frames=sorted((dest/'.frames'/title).glob('frame_*.jpg'))
if len(frames)!=length: raise RuntimeError('Capture the entire sequence first.')
s.render.resolution_x,s.render.resolution_y=1280,720
s.render.resolution_percentage=100
s.render.fps=24
s.render.fps_base=1
s.render.filepath=str(dest/(title+'.mp4'))
s.render.image_settings.media_type='VIDEO'
s.render.image_settings.file_format='FFMPEG'
s.render.ffmpeg.format='MPEG4'
s.render.ffmpeg.codec='H264'
s.render.ffmpeg.constant_rate_factor='HIGH'
s.render.ffmpeg.audio_codec='NONE'
s.view_settings.view_transform='Standard'
s.render.use_file_extension=True
s.frame_start,s.frame_end=1,len(frames)
vse=s.sequence_editor_create()
strip=vse.strips.new_image("Behind Giovanni's",str(frames[0]),1,1)
for file in frames[1:]:
    strip.elements.append(file.name)
strip.frame_final_duration=len(frames)
s.render.use_sequencer=True
bpy.ops.render.render(animation=True)
