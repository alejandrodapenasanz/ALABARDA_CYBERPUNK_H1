"""Convert the creator-authorized Source revolver, preserving all 44 bones and 19 clips.

blender --background --factory-startup --python-exit-code 1 --python tools/art/prepare_revolver_eotech.py -- --sourceio=C:/dev/tools/sourceio-6.1.0
Originals are read-only. D-050 tracks the local derivatives under resources/local_experiments.
"""
from pathlib import Path
import hashlib
import json
import math
import sys

import bpy
import bmesh
from mathutils import Matrix, Vector, Quaternion

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/revolver'
OUT = ROOT / 'resources/local_experiments/revolver_eotech'
ARMS = ROOT / 'assets/psx-first-person-arms-free-game-assets'
WEAPON_SCALE = 1.68  # D-066. Only the body subtree grows. Both hands keep their source scale.


def fit_psx_arms(rig, old_hands):
    """Rebind the supplied CC0 arms geometry/UV to the revolver's animated hand bones.

    Match anatomical joint segments rather than unrelated bone roll conventions. The source
    meshes and 52-bone arms rig stay untouched in assets; the derivative uses the gun's 44 bones.
    """
    existing_objects = set(bpy.data.objects)
    existing_actions = set(bpy.data.actions)
    # Bone display helpers are meshes too, and Blender deliberately excludes them from glTF.
    # Do not let an unordered mesh lookup select a helper and discard the actual skinned arms.
    bpy.ops.import_scene.gltf(filepath=str(ARMS / 'arms_rig.glb'), disable_bone_shape=True)
    imported = set(bpy.data.objects) - existing_objects
    arms_rig = next(o for o in imported if o.type == 'ARMATURE')
    skinned_meshes = [o for o in imported if o.type == 'MESH' and any(
        modifier.type == 'ARMATURE' and modifier.object == arms_rig for modifier in o.modifiers)]
    if len(skinned_meshes) != 1:
        raise RuntimeError('Expected the single skinned arms mesh, found: ' +
                           ', '.join(o.name for o in skinned_meshes))
    arms = skinned_meshes[0]
    arms.name = 'PSXArmsGloves'
    source_bones, arm_bones = rig.data.bones, arms_rig.data.bones
    transforms, mapping = {}, {}

    def frame(head, end, normal):
        y = (end - head).normalized()
        x = y.cross(normal).normalized()
        z = x.cross(y).normalized()
        result = Matrix((x, y, z)).transposed().to_4x4()
        result.translation = head
        return result

    for side, prefix in [('R', 'Right'), ('L', 'Left')]:
        wrist = arm_bones['hand.' + side].head_local
        index = arm_bones['f_index.01.' + side].head_local
        pinky = arm_bones['f_pinky.01.' + side].head_local
        normal = (index - wrist).cross(pinky - wrist).normalized()
        source_wrist = source_bones[prefix + '_Hand'].head_local
        source_index = source_bones[prefix + '4'].head_local
        source_pinky = source_bones[prefix + '13'].head_local
        source_normal = (source_index - source_wrist).cross(source_pinky - source_wrist).normalized()
        width_scale = (source_index - source_pinky).length / (index - pinky).length
        pairs = [('upper_arm.' + side, prefix + '_U_Arm', prefix + '_L_Arm'),
                 ('forearm.' + side, prefix + '_L_Arm', prefix + '_Hand'),
                 ('hand.' + side, prefix + '_Hand', prefix + '7')]
        for finger, start in [('thumb', 1), ('f_index', 4), ('f_middle', 7), ('f_ring', 10), ('f_pinky', 13)]:
            for joint in range(3):
                pairs.append((f'{finger}.{joint + 1:02d}.{side}', prefix + str(start + joint),
                              prefix + str(start + joint + 1) if joint < 2 else None))
        for arm_name, source_name, next_name in pairs:
            old = arm_bones[arm_name]
            new = source_bones[source_name]
            old_end = arm_bones['f_middle.01.' + side].head_local if arm_name.startswith('hand.') else old.tail_local
            new_end = source_bones[next_name].head_local if next_name else new.head_local + (new.head_local - new.parent.head_local) * 0.75
            length_scale = (new_end - new.head_local).length / (old_end - old.head_local).length
            scale = Matrix.Diagonal((width_scale, length_scale, width_scale, 1))
            transforms[arm_name] = frame(new.head_local, new_end, source_normal) @ scale @ frame(old.head_local, old_end, normal).inverted()
            mapping[arm_name] = source_name
        for palm in range(1, 5):
            name = f'palm.{palm:02d}.{side}'
            transforms[name] = transforms['hand.' + side]
            mapping[name] = prefix + '_Hand'
        transforms['shoulder.' + side] = transforms['upper_arm.' + side]
        mapping['shoulder.' + side] = prefix + '_U_Arm'

    mesh_to_arm = arms_rig.matrix_world.inverted() @ arms.matrix_world
    assignments = []
    for vertex in arms.data.vertices:
        point = mesh_to_arm @ vertex.co
        weighted, total, groups = Vector(), 0.0, {}
        for influence in vertex.groups:
            name = arms.vertex_groups[influence.group].name
            if influence.weight <= 0 or name not in mapping:
                continue
            weighted += (transforms[name] @ point) * influence.weight
            total += influence.weight
            groups[mapping[name]] = groups.get(mapping[name], 0) + influence.weight
        if total == 0:
            name = 'upper_arm.R' if point.x < 0 else 'upper_arm.L'
            weighted, total, groups = transforms[name] @ point, 1.0, {mapping[name]: 1.0}
        vertex.co = weighted / total
        assignments.append({name: weight / total for name, weight in groups.items()})
    arms.vertex_groups.clear()
    for name in sorted(set(mapping.values())):
        arms.vertex_groups.new(name=name)
    for vertex, groups in enumerate(assignments):
        for name, weight in groups.items():
            arms.vertex_groups[name].add([vertex], weight, 'REPLACE')
    for modifier in list(arms.modifiers):
        arms.modifiers.remove(modifier)
    arms.parent = rig
    arms.matrix_parent_inverse = Matrix.Identity(4)
    arms.matrix_basis = Matrix.Identity(4)
    modifier = arms.modifiers.new('RevolverAnimationRig', 'ARMATURE')
    modifier.object = rig
    for material in arms.data.materials:
        for node in material.node_tree.nodes:
            if node.type == 'TEX_IMAGE':
                node.image = bpy.data.images.load(str(ARMS / 'arms_gloves_01.png'), check_existing=True)
                node.interpolation = 'Linear'
    bpy.context.view_layer.objects.active = arms
    bpy.ops.object.select_all(action='DESELECT')
    arms.select_set(True)
    if arms.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    arms.data.update()
    bpy.data.objects.remove(old_hands, do_unlink=True)
    for obj in imported:
        if obj != arms:
            bpy.data.objects.remove(obj, do_unlink=True)
    for action in set(bpy.data.actions) - existing_actions:
        bpy.data.actions.remove(action)
    return arms, mapping


