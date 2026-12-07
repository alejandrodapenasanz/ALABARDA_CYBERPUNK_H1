"""D-051 · Minimal read-only binary FBX (7.x) reader: node tree, Models, Geometry, connections.

Enough for rigidly parented meshes as exported by Blender (no skin deformers, no curves).
"""
import math
import struct
import zlib

import numpy as np


def _props(d, o, n):
    out = []
    for _ in range(n):
        t = chr(d[o]); o += 1
        if t == 'Y': out.append(struct.unpack_from('<h', d, o)[0]); o += 2
        elif t == 'C': out.append(bool(d[o])); o += 1
        elif t == 'I': out.append(struct.unpack_from('<i', d, o)[0]); o += 4
        elif t == 'F': out.append(struct.unpack_from('<f', d, o)[0]); o += 4
        elif t == 'D': out.append(struct.unpack_from('<d', d, o)[0]); o += 8
        elif t == 'L': out.append(struct.unpack_from('<q', d, o)[0]); o += 8
        elif t in 'fdlib':
            ln, enc, cl = struct.unpack_from('<III', d, o); o += 12
            raw = d[o:o + cl]; o += cl
            if enc:
                raw = zlib.decompress(raw)
            fmt = {'f': 'f', 'd': 'd', 'l': 'q', 'i': 'i', 'b': 'B'}[t]
            out.append(np.frombuffer(raw, '<' + fmt, ln))
        elif t in 'SR':
            ln = struct.unpack_from('<I', d, o)[0]; o += 4
            v = d[o:o + ln]; o += ln
            out.append(v.decode('utf8', 'replace') if t == 'S' else v)
        else:
            raise ValueError('unknown FBX property type %r' % t)
    return out


class Node:
    def __init__(self, name, props, children):
        self.name, self.props, self.children = name, props, children

    def find(self, name):
        return next((c for c in self.children if c.name == name), None)

    def all(self, name):
        return [c for c in self.children if c.name == name]


def _node(d, o, wide):
    if wide:
        end, n, pl = struct.unpack_from('<QQQ', d, o); o += 24
    else:
        end, n, pl = struct.unpack_from('<III', d, o); o += 12
    nl = d[o]; o += 1
    if end == 0:
        return None, o
    name = d[o:o + nl].decode(); o += nl
    props = _props(d, o, n); o += pl
    children = []
    sentinel = 25 if wide else 13
    while o < end:
        if end - o == sentinel:
            o = end
            break
        child, o = _node(d, o, wide)
        if child is None:
            break
        children.append(child)
    return Node(name, props, children), end


def parse(data: bytes):
    if not data.startswith(b'Kaydara FBX Binary'):
        raise ValueError('not a binary FBX')
    version = struct.unpack_from('<I', data, 23)[0]
    wide = version >= 7500
    o, top = 27, []
    while o < len(data):
        node, o2 = _node(data, o, wide)
        if node is None:
            break
        top.append(node)
        o = o2
    return Node('root', [], top)


def properties70(node):
    p70 = node.find('Properties70')
    return {p.props[0]: p.props[4:] for p in p70.children} if p70 else {}


def euler_xyz_matrix(deg):
    """FBX eEulerXYZ: R = Rz * Ry * Rx (X applied first)."""
    x, y, z = (math.radians(v) for v in deg)
    rx = np.array([[1, 0, 0], [0, math.cos(x), -math.sin(x)], [0, math.sin(x), math.cos(x)]])
    ry = np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]])
    rz = np.array([[math.cos(z), -math.sin(z), 0], [math.sin(z), math.cos(z), 0], [0, 0, 1]])
    return rz @ ry @ rx


