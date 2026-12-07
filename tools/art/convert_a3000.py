"""D-051 · Tactical A3000 (GoldSrc v_usp.mdl) -> Godot viewmodel GLB, world GLB and manifest.

Pure Python (numpy + Pillow); Blender/SourceIO are not required. The supplied pack in
`assets/Tactical A3000/` is read only. Outputs in resources/local_experiments/a3000/:
  a3000.glb         skinned viewmodel: weapon + the pack's own hands, 42 bones, 16 native clips
  a3000_world.glb   static weapon (rest pose, no hands) for pickups, wall and showcase
  sound/*.wav       copies of the pack's mechanical sounds, played on the native MDL events
  conversion.json   hashes, clips (fps/frames/events), muzzle, weapon-only wall bounds

The GLB keeps the GoldSrc eye at its origin: the runtime places that origin on the camera,
so framing matches the original first-person view. Usage:
  python tools/art/convert_a3000.py [--root <godot project>]
"""
import argparse
import hashlib
import json
import math
import shutil
from pathlib import Path

import numpy as np

from goldsrc_mdl import Mdl, NF_ADDITIVE, NF_MASKED, quat_matrix
from gltf_writer import GlbWriter

INCH = 0.0254
# GoldSrc (X forward, Y left, Z up) -> Godot (X right, Y up, -Z forward)
BASIS = np.array([[0, -1, 0], [0, 0, 1], [-1, 0, 0]], float)
# The pack is authored left-handed (gun at +Y, left of the eye); GoldSrc mirrors it with
# cl_righthand. Same here: the viewmodel root mirrors source Y so the gun sits right of the eye.
RIGHT_HAND = np.diag([1.0, -1.0, 1.0])
VIEW_BASIS = BASIS @ RIGHT_HAND
HAND_PARTS = {'studio_1'}  # body part index 1 holds REF_HANDS
WORLD_LENGTH_M = 0.40
# Clips the runtime plays (silencer attached). The *_unsil clips park the silencer behind the eye.
USED_CLIPS = ['idle', 'shoot1', 'shoot2', 'shoot3', 'shootlast', 'reload', 'draw']


def matrix_quat(m):
    t = np.trace(m)
    if t > 0:
        s = math.sqrt(t + 1.0) * 2
        return ((m[2, 1] - m[1, 2]) / s, (m[0, 2] - m[2, 0]) / s, (m[1, 0] - m[0, 1]) / s, 0.25 * s)
    i = int(np.argmax(np.diag(m)))
    j, k = (i + 1) % 3, (i + 2) % 3
    s = math.sqrt(1.0 + m[i, i] - m[j, j] - m[k, k]) * 2
    q = [0.0, 0.0, 0.0, 0.0]
    q[i] = 0.25 * s
    q[j] = (m[j, i] + m[i, j]) / s
    q[k] = (m[k, i] + m[i, k]) / s
    q[3] = (m[k, j] - m[j, k]) / s
    return tuple(q)


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def build_geometry(mdl, world, part_filter):
    """Triangles of the selected body parts, posed by `world` bone matrices, GoldSrc space."""
    groups = {}
    for p, part in enumerate(mdl.bodyparts):
        if not part_filter(p):
            continue
        model = part['models'][0]
        for mesh in model['meshes']:
            tex_index = mdl.skinref[mesh['skinref']]
            tex = mdl.textures[tex_index]
            g = groups.setdefault((p, tex_index), {'pos': [], 'nrm': [], 'uv': [], 'joint': [], 'index': [], 'map': {}})
            for tri in mesh['tris']:
                ids = []
                for vert, norm, s, t in tri:
                    key = (vert, norm, s, t)
                    if key not in g['map']:
                        vb = model['vert_bones'][vert]
                        nb = model['norm_bones'][norm]
                        pos = world[vb] @ np.r_[model['verts'][vert], 1.0]
                        nrm = world[nb][:3, :3] @ model['norms'][norm]
                        g['map'][key] = len(g['pos'])
                        g['pos'].append(pos[:3])
                        g['nrm'].append(nrm / (np.linalg.norm(nrm) or 1.0))
                        g['uv'].append((s / tex['width'], t / tex['height']))
                        g['joint'].append(vb)
                    ids.append(g['map'][key])
                g['index'].append(ids)
    for g in groups.values():
        for key in ['pos', 'nrm', 'uv', 'index']:
            g[key] = np.array(g[key], float if key != 'index' else int)
        g['joint'] = np.array(g['joint'], int)
        # GoldSrc front faces are clockwise; glTF wants counter-clockwise. Decide from normals.
        p = g['pos'][g['index']]
        face = np.cross(p[:, 1] - p[:, 0], p[:, 2] - p[:, 0])
        agree = np.einsum('ij,ij->i', face, g['nrm'][g['index']].sum(1))
        if (agree < 0).sum() > (agree > 0).sum():
            g['index'] = g['index'][:, [0, 2, 1]]
        g['agreement'] = float(max((agree < 0).sum(), (agree > 0).sum()) / max(1, len(agree)))
    return groups


