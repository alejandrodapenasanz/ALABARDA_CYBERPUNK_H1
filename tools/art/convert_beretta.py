"""D-052 · Beretta M9 (PSX Pistol Pack) -> Godot viewmodel GLB + world GLB for the suppressed pistol.

The supplied `assets/GUNS/PSX_PISTOL_PACK/Files/Baretta9M/` pack is read only. Its FBX holds seven
rigid meshes (Body, Slide, Hammer&Trigger, MagazineFull, Supressor, plus a loose Magazine and a 9MM
round used only for the pack previews) and NO animation: no AnimationStack, no skin, and the
"slides back" image is a still preview. Because the slide, the magazine and the hammer/trigger are
separate pieces, the clips below are authored here on those pieces (own work, D-052): the slide
cycles on every shot and locks back on the last round, the empty reload releases it.

Outputs in resources/local_experiments/beretta_m9/: beretta_m9.glb, beretta_m9_world.glb,
conversion.json. Mechanical sounds reuse the local A3000 WAVs (A-019) through sound events.
Usage: python tools/art/convert_beretta.py [--root <godot project>]
"""
import argparse
import hashlib
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image

from fbx_binary import Scene
from gltf_writer import GlbWriter

PACK = 'assets/GUNS/PSX_PISTOL_PACK/Files/Baretta9M'
# Model-space placement (pre-viewmodel_offset), shared with the A-008 pistol grip (D-048) and the Uzi.
GRIP_TARGET = np.array([-0.01, -0.20, -0.06])
REAL_LENGTH_M = 0.217                         # Beretta 92FS / M9 overall length without suppressor
# The A-008 hands are large: at real size the pistol reads as a toy (creator feedback D-052, like
# the revolver x1.35 in D-047). Viewmodel only; the world model keeps the real size.
VIEW_SCALE = 1.5
GRIP_SOURCE = np.array([-76.0, 95.0, 0.0])    # centre of the grip, FBX world units
MUZZLE_SOURCE = np.array([279.5, 168.6, 0.0])  # front face of the suppressor, FBX world units
HAMMER_PIVOT = np.array([-93.0, 158.0, 0.0])
TRIGGER_PIVOT = np.array([-18.0, 140.0, 0.0])
MAG_AXIS_SOURCE = np.array([-36.0, -120.0, 0.0])  # magazine well, top -> bottom
SLIDE_TRAVEL_M = 0.032
SOUNDS = 'res://resources/local_experiments/a3000/sound/'

# FBX world (Y up, muzzle +X) -> Godot (Y up, muzzle -Z): +X -> -Z, +Z -> +X. Proper rotation.
ROT = np.array([[0.0, 0.0, 1.0], [0.0, 1.0, 0.0], [-1.0, 0.0, 0.0]])
RIGHT, BACK = np.array([1.0, 0, 0]), np.array([0, 0, 1.0])


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def black_metal():
    """Paint a soft studio reflection into the UVs, also visible under the matte PSX shader."""
    angle, u = np.mgrid[0:128, 0:256]
    angle = (angle + .5) * (2 * np.pi / 128)
    u = (u + .5) / 256
    def band(a, sharpness):
        return np.exp((np.cos(angle - a) - 1) * sharpness)
    shade = 19 + 26 * band(-.32, 4) + 35 * band(-.52, 48) + 18 * band(1.47, 24) + 12 * band(-1.85, 32)
    edge = np.minimum(u, 1-u)
    shade *= np.clip(edge / .09, .54, 1)
    shade += 29 * np.exp(-((edge - .067) / .012)**2)
    shade -= 9 * np.exp(-((edge - .106) / .007)**2)
    shade += np.random.default_rng(58).normal(0, 2.1, u.shape)
    return np.clip(shade[..., None] * [.93, .97, 1.04], 0, 255).astype(np.uint8)


