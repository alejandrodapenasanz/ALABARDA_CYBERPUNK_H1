"""Create three editable Blender timelines and Godot view/world GLBs from the supplied meshes.

blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/art/prepare_rifles.py
Append -- --export-only to publish local edits from the generated .blend files.
"""
import hashlib
import json
import math
from pathlib import Path
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import prepare_weapon_arms as hands
from gltf_writer import GlbWriter

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'art_sources/rifles'
OUT = ROOT / 'resources/local_experiments/rifles'
# Folder, atlas, visual scale, support point, kick amplitude, roll and hand offset.
MODELS = {
    'as_val': ('AS_VAL', 'ASS-VAL.png', .067, 2.03, 1., 1., 0.),
    'vihr_sr3': ('VIHR_SR-3', 'SR-3.png', .069, 1.99, .87, -.75, 0.),
    'vs_vin': ('VS_VIN', 'VS-VIN.png', .067, 2.08, 1.14, .72, .009),
}
FPS = 60
# Inclusive Blender frame intervals. Godot takes timing for actions from WeaponData.
TAKES = {'draw': (1, 25), 'idle': (26, 146), 'shoot': (147, 201),
         'reload': (202, 310), 'holster': (311, 332)}
ORIGIN = Vector((0, -1.73, -1.20))
KICK = Vector((-.115, -.025, -.030))  # Blender space, before the Godot mount.
ARMS = ('GloveR', 'GloveL')
MOVING = ('Kick', 'Extractor', 'Trigger', 'Magazine', 'GloveL')
TO_GODOT = Matrix.Rotation(-math.pi/2, 4, 'X')
AXES = np.array(((1., 0., 0.), (0., 0., 1.), (0., -1., 0.)))


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def material(name, path):
    image = bpy.data.images.load(str(path), check_existing=False)
    image.pack()
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get('Principled BSDF')
    bsdf.inputs['Roughness'].default_value = .79
    tex = nodes.new('ShaderNodeTexImage')
    tex.image = image
    tex.location = (-350, 240)
    mat.node_tree.links.new(tex.outputs['Color'], bsdf.inputs['Base Color'])
    return mat


def new_piece(name, mesh, location, parent, mat):
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    obj.parent = parent
    obj.location = location
    obj.rotation_mode = 'QUATERNION'
    if mesh:
        mesh.materials.clear()
        mesh.materials.append(mat)
        for face in mesh.polygons:
            face.material_index = 0
    return obj


def import_parts(source, image, model, scale):
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
    # Copy only the visible pose. The short variant's source hides an alternative long mesh.
    pieces = []
    for obj in bpy.context.scene.objects:
        if obj.type != 'MESH' or obj.hide_get() or obj.hide_render or obj.hide_viewport:
            continue
        mesh = obj.data.copy()
        pivot = obj.matrix_world.translation.copy()
        mesh.transform(Matrix.Scale(scale, 4) @ Matrix.Translation(-pivot) @ obj.matrix_world)
        if obj.matrix_world.to_3x3().determinant() < 0:
            mesh.flip_normals()
        pieces.append((obj.name.title().replace(' ', ''), mesh, (pivot - ORIGIN) * scale))
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    bpy.context.scene.animation_data_clear()
    mat = material(model, image)
    kick = new_piece('Kick', None, KICK, None, None)
    for name, mesh, location in pieces:
        new_piece(name, mesh, location, kick, mat)
    return kick


