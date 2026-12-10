class_name Shuriken
extends DamageProjectile
## B6 · H20 · Boss shuriken: a DamageProjectile (segment ray-cast every step, so it never tunnels through
## walls, pillars or hitboxes; one target at most; world clock for Dead Eye) with its own spinning star
## mesh. Deflectable by the katana stance like enemy bullets (D-033; PROVISIONAL, P-006). This is the
## enemy projectile of the boss only: shurikens are NOT a player weapon (D-010, flag for the future).

const GROUP := &"boss_shurikens"
const SPIN_RAD_S := 18.0


func _ready() -> void:
    add_to_group(GROUP)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color("d8dde0")
    mat.metallic = 0.6
    mat.roughness = 0.35
    mat.emission_enabled = true
    mat.emission = Color("ff5a4a")
    mat.emission_energy_multiplier = 0.6
    for yaw in [0.0, PI * 0.25]:
        for axis in [Vector3(0.42, 0.02, 0.07), Vector3(0.07, 0.02, 0.42)]:
            var blade := MeshInstance3D.new()
            var box := BoxMesh.new()
            box.size = axis
            blade.mesh = box
            blade.material_override = mat
            blade.rotation.y = yaw
            add_child(blade)


func step(delta: float) -> void:
    super.step(delta)
    if not finished and is_finite(delta) and delta > 0.0:
        rotate_y(WorldClock.world_delta(delta) * SPIN_RAD_S)
