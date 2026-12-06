extends RefCounted
## A-008 arms and gloves, posed on each weapon's grip. Model animation moves weapon and hands
## together. The imported revolver already supplies its own animated hands and skips this helper.

const SCENE := preload("res://resources/viewmodels/arms/weapon_grips.glb")


static func attach(model: Node3D, weapon_id: StringName, local_pistol: bool) -> void:
    var arms := SCENE.instantiate() as Node3D
    arms.name = "FirstPersonArms"
    model.add_child(arms)
    var animator := arms.find_child("AnimationPlayer", true, false) as AnimationPlayer
    var pose := &"pistol_local" if local_pistol else weapon_id
    if animator != null:
        if not animator.has_animation(pose):
            pose = &"pistol_suppressed"
        animator.play(pose)
        animator.advance(0.0)
        animator.pause()
    for child in arms.find_children("*", "MeshInstance3D", true, false):
        var mesh := child as MeshInstance3D
        mesh.set_meta("viewmodel_arms", true)
        mesh.extra_cull_margin = 2.0
