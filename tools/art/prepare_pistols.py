"""D-060. Blender 5.3 conversion of the two supplied GLBs, including studio renders.

Run with --background --factory-startup --disable-autoexec --python-exit-code 1
--python tools/art/prepare_pistols.py [-- --render]  (or -- --render-only for saved edits).
Append --heavy-only after -- to leave the Hudson files intact.
"""
from collections import defaultdict
from copy import deepcopy
import json
from pathlib import Path
import sys

import bpy
import numpy as np
from mathutils import Quaternion, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gltf_writer import GlbWriter
from prepare_beretta_textures import ROOT, RUNTIME, aim, read_glb, sha

ART = ROOT / 'art_sources/pistols'
OUT = ROOT / 'resources/local_experiments/pistols'
RENDERS = ROOT / 'validation/B05/pistols_20261212'
TEMPLATE = RUNTIME / 'beretta_m9.glb'
# Uniform visual scale, then translation to the rest pose of the A-008 glove in Kick space.
# Offsets measured across the grip at three heights. Last values tune the screen animation.
MODELS = {
    'heavy_pistol': ('HEAVY PISTOL/chaos_jke-x1_maelstrom_cyberpunk.glb',
                     .94, (0., .119, .0435), .082, 1.07),
    'hudson': ('hudson/low-poly_hudson_h9 (1).glb',
               .15, (0., .088, .017), .075, .94),
}
AXES = np.array(((1., 0., 0.), (0., 0., 1.), (0., -1., 0.)))
HUDSON_AXES = np.array(((0., -1., 0.), (0., 0., 1.), (-1., 0., 0.)))
KICK = np.array((-.01, -.20, -.06))
PARTS = ('Frame', 'Slide', 'Trigger', 'Magazine')
HEAVY_UPPER = dict(base_y=.086, height=1.25, width=1.10)
HUDSON_GROUPS = {
    'h9 slide_0': 'Slide', 'h9 frame_4': 'Frame', 'h9 slide catch_5': 'Frame',
    'h9 barrel_1': 'Frame', 'h9 trigga_6': 'Trigger', 'h9 17rnd mag empty_7': 'Magazine',
}


def heavy_groups(points, mesh):
    """Trace islands through UV seams on the source, without welding rendered vertices."""
    connected = list(range(len(points)))

    def root(i):
        while i != connected[i]:
            connected[i] = connected[connected[i]]
            i = connected[i]
        return i

    def join(a, b):
        a, b = root(a), root(b)
        connected[max(a,b)] = min(a,b)

    seen = {}
    for i, point in enumerate(points.round(5)):
        join(i, seen.setdefault(tuple(point), i))
    for edge in mesh.edges:
        join(*edge.vertices)
    # First vertex of each island in Cube.001 in Blender 5.3. Keep the lower shell static.
    parts = {i: 'Slide' for i in (0, 76, 274, 810, 3923)}
    parts.update({42: 'Magazine', 3879: 'Trigger'})
    return [parts.get(root(i), 'Frame') for i in range(len(points))]


def shape_heavy_upper(positions, normals):
    """D-064. Keep the grip fixed and give the upper silhouette more weight in both exports."""
    base = HEAVY_UPPER['base_y']
    height, width = HEAVY_UPPER['height'], HEAVY_UPPER['width']
    x, y = positions[:, 0], positions[:, 1]
    # Blend the extra width into the frame above the hand. All Slide vertices
    # are above the blend, so the part stays rigid through the original clips.
    blend = (y - .077) / (base - .077)
    sx = 1. + (width - 1.) * np.clip(blend, 0., 1.)
    sy = np.where(y > base, height, 1.)
    slope = np.where((blend > 0) & (blend < 1), (width - 1.) / (base - .077), 0.)
    # Apply the inverse transpose of the local deformation to the split normals.
    normals[:, 0] /= sx
    normals[:, 1] = (normals[:, 1] - normals[:, 0] * x * slope) / sy
    x *= sx
    y[:] = base + (y - base) * sy


