"""Pose the existing CC0 A-008 arms on every weapon grip; originals stay read-only.

blender --background --factory-startup --python-exit-code 1 --python tools/art/prepare_weapon_arms.py
The 52-bone rig, UV and glove texture are preserved. Gameplay moves the posed arms with Model.
"""
from pathlib import Path
import hashlib
import json
import math

import bpy
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/psx-first-person-arms-free-game-assets'
OUT = ROOT / 'resources/viewmodels/arms'

# Coordinates are relative to Weapon/Model in Godot (+Y up, -Z forward).
# Each hand: palm centre, wrist-to-knuckles direction, anatomical palm-plane normal.
PISTOL_R = ((0.055, -0.18, 0.095), (-0.25, 0.45, -0.86), (-1, 0, 0.3))
PISTOL_L = ((-0.045, -0.19, 0.10), (0.50, 0.22, -0.84), (-1, 0, -0.3))
GRIPS = {
    'pistol_suppressed': (PISTOL_R, PISTOL_L),
    # D-058: fit the right palm directly to the enlarged Beretta viewmodel.
    'beretta_m9': (((0.0182, -0.2071, -0.0557), (-0.1475, -0.0741, -0.9886),
                    (-1.0211, 0.1590, 0.1485)), PISTOL_L),
    'pistol_local': (((0.040, -0.10, 0.075), (-0.25, 0.45, -0.86), (-1, 0, 0.3)),
                     ((-0.035, -0.115, 0.08), (0.50, 0.22, -0.84), (-1, 0, -0.3))),
    'revolver': (PISTOL_R, PISTOL_L),  # Procedural fallback only; EoTech keeps its source rig.
    'rifle_suppressed': (PISTOL_R,
                        ((-0.025, -0.105, -0.27), (0.85, 0.25, -0.46), (0, -1, 0))),
    'shotgun_double': (((0.055, -0.18, 0.135), (-0.25, 0.45, -0.86), (-1, 0, 0.3)),
                       ((-0.025, -0.065, -0.25), (0.85, 0.25, -0.46), (0, -1, 0))),
    'katana': (((0.025, -0.05, 0.065), (-1, 0, -0.1), (0, 1, 0)),
               ((-0.025, -0.05, 0.17), (1, 0, -0.1), (0, 1, 0))),
    'chainsword': (((0.030, -0.06, 0.085), (-1, 0, -0.1), (0, 1, 0)),
                   ((-0.030, -0.06, 0.195), (1, 0, -0.1), (0, 1, 0))),
}


def blender(vector):
    x, y, z = vector
    return Vector((x, -z, y))


def frame(head, direction, normal):
    y = direction.normalized()
    x = y.cross(normal).normalized()
    z = x.cross(y).normalized()
    matrix = Matrix((x, y, z)).transposed().to_4x4()
    matrix.translation = head
    return matrix


def closed_hand(rig, side):
    """Use the closed portion of the pack's grab gesture, independent of its frame rate."""
    action = bpy.data.actions['grab.' + side]
    rig.animation_data.action = action
    rig.animation_data.action_slot = action.slots[0]
    start, end = action.frame_range
    best_score, snapshot = -1, None
    for step in range(21):
        time = start + (end - start) * step / 20
        bpy.context.scene.frame_set(int(time), subframe=time % 1)
        score = 0
        for finger in ['f_middle', 'f_ring', 'f_pinky']:
            a = rig.pose.bones[f'{finger}.01.{side}']
            b = rig.pose.bones[f'{finger}.03.{side}']
            score += (a.tail - a.head).angle(b.tail - b.head)
        if score > best_score:
            best_score = score
            names = ['hand.' + side] + [b.name for b in rig.data.bones['hand.' + side].children_recursive]
            snapshot = {name: rig.pose.bones[name].matrix.copy() for name in names}
    return snapshot


