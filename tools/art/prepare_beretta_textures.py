"""D-056: reconstruct the supplied Beretta atlas in Blender, preserving its UV layout.

blender --background --factory-startup --python-exit-code 1 --python
  tools/art/prepare_beretta_textures.py -- --evidence <new directory> [--apply]

Uses Blender image buffers and bundled numpy only. No upscaling model or downloaded art.
The higher resolution photos already supplied with A-024 are registered against the small
atlas. Blender creates editable materials and real before/after renders. Runtime GLBs
receive the PNG and two material assignments: geometry, UVs, animation bytes and node names
survive unchanged. This avoids resampling mechanical clips through another exporter.
"""
import argparse
import hashlib
import json
import math
from pathlib import Path
import struct
import sys

import bpy
import numpy as np
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/GUNS/PSX_PISTOL_PACK/Files/Baretta9M'
RUNTIME = ROOT / 'resources/local_experiments/beretta_m9'
EDITABLE = ROOT / 'art_sources/beretta_m9'
ATLAS_SIZE = (2110, 740)  # 5x layout; lateral photo uses ~950 of its original 1280 pixels.
METAL_NAME = 'Beretta_DarkMetal_D056'
METAL_COLOR = (.035, .04, .045, 1.)  # Linear: dark, matte coated metal; no external image.


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def load_pixels(path):
    image = bpy.data.images.load(str(path), check_existing=True)
    data = np.empty(image.size[0] * image.size[1] * 4, np.float32)
    image.pixels.foreach_get(data)
    return image, data.reshape(image.size[1], image.size[0], 4)[::-1].copy()


def sample(data, x, y):
    x = np.clip(x, 0, data.shape[1] - 1)
    y = np.clip(y, 0, data.shape[0] - 1)
    x0, y0 = x.astype(int), y.astype(int)
    x1, y1 = np.minimum(x0 + 1, data.shape[1] - 1), np.minimum(y0 + 1, data.shape[0] - 1)
    fx, fy = (x - x0)[..., None], (y - y0)[..., None]
    return (data[y0, x0] * (1-fx) + data[y0, x1] * fx) * (1-fy) + (data[y1, x0] * (1-fx) + data[y1, x1] * fx) * fy


def bbox(data):
    ys, xs = np.where(np.min(data[..., :3], axis=2) < 0.65)
    return np.array([xs.min(), ys.min(), xs.max(), ys.max()], float)


def register(reference, target):
    """Fit independent XY scale/translation using the actual low-resolution atlas pixels.

    A four-sample footprint approximates the downsampling that produced the JPEG. Compare
    all RGB channels, including silhouette, so matching grain cannot move the projection.
    """
    rb, tb = bbox(reference), bbox(target)
    scale = (tb[2:] - tb[:2]) / (rb[2:] - rb[:2])
    origin = tb[:2] - rb[:2] * scale
    initial = np.r_[origin, np.array(reference.shape[1::-1]) * scale]
    yy, xx = np.mgrid[:target.shape[0], :target.shape[1]]

    def score(params):
        sx, sy = params[2:] / np.array(reference.shape[1::-1])
        value = sum(sample(reference, (xx + dx - params[0]) / sx,
                           (yy + dy - params[1]) / sy)[..., :3]
                    for dx, dy in [(-.25, -.25), (.25, -.25), (-.25, .25), (.25, .25)]) / 4
        return float(np.mean(np.abs(value - target[..., :3])))

    best, error = initial.copy(), score(initial)
    for step in [2., 1., .5, .25, .1, .05, .02]:
        for _ in range(24):
            improved = False
            for axis in range(4):
                for sign in [-1, 1]:
                    proposal = best.copy()
                    proposal[axis] += sign * step
                    cost = score(proposal)
                    if cost < error:
                        best, error, improved = proposal, cost, True
            if not improved:
                break
    return best, error


def save_pixels(name, data, path):
    image = bpy.data.images.new(name, width=data.shape[1], height=data.shape[0], alpha=False)
    image.colorspace_settings.name = 'sRGB'
    image.pixels.foreach_set(np.ascontiguousarray(data[::-1], dtype=np.float32).ravel())
    image.filepath_raw = str(path)
    image.file_format = 'PNG'
    image.save()
    return image


