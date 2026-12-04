"""D-046: Blender conversion of creator-supplied local visual trials; originals untouched.

blender --background --factory-startup --python-exit-code 1 --python tools/art/prepare_local_visual_assets.py -- --sourceio=C:/dev/tools/sourceio-6.1.0
Outputs stay in ignored resources/local_experiments. No Source animations/audio/hands exported.
"""
from pathlib import Path
import hashlib
import json
import sys
import bpy
from mathutils import Matrix, Vector

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'resources/local_experiments'


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def export(name, objects, source):
    folder = OUT / name
    folder.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action='DESELECT')
    for obj in objects:
        obj.hide_set(False)
        obj.hide_viewport = False
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    path = folder / (name + '.glb')
    bpy.ops.export_scene.gltf(filepath=str(path), export_format='GLB', use_selection=True,
                             export_animations=False, export_skins=False, export_yup=True)
    record = {'blender': bpy.app.version_string, 'source': source.relative_to(ROOT).as_posix(),
              'source_sha256': sha(source), 'output': path.relative_to(ROOT).as_posix(),
              'output_sha256': sha(path), 'meshes': len(objects),
              'scope': 'Creator-authorized local visual trial; not public redistribution approval',
              'vertices': sum(len(o.data.vertices) for o in objects)}
    (folder / 'conversion.json').write_text(json.dumps(record, indent=2) + '\n', encoding='utf-8')
    print('LOCAL_ASSET_READY', json.dumps(record))


def retro_pc():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    source = ROOT / 'assets/Retro Pc/Retro Pc.glb'
    bpy.ops.import_scene.gltf(filepath=str(source))
    objects = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    # Original faces +X. Rotate to Blender -Y / Godot +Z, centered on its screen.
    transform = Matrix(((0, 1.65, 0, -1.52375 * 1.65),
                        (-1.65, 0, 0, 1.868 * 1.65),
                        (0, 0, 1.65, 0.005150468 * 1.65), (0, 0, 0, 1)))
    for obj in objects:
        obj.data.transform(transform @ obj.matrix_world)
        obj.parent = None
        obj.matrix_world = Matrix.Identity(4)
        for i, material in enumerate(obj.data.materials):
            if material is None or material.name != 'Monitor_Glass':
                continue
            material.name = 'RetroPCScreen'
            polygons = [p for p in obj.data.polygons if p.material_index == i]
            coords = [obj.data.vertices[v].co for p in polygons for v in p.vertices]
            low_x, high_x = min(v.x for v in coords), max(v.x for v in coords)
            low_z, high_z = min(v.z for v in coords), max(v.z for v in coords)
            uv = obj.data.uv_layers[0].data
            for poly in polygons:
                for loop in poly.loop_indices:
                    v = obj.data.vertices[obj.data.loops[loop].vertex_index].co
                    uv[loop].uv = ((v.x - low_x) / (high_x - low_x), (v.z - low_z) / (high_z - low_z))
    export('retro_pc', objects, source)


def pistol(sourceio):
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
    source = ROOT / 'assets/pistola_silenciada/Silenced Five-Seven/models/weapons/v_pist_fiveseven.mdl'
    content = ContentManager()
    for name in ['assets/pistola_silenciada', 'assets/pistola_silenciada/Silenced Five-Seven']:
        content.add_child(LooseFilesContentProvider(TinyPath(str(ROOT / name))))
    options = ModelOptions.default()
    options.import_animations = False
    options.use_bvlg = False
    with FileBuffer(TinyPath(str(source))) as buffer:
        model = import_model(TinyPath(str(source)), buffer, content, options)
    put_into_collections(model, 'LocalPistol', bodygroup_grouping=False)
    gun = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and 'fiveseven_reference' in o.name)
    # Freeze the imported reference geometry; Source hands and animation skeleton stay out.
    for modifier in list(gun.modifiers):
        gun.modifiers.remove(modifier)
    world = gun.matrix_world.copy()
    gun.parent = None
    gun.matrix_world = world
    vertices = [world @ v.co for v in gun.data.vertices]
    center_x = (min(v.x for v in vertices) + max(v.x for v in vertices)) * 0.5
    rear = max(v.y for v in vertices)
    top = max(v.z for v in vertices)
    scale = 0.55 / (rear - min(v.y for v in vertices))
    for v, point in zip(gun.data.vertices, vertices):
        v.co = Vector((-(point.x - center_x) * scale,
                       -(point.y - rear) * scale - 0.15, (point.z - top) * scale + 0.04))
    gun.matrix_world = Matrix.Identity(4)
    gun.name = 'SilencedFiveSeven'
    gun.vertex_groups.clear()
    diffuse = next(image for image in bpy.data.images if 'echo_diffuse' in image.name)
    for i, original in enumerate(list(gun.data.materials)):
        material = bpy.data.materials.new('SuppressedPistolBody' if original.name == 'pist_fiveseven' else 'SuppressorDarkMetal')
        material.use_nodes = True
        bsdf = material.node_tree.nodes.get('Principled BSDF')
        bsdf.inputs['Roughness'].default_value = 0.63
        bsdf.inputs['Metallic'].default_value = 0.3
        if original.name == 'pist_fiveseven':
            image_node = material.node_tree.nodes.new('ShaderNodeTexImage')
            image_node.image = diffuse
            material.node_tree.links.new(image_node.outputs['Color'], bsdf.inputs['Base Color'])
        else:
            # The supplied archive has no pist_usp VMT/VTF used by its suppressor.
            bsdf.inputs['Base Color'].default_value = (0.055, 0.062, 0.075, 1)
        gun.data.materials[i] = material
    export('pistol_suppressed', [gun], source)


if __name__ == '__main__':
    args = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
    sourceio = next((arg.split('=', 1)[1] for arg in args if arg.startswith('--sourceio=')), '')
    if not sourceio:
        raise RuntimeError('Provide the external SourceIO 6.1.0 parent directory with --sourceio=...')
    retro_pc()
    pistol(sourceio)
