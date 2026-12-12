"""D-051 · Minimal glTF 2.0 binary (GLB) writer used by the local weapon converters.

Supports nodes (TRS), triangle meshes (POSITION/NORMAL/TEXCOORD_0, optional JOINTS_0/WEIGHTS_0),
embedded PNG textures, one skin and node TRS animations with LINEAR interpolation.
Output is deterministic for identical input (stable ordering, no timestamps).
"""
import io
import json
import struct

import numpy as np

FLOAT, USHORT, UINT, UBYTE = 5126, 5123, 5125, 5121


class GlbWriter:
    def __init__(self, generator='ALABARDA tools/art (D-051)'):
        self.gltf = {'asset': {'version': '2.0', 'generator': generator}, 'scene': 0,
                     'scenes': [{'nodes': []}], 'nodes': [], 'meshes': [], 'materials': [],
                     'textures': [], 'images': [], 'samplers': [], 'accessors': [],
                     'bufferViews': [], 'buffers': [], 'skins': [], 'animations': []}
        self.blob = bytearray()

    # --- low level ------------------------------------------------------------------------
    def _view(self, data: bytes, target=None):
        while len(self.blob) % 4:
            self.blob.append(0)
        view = {'buffer': 0, 'byteOffset': len(self.blob), 'byteLength': len(data)}
        if target:
            view['target'] = target
        self.blob.extend(data)
        self.gltf['bufferViews'].append(view)
        return len(self.gltf['bufferViews']) - 1

    def accessor(self, array, kind, component=FLOAT, target=None, bounds=False, normalized=False):
        dtype = {FLOAT: np.float32, USHORT: np.uint16, UINT: np.uint32, UBYTE: np.uint8}[component]
        array = np.ascontiguousarray(array, dtype)
        acc = {'bufferView': self._view(array.tobytes(), target), 'componentType': component,
               'count': int(array.shape[0]), 'type': kind}
        if normalized:
            acc['normalized'] = True
        if bounds:
            flat = array.reshape(array.shape[0], -1)
            acc['min'] = [float(v) for v in flat.min(0)]
            acc['max'] = [float(v) for v in flat.max(0)]
        self.gltf['accessors'].append(acc)
        return len(self.gltf['accessors']) - 1

    # --- scene ------------------------------------------------------------------------------
    def node(self, name, parent=None, translation=None, rotation=None, scale=None, **extra):
        n = {'name': name}
        if translation is not None and any(abs(v) > 1e-12 for v in translation):
            n['translation'] = [float(v) for v in translation]
        if rotation is not None and abs(rotation[3] - 1.0) > 1e-12:
            n['rotation'] = [float(v) for v in rotation]
        if scale is not None and any(abs(v - 1.0) > 1e-12 for v in scale):
            n['scale'] = [float(v) for v in scale]
        n.update(extra)
        self.gltf['nodes'].append(n)
        index = len(self.gltf['nodes']) - 1
        if parent is None:
            self.gltf['scenes'][0]['nodes'].append(index)
        else:
            self.gltf['nodes'][parent].setdefault('children', []).append(index)
        return index

    def texture(self, rgba: np.ndarray | bytes, name: str, nearest=True):
        if isinstance(rgba, bytes):
            payload = rgba  # Already encoded PNG, e.g. the Blender atlas.
        else:
            from PIL import Image
            png = io.BytesIO()
            Image.fromarray(rgba, 'RGBA' if rgba.shape[2] == 4 else 'RGB').save(png, 'PNG', optimize=True)
            payload = png.getvalue()
        self.gltf['images'].append({'name': name, 'mimeType': 'image/png',
                                    'bufferView': self._view(payload)})
        filt = 9728 if nearest else 9729
        self.gltf['samplers'].append({'magFilter': filt, 'minFilter': 9987 if not nearest else 9984,
                                      'wrapS': 10497, 'wrapT': 10497})
        self.gltf['textures'].append({'source': len(self.gltf['images']) - 1,
                                      'sampler': len(self.gltf['samplers']) - 1})
        return len(self.gltf['textures']) - 1

    def material(self, name, texture=None, color=(1, 1, 1, 1), alpha_mode='OPAQUE', double_sided=False,
                 roughness=0.85, metallic=0.0, emissive=None):
        m = {'name': name, 'pbrMetallicRoughness': {'baseColorFactor': [float(c) for c in color],
                                                     'metallicFactor': metallic, 'roughnessFactor': roughness}}
        if texture is not None:
            m['pbrMetallicRoughness']['baseColorTexture'] = {'index': texture}
        if alpha_mode != 'OPAQUE':
            m['alphaMode'] = alpha_mode
            if alpha_mode == 'MASK':
                m['alphaCutoff'] = 0.5
        if double_sided:
            m['doubleSided'] = True
        if emissive is not None:
            m['emissiveFactor'] = [float(c) for c in emissive]
            if texture is not None:
                m['emissiveTexture'] = {'index': texture}
        self.gltf['materials'].append(m)
        return len(self.gltf['materials']) - 1

    def mesh(self, name, primitives):
        """primitives: list of dicts with positions, normals, uvs, indices, material, joints?, weights?"""
        prims = []
        for p in primitives:
            attrs = {'POSITION': self.accessor(p['positions'], 'VEC3', target=34962, bounds=True),
                     'NORMAL': self.accessor(p['normals'], 'VEC3', target=34962),
                     'TEXCOORD_0': self.accessor(p['uvs'], 'VEC2', target=34962)}
            if 'joints' in p:
                attrs['JOINTS_0'] = self.accessor(p['joints'], 'VEC4', USHORT, target=34962)
                attrs['WEIGHTS_0'] = self.accessor(p['weights'], 'VEC4', target=34962)
            indices = np.asarray(p['indices']).reshape(-1)
            comp = USHORT if indices.max() < 65535 else UINT
            prims.append({'attributes': attrs, 'material': p['material'], 'mode': 4,
                          'indices': self.accessor(indices, 'SCALAR', comp, target=34963)})
        self.gltf['meshes'].append({'name': name, 'primitives': prims})
        return len(self.gltf['meshes']) - 1

    def skin(self, name, joints, inverse_binds, skeleton=None):
        ibm = np.array([m.T.reshape(-1) for m in inverse_binds], np.float32)
        s = {'name': name, 'joints': list(joints), 'inverseBindMatrices': self.accessor(ibm, 'MAT4')}
        if skeleton is not None:
            s['skeleton'] = skeleton
        self.gltf['skins'].append(s)
        return len(self.gltf['skins']) - 1

    def animation(self, name, channels):
        """channels: list of (node, 'translation'|'rotation'|'scale', times[N], values[N, 3|4])."""
        anim = {'name': name, 'samplers': [], 'channels': []}
        time_cache = {}
        for node, path, times, values in channels:
            key = tuple(np.round(times, 6))
            if key not in time_cache:
                time_cache[key] = self.accessor(np.asarray(times).reshape(-1, 1), 'SCALAR', bounds=True)
            out = self.accessor(values, 'VEC4' if path == 'rotation' else 'VEC3')
            anim['samplers'].append({'input': time_cache[key], 'output': out, 'interpolation': 'LINEAR'})
            anim['channels'].append({'sampler': len(anim['samplers']) - 1, 'target': {'node': node, 'path': path}})
        self.gltf['animations'].append(anim)

    def save(self, path, extras=None):
        if extras:
            self.gltf['asset']['extras'] = extras
        while len(self.blob) % 4:
            self.blob.append(0)
        self.gltf['buffers'] = [{'byteLength': len(self.blob)}]
        for key in ['meshes', 'materials', 'textures', 'images', 'samplers', 'skins', 'animations']:
            if not self.gltf[key]:
                del self.gltf[key]
        js = json.dumps(self.gltf, separators=(',', ':'), sort_keys=True).encode()
        js += b' ' * ((4 - len(js) % 4) % 4)
        out = struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(self.blob))
        out += struct.pack('<II', len(js), 0x4E4F534A) + js
        out += struct.pack('<II', len(self.blob), 0x004E4942) + bytes(self.blob)
        with open(path, 'wb') as handle:
            handle.write(out)