def pose_gloves(kick, scale, support, offset):
    """Pose CC0 A-008 on this model, baking the two arm silhouettes as rigid pieces."""
    scene = bpy.context.scene
    original = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(hands.SOURCE / 'arms_rig.glb'), disable_bone_shape=True)
    imported = set(bpy.data.objects) - original
    rig = next(o for o in imported if o.type == 'ARMATURE')
    mesh_obj = next(o for o in imported if o.type == 'MESH' and any(
        m.type == 'ARMATURE' and m.object == rig for m in o.modifiers))
    snapshots = {side: hands.closed_hand(rig, side) for side in ('R', 'L')}
    rig.animation_data_clear()
    # Pose in Model space so the wrist and the two-bone elbow solve use the game mount.
    grips = {'R': ((KICK.x + .025, KICK.z + .002, -KICK.y + offset),
                   (-.147, -.074, -.989), (-1., .16, .15)),
             'L': ((KICK.x - .024, KICK.z + .036, -KICK.y - (support - ORIGIN.y)*scale),
                   (.85, .25, -.46), (0., -1., 0.))}
    desired = {}
    for side in grips:
        desired.update(hands.pose_hand(rig, side, snapshots[side], grips[side]))
    joint = desired['f_index.01.R'].translation
    index_turn = Matrix.Translation(joint) @ Matrix.Rotation(math.radians(-65), 4, 'Z') @ Matrix.Translation(-joint)
    for bone in sorted(rig.pose.bones, key=lambda b: len(b.parent_recursive)):
        if bone.name in desired:
            target = desired[bone.name]
            bone.matrix = index_turn @ target if bone.name.startswith('f_index.') else target
            bpy.context.view_layer.update()
    posed = bpy.data.meshes.new_from_object(mesh_obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    posed.transform(Matrix.Translation(-KICK) @ mesh_obj.matrix_world)
    sides = {group.index: group.name[-1] for group in mesh_obj.vertex_groups}
    labels = [sides[max(v.groups, key=lambda g: g.weight).group] if v.groups else ''
              for v in mesh_obj.data.vertices]
    glove = material('Gloves', hands.SOURCE / 'arms_gloves_01.png')
    for side in ('R', 'L'):
        bm = bmesh.new()
        bm.from_mesh(posed)
        bm.verts.index_update()
        other = [v for v in bm.verts if labels[v.index] != side]
        bmesh.ops.delete(bm, geom=other, context='VERTS')
        data = bpy.data.meshes.new('Arm' + side)
        bm.to_mesh(data)
        bm.free()
        palm = hands.blender(grips[side][0]) - KICK
        data.transform(Matrix.Translation(-palm))
        new_piece('Glove' + side, data, palm, kick, glove)
    for obj in imported:
        bpy.data.objects.remove(obj, do_unlink=True)
    for action in list(bpy.data.actions):
        bpy.data.actions.remove(action)
    bpy.data.orphans_purge(do_recursive=True)


def animate(strength, roll):
    scene = bpy.context.scene
    scene.render.fps = FPS
    scene.frame_start, scene.frame_end = 1, TAKES['holster'][1]
    scene.timeline_markers.clear()
    objs = {key: bpy.data.objects[key] for key in MOVING}
    rest = {key: obj.location.copy() for key, obj in objs.items()}
    for obj in objs.values():
        obj['rest'] = tuple(obj.location)

    def key(name, frame, shift=(0, 0, 0), angles=(0, 0, 0)):
        obj = objs[name]
        obj.location = rest[name] + Vector(shift)
        obj.rotation_quaternion = Euler(tuple(math.radians(a) for a in angles)).to_quaternion()
        for prop in ('location', 'rotation_quaternion'):
            obj.keyframe_insert(prop, frame=frame, group=name)

    for clip, (start, end) in TAKES.items():
        scene.timeline_markers.new(clip, frame=start)
        for name in MOVING:
            key(name, start)
            key(name, end)
    # The peak is slightly later than the separate piece motion for a readable PSX silhouette.
    shot = TAKES['shoot'][0]
    for f, back, up, pitch, bank in [(1,.042,.008,3,1), (3,.082,.022,9,3.8),
                                      (5,.071,.025,10,3.1), (8,.043,.018,7,2),
                                      (13,.013,.004,1.7,.45), (17,-.003,-.002,-.7,-.3),
                                      (24,0,0,0,0)]:
        key('Kick', shot+f, (.001*bank, -back*strength, up*strength),
            (pitch*strength, -bank*roll, 0))
    for f, amount in [(2,1), (7,1), (10,.47), (12,0)]:
        key('Extractor', shot+f, (0, -.076*amount, 0))
    for f, angle in [(1,-18), (6,-18), (11,0)]:
        key('Trigger', shot+f, angles=(angle,0,0))
    for f, amount in [(30,1), (60,0), (90,-1)]:
        key('Kick', TAKES['idle'][0]+f, (0,0,.002*amount), (.28*amount,0,0))

    def lower(f, t):
        key('Kick', f, (.035*t, -.04*t, -.18*t), (-22*t, 9*t, -3*t))
    for f,t in [(1,1.), (10,.36), (17,-.065), (22,0.), (318,.12), (326,.67), (332,1.)]:
        lower(f,t)

    start = TAKES['reload'][0]
    for f, shift, angles in [(9,(-.03,-.01,.018),(3,-9,0)),
                             (20,(-.047,-.034,.043),(8,-25,4)),
                             (49,(-.045,-.032,.04),(6,-23,4)),
                             (65,(-.042,-.030,.037),(5,-24,3)),
                             (72,(-.04,-.026,.05),(7,-23,3)),
                             (85,(-.018,-.015,.026),(3,-13,1)),
                             (100,(.002,0,-.002),(-.5,1,0))]:
        key('Kick', start+f, shift, angles)
    # Keep the left glove and magazine in the same local transform during their shared arc.
    mag = rest['Magazine']
    palm = rest['GloveL']
    contact = Vector((-.024, mag.y+.001, mag.z-.016))
    for f, delta in [(5,(0,0,0)), (12,(-.043,-.022,-.042)), (20,contact-palm)]:
        key('GloveL', start+f, delta)
    for f, shift, angle in [(20,(0,0,0),0), (29,(-.01,.008,-.081),4),
                             (39,(-.055,.028,-.227),10), (50,(-.062,.032,-.247),12),
                             (61,(-.02,.016,-.108),7), (69,(0,0,-.012),1),
                             (72,(0,0,.002),0), (75,(0,0,0),0)]:
        key('Magazine', start+f, shift, (angle,0,0))
        turn = Matrix.Rotation(math.radians(angle), 3, 'X')
        grip = mag + Vector(shift) + turn @ (contact-mag)
        key('GloveL', start+f, grip-palm, (angle,0,0))
    key('GloveL', start+82, (-.044,-.035,-.054))
    key('GloveL', start+94)
    for action in bpy.data.actions:
        for layer in action.layers:
            for strip in layer.strips:
                for bag in strip.channelbags:
                    for curve in bag.fcurves:
                        for point in curve.keyframe_points:
                            point.interpolation = 'LINEAR'
    scene.frame_set(TAKES['idle'][0])
    bpy.ops.object.select_all(action='DESELECT')
    objs['Kick'].select_set(True)
    bpy.context.view_layer.objects.active = objs['Kick']
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type == 'VIEW_3D':
                space = area.spaces.active
                space.shading.type = 'MATERIAL'
                space.region_3d.view_perspective = 'ORTHO'
                space.region_3d.view_location = KICK + Vector((0,.12,0))
                space.region_3d.view_distance = 1.15
                space.region_3d.view_rotation = Vector((-.95,.36,-.23)).to_track_quat('-Z','Y')


def primitive(obj, material):
    mesh = obj.data
    mesh.calc_loop_triangles()
    uv = mesh.uv_layers.active.data
    loops = [i for tri in mesh.loop_triangles for i in tri.loops]
    positions = np.array([mesh.vertices[mesh.loops[i].vertex_index].co[:] for i in loops])
    normals = np.array([mesh.corner_normals[i].vector[:] for i in loops])
    coords = np.array([uv[i].uv[:] for i in loops])
    coords[:, 1] = 1 - coords[:, 1]
    return dict(positions=positions @ AXES.T, normals=normals @ AXES.T, uvs=coords,
                indices=np.arange(len(loops)).reshape(-1, 3), material=material)


def box(mesh):
    lo, hi = mesh['positions'].min(0), mesh['positions'].max(0)
    return np.array([[x,y,z] for x in (lo[0],hi[0]) for y in (lo[1],hi[1]) for z in (lo[2],hi[2])])


def export(model, source, image, editable):
    scene = bpy.context.scene
    scene.frame_set(TAKES['idle'][0])
    out = OUT / model
    out.mkdir(exist_ok=True, parents=True)
    view = GlbWriter('ALABARDA / Blender / D-059')
    world = GlbWriter('ALABARDA / Blender / D-059')

    def surface(writer, name, path):
        tex = writer.texture(path.read_bytes(), name, nearest=False)
        return writer.material(name, tex, roughness=.79)
    base = surface(view, model, image)
    glove_path = hands.SOURCE / 'arms_gloves_01.png'
    glove = surface(view, 'Gloves', glove_path)
    world_base = surface(world, model, image)
    root = view.node('RifleView')
    kick = bpy.data.objects['Kick']
    nodes = {'Kick': view.node('Kick', root, translation=AXES @ kick.location)}
    world_parts, boxes = [], {}
    for obj in sorted(kick.children, key=lambda o: o.name):
        arm = obj.name in ARMS
        mesh = primitive(obj, glove if arm else base)
        pos = AXES @ obj.location
        nodes[obj.name] = view.node(obj.name, nodes['Kick'], translation=pos, mesh=view.mesh(obj.name, [mesh]))
        if not arm:
            boxes[obj.name] = box(mesh)
            world_parts.append(dict(mesh, positions=mesh['positions'] + pos, material=world_base))
    all_points = np.concatenate([p['positions'] for p in world_parts])
    centre = (all_points.min(0) + all_points.max(0)) / 2
    for part in world_parts:
        part['positions'] -= centre
    world.node('RifleWorld', mesh=world.mesh('RifleWorld', world_parts))
    lo, hi = np.full(3, np.inf), np.full(3, -np.inf)
    clips = {}
    for name, (start, end) in TAKES.items():
        samples = {key: ([], []) for key in MOVING}
        for frame in range(start, end+1):
            scene.frame_set(frame)
            for key, (positions, rotations) in samples.items():
                obj = bpy.data.objects[key]
                pos = AXES @ obj.location
                rot = (TO_GODOT @ obj.rotation_quaternion.to_matrix().to_4x4() @ TO_GODOT.inverted()).to_quaternion()
                positions.append(pos)
                rotations.append((rot.x, rot.y, rot.z, rot.w))
            for key, corners in boxes.items():
                matrix = np.array(bpy.data.objects[key].matrix_world)
                pts = corners @ AXES @ matrix[:3,:3].T @ AXES.T + AXES @ matrix[:3,3]
                lo, hi = np.minimum(lo, pts.min(0)), np.maximum(hi, pts.max(0))
        times = np.arange(end-start+1) / FPS
        channels = []
        for key, (pos, rot) in samples.items():
            channels.extend([(nodes[key], 'translation', times, np.array(pos)),
                             (nodes[key], 'rotation', times, np.array(rot))])
        view.animation(name, channels)
        clips[name] = dict(duration=(end-start)/FPS, frames=[start,end], nodes=list(samples))
    fps_file, world_file = out/(model+'.glb'), out/(model+'_world.glb')
    view.save(fps_file)
    world.save(world_file)
    meta = dict(decision='D-059', tool='tools/art/prepare_rifles.py', blender=bpy.app.version_string,
                source_sha256={p.relative_to(ROOT).as_posix():sha(p) for p in
                    [source,image,hands.SOURCE/'arms_rig.glb',glove_path,editable]},
                animations=clips, fps=FPS, pieces=list(boxes), hands=list(ARMS),
                wall_bounds={'position':(lo-.004).tolist(), 'size':(hi-lo+.008).tolist()},
                wall_bounds_scope='Moving mesh bounds, excluding arms. Model space before viewmodel_offset.',
                output_sha256={p.name:sha(p) for p in (fps_file,world_file)})
    (out/'conversion.json').write_text(json.dumps(meta,indent=2)+'\n', encoding='utf-8')
    print('EXPORTED',model,flush=True)


def main():
    ART.mkdir(exist_ok=True, parents=True)
    bpy.context.preferences.filepaths.save_version = 0
    for model,(folder,atlas,scale,support,strength,roll,offset) in MODELS.items():
        sources = ROOT/'assets/GUNS'/folder
        source, image = next(sources.glob('*.blend')), sources/atlas
        editable = ART/(model+'.blend')
        if '--export-only' in sys.argv:
            bpy.ops.wm.open_mainfile(filepath=str(editable), load_ui=False, use_scripts=False)
        else:
            kick = import_parts(source, image, model, scale)
            pose_gloves(kick, scale, support, offset)
            animate(strength, roll)
            bpy.ops.wm.save_as_mainfile(filepath=str(editable))
        export(model, source, image, editable)


if __name__ == '__main__':
    main()

