"""D-051 · RetroPSX Regular UZI (Todai, purchased pack) -> Godot viewmodel GLB + world GLB.

The supplied `assets/guns/RetroPSX_Regular_UZI/` pack is read only. Its FBX and .blend carry the
rig (ROOT, chamber, mag, trigger, stock1/2, safety) but zero keyframes: the single action in
uzi.blend is empty. The clips below are authored here ON THAT RIG (own work, D-051), plus a
`Kick` node pivoting at the grip so the A-008 hands follow the gun. The muzzle sprite of the pack
is copied for the runtime flash.

Outputs in resources/local_experiments/uzi/: uzi.glb, uzi_world.glb, muzzle.png, conversion.json.
Usage: python tools/art/convert_uzi.py [--root <godot project>]
"""
import argparse
import hashlib
import json
import math
import shutil
from pathlib import Path

import numpy as np
from PIL import Image

from fbx_binary import Scene
from gltf_writer import GlbWriter

# Model-space placement (pre-viewmodel_offset), shared with the pistol grip of A-008 (D-048).
GRIP_TARGET = np.array([-0.01, -0.20, -0.06])
SCALE = 0.045                # source units -> metres (real Uzi length with the stock out)
UNIT = 0.01                  # FBX world (uzirig x100, centimetres) -> source units used below
GRIP_SOURCE = np.array([0.0, -0.75, 1.70])   # centre of the pistol grip, source units
MUZZLE_SOURCE = np.array([0.0, 1.82, -7.23])  # front face of the barrel (Cylinder.003), source units
WORLD_LENGTH_M = 0.55
TEXTURED = 'Material'


def decompose(m):
    t = m[:3, 3].copy()
    basis = m[:3, :3]
    s = np.linalg.norm(basis, axis=0)
    r = basis / s
    if np.linalg.det(r) < 0:
        s[0] = -s[0]
        r[:, 0] = -r[:, 0]
    return t, quat(r), s


def quat(r):
    tr = np.trace(r)
    if tr > 0:
        k = math.sqrt(tr + 1.0) * 2
        q = ((r[2, 1] - r[1, 2]) / k, (r[0, 2] - r[2, 0]) / k, (r[1, 0] - r[0, 1]) / k, 0.25 * k)
    else:
        i = int(np.argmax(np.diag(r)))
        j, l = (i + 1) % 3, (i + 2) % 3
        k = math.sqrt(1.0 + r[i, i] - r[j, j] - r[l, l]) * 2
        q = [0.0] * 4
        q[i] = 0.25 * k
        q[j] = (r[j, i] + r[i, j]) / k
        q[l] = (r[l, i] + r[i, l]) / k
        q[3] = (r[l, j] - r[j, l]) / k
    q = np.array(q)
    return tuple(q / np.linalg.norm(q))


def axis_angle(axis, degrees):
    axis = np.asarray(axis, float) / np.linalg.norm(axis)
    h = math.radians(degrees) * 0.5
    return np.r_[axis * math.sin(h), math.cos(h)]


def qmul(a, b):
    ax, ay, az, aw = a
    bx, by, bz, bw = b
    return np.array([aw * bx + ax * bw + ay * bz - az * by, aw * by - ax * bz + ay * bw + az * bx,
                     aw * bz + ax * by - ay * bx + az * bw, aw * bw - ax * bx - ay * by - az * bz])