def split_support_arm(arms):
    """D-084: keep the animated left arm available only for reloading in Godot."""
    left = set()
    for vertex in arms.data.vertices:
        sides = {arms.vertex_groups[g.group].name.startswith('Left')
                 for g in vertex.groups if g.weight > 0}
        if len(sides) != 1:
            raise RuntimeError('Arms must have separate left/right skin weights')
        if True in sides:
            left.add(vertex.index)
    if not left or len(left) == len(arms.data.vertices):
        raise RuntimeError('Expected both arms before splitting')
    support = arms.copy()
    support.data = arms.data.copy()
    support.name = 'PSXSupportArm'
    bpy.context.scene.collection.objects.link(support)
    for obj, keep_left in [(arms, False), (support, True)]:
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bm.verts.ensure_lookup_table()
        bmesh.ops.delete(bm, geom=[v for v in bm.verts if (v.index in left) != keep_left], context='VERTS')
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()
    return support


def enlarge_weapon(rig, actions, factor=WEAPON_SCALE):
    """Scale the weapon-root subtree around the grip, leaving the arms' size unchanged."""
    grip = (rig.data.bones['Right_Hand'].head_local + rig.data.bones['Right4'].head_local) * 0.5
    pivot = rig.data.bones['body'].matrix_local.inverted() @ grip
    offset = pivot * (1 - factor)
    for name in actions:
        action = bpy.data.actions[name]
        locations = [action.fcurves.find('pose.bones["body"].location', index=i) for i in range(3)]
        rotations = [action.fcurves.find('pose.bones["body"].rotation_quaternion', index=i) for i in range(4)]
        if any(c is None for c in locations + rotations):
            raise RuntimeError('Missing animated weapon root in ' + name)
        for key in range(len(locations[0].keyframe_points)):
            time = locations[0].keyframe_points[key].co.x
            delta = Quaternion(tuple(c.evaluate(time) for c in rotations)) @ offset
            for axis, curve in enumerate(locations):
                curve.keyframe_points[key].co.y += delta[axis]
                curve.keyframe_points[key].handle_left.y += delta[axis]
                curve.keyframe_points[key].handle_right.y += delta[axis]
        for axis in range(3):
            curve = action.fcurves.new('pose.bones["body"].scale', index=axis)
            curve.keyframe_points.insert(0, factor)
            curve.keyframe_points.insert(actions[name]['duration'] * 120, factor)