def split_source(path, model, document):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    _, scale, offset, _, _ = MODELS[model]
    transform = HUDSON_AXES if model == 'hudson' else AXES
    groups = {name: [] for name in PARTS}
    materials = {m['name']: i for i, m in enumerate(document['materials'])}
    for obj in bpy.context.scene.objects:
        if obj.type != 'MESH':
            continue
        mesh = obj.data
        matrix = obj.matrix_world
        points = np.array([(matrix @ v.co)[:] for v in mesh.vertices])
        if model == 'hudson':
            part = HUDSON_GROUPS.get(obj.parent.name)
            if part is None:  # Loose objects in the original presentation.
                continue
            labels = [part] * len(points)
        elif obj.parent.name == 'Cube.003':
            labels = ['Magazine'] * len(points)
        else:
            labels = heavy_groups(points, mesh)
        points = scale * points @ transform.T + AXES @ offset
        mesh.calc_loop_triangles()
        faces = defaultdict(list)
        for tri in mesh.loop_triangles:
            faces[labels[tri.vertices[0]]].extend(tri.loops)
        normal_matrix = transform @ np.array(matrix.to_3x3().inverted().transposed())
        uv = mesh.uv_layers.active.data
        for part, loops in faces.items():
            used, indices = np.unique(loops, return_inverse=True)
            positions = points[[mesh.loops[int(i)].vertex_index for i in used]]
            normals = np.array([mesh.corner_normals[int(i)].vector[:] for i in used]) @ normal_matrix.T
            if model == 'heavy_pistol' and part in ('Frame', 'Slide'):
                shape_heavy_upper(positions, normals)
            normals /= np.maximum(1e-12, np.linalg.norm(normals, axis=1, keepdims=True))
            coords = np.array([uv[int(i)].uv[:] for i in used])
            coords[:, 1] = 1 - coords[:, 1]
            groups[part].append(dict(positions=positions, normals=normals, uvs=coords,
                                     indices=indices, material=materials[mesh.materials[0].name]))
    return groups


def material_writer(document, binary):
    writer = GlbWriter('ALABARDA / Blender / D-060')
    for key in ('images', 'textures', 'samplers', 'materials'):
        writer.gltf[key] = deepcopy(document.get(key, []))
    for i, image in enumerate(writer.gltf['images']):
        view = document['bufferViews'][image['bufferView']]
        start = view.get('byteOffset', 0)
        image['bufferView'] = writer._view(binary[start:start + view['byteLength']])
        image['name'] = ('BaseColor', 'MetalRough', 'Normal')[i]
    # The supplied Heavy GLB has byte-identical TEXCOORD_0 and TEXCOORD_1.
    for mat in writer.gltf['materials']:
        if 'normalTexture' in mat:
            mat['normalTexture']['texCoord'] = 0
    return writer


def bounds(primitives):
    pts = np.concatenate([p['positions'] for p in primitives])
    return pts.min(0), pts.max(0)


def animation_curves(travel, strength, pivot):
    """Retarget the project's own timing without quantising the short peaks to render frames."""
    doc, blob = read_glb(TEMPLATE)

    def floats(index):
        a = doc['accessors'][index]
        view = doc['bufferViews'][a['bufferView']]
        width = {'SCALAR': 1, 'VEC3': 3, 'VEC4': 4}[a['type']]
        offset = view.get('byteOffset', 0) + a.get('byteOffset', 0)
        data = np.frombuffer(blob, '<f4', a['count'] * width, offset)
        return data.reshape(-1, width).astype(float)

    for clip in doc['animations']:
        tracks = {}
        for chan in clip['channels']:
            target = chan['target']
            name, path = doc['nodes'][target['node']]['name'], target['path']
            if name not in ('Kick', 'Slide', 'Trigger', 'Magazine'):
                continue
            sample = clip['samplers'][chan['sampler']]
            times, values = floats(sample['input']).ravel(), floats(sample['output'])
            if path == 'translation':
                if name == 'Slide':
                    values *= travel / .09
                elif name == 'Trigger':
                    values[:] = pivot
                elif name == 'Kick' and clip['name'] in ('shoot', 'shootlast'):
                    values[:] = KICK + strength * (values - KICK)
            tracks[name, path] = values
        yield clip['name'], times, tracks


def moving_bounds(boxes, times, tracks):
    def pose(part, i):
        x, y, z, w = tracks[part, 'rotation'][i]
        return np.array(Quaternion((w, x, y, z)).to_matrix()), tracks[part, 'translation'][i]

    # D-057 channels within a take share a time vector. Include the whole reload arc.
    for i in range(len(times)):
        rot, pos = pose('Kick', i)
        for part, corners in boxes.items():
            vertices = corners
            if part != 'Frame':
                r, p = pose(part, i)
                vertices = vertices @ r.T + p
            yield vertices @ rot.T + pos

