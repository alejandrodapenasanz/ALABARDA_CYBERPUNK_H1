class_name WeaponData
extends Resource
## H07 · Data for one weapon model. Every number is PROVISIONAL_VALUE / PENDING_PLAYTEST
## (docs/BALANCE_PROVISIONAL.md) except magazine/barrel facts approved in D-004/D-005.
## Fallback viewmodels use boxes: each part is {pos, size, color}; imported visuals are optional.
## Legacy poses translate Model; rig adapters provide their own bone tracks and collision envelope.

enum Kind { FIREARM, MELEE }
enum Secondary { NONE, SCOPE, DOUBLE_BARREL, DEFLECT }

@export var id: StringName = &"default"
@export var display_name := "WEAPON"
@export var kind: Kind = Kind.FIREARM
@export var suppressed := false
@export var damage := 35.0
@export var range_m := 90.0
@export var pellets_per_shot := 1
@export var spread_deg := 0.0
@export var magazine_size := 12
@export var attack_anim_s := 0.10
@export var hit_time_s := 0.03
@export var recovery_anim_s := 0.13
@export var reload_anim_s := 0.9
@export var draw_anim_s := 0.25
@export var holster_anim_s := 0.2
@export var melee_reach_m := 2.2
@export var melee_arc_deg := 60.0
@export var secondary: Secondary = Secondary.NONE
@export var scope_fov := 30.0
@export var deflect_cone_deg := 120.0
## B4 · Multiplier of the damage this weapon deals to an armor pool (firmware A3). 1.0 = B3 behaviour.
@export var armor_damage_scale := 1.0
@export var attack_pose := Vector3(0, 0.03, 0.09)
@export var reload_pose := Vector3(0, -0.25, 0.05)
@export var draw_pose := Vector3(0, -0.3, 0.12)
@export var viewmodel_parts: Array = []
## FPS-only framing shared by weapon geometry and its hands; world previews keep their placement.
@export var viewmodel_offset := Vector3.ZERO
## D-059 · Shared by first person, pickups and the rack for rifle_suppressed.
@export_enum("AS_VAL", "VIHR_SR3", "VS_VIN") var rifle_model: String = "AS_VAL"
## D-060 · Visual selection shared by the suppressed pistol and its world model.
@export_enum("BERETTA_M9", "HEAVY_PISTOL", "HUDSON") var pistol_model: String = "BERETTA_M9"
## D-106 · Two supplied Desert Eagle models; the range offers both until the creator picks one.
@export_enum("N64", "PS1") var deagle_model: String = "N64"

const B1_PARTS := [
    {"pos": Vector3(0, -0.04, 0), "size": Vector3(0.22, 0.20, 0.44), "color": Color("202932")},
    {"pos": Vector3(0, 0.005, -0.26), "size": Vector3(0.10, 0.10, 0.24), "color": Color("75d6df")},
    {"pos": Vector3(-0.01, -0.20, 0.08), "size": Vector3(0.11, 0.24, 0.12), "color": Color("111b24")},
]


func is_firearm() -> bool:
    return kind == Kind.FIREARM


func uses_ammo() -> bool:
    return kind == Kind.FIREARM


## Built-in data identical to the approved B1 weapon (look, timings, damage 35, magazine 12).
static func default_data() -> WeaponData:
    var data := WeaponData.new()
    data.viewmodel_parts = B1_PARTS.duplicate(true)
    return data


func parts() -> Array:
    return viewmodel_parts if not viewmodel_parts.is_empty() else B1_PARTS


func validation_errors() -> PackedStringArray:
    var errors := PackedStringArray()
    for key in ["damage", "range_m", "attack_anim_s", "recovery_anim_s", "draw_anim_s", "holster_anim_s"]:
        var value: float = get(key)
        if not is_finite(value) or value <= 0.0:
            errors.append("%s: expected finite positive value" % key)
    if not is_finite(hit_time_s) or hit_time_s <= 0.0 or hit_time_s >= attack_anim_s:
        errors.append("hit_time_s: must be inside the attack animation")
    if pellets_per_shot < 1:
        errors.append("pellets_per_shot: expected >= 1")
    if is_firearm():
        if magazine_size < 1:
            errors.append("magazine_size: firearms need a magazine")
        if not is_finite(reload_anim_s) or reload_anim_s <= 0.0:
            errors.append("reload_anim_s: expected finite positive value")
    elif not is_finite(melee_reach_m) or melee_reach_m <= 0.0:
        errors.append("melee_reach_m: expected finite positive value")
    if secondary == Secondary.DOUBLE_BARREL and (not is_firearm() or magazine_size < 2):
        errors.append("secondary: double barrel needs a firearm with 2 shells")
    if secondary == Secondary.DEFLECT and is_firearm():
        errors.append("secondary: deflect is a melee stance")
    for part in parts():
        if not (part is Dictionary and part.get("pos") is Vector3 and part.get("size") is Vector3):
            errors.append("viewmodel_parts: each part needs pos and size")
            break
    return errors
