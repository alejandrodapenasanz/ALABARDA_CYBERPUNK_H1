class_name Levels
extends RefCounted
## D-107 · Builds each floor of the contract from its global number (docs/CONTRACT_LEVEL_DESIGN.md). One file
## per level; the floors of a level share palette, enemy roster and story. Greybox: own primitives (D-045
## palette) and the OFFICE pack furniture (A-006) only.

const SQUISHY := preload("res://resources/enemies/squishy.tres")
const RANGED := preload("res://resources/enemies/ranged.tres")
const TANK := preload("res://resources/enemies/tank.tres")
const NINJA := preload("res://resources/enemies/ninja.tres")
const BOUNCER := preload("res://resources/enemies/bouncer.tres")
const BODYGUARD := preload("res://resources/enemies/bodyguard.tres")
const CYBORG := preload("res://resources/enemies/cyborg.tres")
const NETRUNNER := preload("res://resources/enemies/netrunner.tres")
const KAGE := preload("res://resources/enemies/kage.tres")
const SAITO := preload("res://resources/enemies/saito.tres")
const REN := preload("res://resources/enemies/ren.tres")
const ISHIDA := preload("res://resources/enemies/ishida.tres")


static func build(f: ContractFloor, contract: YakuzaContract) -> void:
    match f.index:
        1:
            Bathhouse.build_floor_1(f)
            BathhouseLevel.augment_floor_1(f, contract)
        2:
            BathhouseLevel.build_service(f, contract)
        3:
            BathhouseLevel.build_dojo(f, contract)
        4:
            CasinoLevel.build_gaming_floor(f, contract)
        5:
            CasinoLevel.build_back_of_house(f, contract)
        6:
            CasinoLevel.build_vault(f, contract)
        7:
            RedLotusLevel.build_club_floor(f, contract)
        8:
            RedLotusLevel.build_backstage(f, contract)
        9:
            RedLotusLevel.build_archive(f, contract)
        10:
            HospitalLevel.build_emergency(f, contract)
        11:
            HospitalLevel.build_wards(f, contract)
        12:
            HospitalLevel.build_closed_wing(f, contract)
        13:
            TowerLevel.build_lobby(f, contract)
        14:
            TowerLevel.build_offices(f)
            TowerLevel.augment_offices(f)
        15:
            TowerLevel.build_servers(f)
            TowerLevel.augment_servers(f)
        16:
            TowerLevel.build_anteroom(f)


## Arrival elevator (south wall) of a floor of `size`: the player appears in front of it facing north.
static func arrival(f: ContractFloor, size: Vector2, x: float = 0.0) -> void:
    var z := size.y * 0.5 - 1.6
    f.spawn_local = Vector3(x, 1.0, z - 1.4)
    f.spawn_yaw = 0.0
    f.elevator_cabin(Vector3(x, 0, z), Vector3(0, 0, -1), false)


## Elevator up (north wall) to the next floor of the level, optionally locked by a key.
static func elevator_up(f: ContractFloor, size: Vector2, x: float = 0.0, key_id: String = "") -> HideoutStation:
    return f.elevator_cabin(Vector3(x, 0, -size.y * 0.5 + 1.6), Vector3(0, 0, 1), true, f.local_number() + 1, key_id)


## Story clue shown when the level target falls (the lead to the next level).
static func on_target_down(contract: YakuzaContract, enemy: Enemy, clue: String) -> void:
    contract.set_target(enemy)
    enemy.defeated.connect(func(_fallen: Enemy):
        contract.notice.emit("FINGER CUT · %s · %s" % [contract.target_name(), clue]), CONNECT_ONE_SHOT)


## Calls `on_cleared` once every enemy of `group` is dead (set piece waves).
static func when_cleared(group: Array[Enemy], on_cleared: Callable) -> void:
    var left := [group.size()]
    if left[0] == 0:
        on_cleared.call()
        return
    for enemy in group:
        enemy.defeated.connect(func(_fallen: Enemy):
            left[0] -= 1
            if left[0] == 0:
                on_cleared.call(), CONNECT_ONE_SHOT)


static func player_position(contract: YakuzaContract, f: ContractFloor) -> Vector3:
    return contract.player.global_position if contract.player != null else f.spawn_position()