def convert(model):
    source, scale, offset, travel, strength = MODELS[model]
    path = ROOT / 'assets/GUNS' / source
    document, blob = read_glb(path)
    groups = split_source(path, model, document)
    out = OUT / model
    out.mkdir(exist_ok=True, parents=True)
    view = material_writer(document, blob)
    world = material_writer(document, blob)
    root = view.node('PistolView')
    nodes = {'Kick': view.node('Kick', root, translation=KICK)}
    boxes, static = {}, []
    low, high = bounds(groups['Trigger'])
    pivot = np.array([0., high[1], (low[2] + high[2]) / 2])
    for name, surfaces in groups.items():
        anchor = pivot if name == 'Trigger' else np.zeros(3)
        for surface in surfaces:
            static.append(surface.copy())
            surface['positions'] = surface['positions'] - anchor
        nodes[name] = view.node(name, nodes['Kick'], translation=anchor, mesh=view.mesh(name, surfaces))
        lo, hi = bounds(surfaces)
        boxes[name] = np.array([[x,y,z] for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])])
    lo, hi = bounds(static)
    centre = (lo + hi) / 2
    for part in static:
        part['positions'] = (part['positions'] - centre) / 1.5
    world.node('PistolWorld', mesh=world.mesh('PistolWorld', static))
    base = json.loads((RUNTIME / 'conversion.json').read_text(encoding='utf-8'))
    clips, poses = {}, []
    for clip, times, curves in animation_curves(travel, strength, pivot):
        view.animation(clip, [(nodes[n], path, times, vs) for (n, path), vs in curves.items()])
        poses.extend(moving_bounds(boxes, times, curves))
        clips[clip] = dict(base['animations'][clip], nodes=sorted({n for n, _ in curves}))
    points = np.concatenate(poses)
    credits = dict(document['asset']['extras'], changes='ALABARDA D-060, grouped, scaled and animated')
    if model == 'heavy_pistol':
        credits['changes'] += '. D-064, taller and wider upper silhouette'
    fps_path, world_path = out / (model + '.glb'), out / (model + '_world.glb')
    view.save(fps_path, credits)
    world.save(world_path, credits)
    record = dict(decision='D-060', tool='tools/art/prepare_pistols.py', blender=bpy.app.version_string,
                  source_sha256={f.relative_to(ROOT).as_posix():sha(f) for f in (path, TEMPLATE)},
                  credits=credits, nodes=list(nodes), animations=clips, arms_pose=model,
                  one_hand=True, arms_parent='Kick', slide_travel_m=travel,
                  visual_scale=scale, grip_offset=offset, view_scale=1.5,
                  fps_dimensions=(hi-lo).tolist(), world_dimensions=((hi-lo)/1.5).tolist(),
                  wall_bounds={'position':(points.min(0)-.004).tolist(),
                               'size':(np.ptp(points, axis=0)+.008).tolist()},
                  wall_bounds_scope='Weapon meshes over all takes, before viewmodel_offset, excluding the glove.',
                  output_sha256={f.name:sha(f) for f in (fps_path, world_path)})
    if model == 'heavy_pistol':
        record.update(decision='D-064', upper_shape=HEAVY_UPPER)
    (out / 'conversion.json').write_text(json.dumps(record, indent=2)+'\n', encoding='utf-8')
    return fps_path


def timeline(scene):
    scene.frame_start, scene.frame_end = 1, 120
    for action in bpy.data.actions:
        action.use_fake_user = True
    for name in ('Kick', 'Slide', 'Trigger', 'Magazine'):
        data = bpy.data.objects[name].animation_data
        data.action = None
        for track in data.nla_tracks:
            track.mute = True
        preview = data.nla_tracks.new()
        preview.name = 'D060_PREVIEW'
        for clip, start in [('idle', 1), ('shoot', 13), ('shootlast', 37), ('reload_empty', 73)]:
            action = bpy.data.actions[clip]
            strip = preview.strips.new(clip, start, action)
            strip.action_slot = next(s for s in action.slots if s.identifier in (name, 'OB' + name))
            if clip == 'idle':
                strip.action_frame_end = 11
                strip.frame_end = 12
            strip.extrapolation = 'HOLD_FORWARD'
    for title, frame in [('Lista', 1), ('Disparo', 13), ('Ultimo cartucho', 37),
                         ('Bloqueo', 44), ('Recarga', 73), ('Retorno', 102)]:
        scene.timeline_markers.new(title, frame=frame)
    scene.frame_set(1)
    bpy.ops.object.select_all(action='DESELECT')
    slide = bpy.data.objects['Slide']
    slide.select_set(True)
    bpy.context.view_layer.objects.active = slide


