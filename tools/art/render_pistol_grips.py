"""Render the four hand/pose tiles in Blender at a common orthographic scale (D-060)."""
from pathlib import Path
import sys
import tempfile

import bmesh
import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from prepare_pistols import ART, ROOT, RENDERS, aim

WIDTH, HEIGHT = 1000, 670


def add_glove(scene, model):
    # Use the exact skinned pose loaded by first_person_arms.gd. Bake only the right arm
    # for the studio render. Godot already attaches both the rig and the glove at runtime.
    original = set(scene.objects)
    src = ROOT / 'resources/viewmodels/arms/weapon_grips.glb'
    bpy.ops.import_scene.gltf(filepath=str(src), disable_bone_shape=True)
    imported = set(scene.objects) - original
    rig = next(obj for obj in imported if obj.type == 'ARMATURE')
    obj = next(obj for obj in imported if obj.type == 'MESH' and
               any(mod.type == 'ARMATURE' and mod.object == rig for mod in obj.modifiers))
    anim = rig.animation_data
    for track in anim.nla_tracks:
        track.mute = True
    anim.action = bpy.data.actions[model]
    anim.action_slot = anim.action.slots[0]
    scene.frame_set(1)
    deps = bpy.context.evaluated_depsgraph_get()
    mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(deps))
    sides = {group.index: group.name.endswith('.R') for group in obj.vertex_groups}
    right = [v.groups and sides[max(v.groups, key=lambda g: g.weight).group]
             for v in obj.data.vertices]
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bm.verts.index_update()
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not right[v.index]], context='VERTS')
    bm.to_mesh(mesh)
    bm.free()
    kick = bpy.data.objects['Kick']
    mesh.transform(kick.matrix_world.inverted() @ obj.matrix_world)
    glove = bpy.data.objects.new('A-008', mesh)
    scene.collection.objects.link(glove)
    glove.parent = kick
    for item in imported:
        bpy.data.objects.remove(item, do_unlink=True)


def caption(scene, body, x, align, color):
    text = bpy.data.curves.new('Caption', 'FONT')
    text.body, text.align_x = body, align
    text.size = .012
    text.space_character = 1.15
    mat = bpy.data.materials.new(body)
    mat.use_nodes = True
    tree = mat.node_tree
    light = tree.nodes.new('ShaderNodeEmission')
    light.inputs['Color'].default_value = (*color, 1)
    tree.links.new(light.outputs[0], tree.nodes.get('Material Output').inputs[0])
    text.materials.append(mat)
    obj = bpy.data.objects.new(body, text)
    scene.collection.objects.link(obj)
    obj.parent = scene.camera
    obj.location = (x, .17, -.12)
    obj.visible_shadow = False
    return text


def render_row(model, title, path):
    bpy.ops.wm.open_mainfile(filepath=str(ART / (model + '.blend')), load_ui=False, use_scripts=False)
    scene = bpy.context.scene
    add_glove(scene, model)
    if model == 'heavy_pistol':
        # Match the FPS scale relative to the glove, keeping the side-by-side camera fixed.
        bpy.data.objects['Kick'].scale = (1.1,) * 3
        bpy.data.objects['A-008'].scale = (1 / 1.1,) * 3
    camera = scene.camera
    focus = Vector((-.01, .160, -.179))
    camera.location = focus + Vector((1., -.19, .13))
    aim(camera, focus)
    camera.data.ortho_scale = .60
    scene.render.resolution_x, scene.render.resolution_y = WIDTH, HEIGHT
    scene.render.use_persistent_data = True
    scene.cycles.samples = 20
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_depth = '16'
    caption(scene, title, -.276, 'LEFT', (1.3, 1.6, 2.0))
    state = caption(scene, 'REPOSO', .276, 'RIGHT', (.28, 1.5, 1.8))
    tiles = []
    for frame, label in [(1, 'EN REPOSO'), (48, 'CORREDERA ATRÁS')]:
        scene.frame_set(frame)
        state.body = label
        scene.render.filepath = str(path / f'{model}_{frame}.png')
        bpy.ops.render.render(write_still=True)
        image = bpy.data.images.load(scene.render.filepath, check_existing=False)
        pixels = np.empty((HEIGHT, WIDTH, 4), dtype=np.float32)
        image.pixels.foreach_get(pixels.ravel())
        tiles.append(pixels)
        bpy.data.images.remove(image)
    return tiles


def main():
    RENDERS.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory() as folder:
        upper = render_row('heavy_pistol', '01   /   HEAVY PISTOL', Path(folder))
        lower = render_row('hudson', '02   /   HUDSON H9', Path(folder))
    # Blender pixels have a bottom-left origin. Preserve the display transform of each tile.
    canvas = np.zeros((2*HEIGHT+4, 2*WIDTH+4, 4), dtype=np.float32)
    canvas[:] = (.08, .11, .15, 1)
    for y, row in [(0, lower), (HEIGHT+4, upper)]:
        for x, tile in zip((0, WIDTH+4), row):
            canvas[y:y+HEIGHT, x:x+WIDTH] = tile
    image = bpy.data.images.new('A-008', width=canvas.shape[1], height=canvas.shape[0],
                                alpha=False, float_buffer=True)
    image.pixels.foreach_set(canvas.ravel())
    scene = bpy.context.scene
    scene.view_settings.view_transform = 'Standard'
    scene.render.image_settings.color_depth = '8'
    image.save_render(str(RENDERS / 'comparativa.png'), scene=scene)


if __name__ == '__main__':
    main()