class Scene:
    def __init__(self, data: bytes):
        root = parse(data)
        self.objects = {}
        for obj in root.find('Objects').children:
            self.objects[obj.props[0]] = obj
        self.parent = {}
        self.links = []
        for c in root.find('Connections').children:
            kind, child, parent = c.props[:3]
            self.links.append((kind, child, parent))
            if kind == 'OO':
                child_obj = self.objects.get(child)
                parent_obj = self.objects.get(parent)
                if child_obj is not None and child_obj.name == 'Model' and (parent == 0 or (parent_obj is not None and parent_obj.name == 'Model')):
                    self.parent[child] = parent

    @staticmethod
    def name_of(obj):
        return obj.props[1].split('\x00')[0]

    def models(self):
        return {k: o for k, o in self.objects.items() if o.name == 'Model'}

    def children_of(self, uid, kind):
        return [c for k, c, p in self.links if p == uid and k == 'OO' and self.objects.get(c) is not None
                and self.objects[c].name == kind]

    def local_matrix(self, uid):
        p = properties70(self.objects[uid])
        for unsupported in ['PreRotation', 'PostRotation', 'RotationPivot', 'ScalingPivot', 'RotationOffset', 'ScalingOffset']:
            if unsupported in p and any(abs(v) > 1e-9 for v in p[unsupported]):
                raise ValueError('%s on %s is not supported' % (unsupported, self.name_of(self.objects[uid])))
        if p.get('RotationOrder', [0])[0] not in (0,):
            raise ValueError('only eEulerXYZ rotation order is supported')
        m = np.eye(4)
        m[:3, :3] = euler_xyz_matrix(p.get('Lcl Rotation', [0, 0, 0])) @ np.diag(p.get('Lcl Scaling', [1, 1, 1]))
        m[:3, 3] = p.get('Lcl Translation', [0, 0, 0])
        return m

    def geometric_matrix(self, uid):
        p = properties70(self.objects[uid])
        m = np.eye(4)
        m[:3, :3] = euler_xyz_matrix(p.get('GeometricRotation', [0, 0, 0])) @ np.diag(p.get('GeometricScaling', [1, 1, 1]))
        m[:3, 3] = p.get('GeometricTranslation', [0, 0, 0])
        return m

    def world_matrix(self, uid):
        m = self.local_matrix(uid)
        parent = self.parent.get(uid, 0)
        return m if parent == 0 else self.world_matrix(parent) @ m

    def mesh(self, geometry_uid):
        """Triangulated (positions, normals, uvs, material slot per triangle) in geometry space."""
        g = self.objects[geometry_uid]
        verts = np.asarray(g.find('Vertices').props[0], float).reshape(-1, 3)
        pvi = np.asarray(g.find('PolygonVertexIndex').props[0], int)
        polys, cur = [], []
        for corner, value in enumerate(pvi):
            cur.append((corner, value if value >= 0 else ~value))
            if value < 0:
                polys.append(cur)
                cur = []

        def layer(name, data_key, index_key):
            el = g.find(name)
            if el is None:
                return None
            data = np.asarray(el.find(data_key).props[0], float)
            mapping = el.find('MappingInformationType').props[0]
            ref = el.find('ReferenceInformationType').props[0]
            index = np.asarray(el.find(index_key).props[0], int) if el.find(index_key) else None
            return data, mapping, ref, index

        def value(lay, size, corner, vertex):
            data, mapping, ref, index = lay
            key = corner if mapping == 'ByPolygonVertex' else vertex
            if ref == 'IndexToDirect':
                key = index[key]
            return data[key * size:(key + 1) * size]

        normals = layer('LayerElementNormal', 'Normals', 'NormalsIndex')
        uvs = layer('LayerElementUV', 'UV', 'UVIndex')
        mats = g.find('LayerElementMaterial')
        mat_data = np.asarray(mats.find('Materials').props[0], int) if mats else np.zeros(1, int)
        mat_all_same = mats is None or mats.find('MappingInformationType').props[0] == 'AllSame'
        P, N, UV, M = [], [], [], []
        for poly_index, poly in enumerate(polys):
            for k in range(1, len(poly) - 1):
                for corner, vertex in (poly[0], poly[k], poly[k + 1]):
                    P.append(verts[vertex])
                    N.append(value(normals, 3, corner, vertex) if normals else (0, 1, 0))
                    UV.append(value(uvs, 2, corner, vertex) if uvs else (0, 0))
                M.append(int(mat_data[0] if mat_all_same else mat_data[poly_index]))
        return np.array(P), np.array(N), np.array(UV), np.array(M)
