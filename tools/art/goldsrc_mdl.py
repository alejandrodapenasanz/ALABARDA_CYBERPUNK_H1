"""D-051 · Pure-Python GoldSrc (Half-Life 1, IDST v10) MDL reader.

No Blender/SourceIO needed. Reads bones, sequences (anim values), events, attachments, textures
(8-bit palette) and body parts. Used by convert_a3000.py; the source .mdl is never modified.
Coordinate system is the native GoldSrc one (X forward, Y left, Z up, inches).
"""
import math
import struct

import numpy as np

NF_CHROME = 0x02
NF_ADDITIVE = 0x20
NF_MASKED = 0x40


def angle_quaternion(x, y, z):
    """GoldSrc AngleQuaternion: q = Rz(z) * Ry(y) * Rx(x). Returns (x, y, z, w)."""
    sy, cy = math.sin(z * 0.5), math.cos(z * 0.5)
    sp, cp = math.sin(y * 0.5), math.cos(y * 0.5)
    sr, cr = math.sin(x * 0.5), math.cos(x * 0.5)
    return (sr * cp * cy - cr * sp * sy,
            cr * sp * cy + sr * cp * sy,
            cr * cp * sy - sr * sp * cy,
            cr * cp * cy + sr * sp * sy)


def quat_matrix(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def trs(position, quaternion):
    m = np.eye(4)
    m[:3, :3] = quat_matrix(quaternion)
    m[:3, 3] = position
    return m


class Mdl:
    def __init__(self, data: bytes):
        self.d = d = data
        if d[:4] != b'IDST' or struct.unpack_from('<i', d, 4)[0] != 10:
            raise ValueError('not a GoldSrc v10 studio model')
        if struct.unpack_from('<i', d, 140 + 4 * 6)[0] == 0 and False:
            pass
        h = struct.unpack_from('<20i', d, 140)
        (nbones, boneindex, _nbc, _bci, _nhb, _hbi, nseq, seqindex, nseqgroups, _sgi,
         ntex, texindex, _texdata, nskinref, nskinfam, skinindex, nbody, bodyindex, natt, attindex) = h
        self.bones = []
        for i in range(nbones):
            o = boneindex + i * 112
            self.bones.append({
                'name': self._str(o, 32),
                'parent': struct.unpack_from('<i', d, o + 32)[0],
                'value': struct.unpack_from('<6f', d, o + 64),
                'scale': struct.unpack_from('<6f', d, o + 88),
            })
        if nseqgroups != 1:
            raise ValueError('external sequence groups are not supported')
        self.sequences = []
        for i in range(nseq):
            o = seqindex + i * 176
            fps, _flags, _act, _aw, nev, evi, nframes = struct.unpack_from('<f6i', d, o + 32)
            events = []
            for e in range(nev):
                eo = evi + e * 76
                frame, event, _type = struct.unpack_from('<3i', d, eo)
                events.append({'frame': frame, 'event': event, 'options': self._str(eo + 12, 64)})
            numblends, animindex = struct.unpack_from('<2i', d, o + 120)
            seqgroup = struct.unpack_from('<i', d, o + 156)[0]
            if seqgroup != 0:
                raise ValueError('sequence %d lives in an external group' % i)
            self.sequences.append({'name': self._str(o, 32), 'fps': fps, 'frames': nframes,
                                   'events': events, 'animindex': animindex, 'blends': numblends})
        self.textures = []
        for i in range(ntex):
            o = texindex + i * 80
            flags, w, hgt, index = struct.unpack_from('<4i', d, o + 64)
            pixels = np.frombuffer(d, np.uint8, w * hgt, index).reshape(hgt, w)
            palette = np.frombuffer(d, np.uint8, 768, index + w * hgt).reshape(256, 3)
            self.textures.append({'name': self._str(o, 64), 'flags': flags, 'width': w, 'height': hgt,
                                  'pixels': pixels, 'palette': palette})
        self.skinref = list(struct.unpack_from('<%dh' % nskinref, d, skinindex)) if nskinfam else list(range(ntex))
        self.bodyparts = []
        for i in range(nbody):
            o = bodyindex + i * 76
            nmodels, _base, modelindex = struct.unpack_from('<3i', d, o + 64)
            models = [self._model(modelindex + m * 112) for m in range(nmodels)]
            self.bodyparts.append({'name': self._str(o, 64), 'models': models})
        self.attachments = []
        for i in range(natt):
            o = attindex + i * 88
            _type, bone = struct.unpack_from('<2i', d, o + 32)
            self.attachments.append({'name': self._str(o, 32), 'bone': bone,
                                     'origin': struct.unpack_from('<3f', d, o + 40)})

    def _str(self, o, n):
        return self.d[o:o + n].split(b'\0')[0].decode('latin1')

    def _model(self, o):
        d = self.d
        nmesh, meshindex, nverts, vertinfo, vertindex, nnorms, norminfo, normindex = \
            struct.unpack_from('<8i', d, o + 72)
        verts = np.frombuffer(d, np.float32, nverts * 3, vertindex).reshape(-1, 3).astype(np.float64)
        vbones = np.frombuffer(d, np.uint8, nverts, vertinfo).astype(int)
        norms = np.frombuffer(d, np.float32, nnorms * 3, normindex).reshape(-1, 3).astype(np.float64)
        nbones = np.frombuffer(d, np.uint8, nnorms, norminfo).astype(int)
        meshes = []
        for m in range(nmesh):
            mo = meshindex + m * 20
            _ntris, triindex, skinref, _nn, _ni = struct.unpack_from('<5i', d, mo)
            meshes.append({'skinref': skinref, 'tris': self._tricmds(triindex)})
        return {'name': self._str(o, 64), 'verts': verts, 'vert_bones': vbones,
                'norms': norms, 'norm_bones': nbones, 'meshes': meshes}

    def _tricmds(self, o):
        """Expand strips/fans into triangles of (vert, norm, s, t) corners, in file winding."""
        d = self.d
        tris = []
        while True:
            n = struct.unpack_from('<h', d, o)[0]
            o += 2
            if n == 0:
                break
            fan = n < 0
            n = abs(n)
            corners = [struct.unpack_from('<4h', d, o + k * 8) for k in range(n)]
            o += n * 8
            for k in range(n - 2):
                if fan:
                    tris.append((corners[0], corners[k + 1], corners[k + 2]))
                elif k % 2 == 0:
                    tris.append((corners[k], corners[k + 1], corners[k + 2]))
                else:
                    tris.append((corners[k + 1], corners[k], corners[k + 2]))
        return tris

    # --- animation ---------------------------------------------------------------------------
    def _anim_value(self, base, offset, frame):
        """Standard HL SDK run-length decoding of one channel at an integer frame."""
        d = self.d
        p = base + offset
        k = frame
        while True:
            valid, total = d[p], d[p + 1]
            if total == 0:
                return 0
            if total > k:
                break
            k -= total
            p += (valid + 1) * 2
        if valid > k:
            return struct.unpack_from('<h', d, p + (k + 1) * 2)[0]
        return struct.unpack_from('<h', d, p + valid * 2)[0]

    def bone_pose(self, seq_index, frame):
        """Local (position, quaternion) of every bone at integer frame of a sequence."""
        seq = self.sequences[seq_index]
        pose = []
        for b, bone in enumerate(self.bones):
            base = seq['animindex'] + b * 12
            offsets = struct.unpack_from('<6H', self.d, base)
            values = []
            for j in range(6):
                v = bone['value'][j]
                if offsets[j]:
                    v += self._anim_value(base, offsets[j], frame) * bone['scale'][j]
                values.append(v)
            pose.append((tuple(values[:3]), angle_quaternion(*values[3:])))
        return pose

    def rest_pose(self):
        return [(tuple(b['value'][:3]), angle_quaternion(*b['value'][3:])) for b in self.bones]

    def world_matrices(self, pose):
        world = []
        for i, bone in enumerate(self.bones):
            local = trs(*pose[i])
            world.append(local if bone['parent'] < 0 else world[bone['parent']] @ local)
        return world

    def texture_rgba(self, index):
        tex = self.textures[index]
        rgb = tex['palette'][tex['pixels']]
        alpha = np.full(tex['pixels'].shape, 255, np.uint8)
        if tex['flags'] & NF_MASKED:
            alpha[tex['pixels'] == 255] = 0
        return np.dstack([rgb, alpha])
