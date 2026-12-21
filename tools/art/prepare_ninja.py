"""D-086: prepare the supplied skinned ninja and author its combat clips in Blender.

blender --background --python-exit-code 1 --python tools/art/prepare_ninja.py
Original GLB, geometry, UVs and texture are preserved; finger weights are added to the rigid hands.
No external animation library.
"""
from pathlib import Path
import hashlib
import json
import math
import struct
import bpy
from mathutils import Matrix, Vector, Quaternion

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'assets/NPC/Modern Rebel Soldier Character/ninja_character_psx_style.glb'
OUT = ROOT / 'resources/characters/ninja'
ART = ROOT / 'art_sources/ninja'
FPS = 120
HEIGHT = 1.75


def activate(obj):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def prepare():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SOURCE), disable_bone_shape=True)
    rig = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
    meshes = [o for o in bpy.context.scene.objects if o.type == 'MESH' and any(
        m.type == 'ARMATURE' and m.object == rig for m in o.modifiers)]
    # The supplied skin has a non-identity bind pose. Bake that pose BEFORE clearing it;
    # resetting the imported bone channels directly would rotate the whole character sideways.
    worlds = {o: o.matrix_world.copy() for o in [*meshes, rig]}
    for o in [*meshes, rig]:
        o.parent = None
        o.matrix_world = worlds[o]
    for mesh in meshes:
        activate(mesh)
        for modifier in list(mesh.modifiers):
            if modifier.type == 'ARMATURE':
                bpy.ops.object.modifier_apply(modifier=modifier.name)
    activate(rig)
    bpy.ops.object.mode_set(mode='POSE')
    bpy.ops.pose.armature_apply(selected=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    body = max(meshes, key=lambda o: len(o.data.vertices))
    pts = [body.matrix_world @ v.co for v in body.data.vertices]
    bottom = min(p.z for p in pts)
    scale = HEIGHT / (max(p.z for p in pts) - bottom)
    transform = Matrix.Scale(scale, 4) @ Matrix.Translation((0, 0, -bottom)) @ Matrix.Rotation(math.pi, 4, 'Z')
    for mesh in meshes:
        mesh.data.transform(transform @ mesh.matrix_world)
        mesh.matrix_world = Matrix.Identity(4)
    rig.data.transform(transform @ rig.matrix_world)
    rig.matrix_world = Matrix.Identity(4)
    rig.name = 'NinjaRig'
    rig.data.name = 'NinjaSkeleton'
    for mesh in meshes:
        mesh.name = 'NinjaBody' if mesh == body else 'NinjaKatana'
        mesh.parent = rig
        mesh.matrix_parent_inverse = Matrix.Identity(4)
        modifier = mesh.modifiers.new('NinjaSkin', 'ARMATURE')
        modifier.object = rig
    for obj in list(bpy.data.objects):
        if obj not in [*meshes, rig]:
            bpy.data.objects.remove(obj, do_unlink=True)
    # Source end markers include zero-length / origin markers. Fix display tails only;
    # joint matrices, hierarchy and all skin weights remain intact.
    activate(rig)
    bpy.ops.object.mode_set(mode='EDIT')
    for bone in rig.data.edit_bones:
        if '_end_' in bone.name:
            bone.use_deform = False
        if bone.length > .5 and bone.name != '_rootJoint':
            bone.length = .12
    bpy.ops.object.mode_set(mode='OBJECT')
    for bone in rig.pose.bones:
        bone.rotation_mode = 'QUATERNION'
    bpy.context.view_layer.update()
    weight_fingers(rig, body)
    return rig, meshes, scale


def weight_fingers(rig, body):
    """The supplied hand vertices are bound only to the wrists, despite having finger bones.
    Paint local finger weights using their anatomical segments; keep the palm/wrist blend.
    """
    def distance(point, a, b):
        delta=b-a
        t=max(0,min(1,(point-a).dot(delta)/max(delta.length_squared,1e-10)))
        return (point-(a+t*delta)).length
    counts={}
    for side,hand_name in [('L','Left hand_09'),('R','Right hand_029')]:
        hand=rig.data.bones[hand_name]
        middle=next(b for b in rig.data.bones if b.name.startswith('MiddleFinger1_'+side+'_'))
        axis=(middle.head_local-hand.head_local).normalized()
        knuckle=(middle.head_local-hand.head_local).length
        segments=[]
        for stem in ['IndexFinger','MiddleFinger','RingFinger','LittleFinger','Thumb']:
            chain=sorted([b for b in rig.data.bones if b.name.startswith(stem) and '_'+side+'_' in b.name
                          and '_end_' not in b.name],key=lambda b:b.name)
            for i,b in enumerate(chain):
                end=chain[i+1].head_local if i+1<len(chain) else b.head_local+(b.head_local-chain[i-1].head_local).normalized()*.022
                segments.append((b.name,b.head_local.copy(),end.copy(),stem=='Thumb'))
                if body.vertex_groups.get(b.name) is None:body.vertex_groups.new(name=b.name)
        group=body.vertex_groups[hand_name]
        count=0
        for v in body.data.vertices:
            weight=next((g.weight for g in v.groups if g.group==group.index),0)
            if weight<.5:continue
            along=(v.co-hand.head_local).dot(axis)
            nearest=sorted([(distance(v.co,a,b),name,thumb) for name,a,b,thumb in segments])
            dist,name,thumb=nearest[0]
            blend=max(0,min(1,(along-(knuckle-.025))/.025))
            if thumb and dist<.028 and along>.025:blend=max(blend,1-dist/.05)
            if blend<=.001:continue
            group.add([v.index],weight*(1-blend),'REPLACE')
            near=[item for item in nearest[:3] if item[0]<dist+.014]
            total=sum(1/(d+.004)**3 for d,_,_ in near)
            for d,n,_ in near:
                body.vertex_groups[n].add([v.index],weight*blend/(d+.004)**3/total,'REPLACE')
            count+=1
        counts[side]=count
    body['finger_vertices_reweighted']=json.dumps(counts)
    assert min(counts.values())>=20,counts


class Poses:
    def __init__(self, rig):
        self.rig = rig
        self.rest = {b.name: b.matrix.copy() for b in rig.pose.bones}
        self.names = dict(hips='Pelvis_01', spine='Spine_02', chest='Chest_03', head='Head_05', blade='prop_katana_025')
        self.arms = [('Left arm_07', 'Left elbow_08', 'Left hand_09'), ('Right arm_027', 'Right elbow_028', 'Right hand_029')]
        self.legs = [('Left leg_045', 'Left knee_046', 'Left foot_047'), ('Right leg_049', 'Right knee_050', 'Right foot_051')]
        self.sole = [self.rest[n[2]].translation.z for n in self.legs]

    def reset(self):
        for b in self.rig.pose.bones:
            b.matrix_basis = Matrix.Identity(4)
        bpy.context.view_layer.update()

    def rotate(self, name, degrees, axis='X'):
        b = self.rig.pose.bones[name]
        matrix = b.matrix.copy()
        rotation = Matrix.Rotation(math.radians(degrees), 4, axis)
        matrix = rotation @ matrix
        matrix.translation = b.matrix.translation
        b.matrix = matrix
        bpy.context.view_layer.update()

    def aim(self, name, end):
        b = self.rig.pose.bones[name]
        direction = Vector(end) - b.head
        q = (b.tail - b.head).normalized().rotation_difference(direction.normalized())
        m = q.to_matrix().to_4x4() @ b.matrix
        m.translation = b.head
        b.matrix = m
        bpy.context.view_layer.update()

    def limb(self, chain, target, pole):
        upper, lower, tip = [self.rig.pose.bones[n] for n in chain]
        root = upper.head.copy()
        a = (self.rest[chain[1]].translation - self.rest[chain[0]].translation).length
        b = (self.rest[chain[2]].translation - self.rest[chain[1]].translation).length
        delta = Vector(target) - root
        length = max(abs(a - b) + .001, min(delta.length, a + b - .001))
        forward = delta.normalized()
        across = Vector(pole) - root
        across -= forward * across.dot(forward)
        across.normalize()
        along = (a*a - b*b + length*length) / (2*length)
        elbow = root + forward * along + across * math.sqrt(max(0, a*a-along*along))
        self.aim(chain[0], elbow)
        self.aim(chain[1], root + forward * length)
        matrix = self.rest[chain[2]].copy()
        matrix.translation = tip.head
        tip.matrix = matrix
        bpy.context.view_layer.update()

    def body(self, crouch=.055, lean=4, twist=0, feet=None):
        self.reset()
        hip = self.rig.pose.bones[self.names['hips']]
        matrix = hip.matrix.copy()
        matrix.translation.z -= crouch
        hip.matrix = matrix
        bpy.context.view_layer.update()
        self.rotate(self.names['spine'], -lean)
        self.rotate(self.names['chest'], twist, 'Z')
        self.rotate(self.names['head'], lean*.65)
        feet = feet or [(-.18, .10, self.sole[0]), (.18, -.12, self.sole[1])]
        for i, target in enumerate(feet):
            self.limb(self.legs[i], target, (-.18 if i == 0 else .18, 1, .5))

    def hands(self, left, right, blade):
        rest = self.rest[self.names['blade']]
        axis=Vector(blade).normalized()
        q = rest.to_3x3().col[1].normalized().rotation_difference(axis)
        matrix = q.to_matrix().to_4x4() @ rest
        matrix.translation = Vector(left)-axis*.03
        radial=Vector((-1,0,0));radial=(radial-axis*radial.dot(axis)).normalized()
        for i in range(2):
            side='L' if i==0 else 'R'
            radius=radial if i==0 else -radial
            grip=matrix.translation+axis*(.03 if i==0 else -.065)
            wrist_rest=self.rest[self.arms[i][2]].translation
            finger=lambda stem: next(self.rest[n].translation for n in self.rest if n.startswith(stem+'1_'+side+'_'))
            palm_offset=finger('MiddleFinger')-wrist_rest
            u=palm_offset.normalized();v=(finger('IndexFinger')-finger('LittleFinger')).normalized()
            v=(v-u*v.dot(u)).normalized()
            source_frame=Matrix((u,v,u.cross(v))).transposed()
            dest_frame=Matrix((-radius,axis,(-radius).cross(axis))).transposed()
            hand_rotation=dest_frame @ source_frame.transposed()
            wrist=grip+radius*.027-hand_rotation @ palm_offset
            self.limb(self.arms[i], wrist, (-.75 if i == 0 else .75, -.12, 1.04))
            hand = self.rig.pose.bones[self.arms[i][2]]
            hand_matrix = hand_rotation.to_4x4() @ self.rest[hand.name]
            hand_matrix.translation = hand.head
            hand.matrix = hand_matrix
            bpy.context.view_layer.update()
            if i == 0:
                # IK may clamp at full extension. The sword follows the ACTUAL palm, never
                # the unreachable target; the supporting hand follows this resolved hilt.
                matrix.translation = hand.head + hand_rotation @ palm_offset-radius*.027-axis*.03
        self.rig.pose.bones[self.names['blade']].matrix = matrix
        bpy.context.view_layer.update()
        self.close_grip(matrix.translation, Vector(blade).normalized())

    def close_grip(self, origin, axis):
        """Curl the supplied finger chains around the hilt; no detached sword or flat palms."""
        for side in ['L','R']:
            for finger in ['IndexFinger','MiddleFinger','RingFinger','LittleFinger']:
                chain=[b.name for b in self.rig.pose.bones if b.name.startswith(finger)
                       and '_'+side+'_' in b.name and '_end_' not in b.name]
                chain.sort()
                root=self.rig.pose.bones[chain[0]].head.copy()
                center=origin+axis*(root-origin).dot(axis)
                radial=(root-center).normalized()
                forward=self.rig.pose.bones[chain[1]].head-root
                sign=1 if forward.dot(axis.cross(radial))>=0 else -1
                for name,angle in zip(chain,[75,145,205]):
                    around=Quaternion(axis,math.radians(angle*sign)) @ radial
                    self.aim(name,center+around*.022)
            chain=[b.name for b in self.rig.pose.bones if b.name.startswith('Thumb')
                   and '_'+side+'_' in b.name and '_end_' not in b.name]
            chain.sort()
            root=self.rig.pose.bones[chain[0]].head.copy()
            center=origin+axis*(root-origin).dot(axis)
            radial=(root-center).normalized()
            forward=self.rig.pose.bones[chain[1]].head-root
            sign=1 if forward.dot(axis.cross(radial))>=0 else -1
            for name,angle,radius in zip(chain,[35,70,100],[.035,.025,.023]):
                self.aim(name,center+(Quaternion(axis,math.radians(angle*sign)) @ radial)*radius)

    def guard(self, t=0):
        breath = math.sin(t*math.tau)
        self.body(.055 + .004*breath, 4, -8)
        self.hands((-.11,.34,1.10+.004*breath), (.04,.28,1.00), (-.12,.70,.70))

    def defense(self, t=0):
        self.body(.08, 3, 10)
        self.hands((.23,.38,1.20), (.29,.28,1.10), (-.82,.12,.56))

    def parry(self, t=0):
        self.body(.08, 3, 10+9*math.sin(math.pi*t))
        recoil=math.sin(math.pi*t)
        self.hands((.23-.05*recoil,.38-.06*recoil,1.20), (.29,.28-.06*recoil,1.10), (-.82,.12+.17*recoil,.56))

    def gait(self, t, running=False):
        stride = .36 if running else .22
        lift = .13 if running else .065
        feet=[]
        for i in range(2):
            phase=t*math.tau+i*math.pi
            feet.append((-.16 if i==0 else .16, math.cos(phase)*stride,
                         self.sole[i]+max(0,math.sin(phase))*lift))
        self.body(.07+.018*math.cos(t*math.tau*2), 12 if running else 5, 6*math.sin(t*math.tau), feet)
        self.hands((-.15,.28,1.04), (.18,.18,1.03), (-.14,.86,.49))

    def strike(self, t, variant):
        # Exact strike key at 0.55 s matches EnemyArchetype.windup_s. Each recovery is exposed.
        sequences = [
            [(0,(-.11,.34,1.10),(-.12,.70,.70),-8),(.35,(-.32,.05,1.65),(.20,-.35,.92),-28),
             (.55,(.12,.53,1.02),(.20,.93,-.30),18),(.72,(.31,.27,.87),(.58,.58,-.58),30),(1.1,(-.11,.34,1.10),(-.12,.70,.70),-8)],
            [(0,(-.11,.34,1.10),(-.12,.70,.70),-8),(.35,(-.38,.03,1.16),(-.92,-.10,.35),-35),
             (.55,(.12,.52,1.21),(.90,.40,.10),24),(.72,(.30,.19,1.20),(.94,-.24,.15),32),(1.1,(-.11,.34,1.10),(-.12,.70,.70),-8)],
            [(0,(-.11,.34,1.10),(-.12,.70,.70),-8),(.35,(-.23,-.03,1.04),(.10,.98,.12),-20),
             (.55,(-.04,.60,1.15),(.02,1,.05),5),(.72,(-.04,.45,1.10),(.02,1,.05),0),(1.1,(-.11,.34,1.10),(-.12,.70,.70),-8)],
        ]
        seq=sequences[variant]
        for a,b in zip(seq,seq[1:]):
            if a[0]<=t<=b[0]+1e-6:
                f=max(0,min(1,(t-a[0])/(b[0]-a[0]))); f=f*f*(3-2*f)
                hand=Vector(a[1]).lerp(Vector(b[1]),f); blade=Vector(a[2]).lerp(Vector(b[2]),f)
                self.body(.07, 6, a[3]*(1-f)+b[3]*f)
                self.hands(hand, hand-Vector(blade).normalized()*.13+Vector((.06,-.06,0)),blade)
                return

    def hurt(self,t):
        self.guard()
        self.rotate(self.names['chest'], 12*math.sin(math.pi*t))

    def death(self,t):
        self.guard()
        ease=min(1,t/.8);ease=ease*ease*(3-2*ease)
        self.rotate(self.names['hips'], -86*ease)
        root=self.rig.pose.bones['_rootJoint']
        m=root.matrix.copy();m.translation += Vector((0,.25*ease,-.66*ease));root.matrix=m
        bpy.context.view_layer.update()
        body=bpy.data.objects['NinjaBody'].evaluated_get(bpy.context.evaluated_depsgraph_get())
        bottom=min((body.matrix_world @ v.co).z for v in body.data.vertices)
        if bottom < .01:
            m=root.matrix.copy();m.translation.z += .01-bottom;root.matrix=m
            bpy.context.view_layer.update()


def animate(rig):
    poses=Poses(rig)
    clips={
        'guard':(2.0,True,poses.guard), 'walk':(.8,True,lambda t:poses.gait(t)),
        'run':(.48,True,lambda t:poses.gait(t,True)),
        'defense':(1.0,True,poses.defense),'parry':(.24,False,poses.parry),
        'attack_slash':(1.1,False,lambda t:poses.strike(t*1.1,0)),
        'attack_sweep':(1.1,False,lambda t:poses.strike(t*1.1,1)),
        'attack_thrust':(1.1,False,lambda t:poses.strike(t*1.1,2)),
        'hit':(.3,False,poses.hurt),'death':(1.0,False,poses.death),
    }
    rig.animation_data_create()
    for name,(duration,loop,pose) in clips.items():
        action=bpy.data.actions.new(name);rig.animation_data.action=action
        action['loop']=loop
        frames=max(2,round(duration*FPS))
        for frame in range(frames+1):
            bpy.context.scene.frame_set(frame)
            pose(frame/frames)
            for bone in rig.pose.bones:
                bone.keyframe_insert('location',frame=frame,group=bone.name)
                bone.keyframe_insert('rotation_quaternion',frame=frame,group=bone.name)
                bone.keyframe_insert('scale',frame=frame,group=bone.name)
        for fc in action.fcurves:
            for point in fc.keyframe_points:point.interpolation='LINEAR'
        track=rig.animation_data.nla_tracks.new();track.name=name
        strip=track.strips.new(name,0,action);strip.action_frame_start=0;strip.action_frame_end=frames
        track.mute=True
        action.use_fake_user=True
    rig.animation_data.action=bpy.data.actions['guard']
    bpy.context.scene.frame_set(0)
    return {name:dict(duration=round(duration*FPS)/FPS,loop=loop) for name,(duration,loop,_) in clips.items()}


def previews(rig):
    scene=bpy.context.scene
    scene.render.engine='BLENDER_EEVEE_NEXT'
    scene.render.resolution_x=720;scene.render.resolution_y=720;scene.render.resolution_percentage=100
    scene.world=bpy.data.worlds.new('Studio');scene.world.color=(.12,.12,.12)
    scene.view_settings.view_transform='Standard'
    bpy.ops.object.camera_add(location=(2.7,4.6,2.1))
    cam=bpy.context.object;cam.rotation_euler=(Vector((0,.15,.9))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=2.5;scene.camera=cam
    for name,frame in [('guard',0),('defense',0),('attack_slash',round(.55*FPS)),('attack_sweep',round(.55*FPS)),('attack_thrust',round(.55*FPS)),('death',FPS)]:
        rig.animation_data.action=bpy.data.actions[name];scene.frame_set(frame)
        scene.render.filepath=str(ART/(name+'.png'));bpy.ops.render.render(write_still=True)
    rig.animation_data.action=bpy.data.actions['guard'];scene.frame_set(0)
    bpy.data.objects.remove(cam,do_unlink=True)


def lock_support_hand(rig):
    """Bake a two-hand weapon constraint into the exported hierarchy.

    The support wrist follows the hilt; its arm retains the IK-baked elbow motion. This
    preserves contact even BETWEEN keys and while Godot blends two combat poses.
    """
    hand=rig.pose.bones['Right hand_029']
    prop=rig.pose.bones['prop_katana_025']
    samples={}
    for action in bpy.data.actions:
        rig.animation_data.action=action
        values=[]
        for frame in range(int(action.frame_range[1])+1):
            bpy.context.scene.frame_set(frame)
            bpy.context.view_layer.update()
            values.append(prop.matrix.inverted() @ hand.matrix)
        samples[action.name]=values
    rig.animation_data.action=None
    activate(rig)
    bpy.ops.object.mode_set(mode='EDIT')
    edit=rig.data.edit_bones['Right hand_029']
    rest=edit.matrix.copy()
    edit.use_connect=False
    edit.parent=rig.data.edit_bones['prop_katana_025']
    edit.matrix=rest
    bpy.ops.object.mode_set(mode='OBJECT')
    for name,values in samples.items():
        rig.animation_data.action=bpy.data.actions[name]
        for frame,relative in enumerate(values):
            bpy.context.scene.frame_set(frame)
            bpy.context.view_layer.update()
            hand.matrix=prop.matrix @ relative
            for path in ['location','rotation_quaternion','scale']:
                hand.keyframe_insert(path,frame=frame,group=hand.name)
    rig.animation_data.action=bpy.data.actions['guard']
    bpy.context.scene.frame_set(0)


def main():
    OUT.mkdir(parents=True,exist_ok=True);ART.mkdir(parents=True,exist_ok=True)
    rig,meshes,scale=prepare()
    bpy.context.scene.render.fps=FPS
    clips=animate(rig)
    lock_support_hand(rig)
    bpy.ops.file.pack_all()
    bpy.ops.object.select_all(action='DESELECT')
    for obj in [rig,*meshes]:obj.select_set(True)
    bpy.context.view_layer.objects.active=rig
    rig.animation_data.action=None
    for track in rig.animation_data.nla_tracks:track.mute=False
    bpy.ops.export_scene.gltf(filepath=str(OUT/'ninja.glb'),export_format='GLB',use_selection=True,
        export_animations=True,export_animation_mode='NLA_TRACKS',export_force_sampling=True,
        export_optimize_animation_size=False,
        export_frame_range=False,export_yup=True,export_extras=True,export_copyright='Ninja Character PSX Style by vinrax, CC BY 4.0; ALABARDA rig preparation and animations, 2026-12-19')
    for track in rig.animation_data.nla_tracks:track.mute=True
    rig.animation_data.action=bpy.data.actions['guard'];bpy.context.scene.frame_set(0)
    bpy.ops.wm.save_as_mainfile(filepath=str(ART/'ninja.blend'),compress=True)
    b=SOURCE.read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
    info=dict(source=str(SOURCE.relative_to(ROOT)),source_sha256=hashlib.sha256(b).hexdigest(),
        attribution=g['asset']['extras'],blender=bpy.app.version_string,bones=len(rig.data.bones),
        meshes={o.name:dict(vertices=len(o.data.vertices),triangles=len(o.data.polygons)) for o in meshes},
        height_m=HEIGHT,scale=scale,clips=clips,
        finger_vertices_reweighted=json.loads(bpy.data.objects['NinjaBody']['finger_vertices_reweighted']),
        export_sha256=hashlib.sha256((OUT/'ninja.glb').read_bytes()).hexdigest())
    (OUT/'conversion.json').write_text(json.dumps(info,indent=2,ensure_ascii=False)+'\n',encoding='utf-8')
    previews(rig)
    print('NINJA READY',json.dumps(info))


if __name__=='__main__':main()