def remove_rear_sight_dots(gun):
    """D-085: remove the two rear sight billboards identified in the creator's image."""
    evaluated = gun.evaluated_get(bpy.context.evaluated_depsgraph_get())
    mesh = evaluated.to_mesh()
    dots = [p for p in mesh.polygons if gun.data.materials[p.material_index].name == 'Eotech_sightdot']
    if len(dots) != 78:
        raise RuntimeError('Expected three 26-face sight disks before removing the rear pair')
    # In the normalized idle pose the barrel points along +Y in Blender. Two disks
    # sit together at the rear; the third is farther forward, beyond the optic.
    positions = {v: (evaluated.matrix_world @ mesh.vertices[v].co).y for p in dots for v in p.vertices}
    cutoff = (min(positions.values()) + max(positions.values())) * 0.5
    rear = {p.index for p in dots if all(positions[v] < cutoff for v in p.vertices)}
    evaluated.to_mesh_clear()
    if len(rear) != 52:
        raise RuntimeError('Rear sight selection must contain exactly two disks')
    bm = bmesh.new()
    bm.from_mesh(gun.data)
    bm.faces.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.faces[i] for i in sorted(rear)], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(gun.data)
    bm.free()
    gun.data.update()
    return {'removed_disks': 2, 'removed_faces': len(rear), 'front_disk_preserved': True}


def fit_right_thumb(rig, actions):
    """D-085: oppose the thumb around the enlarged grip, then bend its distal joint.

    Calibrate in idle; apply the same local offsets to the supplied rotations in all
    clips. Skin weights, bone rests, the wrist and the other fingers stay untouched.
    """
    angles = {'Right1': 35.0, 'Right2': -35.0}
    offsets = {}
    axis = rig.matrix_world.to_quaternion().inverted() @ Vector((0, 0, 1))
    for name, angle in angles.items():
        bone = rig.pose.bones[name]
        original = bone.rotation_quaternion.copy()
        pivot = bone.head.copy()
        bone.matrix = (Matrix.Translation(pivot) @ Matrix.Rotation(math.radians(angle), 4, axis)
                       @ Matrix.Translation(-pivot) @ bone.matrix)
        bpy.context.view_layer.update()
        offsets[name] = bone.rotation_quaternion @ original.inverted()
    for action_name in actions:
        action = bpy.data.actions[action_name]
        for name, offset in offsets.items():
            path = f'pose.bones["{name}"].rotation_quaternion'
            curves = [action.fcurves.find(path, index=i) for i in range(4)]
            if any(c is None for c in curves):
                raise RuntimeError(f'Missing thumb rotations in {action_name}: {name}')
            for key in range(len(curves[0].keyframe_points)):
                original = Quaternion(tuple(c.keyframe_points[key].co.y for c in curves))
                adjusted = (offset @ original).normalized()
                for i, curve in enumerate(curves):
                    point = curve.keyframe_points[key]
                    delta = adjusted[i] - point.co.y
                    point.co.y += delta
                    point.handle_left.y += delta
                    point.handle_right.y += delta
    bpy.context.scene.frame_set(1)
    bpy.context.scene.frame_set(0)
    bpy.context.view_layer.update()
    return {'idle_opposition_degrees': angles, 'local_rotation_offsets_wxyz':
            {name: list(q) for name, q in offsets.items()}, 'clips_adjusted': len(actions)}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def padded_bounds(low, high):
    return {'position': list(low - Vector((0.015,) * 3)), 'size': list(high - low + Vector((0.03,) * 3))}