def pad_background(data, pixels=12):
    """Extend island edge colors into exterior white only, for bilinear/mipmap seams.

    White highlights inside the photograph remain intact. Padding is not new surface detail.
    """
    white = np.min(data[..., :3], axis=2) > .92
    exterior = (np.logical_and.accumulate(white, axis=0)
                | np.logical_and.accumulate(white[::-1], axis=0)[::-1]
                | np.logical_and.accumulate(white, axis=1)
                | np.logical_and.accumulate(white[:, ::-1], axis=1)[:, ::-1])
    shifts = [(0, 1), (0, -1), (1, 0), (-1, 0)]
    for _ in range(8):
        neighbors = np.zeros_like(white)
        for dy, dx in shifts:
            neighbors |= np.roll(exterior, (dy, dx), (0, 1))
        exterior |= white & neighbors
    known = ~exterior
    result = data.copy()
    for _ in range(pixels):
        total, count = np.zeros_like(result), np.zeros_like(white, dtype=np.float32)
        for dy, dx in shifts:
            mask = np.roll(known, (dy, dx), (0, 1))
            total += np.roll(result, (dy, dx), (0, 1)) * mask[..., None]
            count += mask
        fill = ~known & (count > 0)
        result[fill] = total[fill] / count[fill, None]
        known |= fill
    return result


def rebuild_atlas():
    original, small = load_pixels(SOURCE / 'Textures/BarettaText.jpg')
    width, height = ATLAS_SIZE
    yy, xx = np.mgrid[:height, :width]
    x, y = (xx + .5) / 5 - .5, (yy + .5) / 5 - .5
    result = sample(small, x, y)
    entries = []
    # Regions are existing atlas islands; the tiny unused screenshot label is preserved.
    for name, region, flip, crop in [
        ('BarettaFrontRef.png', (75, 0, 147, 128), True, None),
        ('BarettaBackRef.png', (147, 0, 218, 129), True, (1, 0, 214, 625)),
        ('BarettaRef.jpg', (226, 0, 422, 129), True, None),
    ]:
        _, reference = load_pixels(SOURCE / 'Textures' / name)
        if crop:
            a, b, c, d = crop
            reference = reference[b:d, a:c]
        if flip:
            reference = reference[:, ::-1]
        a, b, c, d = region
        params, error = register(reference, small[b:d, a:c])
        sx, sy = params[2:] / np.array(reference.shape[1::-1])
        selection = (x >= a-.5) & (x < c-.5) & (y >= b-.5) & (y < d-.5)
        result[selection] = sample(reference, (x[selection]-a-params[0])/sx,
                                  (y[selection]-b-params[1])/sy)
        entries.append(dict(source=name, atlas_region=region, crop=crop, flip_x=flip,
                            placement=params.tolist(), mean_absolute_rgb_error=error))
        print('REGISTER', name, params.tolist(), 'MAE', error, flush=True)
    atlas_path = EDITABLE / 'beretta_albedo.png'
    enhanced = save_pixels('Beretta_Albedo_D056', pad_background(result), atlas_path)
    return original, enhanced, entries


def read_glb(path):
    raw = Path(path).read_bytes()
    magic, version, length = struct.unpack_from('<III', raw)
    assert (magic, version, length) == (0x46546C67, 2, len(raw))
    size = struct.unpack_from('<I', raw, 12)[0]
    document = json.loads(raw[20:20+size])
    return document, raw[28+size:]