def pose_hand(rig, side, snapshot, grip):
    wrist = snapshot['hand.' + side].translation
    index = snapshot['f_index.01.' + side].translation
    pinky = snapshot['f_pinky.01.' + side].translation
    knuckles = (index + pinky) * 0.5
    centre = (wrist + knuckles) * 0.5
    source_frame = frame(centre, knuckles - wrist, (index - wrist).cross(pinky - wrist))
    palm, direction, normal = [blender(v) for v in grip]
    transform = frame(palm, direction, normal) @ source_frame.inverted()
    matrices = {name: transform @ matrix for name, matrix in snapshot.items()}
    target_wrist = matrices['hand.' + side].translation

    # Two-bone arm solve. Shoulders/elbows leave the bottom of the view; hands stay on the grip.
    shoulder = blender((0.24, -0.43, 0.50) if side == 'R' else (-0.45, -0.35, 0.25))
    pole = blender((0.52, -0.60, 0.30) if side == 'R' else (-0.58, -0.55, 0.12))
    upper = rig.data.bones['upper_arm.' + side]
    lower = rig.data.bones['forearm.' + side]
    axis = (target_wrist - shoulder).normalized()
    distance = (target_wrist - shoulder).length
    # Move only the shoulder if an unusual grip lies beyond the arm's reach.
    reach = min(max(distance, abs(upper.length - lower.length) + 0.001), upper.length + lower.length - 0.001)
    shoulder = target_wrist - axis * reach
    along = (upper.length**2 - lower.length**2 + reach**2) / (2 * reach)
    perpendicular = pole - shoulder - axis * (pole - shoulder).dot(axis)
    elbow = shoulder + axis * along + perpendicular.normalized() * math.sqrt(max(0, upper.length**2 - along**2))
    plane = axis.cross(perpendicular).normalized()
    for bone, head, tail in [(upper, shoulder, elbow), (lower, elbow, target_wrist)]:
        rest_frame = frame(bone.head_local, bone.tail_local - bone.head_local, bone.matrix_local.col[2].xyz)
        matrices[bone.name] = frame(head, tail - head, plane) @ rest_frame.inverted() @ bone.matrix_local
    collar = rig.data.bones['shoulder.' + side]
    matrices[collar.name] = matrices[upper.name] @ upper.matrix_local.inverted() @ collar.matrix_local
    return matrices


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SOURCE / 'arms_rig.glb'), disable_bone_shape=True)
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
    arms = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and any(
        m.type == 'ARMATURE' and m.object == rig for m in o.modifiers))
    arms.name = 'FirstPersonArmsGloves'
    captures = {side: closed_hand(rig, side) for side in ['R', 'L']}
    rig.animation_data_clear()
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    for mat in arms.data.materials:
        for node in mat.node_tree.nodes:
            if node.type == 'TEX_IMAGE':
                node.image = bpy.data.images.load(str(SOURCE / 'arms_gloves_01.png'), check_existing=True)
                node.interpolation = 'Linear'
    rig.animation_data_create()
    bpy.context.scene.render.fps = 30
    hierarchy = sorted(rig.pose.bones, key=lambda b: len(b.parent_recursive))
    for name, grips in GRIPS.items():
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        for bone in hierarchy:
            bone.matrix_basis = Matrix.Identity(4)
            bone.rotation_mode = 'QUATERNION'
        bpy.context.view_layer.update()
        desired = {}
        for side, grip in zip(['R', 'L'], grips):
            desired.update(pose_hand(rig, side, captures[side], grip))
        if name == 'beretta_m9':
            # Separate the index silhouette from the closed grab gesture.
            joint = desired['f_index.01.R'].translation
            turn = Matrix.Translation(joint) @ Matrix.Rotation(math.radians(-68), 4, 'Z') @ Matrix.Translation(-joint)
            for key in desired:
                if key.startswith('f_index.') and key.endswith('.R'):
                    desired[key] = turn @ desired[key]
        for bone in hierarchy:
            if bone.name in desired:
                bone.matrix = desired[bone.name]
                bpy.context.view_layer.update()
            for time in [1, 2]:
                for prop in ['location', 'rotation_quaternion', 'scale']:
                    bone.keyframe_insert(prop, frame=time, group=bone.name)
    rig.animation_data.action = bpy.data.actions['pistol_suppressed']
    rig.animation_data.action_slot = rig.animation_data.action.slots[0]
    bpy.context.scene.frame_set(1)
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [rig, arms]:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    OUT.mkdir(parents=True, exist_ok=True)
    output = OUT / 'weapon_grips.glb'
    bpy.ops.export_scene.gltf(filepath=str(output), export_format='GLB', use_selection=True,
                             export_skins=True, export_animations=True, export_animation_mode='ACTIONS',
                             export_frame_range=False, export_force_sampling=True, export_bake_animation=True)
    record = {'source': str(SOURCE.relative_to(ROOT)), 'author': 'Drillimpact', 'license': 'CC0-1.0',
              'source_sha256': {name: hashlib.sha256((SOURCE / name).read_bytes()).hexdigest()
                                for name in ['arms_rig.glb', 'arms_gloves_01.png']},
              'blender': bpy.app.version_string, 'bones': len(rig.data.bones),
              'grips': GRIPS, 'output_sha256': hashlib.sha256(output.read_bytes()).hexdigest(),
              'notes': 'Original mesh/UV/gloves and 52-bone rig; authored grip poses based on native grab gestures; gameplay moves arms with weapon Model. No Source revolver data included.'}
    (OUT / 'conversion.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8')
    print('WEAPON_ARMS_READY', str(output), len(GRIPS), 'grips')


if __name__ == '__main__':
    main()