def sha(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


class Track:
    """Keyframes of one node: offsets in Godot space (metres / degrees about Godot axes)."""

    def __init__(self):
        self.keys = {}

    def key(self, t, move=(0, 0, 0), turn=None):
        self.keys[round(t, 4)] = (np.asarray(move, float), turn)
        return self


# Authored motion (own work). Times in seconds at native speed; the runtime retimes reload/draw
# to WeaponData and plays shots at native speed, so cadence still comes from WeaponData.
def clips():
    right, back = (1, 0, 0), (0, 0, 1)
    c = {}
    # idle: breathing sway, looped
    k = Track()
    for t, y, pitch in [(0, 0, 0), (0.5, 0.0025, 0.35), (1.0, 0, 0), (1.5, -0.0025, -0.35), (2.0, 0, 0)]:
        k.key(t, (0, y, 0), (right, pitch))
    c['idle'] = {'Kick': k}
    # shoot: kick back + muzzle climb around the grip, trigger squeeze, fast settle
    k = Track().key(0, turn=(right, 0)).key(0.035, (0.004, 0.006, 0.03), (right, 4.5)) \
        .key(0.09, (0.001, 0.002, 0.008), (right, 1.2)).key(0.16, turn=(right, 0))
    trig = Track().key(0, turn=(right, 0)).key(0.02, turn=(right, -18)).key(0.07, turn=(right, -18)).key(0.12, turn=(right, 0))
    c['shoot'] = {'Kick': k, 'trigger': trig}
    # reload: roll the gun, drop the magazine, insert a fresh one, rack the charging handle
    k = Track().key(0, turn=(back, 0)).key(0.25, (-0.02, -0.03, 0.02), (back, 28)).key(1.15, (-0.02, -0.03, 0.02), (back, 28)) \
        .key(1.3, (0.0, -0.02, 0.02), (right, 8)).key(1.42, (0, -0.02, 0.035), (right, 10)).key(1.6, turn=(right, 0))
    mag = Track().key(0, (0, 0, 0)).key(0.3, (0, 0, 0)).key(0.45, (0, -0.32, 0.02)).key(0.75, (0, -0.32, 0.02)) \
        .key(0.95, (0, -0.03, 0)).key(1.02, (0, 0, 0)).key(1.6, (0, 0, 0))
    bolt = Track().key(0, (0, 0, 0)).key(1.18, (0, 0, 0)).key(1.3, (0, 0, 0.11)).key(1.36, (0, 0, 0.11)).key(1.42, (0, 0, 0)).key(1.6, (0, 0, 0))
    c['reload'] = {'Kick': k, 'mag': mag, 'chamber': bolt}
    # draw: rise from below the screen, overshoot, rack
    # (kept compact: the wall-guard envelope covers every key, plus the procedural holster)
    k = Track().key(0, (0.03, -0.12, 0.05), (right, -18)).key(0.28, (0, 0.01, 0), (right, 3)).key(0.4, turn=(right, 0)).key(0.6, turn=(right, 0))
    bolt = Track().key(0, (0, 0, 0)).key(0.32, (0, 0, 0)).key(0.42, (0, 0, 0.11)).key(0.5, (0, 0, 0)).key(0.6, (0, 0, 0))
    c['draw'] = {'Kick': k, 'chamber': bolt}
    # Every clip drives every animated node, so no pose leaks from the previous clip.
    for tracks in c.values():
        end = max(t for tr in tracks.values() for t in tr.keys)
        for name in ['Kick', 'trigger', 'mag', 'chamber']:
            if name not in tracks:
                tracks[name] = Track().key(0, turn=(right, 0)).key(end, turn=(right, 0))
    return c


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', default=str(Path(__file__).resolve().parents[2]))
    args = parser.parse_args()
    root = Path(args.root)
    source = root / 'assets/guns/RetroPSX_Regular_UZI'
    out = root / 'resources/local_experiments/uzi'
    out.mkdir(parents=True, exist_ok=True)
    scene = Scene((source / 'uzi3.fbx').read_bytes())
    texture = np.asarray(Image.open(source / 'UziTexture.png').convert('RGBA'))

    models = scene.models()
    by_name = {scene.name_of(m): uid for uid, m in models.items()}
    top = [uid for uid in models if scene.parent.get(uid, 0) == 0]
    assert [scene.name_of(models[u]) for u in top] == ['uzirig'], 'unexpected FBX root'
    world = {uid: scene.world_matrix(uid) for uid in models}

    # Godot space: same axes (Y up, -Z forward), uniform SCALE, grip centred on GRIP_TARGET.
    place = np.eye(4)
    place[:3, :3] *= SCALE * UNIT
    place[:3, 3] = -GRIP_SOURCE * SCALE

    def to_godot(points):
        """FBX world points -> Godot Model space."""
        return (place @ np.c_[points, np.ones(len(points))].T).T[:, :3] + GRIP_TARGET

    w = GlbWriter()
    viewmodel = w.node('UziViewmodel')
    kick = w.node('Kick', viewmodel, translation=GRIP_TARGET)
    t, r, s = decompose(place)
    source_root = w.node('UziSource', kick, translation=t, rotation=r, scale=s)
    material = w.material('Uzi_Body', w.texture(texture, 'UziTexture', nearest=False), roughness=0.7, metallic=0.25)
    black = w.material('Uzi_JustBlack', color=(0.03, 0.03, 0.035, 1), roughness=0.6)
    node_of = {}
    weapon_tris = {}

    def emit(uid, parent):
        m = models[uid]
        t, r, s = decompose(scene.local_matrix(uid))
        extra = {}
        prims = []
        mats = [scene.name_of(scene.objects[x]) for x in scene.children_of(uid, 'Material')]
        for gid in scene.children_of(uid, 'Geometry'):
            P, N, UV, M = scene.mesh(gid)
            geo = scene.geometric_matrix(uid)
            P = (geo @ np.c_[P, np.ones(len(P))].T).T[:, :3]
            N = (geo[:3, :3] @ N.T).T
            N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
            UV = UV.copy()
            UV[:, 1] = 1.0 - UV[:, 1]
            weapon_tris[uid] = (world[uid] @ geo @ np.c_[P, np.ones(len(P))].T).T[:, :3]
            for slot, name in enumerate(mats):
                sel = np.repeat(M == slot, 3)
                if not sel.any():
                    continue
                count = int(sel.sum())
                prims.append({'positions': P[sel], 'normals': N[sel], 'uvs': UV[sel],
                              'indices': np.arange(count).reshape(-1, 3),
                              'material': material if name == TEXTURED else black})
        if prims:
            extra['mesh'] = w.mesh(scene.name_of(m), prims)
        node_of[uid] = w.node(scene.name_of(m), parent, translation=t, rotation=r, scale=s, **extra)
        for child in sorted(c for c, p in scene.parent.items() if p == uid):
            emit(child, node_of[uid])

    emit(top[0], source_root)
    muzzle_godot = to_godot(MUZZLE_SOURCE[None] / UNIT)[0]
    w.node('Muzzle', kick, translation=muzzle_godot - GRIP_TARGET)

    # Animations: Godot-space offsets converted into each node's parent frame.
    rest = {}
    for uid, node in node_of.items():
        rest[uid] = decompose(scene.local_matrix(uid))
    authored = clips()
    clip_info = {}
    kick_world_rest = np.eye(4)
    kick_world_rest[:3, 3] = GRIP_TARGET
    low, high = np.full(3, np.inf), np.full(3, -np.inf)
    for name, tracks in authored.items():
        times = sorted({t for tr in tracks.values() for t in tr.keys})
        channels = []
        sampled = {}
        for target, track in tracks.items():
            keys = sorted(track.keys.items())
            pos, rot = [], []
            for t in times:
                move, turn = _interp(keys, t)
                if target == 'Kick':
                    pos.append(GRIP_TARGET + move)
                    rot.append(axis_angle(*turn) if turn else np.array([0, 0, 0, 1.0]))
                else:
                    uid = by_name[target]
                    parent_world = world[scene.parent[uid]]
                    # Godot-space metres -> source world units -> parent local (pre-Kick)
                    delta = np.linalg.inv(parent_world[:3, :3]) @ (np.asarray(move) / (SCALE * UNIT))
                    t0, r0, s0 = rest[uid]
                    pos.append(t0 + delta)
                    if turn:
                        axis_parent = np.linalg.inv(parent_world[:3, :3]) @ np.asarray(turn[0], float)
                        rot.append(qmul(axis_angle(axis_parent, turn[1]), r0))
                    else:
                        rot.append(np.array(r0))
            for k in range(1, len(rot)):
                if np.dot(rot[k], rot[k - 1]) < 0:
                    rot[k] = -rot[k]
            node = kick if target == 'Kick' else node_of[by_name[target]]
            channels.append((node, 'translation', np.array(times), np.array(pos)))
            channels.append((node, 'rotation', np.array(times), np.array(rot)))
            sampled[target] = (np.array(pos), np.array(rot))
        w.animation(name, channels)
        clip_info[name] = {'duration': times[-1], 'keys': len(times), 'nodes': sorted(tracks)}
        # Envelope: every weapon mesh posed by Kick and by its animated ancestor at each key.
        kpos, krot = sampled['Kick']
        for uid, pts_world in weapon_tris.items():
            pts = to_godot(pts_world)
            owner, cursor = None, uid
            while cursor in models and owner is None:
                if scene.name_of(models[cursor]) in tracks and scene.name_of(models[cursor]) != 'Kick':
                    owner = scene.name_of(models[cursor])
                cursor = scene.parent.get(cursor, 0)
            for index, (p, q) in enumerate(zip(kpos, krot)):
                # A magazine out of the gun is visual like the hands (it is in the off hand).
                detached = owner == 'mag'
                move = _interp(sorted(tracks[owner].keys.items()), times[index])[0] if owner and not detached else np.zeros(3)
                moved = (_qm(q) @ (pts + move - GRIP_TARGET).T).T + p
                low = np.minimum(low, moved.min(0))
                high = np.maximum(high, moved.max(0))
    glb = out / 'uzi.glb'
    w.save(glb, extras={'source': 'RetroPSX Regular UZI by Todai (creator-purchased pack)', 'decision': 'D-051',
                        'clips': 'authored for ALABARDA on the supplied rig'})

    # World model: rest pose, centred, length normalised.
    ww = GlbWriter()
    pts_all = np.concatenate(list(weapon_tris.values()))
    lo, hi = pts_all.min(0), pts_all.max(0)
    k = WORLD_LENGTH_M / float(hi[2] - lo[2])
    centre = (lo + hi) / 2
    wm = ww.material('Uzi_Body', ww.texture(texture, 'UziTexture', nearest=False), roughness=0.7, metallic=0.25)
    wb = ww.material('Uzi_JustBlack', color=(0.03, 0.03, 0.035, 1), roughness=0.6)
    prims = []
    for uid in weapon_tris:
        m = models[uid]
        mats = [scene.name_of(scene.objects[x]) for x in scene.children_of(uid, 'Material')]
        for gid in scene.children_of(uid, 'Geometry'):
            P, N, UV, M = scene.mesh(gid)
            full = world[uid] @ scene.geometric_matrix(uid)
            P = ((full @ np.c_[P, np.ones(len(P))].T).T[:, :3] - centre) * k
            N = (np.linalg.inv(full[:3, :3]).T @ N.T).T
            N /= np.maximum(np.linalg.norm(N, axis=1, keepdims=True), 1e-9)
            UV = UV.copy()
            UV[:, 1] = 1.0 - UV[:, 1]
            if np.linalg.det(full[:3, :3]) < 0:
                P, N, UV = (a.reshape(-1, 3, a.shape[1])[:, [0, 2, 1]].reshape(-1, a.shape[1]) for a in (P, N, UV))
            for slot, name in enumerate(mats):
                sel = np.repeat(M == slot, 3)
                if sel.any():
                    prims.append({'positions': P[sel], 'normals': N[sel], 'uvs': UV[sel],
                                  'indices': np.arange(int(sel.sum())).reshape(-1, 3),
                                  'material': wm if name == TEXTURED else wb})
    ww.node('UziWorld', mesh=ww.mesh('UziWorld', prims))
    world_glb = out / 'uzi_world.glb'
    ww.save(world_glb, extras={'source': 'RetroPSX Regular UZI by Todai (rest pose)', 'decision': 'D-051'})
    shutil.copyfile(source / 'muzzle.png', out / 'muzzle.png')

    manifest = {
        'tool': 'tools/art/convert_uzi.py', 'decision': 'D-051',
        'source_files': {str(p.relative_to(root)).replace('\\', '/'): sha(p) for p in sorted(source.iterdir()) if p.is_file()},
        'source_animation': 'uzi3.fbx: no AnimationStack; uzi.blend: action uzirigAction with 0 F-curves',
        'rig_nodes': sorted(n for n in by_name),
        'animations': clip_info,
        'animation_authorship': 'own work for ALABARDA on the supplied rig (D-051)',
        'scale': SCALE, 'grip_target': GRIP_TARGET.tolist(), 'muzzle': muzzle_godot.tolist(),
        'arms_pose': 'pistol_suppressed', 'arms_parent': 'Kick',
        'wall_bounds': {'position': low.tolist(), 'size': (high - low).tolist()},
        'wall_bounds_scope': 'weapon meshes only, Model space before viewmodel_offset; hands and the dropped magazine are visual',
        'world_model': {'length_m': WORLD_LENGTH_M},
        'output_sha256': {p.name: sha(p) for p in [glb, world_glb, out / 'muzzle.png']},
    }
    (out / 'conversion.json').write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + '\n', encoding='utf-8')
    print(json.dumps({k: manifest[k] for k in ['animations', 'muzzle', 'wall_bounds', 'output_sha256']}, indent=1))