def main(sourceio):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sys.path.insert(0, sourceio)
    import SourceIO
    SourceIO.register()
    from SourceIO.blender_bindings.models import import_model
    from SourceIO.blender_bindings.models.common import put_into_collections
    from SourceIO.blender_bindings.operators.import_settings_base import ModelOptions
    from SourceIO.library.shared.content_manager import ContentManager
    from SourceIO.library.shared.content_manager.providers.loose_files import LooseFilesContentProvider
    from SourceIO.library.utils import FileBuffer
    from SourceIO.library.utils.tiny_path import TinyPath
    from SourceIO.library.models.mdl.v49 import MdlV49
    from SourceIO.library.models.mdl.load_animations import load_animations_from_mdl

    OUT.mkdir(parents=True, exist_ok=True)
    files = {p.relative_to(SOURCE).as_posix(): sha(p) for p in SOURCE.rglob('*') if p.is_file()}
    content = ContentManager()
    base = SOURCE / '#Required(Iron Sights)'
    variant = SOURCE / 'Attachments/EoTech'
    for folder in [variant, base]:
        content.add_child(LooseFilesContentProvider(TinyPath(str(folder))))
    options = ModelOptions.default()
    options.import_animations = True
    options.compact_animations = False
    options.use_bvlg = False
    path = TinyPath(str(base / 'models/weapons/v_pist_deagle.mdl'))
    with FileBuffer(path) as buffer:
        model = import_model(path, buffer, content, options)
    put_into_collections(model, 'RevolverEotech', bodygroup_grouping=False)
    rig = model.armature
    rig.name = 'RevolverRig'
    gun = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and len(o.data.materials) > 1)
    hands = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and o != gun)
    gun.name = 'RevolverEotech'
    hands.name = 'Hands'
    # SourceIO's Python-only FastMesh subclass is rejected by Blender's C bmesh API.
    for obj in [gun, hands]:
        obj.data.__class__ = bpy.types.Mesh

    # These are variants of the same mesh: obey the supplied EoTech $no_draw material switches.
    hidden = set()
    for i, material in enumerate(gun.data.materials):
        vmt = variant / 'materials/models/weapons/v_models/REVOLVER' / (material.name + '.vmt')
        if vmt.exists() and '$no_draw 1' in vmt.read_text().lower():
            hidden.add(i)
    bm = bmesh.new()
    bm.from_mesh(gun.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index in hidden], context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.to_mesh(gun.data)
    bm.free()

    def material(name, color=None, texture=None, normal=None, transparent=False):
        mat = bpy.data.materials.new(name)
        mat.use_nodes = True
        bsdf = mat.node_tree.nodes.get('Principled BSDF')
        bsdf.inputs['Roughness'].default_value = 0.6
        bsdf.inputs['Metallic'].default_value = 0.25
        if color:
            bsdf.inputs['Base Color'].default_value = color
        if texture:
            image = next(i for i in bpy.data.images if i.name.lower() == texture.lower())
            node = mat.node_tree.nodes.new('ShaderNodeTexImage')
            node.image = image
            mat.node_tree.links.new(node.outputs['Color'], bsdf.inputs['Base Color'])
            if transparent:
                mat.surface_render_method = 'DITHERED'
                mat.node_tree.links.new(node.outputs['Alpha'], bsdf.inputs['Alpha'])
                mat.use_backface_culling = False
        if normal:
            image = next(i for i in bpy.data.images if i.name.lower() == normal.lower())
            image.colorspace_settings.name = 'Non-Color'
            node = mat.node_tree.nodes.new('ShaderNodeTexImage')
            node.image = image
            normal_node = mat.node_tree.nodes.new('ShaderNodeNormalMap')
            mat.node_tree.links.new(node.outputs['Color'], normal_node.inputs['Color'])
            mat.node_tree.links.new(normal_node.outputs['Normal'], bsdf.inputs['Normal'])
        return mat

    visible = {'revolver_b': ('REVOLVER_B', 'REVOLVER_B_N'), 'revolver': ('REVOLVER', 'REVOLVER_N'),
               'eotech_d': ('eotech_d', 'eotech_N'), 'eotech_lense_d': ('eotech_lense_d', 'eotech_lense_n'),
               'sightdot': ('sightdot', None)}
    for i, old in enumerate(list(gun.data.materials)):
        if i not in hidden:
            texture, normal = visible[old.name.lower()]
            gun.data.materials[i] = material('Eotech_' + old.name, texture=texture, normal=normal,
                                             transparent=old.name.lower() in ['sightdot', 'eotech_lense_d'])
    hands, arms_mapping = fit_psx_arms(rig, hands)
    support = split_support_arm(hands)

    # Keep the armature, weights and local bone animations intact; normalize via one parent.
    root = bpy.data.objects.new('ViewmodelOrigin', None)
    bpy.context.scene.collection.objects.link(root)
    root.rotation_euler.z = math.pi
    root.scale = (1.85,) * 3
    # Creator revision: larger gun relative to hands, closer FPS framing like the supplied CSS images.
    root.location = (-0.09766, -0.2922, 0.0568)
    rig.parent = root
    bpy.context.scene.render.fps = 120
    descriptions = {d.name: (d.fps, d.frame_count) for d in model.mdl.anim_descs}
    # Preserve the separate packages too, including small differences in their compiled motion.
    def motions(source):
        with FileBuffer(TinyPath(str(source))) as buffer:
            mdl = MdlV49.from_buffer(buffer)
            animations = load_animations_from_mdl(mdl, buffer, content, TinyPath(str(source)))
        hashes = {a.name: hashlib.sha256(b''.join(n.encode() + a.frames[n].tobytes() for n in sorted(a.frames))).hexdigest() for a in animations}
        return animations, hashes
    _, reference = motions(base / 'models/weapons/v_pist_deagle.mdl')
    draw_comparison = {}
    from SourceIO.blender_bindings.models.import_animations import import_animations_to_armature
    for draw in ['draw1', 'draw2']:
        source = SOURCE / 'Separated DRAW Anims' / draw / 'models/weapons/v_pist_deagle.mdl'
        motions_list, hashes = motions(source)
        for animation in motions_list:
            animation.name = 'separate_' + draw + '_' + animation.name.lstrip('@')
            descriptions[animation.name] = (animation.fps, animation.frame_count)
        import_animations_to_armature(rig, TinyPath(str(source)), {str(source): motions_list}, options.scale, False)
        draw_comparison[draw] = {'motion_sha256': hashes, 'imported_clips': [a.name for a in motions_list]}
    actions = {}
    for action in list(bpy.data.actions):
        fps, frames = descriptions[action.name]
        action.name = action.name.lstrip('@')
        action.use_fake_user = True
        for curve in action.fcurves:
            for key in curve.keyframe_points:
                key.co.x *= 120 / fps
                key.handle_left.x *= 120 / fps
                key.handle_right.x *= 120 / fps
        actions[action.name] = {'fps': fps, 'frames': frames, 'duration': (frames - 1) / fps}

    enlarge_weapon(rig, actions)

    rig.animation_data.action = bpy.data.actions['idle1']
    rig.animation_data.action_slot = bpy.data.actions['idle1'].slots[0]
    bpy.context.scene.frame_set(0)
    bpy.context.view_layer.update()
    rear_sight_revision = remove_rear_sight_dots(gun)
    thumb_revision = fit_right_thumb(rig, actions)

    # Hands belong to the player's body, not the weapon collision hull. Including their full
    # reach made the guard tuck/freeze the whole viewmodel out of sight when picking it up.
    # Keep every mechanical pose of the weapon itself in the world collision envelope.
    low, high = Vector((1e9,) * 3), Vector((-1e9,) * 3)
    idle_low, idle_high = low.copy(), high.copy()
    for name in actions:
        rig.animation_data.action = bpy.data.actions[name]
        rig.animation_data.action_slot = bpy.data.actions[name].slots[0]
        end = actions[name]['duration'] * 120
        for frame in range(math.ceil(end) + 1):
            sample = min(float(frame), end)
            bpy.context.scene.frame_set(int(sample), subframe=sample % 1)
            deps = bpy.context.evaluated_depsgraph_get()
            for obj in [gun]:
                evaluated = obj.evaluated_get(deps)
                for corner in evaluated.bound_box:
                    p = evaluated.matrix_world @ Vector(corner)
                    p = Vector((p.x, p.z, -p.y))  # glTF/Godot Y-up
                    for axis in range(3):
                        low[axis] = min(low[axis], p[axis])
                        high[axis] = max(high[axis], p[axis])
                        # The procedural holster starts and stays at idle1 frame 0.
                        if name == 'idle1' and frame == 0:
                            idle_low[axis] = min(idle_low[axis], p[axis])
                            idle_high[axis] = max(idle_high[axis], p[axis])
    if any(a >= b for a, b in zip(idle_low, idle_high)):
        raise RuntimeError('No valid idle1 pose for the holster envelope')
    rig.animation_data.action = bpy.data.actions['idle1']
    rig.animation_data.action_slot = bpy.data.actions['idle1'].slots[0]
    bpy.context.scene.frame_set(0)
    bpy.context.view_layer.update()

    # World/rack version has no floating arms and no animation player.
    world_mesh = bpy.data.meshes.new_from_object(gun.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    world = bpy.data.objects.new('RevolverEotechWorld', world_mesh)
    bpy.context.scene.collection.objects.link(world)
    world.matrix_world = gun.matrix_world.copy()
    bpy.ops.object.select_all(action='DESELECT')
    world.select_set(True)
    bpy.context.view_layer.objects.active = world
    bpy.ops.export_scene.gltf(filepath=str(OUT / 'revolver_eotech_world.glb'), export_format='GLB', use_selection=True,
                             export_animations=False, export_skins=False)
    bpy.data.objects.remove(world, do_unlink=True)
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [root, rig, gun, hands, support]:
        obj.hide_set(False)
        obj.select_set(True)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.export_scene.gltf(filepath=str(OUT / 'revolver_eotech.glb'), export_format='GLB', use_selection=True,
                             export_animations=True, export_skins=True, export_animation_mode='ACTIONS',
                             export_frame_range=False, export_force_sampling=True, export_bake_animation=True,
                             export_all_influences=True)
    # Positive padding covers interpolation between samples; runtime uses this only for the rig.
    bounds = padded_bounds(low, high)
    record = {'blender': bpy.app.version_string, 'source_files': files, 'source_motion_sha256': reference,
              'separate_draw_packages': draw_comparison, 'bones': len(rig.data.bones), 'animations': actions,
              'hidden_materials': sorted(hidden), 'wall_bounds': bounds,
              'holster_start_bounds': padded_bounds(idle_low, idle_high),
              'wall_bounds_scope': 'weapon_mesh_only; arms are visual and covered by the player capsule',
              'arms_source': {name: sha(ARMS / name) for name in ['arms_rig.glb', 'arms_gloves_01.png']},
              'arms_mesh': {'name': hands.name, 'vertices': len(hands.data.vertices),
                            'polygons': len(hands.data.polygons), 'binding': 'ARMATURE modifier to RevolverRig'},
              'support_arm_mesh': {'name': support.name, 'vertices': len(support.data.vertices),
                                   'polygons': len(support.data.polygons), 'visibility': 'reload clips only'},
              'rear_sight_revision': rear_sight_revision,
              'right_thumb_revision': thumb_revision,
              'arms_binding': arms_mapping, 'weapon_scale_relative_to_hands': WEAPON_SCALE,
              'framing_change_m': [-0.02, 0.03, 0.12],
              'missing_source_material': 'v_hands unused: source hands replaced by creator-selected A-008 arms and gloves',
              'output_sha256': {p.name: sha(p) for p in OUT.glob('*.glb')},
              'scope': 'Creator-authorized local trial. D-050 allows versioning. No new distribution rights.'}
    (OUT / 'conversion.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8')
    print('REVOLVER_READY', json.dumps({k:v for k,v in record.items() if k != 'source_files'}))


if __name__ == '__main__':
    args = sys.argv[sys.argv.index('--') + 1:]
    main(next(arg.split('=', 1)[1] for arg in args if arg.startswith('--sourceio=')))