def material_for(writer, mdl, tex_index, cache):
    if tex_index in cache:
        return cache[tex_index]
    tex = mdl.textures[tex_index]
    rgba = mdl.texture_rgba(tex_index)
    texture = writer.texture(rgba, Path(tex['name']).stem, nearest=False)
    mode, color = 'OPAQUE', (1, 1, 1, 1)
    if tex['flags'] & NF_MASKED:
        mode = 'MASK'
    if tex['flags'] & NF_ADDITIVE:
        mode, color = 'BLEND', (1, 1, 1, 0.35)
    cache[tex_index] = writer.material('A3000_' + Path(tex['name']).stem, texture, color, mode,
                                       double_sided=mode != 'OPAQUE')
    return cache[tex_index]


def to_godot(points):
    return (BASIS @ np.asarray(points).T).T * INCH


def to_view(points):
    """Viewmodel space (right-handed mirror), as the A3000Viewmodel root node places it."""
    return (VIEW_BASIS @ np.asarray(points).T).T * INCH


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', default=str(Path(__file__).resolve().parents[2]))
    args = parser.parse_args()
    root = Path(args.root)
    source = root / 'assets/Tactical A3000'
    mdl_path = source / 'models/v_usp.mdl'
    out = root / 'resources/local_experiments/a3000'
    out.mkdir(parents=True, exist_ok=True)
    mdl = Mdl(mdl_path.read_bytes())
    rest = mdl.rest_pose()
    rest_world = mdl.world_matrices(rest)
    hands_part = 1

    # --- skinned viewmodel ---------------------------------------------------------------
    w = GlbWriter()
    origin = w.node('A3000Viewmodel', rotation=matrix_quat(BASIS), scale=(INCH, -INCH, INCH))
    joints = []
    for i, bone in enumerate(mdl.bones):
        parent = origin if bone['parent'] < 0 else joints[bone['parent']]
        joints.append(w.node(bone['name'], parent, translation=rest[i][0], rotation=rest[i][1]))
    skin = w.skin('A3000Skin', joints, [np.linalg.inv(m) for m in rest_world], skeleton=origin)
    cache = {}
    agreement = {}
    for label, selector in [('A3000Weapon', lambda p: p != hands_part), ('A3000Hands', lambda p: p == hands_part)]:
        prims = []
        for (part, tex_index), g in sorted(build_geometry(mdl, rest_world, selector).items()):
            agreement['%s/%s' % (label, mdl.textures[tex_index]['name'])] = round(g['agreement'], 3)
            joints4 = np.zeros((len(g['joint']), 4), int)
            joints4[:, 0] = g['joint']
            weights = np.zeros((len(g['joint']), 4))
            weights[:, 0] = 1.0
            prims.append({'positions': g['pos'], 'normals': g['nrm'], 'uvs': g['uv'], 'indices': g['index'],
                          'material': material_for(w, mdl, tex_index, cache), 'joints': joints4, 'weights': weights})
        mesh = w.mesh(label, prims)
        w.node(label, origin, mesh=mesh, skin=skin)
    for a, att in enumerate(mdl.attachments):
        w.node('Attachment%d' % a, joints[att['bone']], translation=att['origin'])

    clips = {}
    weapon_low, weapon_high = np.full(3, np.inf), np.full(3, -np.inf)
    weapon_geo = build_geometry(mdl, [np.eye(4)] * len(mdl.bones), lambda p: p != hands_part)
    local_points = []
    for (part, _), g in weapon_geo.items():
        local_points.append((g['joint'], g['pos']))
    for s, seq in enumerate(mdl.sequences):
        frames = max(1, seq['frames'])
        times = np.arange(frames) / seq['fps']
        poses = [mdl.bone_pose(s, f) for f in range(frames)]
        channels = []
        for b in range(len(mdl.bones)):
            pos = np.array([p[b][0] for p in poses])
            rot = np.array([p[b][1] for p in poses])
            for k in range(1, len(rot)):
                if np.dot(rot[k], rot[k - 1]) < 0:
                    rot[k] = -rot[k]
            channels.append((joints[b], 'translation', times, pos))
            channels.append((joints[b], 'rotation', times, rot))
        w.animation(seq['name'], channels)
        for pose in (poses if seq['name'] in USED_CLIPS else []):
            world = mdl.world_matrices(pose)
            for bones_of, pts in local_points:
                h = np.c_[pts, np.ones(len(pts))]
                posed = np.einsum('nij,nj->ni', np.array(world)[bones_of], h)[:, :3]
                g = to_view(posed)
                weapon_low = np.minimum(weapon_low, g.min(0))
                weapon_high = np.maximum(weapon_high, g.max(0))
        clips[seq['name']] = {'fps': seq['fps'], 'frames': seq['frames'],
                              'duration': (frames - 1) / seq['fps'] if frames > 1 else 0.0,
                              'events': [{'time': e['frame'] / seq['fps'], 'event': e['event'],
                                          'sound': Path(e['options']).name if e['event'] == 5004 else '',
                                          'options': e['options']} for e in seq['events']]}
    viewmodel = out / 'a3000.glb'
    w.save(viewmodel, extras={'source': 'Tactical A3000 v_usp.mdl (creator-supplied pack)', 'decision': 'D-051'})

    # --- static world model --------------------------------------------------------------
    ww = GlbWriter()
    geo = build_geometry(mdl, rest_world, lambda p: p != hands_part)
    # Lay the weapon level: barrel (Body -> silencer) along -Z, slide above the magazine (+Y).
    names = [b['name'] for b in mdl.bones]
    at = {n: to_godot([rest_world[names.index(n)][:3, 3]])[0] for n in ['Body', 'silencer', 'Magaine', 'f1slide']}
    forward = at['silencer'] - at['Body']
    forward /= np.linalg.norm(forward)
    up = at['f1slide'] - at['Magaine']
    up -= forward * np.dot(up, forward)
    up /= np.linalg.norm(up)
    right = np.cross(forward, up)
    level = np.array([right, up, -forward])  # rows: new X, Y, Z axes in GLB space
    def place(points):
        return (level @ to_godot(points).T).T
    allp = place(np.concatenate([g['pos'] for g in geo.values()]))
    low, high = allp.min(0), allp.max(0)
    length = float((high - low)[2])
    scale = WORLD_LENGTH_M / length
    center = (low + high) / 2
    wcache = {}
    prims = []
    for (part, tex_index), g in sorted(geo.items()):
        prims.append({'positions': (place(g['pos']) - center) * scale,
                      'normals': (level @ BASIS @ g['nrm'].T).T, 'uvs': g['uv'], 'indices': g['index'],
                      'material': material_for(ww, mdl, tex_index, wcache)})
    ww.node('A3000World', mesh=ww.mesh('A3000World', prims))
    world_path = out / 'a3000_world.glb'
    ww.save(world_path, extras={'source': 'Tactical A3000 v_usp.mdl (rest pose, no hands)', 'decision': 'D-051'})

    # --- sounds and manifest ---------------------------------------------------------------
    sound_dir = out / 'sound'
    sound_dir.mkdir(exist_ok=True)
    for wav in sorted((source / 'sound/weapons').glob('*.wav')):
        shutil.copyfile(wav, sound_dir / wav.name)
    manifest = {
        'tool': 'tools/art/convert_a3000.py', 'decision': 'D-051',
        'source_files': {str(p.relative_to(root)).replace('\\', '/'): sha(p) for p in sorted(source.rglob('*')) if p.is_file()},
        'bones': len(mdl.bones), 'textures': [t['name'] for t in mdl.textures],
        'body_parts': [{'name': b['name'], 'model': b['models'][0]['name']} for b in mdl.bodyparts],
        'animations': clips,
        'winding_agreement': agreement,
        'eye_origin': 'GLB origin = GoldSrc eye; runtime places it on the camera',
        'used_clips': USED_CLIPS,
        'wall_bounds': {'position': [float(v) for v in weapon_low], 'size': [float(v) for v in weapon_high - weapon_low]},
        'wall_bounds_scope': 'weapon mesh only, every frame of used_clips, GLB space (right-handed mirror); hands are visual',
        'world_model': {'length_m': WORLD_LENGTH_M, 'source_length_m': length},
        'output_sha256': {p.name: sha(p) for p in [viewmodel, world_path]},
        'sounds': sorted(p.name for p in sound_dir.glob('*.wav')),
    }
    (out / 'conversion.json').write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    print(json.dumps({k: manifest[k] for k in ['bones', 'winding_agreement', 'wall_bounds', 'output_sha256']}, indent=1))


if __name__ == '__main__':
    main()