def studio(scene):
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 32
    scene.cycles.use_denoising = True
    scene.render.resolution_x, scene.render.resolution_y = 1400, 1050
    scene.render.resolution_percentage = 100
    scene.world = bpy.data.worlds.new('Studio')
    scene.world.use_nodes = True
    tree = scene.world.node_tree
    bg = tree.nodes.get('Background')
    bg.inputs['Color'].default_value = (.20, .235, .31, 1)
    ray = tree.nodes.new('ShaderNodeLightPath')
    mix = tree.nodes.new('ShaderNodeMixShader')
    color = tree.nodes.new('ShaderNodeBackground')
    color.inputs[0].default_value = (.016, .025, .043, 1)
    tree.links.new(ray.outputs['Is Camera Ray'], mix.inputs[0])
    tree.links.new(bg.outputs[0], mix.inputs[1])
    tree.links.new(color.outputs[0], mix.inputs[2])
    tree.links.new(mix.outputs[0], tree.nodes.get('World Output').inputs[0])
    focus = Vector((-.01, .158, -.18))
    camera = bpy.data.objects.new('Studio camera', bpy.data.cameras.new('Studio'))
    scene.collection.objects.link(camera)
    camera.location = focus + Vector((1, -.40, .245))
    aim(camera, focus)
    camera.data.type = 'ORTHO'
    camera.data.ortho_scale = .48
    camera.data.clip_start = .01
    scene.camera = camera
    for name, delta, energy, size, tint in [
            ('Key', (.42, -.14, .44), 13, .52, (1., .92, .85)),
            ('Edge', (-.25, .075, .35), 16, .37, (.42, .74, 1.)),
            ('Fill', (.25, .40, .04), 6, .32, (.8, .91, 1.)),
            ('Kicker', (-.1, -.4, .04), 8, .24, (1., .44, .23))]:
        lamp = bpy.data.lights.new(name, 'AREA')
        lamp.energy, lamp.color, lamp.size = energy, tint, size
        lamp.shape, lamp.size_y = 'RECTANGLE', size * .5
        obj = bpy.data.objects.new(name, lamp)
        scene.collection.objects.link(obj)
        obj.location = focus + Vector(delta)
        aim(obj, focus)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                space = area.spaces.active
                space.shading.type = 'MATERIAL'
                space.overlay.show_overlays = False
                space.region_3d.view_perspective = 'ORTHO'
                space.region_3d.view_location = focus
                space.region_3d.view_distance = .65
                space.region_3d.view_rotation = camera.rotation_euler.to_quaternion()


def build(model):
    glb = convert(model)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = 24
    bpy.ops.import_scene.gltf(filepath=str(glb))
    timeline(scene)
    studio(scene)
    bpy.ops.file.pack_all()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ART / (model + '.blend')))
    print('EXPORTED', model, flush=True)

def render(model):
    RENDERS.mkdir(exist_ok=True, parents=True)
    bpy.ops.wm.open_mainfile(filepath=str(ART / (model + '.blend')), load_ui=False, use_scripts=False)
    scene = bpy.context.scene
    prefs = bpy.context.preferences.addons['cycles'].preferences
    if 'OPTIX' in {item[0] for item in prefs.get_device_types(bpy.context)}:
        prefs.compute_device_type = 'OPTIX'
        prefs.refresh_devices()
        for device in prefs.devices:
            device.use = device.type == 'OPTIX'
        if any(device.use for device in prefs.devices):
            scene.cycles.device = 'GPU'
    scene.frame_set(1)
    settings = scene.render
    settings.use_persistent_data = True
    settings.filepath = str(RENDERS / (model + '.png'))
    bpy.ops.render.render(write_still=True)
    # A wider fixed lens for both videos. Ease down briefly for the reload.
    camera = scene.camera
    camera.data.ortho_scale = .60
    origin = camera.location + Vector((0, -.022, .025))
    for f, z in [(1,0.), (60,0.), (82,-.071), (95,-.071), (113,0.)]:
        camera.location = origin + Vector((0,0,z))
        camera.keyframe_insert(data_path='location', frame=f)
    settings.fps = 12  # Half speed for the videos only.
    settings.resolution_x, settings.resolution_y = 800, 600
    scene.cycles.samples = 8
    settings.image_settings.media_type = 'VIDEO'
    settings.image_settings.file_format = 'FFMPEG'
    settings.ffmpeg.format = 'MPEG4'
    settings.ffmpeg.codec = 'H264'
    settings.ffmpeg.constant_rate_factor = 'HIGH'
    settings.filepath = str(RENDERS / (model + '.mp4'))
    bpy.ops.render.render(animation=True)


if __name__ == '__main__':
    ART.mkdir(exist_ok=True, parents=True)
    models = ('heavy_pistol',) if '--heavy-only' in sys.argv else MODELS
    if '--render-only' not in sys.argv:
        for key in models:
            build(key)
    if '--render' in sys.argv or '--render-only' in sys.argv:
        for key in models:
            render(key)