def round_shell(points):
    """Replace the faceted prop silhouette within its existing source-space bounds."""
    lo, hi = points.min(0), points.max(0)
    centre = (hi + lo) / 2
    radius = min(hi[1:] - lo[1:]) / 2
    # Axial fraction, relative radius, normal tilt and U. Keep caps flat and bevels smooth.
    rings = [(0, 0, -90, .004), (0, .90, -90, .052), (.004, .97, -45, .067),
             (.012, 1, 0, .08), (.988, 1, 0, .92), (.996, .97, 45, .933),
             (1, .90, 90, .948), (1, 0, 90, .996)]
    def vertex(i, j):
        t, r, tilt, u = rings[i]
        a = j * math.tau / 32
        axis = np.array([0, math.cos(a), math.sin(a)])
        p = centre + radius * r * axis
        p[0] = lo[0] + t * (hi[0] - lo[0])
        n = axis * math.cos(math.radians(tilt))
        n[0] = math.sin(math.radians(tilt))
        return p, n, (u, j/32)
    corners = []
    for i in range(len(rings)-1):
        for j in range(32):
            a, b = vertex(i, j), vertex(i, j+1)
            c, d = vertex(i+1, j+1), vertex(i+1, j)
            if rings[i][1]:
                corners.extend((a, b, c))
            if rings[i+1][1]:
                corners.extend((a, c, d))
    return (*[np.array(data) for data in zip(*corners)], np.full(len(corners)//3, 'BlackMetal'))


def axis_angle(axis, degrees):
    axis = np.asarray(axis, float) / np.linalg.norm(axis)
    h = math.radians(degrees) * 0.5
    return np.r_[axis * math.sin(h), math.cos(h)]


def qmat(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


class Track:
    """Keys of one node: offset (metres) and rotation (axis, degrees) in Kick space."""

    def __init__(self):
        self.keys = {}

    def key(self, t, move=(0, 0, 0), turn=(RIGHT, 0.0)):
        self.keys[round(t, 4)] = (np.asarray(move, float), (np.asarray(turn[0], float), float(turn[1])))
        return self

    def at(self, t):
        times = sorted(self.keys)
        if t <= times[0]:
            return self.keys[times[0]]
        if t >= times[-1]:
            return self.keys[times[-1]]
        i = max(j for j in range(len(times)) if times[j] <= t)
        t0, t1 = times[i], times[i + 1]
        (m0, (a0, d0)), (m1, (a1, d1)) = self.keys[t0], self.keys[t1]
        f = (t - t0) / (t1 - t0)
        axis = a1 if abs(d1) > 1e-9 else a0
        return m0 + (m1 - m0) * f, (axis, d0 + (d1 - d0) * f)


def clips(mag_axis, motion=None):
    """Authored motion (own work, D-052). Native seconds; the runtime plays shots at native speed
    and retimes reload/draw to WeaponData, so cadence and balance are unchanged."""
    back = (0, 0, SLIDE_TRAVEL_M)
    c = {}
    breath = [(0, 0, 0), (0.5, 0.0025, 0.35), (1.0, 0, 0), (1.5, -0.0025, -0.35), (2.0, 0, 0)]

    def idle(slide_move):
        k = Track()
        for t, y, pitch in breath:
            k.key(t, (0, y, 0), (RIGHT, pitch))
        return {'Kick': k, 'Slide': Track().key(0, slide_move).key(2.0, slide_move)}

    c['idle'] = idle((0, 0, 0))
    c['idle_empty'] = idle(back)

    def shot(last):
        kick = Track().key(0).key(0.03, (0.003, 0.008, 0.035), (RIGHT, 6.0)) \
            .key(0.09, (0.001, 0.003, 0.01), (RIGHT, 1.8)).key(0.22)
        slide = Track().key(0).key(0.025, back)
        if last:
            slide.key(0.22, back)
        else:
            slide.key(0.045, back).key(0.085, (0, 0, 0)).key(0.22, (0, 0, 0))
        trigger = Track().key(0).key(0.015, turn=(RIGHT, -16)).key(0.07, turn=(RIGHT, -16)).key(0.13).key(0.22)
        # The hammer falls on the shot and the slide cocks it again as it runs back.
        hammer = Track().key(0).key(0.01, turn=(RIGHT, -38)).key(0.025, turn=(RIGHT, -38)).key(0.045).key(0.22)
        return {'Kick': kick, 'Slide': slide, 'Trigger': trigger, 'Hammer': hammer}

    c['shoot'] = shot(False)
    c['shootlast'] = shot(True)

    def reload(empty):
        out, gone = mag_axis * 0.05, mag_axis * 0.16
        k = Track().key(0).key(0.22, (-0.015, -0.025, 0.02), (BACK, 24)).key(1.05, (-0.015, -0.025, 0.02), (BACK, 24))
        mag = Track().key(0).key(0.26).key(0.34, out).key(0.48, gone).key(0.70, gone).key(0.92, out).key(1.0)
        if empty:
            k.key(1.2, (0.0, -0.01, 0.015), (RIGHT, 6)).key(1.3, (0, 0.004, 0.03), (RIGHT, 9)).key(1.5)
            slide = Track().key(0, back).key(1.2, back).key(1.25, (0, 0, 0)).key(1.5, (0, 0, 0))
            mag.key(1.5)
        else:
            k.key(1.2, (0, 0, 0.012), (RIGHT, 4)).key(1.35)
            slide = Track().key(0).key(1.35)
            mag.key(1.35)
        return {'Kick': k, 'Magazine': mag, 'Slide': slide}

    c['reload'] = reload(False)
    c['reload_empty'] = reload(True)
    # draw: rise from below the screen with a small overshoot (compact for the wall envelope)
    k = Track().key(0, (0.03, -0.12, 0.05), (RIGHT, -18)).key(0.26, (0, 0.01, 0), (RIGHT, 3)).key(0.38).key(0.5)
    c['draw'] = {'Kick': k, 'Slide': Track().key(0).key(0.5)}
    if motion:
        # D-057: override just the two visual channels exported from Blender.
        for name, keys in motion['kick_xyz_pitch'].items():
            track = Track()
            for time, (x, y, z, pitch) in keys.items():
                track.key(float(time), [x, y, z] - GRIP_TARGET, (RIGHT, pitch))
            c[name]['Kick'] = track
        for name, keys in motion['slide_z'].items():
            track = Track()
            for time, z in keys.items():
                track.key(float(time), (0, 0, z))
            c[name]['Slide'] = track
    # Every clip drives every animated node, so no pose leaks from the previous clip.
    for tracks in c.values():
        end = max(t for tr in tracks.values() for t in tr.keys)
        for name in ['Kick', 'Slide', 'Trigger', 'Hammer', 'Magazine']:
            if name not in tracks:
                tracks[name] = Track().key(0).key(end)
    return c


# Native sound events (seconds on the native clip), keyed by RiggedViewmodel._key_sounds.
EVENTS = {
    'reload': [(0.30, 'usp_magout.wav'), (0.95, 'usp_magin.wav')],
    'reload_empty': [(0.30, 'usp_magout.wav'), (0.95, 'usp_magin.wav'), (1.2, 'usp_sliderelease.wav')],
    'draw': [(0.05, 'usp_draw.wav')],
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', default=str(Path(__file__).resolve().parents[2]))
    parser.add_argument('--original-textures', action='store_true',
                        help='Use the supplied small atlas instead of the D-056 Blender derivative')
    args = parser.parse_args()
    root = Path(args.root)
    source = root / PACK
    out = root / 'resources/local_experiments/beretta_m9'
    out.mkdir(parents=True, exist_ok=True)
    scene = Scene((source / 'Baretta9M.fbx').read_bytes())
    models = scene.models()
    by_name = {scene.name_of(m): uid for uid, m in models.items()}

    def part(name):
        """World-space triangles (positions, normals, uvs, material names per triangle)."""
        uid = by_name[name]
        full = scene.world_matrix(uid) @ scene.geometric_matrix(uid)
        mats = [scene.name_of(scene.objects[x]) for x in scene.children_of(uid, 'Material')]
        P, N, UV, M = scene.mesh(scene.children_of(uid, 'Geometry')[0])
        P = (full @ np.c_[P, np.ones(len(P))].T).T[:, :3]
        N = (np.linalg.inv(full[:3, :3]).T @ N.T).T
        UV = UV.copy()
        UV[:, 1] = 1.0 - UV[:, 1]
        return P, N, UV, np.array([mats[i] for i in M])

    body = part('Body')
    slide = part('Slide')
    length_src = max(body[0][:, 0].max(), slide[0][:, 0].max()) - min(body[0][:, 0].min(), slide[0][:, 0].min())
    scale = REAL_LENGTH_M / float(length_src) * VIEW_SCALE

    def to_kick(points):
        """FBX world -> Kick space (Kick sits on GRIP_TARGET in Model space)."""
        return (ROT @ ((np.atleast_2d(points) - GRIP_SOURCE) * scale).T).T

    textures = {
        'Material.006': np.asarray(Image.open(source / 'Textures/9mm.jpg').convert('RGB')),
        'Material.009': np.asarray(Image.open(source / 'Textures/BarettaMag.jpg').convert('RGB')),
    }
    enhanced_atlas = root / 'art_sources/beretta_m9/beretta_albedo.png'
    atlas_path = enhanced_atlas if enhanced_atlas.is_file() and not args.original_textures else source / 'Textures/BarettaText.jpg'
    enhanced_materials = atlas_path == enhanced_atlas
    gun_texture = atlas_path.read_bytes() if enhanced_materials else np.asarray(Image.open(atlas_path).convert('RGB'))
    for name in ['Material.007', 'Material.008', 'Material.010', 'Material.011']:
        textures[name] = gun_texture

    hammer_trigger = part('Hammer&Trigger')
    centroid_x = hammer_trigger[0].reshape(-1, 3, 3)[:, :, 0].mean(1)
    is_hammer = centroid_x < -60.0

    def subset(tris, mask):
        corner = np.repeat(mask, 3)
        return tuple(a[corner] for a in tris[:3]) + (tris[3][mask],)

    shell = part('Supressor')
    if enhanced_materials:
        shell = round_shell(shell[0])
        textures['BlackMetal'] = black_metal()
    pieces = {  # node -> (pivot in FBX world, [triangle sets])
        'Frame': (GRIP_SOURCE, [body, shell]),
        'Slide': (GRIP_SOURCE, [slide]),
        'Hammer': (HAMMER_PIVOT, [subset(hammer_trigger, is_hammer)]),
        'Trigger': (TRIGGER_PIVOT, [subset(hammer_trigger, ~is_hammer)]),
        'Magazine': (GRIP_SOURCE, [part('MagazineFull')]),
    }
    mag_axis = ROT @ (MAG_AXIS_SOURCE / np.linalg.norm(MAG_AXIS_SOURCE))
    muzzle = to_kick(MUZZLE_SOURCE)[0]

    def build(writer, flat):
        """Writes the meshes; flat=True bakes everything into one rest-pose node set."""
        mat_index = {}
        for name, rgba in textures.items():
            key = id(rgba)
            if key not in mat_index:
                tex = writer.texture(rgba, 'Beretta_%s' % name.replace('.', '_'), nearest=False)
                mat_index[key] = writer.material('Beretta_%s' % name.replace('.', '_'), tex,
                                                 roughness=.34 if name == 'BlackMetal' else .9,
                                                 metallic=.72 if name == 'BlackMetal' else 0.)
        metal_index = writer.material('Beretta_DarkMetal_D056', color=(.035, .04, .045, 1), roughness=.85) if enhanced_materials else None
        prims_by_node = {}
        for node, (pivot, sets) in pieces.items():
            prims = []
            offset = to_kick(pivot)[0]
            for P, N, UV, mats in sets:
                Pk = to_kick(P) - (0 if flat else offset)
                Nk = (ROT @ N.T).T
                Nk /= np.maximum(np.linalg.norm(Nk, axis=1, keepdims=True), 1e-9)
                for name in sorted(set(mats.tolist())):
                    sel = np.repeat(mats == name, 3)
                    prims.append({'positions': Pk[sel], 'normals': Nk[sel], 'uvs': UV[sel],
                                  'indices': np.arange(int(sel.sum())).reshape(-1, 3),
                                  'material': metal_index if enhanced_materials and node == 'Trigger'
                                              else mat_index[id(textures[name])]})
            prims_by_node[node] = (offset, prims)
        return prims_by_node

    # --- viewmodel ------------------------------------------------------------------------
    w = GlbWriter(generator='ALABARDA tools/art (D-052)')
    viewmodel = w.node('BerettaViewmodel')
    kick = w.node('Kick', viewmodel, translation=GRIP_TARGET)
    node_of, rest = {}, {}
    for node, (offset, prims) in build(w, False).items():
        node_of[node] = w.node(node, kick, translation=offset, mesh=w.mesh('Beretta' + node, prims))
        rest[node] = offset
    w.node('Muzzle', kick, translation=muzzle)

    motion_path = enhanced_atlas.with_name('beretta_motion.json')
    motion = json.loads(motion_path.read_text(encoding='utf-8')) if motion_path.is_file() else None
    authored = clips(mag_axis, motion)
    clip_info = {}
    # Corners of each piece's local AABB (what Godot and the wall tests use), not bare vertices:
    # rotated, the box reaches further than the vertices and the envelope must cover it.
    weapon_points = {}
    for node, (pivot, sets) in pieces.items():
        pts = np.concatenate([to_kick(s[0]) - to_kick(pivot)[0] for s in sets])
        lo, hi = pts.min(0), pts.max(0)
        weapon_points[node] = np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])])
    low, high = np.full(3, np.inf), np.full(3, -np.inf)
    for name, tracks in authored.items():
        times = sorted({t for tr in tracks.values() for t in tr.keys})
        channels = []
        for target, track in tracks.items():
            pos, rot = [], []
            for t in times:
                move, (axis, degrees) = track.at(t)
                pos.append((GRIP_TARGET if target == 'Kick' else rest[target]) + move)
                rot.append(axis_angle(axis, degrees))
            for k in range(1, len(rot)):
                if np.dot(rot[k], rot[k - 1]) < 0:
                    rot[k] = -rot[k]
            node = kick if target == 'Kick' else node_of[target]
            channels.append((node, 'translation', np.array(times), np.array(pos)))
            channels.append((node, 'rotation', np.array(times), np.array(rot)))
        w.animation(name, channels)
        info = {'duration': times[-1], 'keys': len(times), 'nodes': sorted(tracks)}
        if name in EVENTS:
            info['events'] = [{'time': t, 'sound': s} for t, s in EVENTS[name]]
        clip_info[name] = info
        # Envelope in Model space: every weapon piece posed by Kick and by itself at each key.
        for t in times:
            kmove, (kaxis, kdeg) = tracks['Kick'].at(t)
            kq = qmat(axis_angle(kaxis, kdeg))
            for node, pts in weapon_points.items():
                move, (axis, deg) = tracks[node].at(t) if node in tracks else (np.zeros(3), (RIGHT, 0.0))
                local = (qmat(axis_angle(axis, deg)) @ pts.T).T + rest[node] + move
                model = (kq @ local.T).T + GRIP_TARGET + kmove
                low = np.minimum(low, model.min(0))
                high = np.maximum(high, model.max(0))
    glb = out / 'beretta_m9.glb'
    w.save(glb, extras={'source': 'PSX Pistol Pack - Baretta9M (creator-supplied pack)', 'decision': 'D-052',
                        'clips': 'authored for ALABARDA on the supplied pieces'})

    # --- world model: rest pose, centred ----------------------------------------------------
    ww = GlbWriter(generator='ALABARDA tools/art (D-052)')
    prims = [p for _, ps in build(ww, True).values() for p in ps]
    allp = np.concatenate([p['positions'] for p in prims])
    centre = (allp.min(0) + allp.max(0)) / 2
    for p in prims:
        p['positions'] = (p['positions'] - centre) / VIEW_SCALE
    ww.node('BerettaWorld', mesh=ww.mesh('BerettaWorld', prims))
    world_glb = out / 'beretta_m9_world.glb'
    ww.save(world_glb, extras={'source': 'PSX Pistol Pack - Baretta9M (rest pose)', 'decision': 'D-052'})

    manifest = {
        'tool': 'tools/art/convert_beretta.py', 'decision': 'D-052',
        'source_files': {str(p.relative_to(root)).replace('\\', '/'): sha(p) for p in sorted(source.rglob('*')) if p.is_file()},
        'source_animation': 'Baretta9M.fbx: no AnimationStack, no skin; seven rigid meshes. '
                            'Images/PistolsMainSlidesBack.png is a still preview, not an animation.',
        'unused_source_meshes': ['Magazine (loose preview magazine)', '9MM (loose preview round)'],
        'nodes': ['Kick'] + list(pieces) + ['Muzzle'],
        'animations': clip_info,
        'animation_authorship': 'own work for ALABARDA on the supplied pieces (D-052)',
        'sounds': SOUNDS + ' (A-019 local WAVs, same UNVERIFIED status)',
        'scale': scale, 'grip_target': GRIP_TARGET.tolist(), 'muzzle': (muzzle + GRIP_TARGET).tolist(),
        'slide_travel_m': max(motion['slide_z']['shoot'].values()) if motion else SLIDE_TRAVEL_M,
        'arms_pose': 'beretta_m9', 'arms_parent': 'Kick', 'one_hand': True,
        'wall_bounds': {'position': low.tolist(), 'size': (high - low).tolist()},
        'wall_bounds_scope': 'local AABB corners of the weapon pieces, Model space before viewmodel_offset; magazine included over its whole reload path; hands are visual',
        'world_model': {'length_m': float((allp.max(0) - allp.min(0))[2]) / VIEW_SCALE},
        'view_scale': VIEW_SCALE, 'material': 'matte (metallic 0, roughness 0.9), as Godot imports the FBX',
        'albedo_atlas': {'path': str(atlas_path.relative_to(root)).replace('\\', '/'),
                         'sha256': sha(atlas_path), 'size': list(Image.open(atlas_path).size)},
        'output_sha256': {p.name: sha(p) for p in [glb, world_glb]},
    }
    if motion:
        manifest['animation_authorship'] += ', visual recoil and slide from Blender actions (D-057)'
        manifest['motion_source'] = {'path': motion_path.relative_to(root).as_posix(), 'sha256': sha(motion_path)}
    revision = out / 'texture_revision.json'
    if enhanced_materials and revision.is_file():
        manifest['texture_revision'] = 'D-056: Blender reconstruction from supplied higher-resolution sources; texture_revision.json'
        manifest['material'] = 'D-058: black metal shell, metallic .72, roughness .34, baked PSX highlights. Matte body and trigger.'
        report = json.loads(revision.read_text(encoding='utf-8'))
        report['own_material']['surfaces'] = ['trigger']
        report['black_metal'] = dict(decision='D-058', name='Beretta_BlackMetal', segments=32,
                                     metallic=.72, roughness=.34, texture='procedural 256x128', external_sources=[])
        report['output_sha256'] = manifest['output_sha256']
        if motion:
            report['editable_sha256'] = sha(enhanced_atlas.with_name('beretta_m9.blend'))
            report['blender_animation_preview'] = {
                'decision': 'D-057', 'fps': motion['fps'], 'frame_range': [1, 120],
                'track': 'D056_PREVIEW', 'source_actions': list(authored),
                'slide_travel_m': manifest['slide_travel_m'], 'motion_source': manifest['motion_source']}
        revision.write_text(json.dumps(report, indent=2)+'\n', encoding='utf-8')
    (out / 'conversion.json').write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    print(json.dumps({k: manifest[k] for k in ['scale', 'muzzle', 'wall_bounds', 'world_model', 'output_sha256']}, indent=1))
    print({k: v['duration'] for k, v in clip_info.items()})


if __name__ == '__main__':
    main()