def _interp(keys, t):
    """Linear interpolation of (move, turn) keys; turn angles interpolate on a shared axis."""
    times = [k for k, _ in keys]
    if t <= times[0]:
        return keys[0][1]
    if t >= times[-1]:
        return keys[-1][1]
    i = max(j for j in range(len(times)) if times[j] <= t)
    (t0, (m0, r0)), (t1, (m1, r1)) = keys[i], keys[i + 1]
    f = (t - t0) / (t1 - t0)
    move = m0 + (m1 - m0) * f
    turn = None
    if r0 or r1:
        a0 = r0 if r0 else (r1[0], 0.0)
        a1 = r1 if r1 else (r0[0], 0.0)
        if np.allclose(a0[0], a1[0]) or abs(a0[1]) < 1e-9 or abs(a1[1]) < 1e-9:
            axis = a1[0] if abs(a1[1]) > 1e-9 else a0[0]
            angle0 = a0[1] if np.allclose(a0[0], axis) else 0.0
            angle1 = a1[1] if np.allclose(a1[0], axis) else 0.0
            turn = (axis, angle0 + (angle1 - angle0) * f)
        else:  # different axes: slerp-free approximation, blend through rest
            turn = (a0[0], a0[1] * (1 - f)) if f < 0.5 else (a1[0], a1[1] * f)
    return move, turn


def _qm(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


if __name__ == '__main__':
    main()
