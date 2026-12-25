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
study = '--stride' in sys.argv
if study: title,length='Stride-study',696
leaps = '--leaps' in sys.argv
if leaps: title,length='Leap-study',504
paired=study or leaps
s.render.resolution_x,s.render.resolution_y=(1920,624) if leaps else (1536,544) if study else (1280,720)
s.render.resolution_percentage=100
s.render.fps=48 if paired else 24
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
s.frame_start,s.frame_end=1,length
vse=s.sequence_editor_create()
sources=['Walk','Run'] if leaps else ['Before','After'] if study else [title]
for channel,source in enumerate(sources,1):
    frames=sorted((dest/'.frames'/source).glob('frame_*.jpg'))
    if len(frames)!=length: raise RuntimeError(f'Capture the entire {source} sequence first.')
    strip=vse.strips.new_image(source,str(frames[0]),channel,1)
    for file in frames[1:]:
        strip.elements.append(file.name)
    strip.frame_final_duration=length
    strip.blend_type='ALPHA_OVER'
    if paired: strip.transform.offset_x=s.render.resolution_x*(-.25 if channel==1 else .25)
s.render.use_sequencer=True
bpy.ops.render.render(animation=True)
if paired:
    s.frame_set(221 if leaps else 49)
    s.render.image_settings.media_type='IMAGE'
    s.render.image_settings.file_format='PNG'
    s.render.filepath=str(dest/(title+'.png'))
    bpy.ops.render.render(write_still=True)
