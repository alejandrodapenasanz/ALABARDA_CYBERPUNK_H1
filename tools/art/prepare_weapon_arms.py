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
    # D-062: a common wrist with separately posed fingers for each model.
    **{name: (((.019, -.209, -.047), (.03, .095, -.994), (-.999, .03, -.03)), PISTOL_L)
       for name in ('beretta_m9', 'heavy_pistol', 'hudson')},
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


def fit_pistol(rig, pose, model):
    # FPS only. XYZ values below use Blender axes relative to the animated parent.
    origin = Vector((-.01, .06, -.20))
    wrist = pose['hand.R'].translation
    # Keep palm and glove volume at the wrist, without enlarging the forearm.
    glove = Matrix.Scale(1.09, 4)
    about_wrist = Matrix.Translation(wrist) @ glove @ Matrix.Translation(-wrist)
    for name in pose:
        if name.endswith('.R') and not name.startswith(('shoulder.', 'upper_arm.', 'forearm.')):
            pose[name] = about_wrist @ pose[name]

    # Take the forearm roll from the wrist bind pose. The generic elbow plane twisted
    # these vertices in opposite directions and pinched the skin at the seam.
    forearm = rig.data.bones['forearm.R']
    hand = rig.data.bones['hand.R']
    bind = pose['hand.R'].to_quaternion() @ hand.matrix_local.to_quaternion().inverted()
    current = bind @ forearm.matrix_local.to_quaternion()
    target = (wrist - pose['forearm.R'].translation).normalized()
    orient = (current @ Vector((0, 1, 0))).rotation_difference(target) @ current
    pose['forearm.R'] = Matrix.Translation(pose['forearm.R'].translation) @ orient.to_matrix().to_4x4()

    def chain(prefix, points):
        for i, (start, end) in enumerate(zip(points, points[1:]), 1):
            name = f'{prefix}.0{i}.R'
            m = pose[name]
            direction = Vector(end) - Vector(start)
            rotation = m.col[1].xyz.rotation_difference(direction) @ m.to_quaternion()
            pose[name] = (Matrix.Translation(origin + Vector(start) * .001)
                          @ rotation.to_matrix().to_4x4() @ glove)

    # Millimetres in the rig's local frame. Keep the knuckles together around the silhouette.
    # Each thumb clears the side panel, with the three fingers tucked around the front.
    y, z, width = {'beretta_m9': (88, 40, 0), 'heavy_pistol': (100, 57, 1), 'hudson': (79, 48, 2)}[model]
    chain('f_index', [(33, 45, 39), (20, y, z), (-3, y + 3, z), (-15, y - 16, z - 4)])
    reach = 4 if model == 'heavy_pistol' else 0
    chain('f_middle', [(31, 55 + reach, 9), (-26, 53 + reach, 9), (-31 - width, 22, 10), (-29 - width, -8, 12)])
    chain('f_ring', [(29, 49 + reach, -13), (-23, 44 + reach, -13), (-31 - width, 12, -12), (-29 - width, -19, -10)])
    chain('f_pinky', [(23, 41 + reach, -34), (-22, 36 + reach, -34), (-31 - width, 14, -33), (-29 - width, -9, -31)])
    chain('thumb', [(7, -49 - reach, 21), (-32 - width, -34, 38), (-36 - width, 0, 34), (-31 - width, 34, 27)])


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
        if name in ('beretta_m9', 'heavy_pistol', 'hudson'):
            fit_pistol(rig, desired, name)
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