def apply_texture(path, png):
    document, blob = read_glb(path)
    image = next(im for im in document['images'] if im['name'] == 'Beretta_Material_007')
    replacement = image['bufferView']
    metal_index = next((i for i, mat in enumerate(document['materials']) if mat['name'] == METAL_NAME), None)
    if metal_index is None:
        metal_index = len(document['materials'])
        document['materials'].append({'name': METAL_NAME, 'pbrMetallicRoughness': {
            'baseColorFactor': list(METAL_COLOR), 'metallicFactor': 0., 'roughnessFactor': .85}})
    # Original converter order is Frame(body, suppressor), Slide, Hammer, Trigger, Magazine.
    # Change assignments only: the geometry/UVs and animation accessors remain byte-identical.
    for mesh in document['meshes']:
        for surface in {'BerettaFrame': [1], 'BerettaTrigger': [0], 'BerettaWorld': [1, 4]}.get(mesh['name'], []):
            primitive = mesh['primitives'][surface]
            if document['materials'][primitive['material']]['name'] != 'Beretta_BlackMetal':
                primitive['material'] = metal_index
    packed = bytearray()
    original_views = [blob[v.get('byteOffset', 0):v.get('byteOffset', 0)+v['byteLength']]
                      for v in document['bufferViews']]
    for i, view in enumerate(document['bufferViews']):
        packed.extend(b'\0' * (-len(packed) % 4))
        payload = png if i == replacement else original_views[i]
        view.update(byteOffset=len(packed), byteLength=len(payload))
        packed.extend(payload)
    packed.extend(b'\0' * (-len(packed) % 4))
    document['buffers'][0]['byteLength'] = len(packed)
    js = json.dumps(document, sort_keys=True, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    raw = struct.pack('<III', 0x46546C67, 2, 28+len(js)+len(packed))
    raw += struct.pack('<II', len(js), 0x4E4F534A) + js
    raw += struct.pack('<II', len(packed), 0x004E4942) + packed
    path.write_bytes(raw)
    after, output = read_glb(path)
    for i, view in enumerate(after['bufferViews']):
        if i != replacement:
            assert output[view['byteOffset']:view['byteOffset']+view['byteLength']] == original_views[i]
    return dict(non_image_buffer_views_preserved=len(original_views)-1, texture_buffer_view=replacement)


def aim(obj, target):
    obj.rotation_euler = (Vector(target) - obj.location).to_track_quat('-Z', 'Y').to_euler()


def frame_preview(scene):
    """Keep the entire moving silhouette inside one fixed, 4:3 inspection camera."""
    camera = scene.camera
    inverse = camera.matrix_world.inverted()
    meshes = [obj for obj in scene.objects if obj.type == 'MESH']
    low, high = np.full(2, np.inf), np.full(2, -np.inf)
    for frame in range(scene.frame_start, scene.frame_end + 1):
        scene.frame_set(frame)
        for obj in meshes:
            matrix = inverse @ obj.matrix_world
            points = np.array([(matrix @ v.co)[:2] for v in obj.data.vertices])
            low, high = np.minimum(low, points.min(0)), np.maximum(high, points.max(0))
    centre = (low + high) / 2
    camera.location += camera.matrix_world.to_quaternion() @ Vector((*centre, 0))
    width, height = high - low
    camera.data.ortho_scale = 1.16 * max(width, height * 4/3)
    scene.render.resolution_x, scene.render.resolution_y = 1600, 1200
    scene.frame_set(scene.frame_start)


def setup_animation_preview():
    """Editable NLA sequence using the seven imported mechanical actions and their slots.

    Native keys use Blender's original 24 fps import. Keep every source action/track,
    mute the individual takes and expose a playable sequence, without changing game clips.
    """
    scene = bpy.context.scene
    scene.render.fps = 24
    scene.frame_start, scene.frame_end = 1, 120
    for action in bpy.data.actions:
        action.use_fake_user = True
    for name in ['Kick', 'Slide', 'Hammer', 'Trigger', 'Magazine']:
        obj = bpy.data.objects[name]
        data = obj.animation_data
        data.action = None
        for track in list(data.nla_tracks):
            if track.name == 'D056_PREVIEW':
                data.nla_tracks.remove(track)
            else:
                track.mute = True
        track = data.nla_tracks.new()
        track.name = 'D056_PREVIEW'
        for clip, start, end in [('idle', 1, 12), ('shoot', 13, None),
                                 ('shootlast', 37, None), ('reload_empty', 73, None)]:
            action = bpy.data.actions[clip]
            strip = track.strips.new(clip, start, action)
            strip.action_slot = next(slot for slot in action.slots if slot.identifier in (name, 'OB' + name))
            if end is not None:
                strip.action_frame_end = end-start
                strip.frame_end = end
            strip.blend_type = 'REPLACE'
            strip.extrapolation = 'HOLD_FORWARD'
    scene.timeline_markers.clear()
    for name, frame in [('Lista', 1), ('Disparo', 13), ('Ultimo cartucho', 37),
                        ('Corredera bloqueada', 44), ('Recarga en vacio', 73),
                        ('Liberar corredera', 102), ('Lista de nuevo', 110)]:
        scene.timeline_markers.new(name, frame=frame)
    frame_preview(scene)
    bpy.ops.object.select_all(action='DESELECT')
    slide = bpy.data.objects['Slide']
    slide.select_set(True)
    bpy.context.view_layer.objects.active = slide


def export_motion():
    """Export linear Blender keys for the viewmodel only. X pitch, Blender -Y = Godot +Z."""
    from bpy_extras.anim_utils import action_get_channelbag_for_slot

    fps = bpy.context.scene.render.fps
    result = {'source': 'beretta_m9.blend', 'fps': fps, 'kick_xyz_pitch': {}, 'slide_z': {}}
    for clip in ('shoot', 'shootlast', 'idle_empty', 'reload_empty'):
        action = bpy.data.actions[clip]
        for node in (['Slide', 'Kick'] if clip.startswith('shoot') else ['Slide']):
            slot = next(s for s in action.slots if s.identifier == 'OB' + node)
            curves = action_get_channelbag_for_slot(action, slot).fcurves
            depth = curves.find('location', index=1)
            if node == 'Slide':
                result['slide_z'][clip] = {round(p.co.x/fps, 4): round(-p.co.y, 6)
                                           for p in depth.keyframe_points}
                continue
            loc = [curves.find('location', index=i) for i in range(3)]
            rot = [curves.find('rotation_quaternion', index=i) for i in range(4)]
            samples = {}
            for frame in sorted({p.co.x for c in loc + rot for p in c.keyframe_points}):
                x, y, z = (c.evaluate(frame) for c in loc)
                w, rx, ry, rz = (c.evaluate(frame) for c in rot)
                assert abs(ry) + abs(rz) < 1e-5, 'Only pitch is supported'
                samples[round(frame/fps, 4)] = [round(x, 6), round(z, 6), round(-y, 6),
                                                round(math.degrees(2*math.atan2(rx, w)), 4)]
            result['kick_xyz_pitch'][clip] = samples
    (EDITABLE / 'beretta_motion.json').write_text(json.dumps(result, indent=2)+'\n', encoding='utf-8')


def render_animation_preview(evidence):
    scene = bpy.context.scene
    info = dict(fps=scene.render.fps, frame_range=[scene.frame_start, scene.frame_end],
                source_actions=sorted(a.name for a in bpy.data.actions))
    expected = json.loads((RUNTIME / 'conversion.json').read_text(encoding='utf-8'))['slide_travel_m']
    scene.cycles.samples = 8
    scene.render.resolution_percentage = 50
    frames = sorted(set([1, 10, 25, 30, 48, 60, 70, 110, 120]
                        + list(range(12, 21)) + list(range(36, 44)) + list(range(73, 110, 2))))
    checks, pitch = {}, {}
    for frame in frames:
        scene.frame_set(frame)
        scene.render.filepath = str(evidence / ('animation_%03d.png' % frame))
        bpy.ops.render.render(write_still=True)
        checks[str(frame)] = list(bpy.data.objects['Slide'].location)
        pitch[str(frame)] = math.degrees(bpy.data.objects['Kick'].rotation_quaternion.to_euler().x)
    base = np.array(checks['1'])
    travel = max(float(np.linalg.norm(np.array(p)-base)) for p in checks.values())
    assert abs(travel - expected) < 1e-5, travel
    for f in ('14', '15', '38', '60', '101'):
        assert abs(checks[f][1] + expected) < 1e-5, f
    for f in ('18', '120'):
        assert np.linalg.norm(np.array(checks[f])-base) < 1e-5 and abs(pitch[f]) < .01, f
    assert min(pitch['14'], pitch['38']) > 10
    info.update(frames=frames, slide_locations=checks, pitch_degrees=pitch, slide_travel_m=travel,
                slide_returns_and_locks=True, editable_sha256=sha(EDITABLE / 'beretta_m9.blend'))
    (evidence / 'animation_report.json').write_text(json.dumps(info, indent=2)+'\n', encoding='utf-8')
    print('ANIMATION_PREVIEW_PASS', travel, flush=True)


def build_editable(original, enhanced, evidence):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    bpy.ops.import_scene.gltf(filepath=str(RUNTIME / 'beretta_m9.glb'))
    bpy.context.scene.frame_set(0)
    # Keep all imported actions editable; preview the rest pose at frame zero.
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    materials = {m for obj in meshes for m in obj.data.materials if m}
    atlas_nodes = [n for m in materials for n in m.node_tree.nodes
                   if n.type == 'TEX_IMAGE' and n.image and 'Material_007' in n.image.name]
    assert atlas_nodes, 'Expected supplied Beretta material not found'
    photo_material = next(m for m in materials if m.name.startswith('Beretta_Material_007'))
    metal = bpy.data.materials.get(METAL_NAME) or bpy.data.materials.new(METAL_NAME)
    metal.use_nodes = True
    bsdf = metal.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = METAL_COLOR
    bsdf.inputs['Roughness'].default_value = .85
    bsdf.inputs['Metallic'].default_value = 0.
    mechanical_faces = []
    for obj in meshes:
        # D-058 has its own UVs and finish. Only the original pack used the photo here.
        if obj.name == 'Frame' and any(m and m.name == 'Beretta_BlackMetal' for m in obj.data.materials):
            continue
        if obj.name in ['Frame', 'Trigger']:
            photo_slot = next((i for i, m in enumerate(obj.data.materials) if m == photo_material), None)
            if photo_slot is None:
                photo_slot = len(obj.data.materials)
                obj.data.materials.append(photo_material)
            metal_slot = next((i for i, m in enumerate(obj.data.materials) if m == metal), None)
            if metal_slot is None:
                metal_slot = len(obj.data.materials)
                obj.data.materials.append(metal)
            faces = list(obj.data.polygons)[185:] if obj.name == 'Frame' else list(obj.data.polygons)
            assert len(faces) == (20 if obj.name == 'Frame' else 16)
            mechanical_faces.append((faces, photo_slot, metal_slot))
    assert mechanical_faces
    for node in atlas_nodes:
        node.interpolation = 'Linear'
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.render.resolution_x = 1600
    scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = 'PNG'
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    scene.world.color = (.15, .15, .15)
    points = [obj.matrix_world @ Vector(v) for obj in meshes for v in obj.bound_box]
    centre = Vector([(min(p[axis] for p in points) + max(p[axis] for p in points))/2 for axis in range(3)])
    bpy.ops.object.camera_add(location=centre + Vector((1, -.3, .25)))
    camera = bpy.context.object
    camera.name = 'TextureReview_Camera'
    camera.data.type = 'ORTHO'
    camera.data.ortho_scale = .85
    aim(camera, centre)
    scene.camera = camera
    for name, offset, energy, size in [('Key', (1, -.5, 1), 90, 2), ('Fill', (-.5, 1, .6), 50, 1.5)]:
        bpy.ops.object.light_add(type='AREA', location=centre + Vector(offset))
        light = bpy.context.object
        light.name = 'TextureReview_' + name
        light.data.energy = energy
        light.data.shape = 'DISK'
        light.data.size = size
        aim(light, centre)
    for label, texture in [('before', original), ('after', enhanced)]:
        for node in atlas_nodes:
            node.image = texture
        for faces, photo_slot, metal_slot in mechanical_faces:
            for face in faces:
                face.material_index = photo_slot if label == 'before' else metal_slot
        scene.render.filepath = str(evidence / ('blender_' + label + '.png'))
        bpy.ops.render.render(write_still=True)
    for image in bpy.data.images:
        if image.source in ['FILE', 'GENERATED'] and image.has_data:
            image.pack()
    # Explicit bytes also pack the freshly saved atlas if Blender unloaded its pixel cache.
    atlas_bytes = (EDITABLE / 'beretta_albedo.png').read_bytes()
    enhanced.pack(data=atlas_bytes, data_len=len(atlas_bytes))
    scene['D056'] = 'Texture review; mechanical animation, geometry and original UV layout preserved.'
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                area.spaces.active.region_3d.view_perspective = 'CAMERA'
                area.spaces.active.shading.type = 'MATERIAL'
    bpy.context.preferences.filepaths.save_version = 0
    setup_animation_preview()
    bpy.ops.wm.save_as_mainfile(filepath=str(EDITABLE / 'beretta_m9.blend'))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--evidence')
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument('--apply', action='store_true')
    modes.add_argument('--export-motion', action='store_true')
    modes.add_argument('--animation-preview', action='store_true',
                        help='Open the editable blend and render its shot/last-shot/empty-reload sequence')
    args = parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    if args.export_motion:
        bpy.ops.wm.open_mainfile(filepath=str(EDITABLE / 'beretta_m9.blend'))
        export_motion()
        return
    if not args.evidence:
        parser.error('--evidence is required for renders')
    evidence = Path(args.evidence).resolve()
    evidence.mkdir(parents=True, exist_ok=True)
    EDITABLE.mkdir(parents=True, exist_ok=True)
    if args.animation_preview:
        bpy.ops.wm.open_mainfile(filepath=str(EDITABLE / 'beretta_m9.blend'))
        render_animation_preview(evidence)
        return
    original, enhanced, alignment = rebuild_atlas()
    build_editable(original, enhanced, evidence)
    report = dict(tool='tools/art/prepare_beretta_textures.py', decision='D-056',
                  blender=bpy.app.version_string, atlas_size=ATLAS_SIZE, original_size=[422, 148],
                  source_files={str(p.relative_to(ROOT)).replace('\\', '/'):sha(p)
                                for p in SOURCE.rglob('*') if p.is_file()},
                  alignment=alignment, exterior_padding_pixels=12, applied=args.apply, preservation={},
                  own_material={'name': METAL_NAME, 'linear_rgba': METAL_COLOR, 'roughness': .85,
                                'surfaces': ['suppressor', 'trigger'], 'external_sources': []},
                  license='A-024 UNVERIFIED, creator-requested local adaptation only',
                  editable_sha256=sha(EDITABLE / 'beretta_m9.blend'),
                  texture_sha256=sha(EDITABLE / 'beretta_albedo.png'))
    if args.apply:
        png = (EDITABLE / 'beretta_albedo.png').read_bytes()
        previous = RUNTIME / 'texture_revision.json'
        if previous.exists():
            saved = json.loads(previous.read_text(encoding='utf-8'))
            if 'black_metal' in saved:
                report['black_metal'] = saved['black_metal']
                report['own_material']['surfaces'] = ['trigger']
            if 'blender_animation_preview' in saved:
                report['blender_animation_preview'] = saved['blender_animation_preview']
        for name in ['beretta_m9.glb', 'beretta_m9_world.glb']:
            report['preservation'][name] = apply_texture(RUNTIME / name, png)
        conversion = json.loads((RUNTIME / 'conversion.json').read_text(encoding='utf-8'))
        conversion['texture_revision'] = 'D-056: Blender reconstruction from supplied higher-resolution sources; texture_revision.json'
        conversion['output_sha256'] = {name:sha(RUNTIME / name) for name in report['preservation']}
        (RUNTIME / 'conversion.json').write_text(json.dumps(conversion, indent=2, ensure_ascii=False)+'\n', encoding='utf-8')
        report['output_sha256'] = conversion['output_sha256']
        (RUNTIME / 'texture_revision.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    (evidence / 'blender_report.json').write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    print('D056_COMPLETE', json.dumps(report['preservation']), flush=True)


if __name__ == '__main__':
    main()
