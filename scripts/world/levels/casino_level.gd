class_name CasinoLevel
extends RefCounted
## D-107 · Level 2 · THE CASINO (ring finger: Goro Saito, "the Croupier"). New idea: the PUBLIC AREA. On the
## gaming floor the player is a customer while the weapon is holstered (PublicZone): guards and cameras look
## and do not react. Drawing a weapon there, or crossing into STAFF ONLY, is the real infiltration. The
## level ends in a LOCKDOWN: steel shutters seal the vault and the house sends waves (CONTRACT_LEVEL_DESIGN §L2).
##   floor 4 · gaming floor: foyer, cloakroom, restrooms, slots, tables, bar, cashier cage; staff band behind
##             a door that needs the pit boss's keycard (he visits the restrooms) OR the cage lock hack
##   floor 5 · back of house: VIP salon, security office (CCTV loop hack), count room, cash storage, staff
##             lounge; the vault door needs the count manager's keycard OR the 20 s time-lock hack
##   floor 6 · vault: deposit rooms, galleries, the hall of pallets and Saito's office; entering the hall drops
##             the shutters, two waves and Saito; his death lifts them and opens the private elevator

const CARPET := Color("4a1420")
const PLUM := Color("2a1a22")
const GOLD := Color("c8a040")
const FELT := Color("1f5a36")
const NEON := Color("ff3a9a")
const CONCRETE := Color("3a3a3e")
const STAFF_WALL := Color("5a5560")


## Floor 4 · GAMING FLOOR (48 × 40 m).
static func build_gaming_floor(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(48, 40)
    f.room(size, CARPET, PLUM, Color("140c10"))
    Levels.arrival(f, size)
    f.public_zone(Vector3(0, 0, 6), Vector3(48, 4, 28))
    # foyer | gaming floor; cloakroom (west) and restrooms (east) open onto the foyer
    f.wall_x(12.0, -24, 24, PLUM, [[-4, 4]])
    f.wall_z(-8.0, 12.0, 20.0, PLUM, [[14, 16]])
    f.wall_z(8.0, 12.0, 20.0, PLUM, [[14, 16]])
    # staff band behind the floor: STAFF ONLY door (pit boss keycard) and the cashier cage (hack)
    f.wall_x(-8.0, -24, 24, PLUM, [[-2, 2], [17, 19]])
    f.locked_door("staff", Vector3(0, 0, -8.0), Vector3(4.0, 3.0, 0.3), "pit_card", "STAFF ONLY")
    f.locked_door("cage", Vector3(18, 0, -8.0), Vector3(2.0, 3.0, 0.3), "", "CASHIER CAGE")
    f.wall_x(-12.0, -24, 12, STAFF_WALL, [[-18, -16], [-5, -3], [5, 9]])
    f.wall_z(-10.0, -20.0, -12.0, STAFF_WALL)
    f.wall_z(2.0, -20.0, -12.0, STAFF_WALL)
    f.wall_z(12.0, -20.0, -8.0, STAFF_WALL, [[-11, -9]])
    Levels.elevator_up(f, size, 7.0)
    _foyer(f)
    _slots(f)
    _tables(f)
    _bar(f)
    _staff_band(f)
    f.hack(Vector3(15.0, 0, -6.7), 0.0, "CAGE LOCK", 20.0, func(): f.open_door("cage"))
    for spot in [Vector3(-16, 0, 16), Vector3(0, 0, 16), Vector3(16, 0, 16), Vector3(-16, 0, 6), Vector3(-16, 0, -3),
            Vector3(0, 0, 0), Vector3(16, 0, -3), Vector3(16, 0, 6), Vector3(-17, 0, -16), Vector3(-4, 0, -16),
            Vector3(7, 0, -16), Vector3(18, 0, -14), Vector3(-6, 0, -10)]:
        f.fluorescent(spot, Color("ffd8b0"), 0.9)
    for spot in [Vector3(-6, 3.4, 6), Vector3(6, 3.4, 6), Vector3(0, 3.4, -2)]:
        f.lamp(spot, NEON, 0.7, 9.0)
    # guards: the floor is public (holstered = customer); the pit boss carries the staff keycard
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-3, 0, 13.2), Vector3(-3.2, 0, 13.2)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(3, 0, 13.2), Vector3(3.2, 0, 13.2)])
    var pit_boss := f.spawn_enemy(Levels.BOUNCER, [Vector3(0, 0, 3), Vector3(10, 0, 9), Vector3(12, 0, 15),
            Vector3(18, 0, 13.5), Vector3(12, 0, 15), Vector3(0, 0, 10)])
    f.key_on(pit_boss, "pit_card")
    f.spawn_enemy(Levels.RANGED, [Vector3(-11.5, 0, -6), Vector3(-11.5, 0, 10)])
    f.spawn_enemy(Levels.RANGED, [Vector3(9, 0, -5.5), Vector3(-9, 0, -5.5), Vector3(-9, 0, 10.5), Vector3(9, 0, 10.5)])
    f.spawn_enemy(Levels.RANGED, [Vector3(14, 0, -14), Vector3(22, 0, -14)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-20, 0, -10), Vector3(10, 0, -10)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-21, 0, -16), Vector3(-13, 0, -16)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-4, 0, -16), Vector3(-4.2, 0, -16)])
    f.spawn_enemy(Levels.TANK, [Vector3(4, 0, -14), Vector3(10, 0, -14)])
    var floor_panel := f.add_panel(Vector3(-23.6, 1.2, 10.0), Vector3.RIGHT)
    var staff_panel := f.add_panel(Vector3(-23.6, 1.2, -14.0), Vector3.RIGHT)
    f.add_camera(Vector3(23.5, 3.4, 11.5), Vector3(-1, 0, -1), floor_panel)
    f.add_camera(Vector3(-23.5, 3.4, -9.0), Vector3(1, 0, 0), staff_panel)
    f.intel(Vector3(-12.0, 1.1, 17.5), "casino_coat", "COAT POCKET",
            "A marker signed by Saito himself: 'Count room is under the floor. Nobody goes down without my card.'")
    f.intel(Vector3(-6.5, 0.75, -17.0), "casino_roster", "DUTY ROSTER",
            "Pit boss break: every round he checks the restrooms. Cage lock override: 20 seconds.")


static func _foyer(f: ContractFloor) -> void:
    f.add_sign("PUBLIC AREA\nKEEP YOUR WEAPON HOLSTERED", Vector3(0, 3.0, 12.2), 0.0, 30, Color("ffcf6a"))
    f.add_sign("CLOAKROOM", Vector3(-7.8, 3.0, 15), PI * 0.5, 28, GOLD)
    f.add_sign("RESTROOMS", Vector3(7.8, 3.0, 15), -PI * 0.5, 28, GOLD)
    f.floor_patch(Vector3(0, 0, 16), Vector2(16, 8), Color("2a1a14"))
    # cloakroom counter and coat racks, attendant behind
    f.solid(Vector3(-12, 0, 16.0), Vector3(0.6, 1.1, 6.0), Color("3a2418"))
    for x in [-22.0, -19.0, -16.0]:
        f.solid(Vector3(x, 0, 18.5), Vector3(2.0, 1.8, 0.5), Color("2a2a2a"))
    f.figure(Vector3(-13.3, 0, 16.0), PI * 0.5, Color("1a1a1a"))
    # restrooms: stalls along the back wall, sinks along the front
    for x in [12.0, 15.0, 18.0, 21.0]:
        f.solid(Vector3(x, 0, 18.4), Vector3(0.1, 2.0, 3.0), Color("8a8a86"))
    f.solid(Vector3(18, 0, 12.6), Vector3(10.0, 0.9, 0.6), Color("d0d0cc"))
    f.lamp(Vector3(16, 3.4, 16), Color("dfeaff"), 0.8, 8.0)


static func _slots(f: ContractFloor) -> void:
    for x in [-21.5, -17.5, -13.5]:
        f.solid(Vector3(x, 0, 2.0), Vector3(1.0, 1.8, 14.0), Color("3a2a4a"))
        var z := -4.5
        while z <= 8.5:
            for side in ([1.0] if x == -21.5 else [-1.0, 1.0]):
                f.decor(Vector3(x + side * 0.52, 1.25, z), Vector3(0.03, 0.4, 0.7), Color("ffb03a") if int(z) % 2 == 0 else NEON, true)
            z += 1.0
    for at in [Vector3(-19.5, 0, 6), Vector3(-15.5, 0, 0), Vector3(-15.5, 0, 7)]:
        f.figure(at, -PI * 0.5 if at.x < -17 else PI * 0.5, Color("3a4a5a"), true)
    f.add_sign("SLOTS", Vector3(-17.5, 3.2, -7.8), 0.0, 34, NEON)


static func _tables(f: ContractFloor) -> void:
    for at in [Vector3(-6, 0, 6), Vector3(0, 0, 6), Vector3(6, 0, 6), Vector3(-5, 0, -1), Vector3(5, 0, -1)]:
        f.solid(at, Vector3(2.6, 0.9, 1.4), Color("3a2418"))
        f.decor(at + Vector3(0, 0.91, 0), Vector3(2.4, 0.02, 1.2), FELT)
        f.figure(at + Vector3(0, 0, -1.1), 0.0, Color("1a1a1a"))  # dealer
        f.figure(at + Vector3(-0.8, 0, 1.15), PI, Color("5a3a2a"), true)
        f.figure(at + Vector3(0.8, 0, 1.15), PI, Color("2a3a5a"), true)


static func _bar(f: ContractFloor) -> void:
    f.solid(Vector3(15.5, 0, 2.0), Vector3(0.8, 1.1, 10.0), Color("3a2418"))
    f.decor(Vector3(15.5, 1.12, 2.0), Vector3(0.95, 0.05, 10.1), GOLD)
    f.solid(Vector3(23.4, 0, 2.0), Vector3(0.6, 2.2, 10.0), Color("2a1a14"))
    for z in [-2.0, 0.0, 2.0, 4.0, 6.0]:
        f.decor(Vector3(23.05, 1.5, z), Vector3(0.1, 0.4, 1.4), Color("6ad0ff"), true)
    f.figure(Vector3(19.5, 0, 2.0), -PI * 0.5, Color("e0e0e0"))
    f.figure(Vector3(14.4, 0, 0.0), PI * 0.5, Color("5a1a2a"))
    f.figure(Vector3(14.4, 0, 4.5), PI * 0.5, Color("1a2a4a"))
    f.add_sign("BAR", Vector3(15.5, 3.3, 2.0), -PI * 0.5, 34, NEON)
    f.add_sign("CASHIER", Vector3(18, 3.2, -7.8), 0.0, 32, GOLD)


static func _staff_band(f: ContractFloor) -> void:
    f.add_sign("STAFF ONLY", Vector3(0, 3.3, -7.8), 0.0, 30, Color("ff6a6a"))
    f.desk(Vector3(-17, 0, -17.5), 0.0)
    for z in [-18.5, -16.0, -13.5]:
        f.decor(Vector3(-23.85, 2.2, z), Vector3(0.05, 1.0, 2.0), Color("3fd0a0"), true)
    f.solid(Vector3(-6.5, 0, -17.0), Vector3(2.4, 0.75, 1.0), Color("5a4a3a"))  # break room table
    f.furniture("coffee_machine", Vector3(0.8, 0, -19.3))
    f.solid(Vector3(18, 0, -16.0), Vector3(8.0, 1.1, 0.8), Color("4a4a4a"))  # cage counting counter
    for x in [15.0, 18.0, 21.0]:
        f.decor(Vector3(x, 1.15, -16.0), Vector3(0.6, 0.12, 0.4), Color("3a7a3a"))
    f.drug_packs(Vector3(20.5, 1.1, -16.0), 2, PI * 0.5)
    f.add_sign("SECURITY", Vector3(-17, 2.9, -11.8), 0.0, 28, Color("7fd8ff"))


## Floor 5 · BACK OF HOUSE (44 × 36 m).
static func build_back_of_house(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(44, 36)
    f.room(size, CONCRETE, STAFF_WALL, Color("1e1c20"))
    Levels.arrival(f, size)
    # south band: VIP salon (west) | arrival | security office (east)
    f.wall_z(-5.0, 6.0, 18.0, STAFF_WALL, [[8, 10]])
    f.wall_z(5.0, 6.0, 18.0, STAFF_WALL, [[8, 10]])
    f.wall_x(6.0, -22, 22, STAFF_WALL, [[-14, -12], [-3, 3], [12, 14]])
    # middle band: cash storage | count room | staff lounge
    f.wall_x(2.0, -22, 22, STAFF_WALL, [[-15, -13], [-2, 2], [13, 15]])
    f.wall_z(-8.0, -10.0, 2.0, STAFF_WALL, [[-6, -4]])
    f.wall_z(8.0, -10.0, 2.0, STAFF_WALL)
    # north band: vault door (count manager's keycard or time-lock hack), cash annex (west), generator (east)
    f.wall_x(-10.0, -22, 22, STAFF_WALL, [[-20, -18], [-2, 2], [18, 20]])
    f.wall_z(-8.0, -18.0, -10.0, STAFF_WALL)
    f.wall_z(8.0, -18.0, -10.0, STAFF_WALL)
    f.locked_door("vault", Vector3(0, 0, -10.0), Vector3(4.0, 3.0, 0.3), "vault_card", "VAULT")
    Levels.elevator_up(f, size)
    # VIP salon: card tables, high rollers, sofas
    f.floor_patch(Vector3(-13.5, 0, 12), Vector2(17, 12), CARPET)
    for at in [Vector3(-16, 0, 13), Vector3(-10, 0, 9.5)]:
        f.solid(at, Vector3(2.4, 0.85, 1.4), Color("3a2418"))
        f.decor(at + Vector3(0, 0.86, 0), Vector3(2.2, 0.02, 1.2), FELT)
        f.figure(at + Vector3(0, 0, 1.15), PI, Color("2a2a2a"), true)
        f.figure(at + Vector3(0, 0, -1.15), 0.0, Color("5a1a1a"), true)
    f.furniture("couch_red", Vector3(-20.6, 0, 9.0), PI * 0.5)
    f.furniture("couch_red", Vector3(-8.0, 0, 16.6), PI)
    f.add_sign("VIP", Vector3(-13.5, 3.0, 5.8), PI, 36, GOLD)
    # security office: CCTV wall, desks, CCTV loop hack (cameras off)
    for z in [8.0, 10.5, 13.0, 15.5]:
        f.decor(Vector3(21.85, 2.2, z), Vector3(0.05, 1.0, 2.0), Color("3fd0a0"), true)
    f.desk(Vector3(11, 0, 15.0), PI)
    f.furniture("file_cabinet_largest", Vector3(6.0, 0, 16.5), PI * 0.5)
    f.hack(Vector3(19.5, 0, 9.0), -PI * 0.5, "CCTV LOOP", 10.0, func(): f.disable_cameras())
    f.add_sign("SECURITY", Vector3(13.5, 3.0, 5.8), PI, 32, Color("7fd8ff"))
    # count room: counting tables with cash, carts, counters at work; the vault time lock
    for at in [Vector3(-4, 0, -3.5), Vector3(4, 0, -3.5), Vector3(-4, 0, -7.5), Vector3(4, 0, -7.5)]:
        f.solid(at, Vector3(3.0, 0.9, 1.2), Color("5a5a5a"))
        for i in 3:
            f.decor(at + Vector3(-0.9 + i * 0.9, 0.97, 0), Vector3(0.5, 0.12, 0.3), Color("3a7a3a"))
        f.figure(at + Vector3(0, 0, 1.0), PI, Color("8a8a7a"), true)
    f.solid(Vector3(0, 0, 0.0), Vector3(1.0, 1.0, 1.4), Color("6a6a6a"))  # money cart
    f.hack(Vector3(6.8, 0, -9.0), -PI * 0.5, "VAULT TIME LOCK", 20.0, func(): f.open_door("vault"))
    f.add_sign("COUNT ROOM", Vector3(0, 3.0, 2.2), 0.0, 32, Color("9fffa8"))
    # cash storage: wire cage shelving rows (cover); staff lounge: lockers, sofa, vending
    for x in [-20.0, -16.5, -13.0]:
        f.solid(Vector3(x, 0, -4.0), Vector3(1.2, 2.2, 8.0), Color("4a4e52"))
    f.add_sign("CASH STORAGE", Vector3(-14, 3.0, 2.2), 0.0, 28, Color("efde99"))
    for z in [-8.5, -6.0, -3.5]:
        f.solid(Vector3(21.5, 0, z), Vector3(0.6, 2.0, 2.0), Color("4a5a52"))
    f.furniture("couch_large_red", Vector3(12.0, 0, 0.9), PI)
    f.furniture("coffee_machine", Vector3(9.0, 0, -9.3))
    f.add_sign("STAFF LOUNGE", Vector3(14, 3.0, 2.2), 0.0, 28, Color("efde99"))
    # north dead ends with rewards: cash annex (intel) and generator room
    f.solid(Vector3(-15, 0, -15.5), Vector3(4.0, 1.0, 2.0), Color("4a4e52"))
    f.solid(Vector3(15, 0, -15.0), Vector3(3.0, 2.4, 3.0), Color("3a4a3a"))
    f.add_sign("VAULT", Vector3(0, 3.4, -9.8), 0.0, 34, GOLD)
    for spot in [Vector3(-13, 0, 12), Vector3(0, 0, 12), Vector3(13, 0, 12), Vector3(-14, 0, 4), Vector3(0, 0, 4),
            Vector3(14, 0, 4), Vector3(-14, 0, -4), Vector3(0, 0, -4), Vector3(14, 0, -4), Vector3(-15, 0, -14),
            Vector3(0, 0, -14), Vector3(15, 0, -14)]:
        f.fluorescent(spot, Color("eef0e0"), 0.9)
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-13, 0, 15.5), Vector3(-13.2, 0, 15.5)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-20, 0, 12), Vector3(-7, 0, 12)])
    f.spawn_enemy(Levels.RANGED, [Vector3(9, 0, 11), Vector3(18, 0, 13)])
    f.spawn_enemy(Levels.TANK, [Vector3(-18, 0, 4), Vector3(18, 0, 4)])
    var manager := f.spawn_enemy(Levels.SQUISHY, [Vector3(-6.5, 0, -1.5), Vector3(6.5, 0, -1.5), Vector3(6.5, 0, -5.5),
            Vector3(-6.5, 0, -5.5)])
    f.key_on(manager, "vault_card")
    f.spawn_enemy(Levels.RANGED, [Vector3(0, 0, -9.0), Vector3(0.3, 0, -9.0)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-18.5, 0, -9), Vector3(-11, 0, 0)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(11, 0, -4), Vector3(19, 0, -4)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(12, 0, -0.6), Vector3(12.2, 0, -0.6)])
    f.spawn_enemy(Levels.RANGED, [Vector3(12, 0, -16), Vector3(19, 0, -13)])
    var corridor_panel := f.add_panel(Vector3(-21.6, 1.2, 3.0), Vector3.RIGHT)
    var security_panel := f.add_panel(Vector3(21.6, 1.2, 17.0), Vector3.LEFT)
    f.add_camera(Vector3(-21.5, 3.4, 4.0), Vector3(1, 0, 0), corridor_panel)
    f.add_camera(Vector3(7.6, 3.4, 1.6), Vector3(-1, 0, -1), security_panel)
    f.add_camera(Vector3(-5.4, 3.4, 17.4), Vector3(-1, 0, -1), corridor_panel)
    f.intel(Vector3(-16, 0.85, 13), "casino_markers", "HIGH ROLLER MARKERS",
            "Inspector Mori owes the house 40 million. Saito tore up the marker 'as a favour to Madame Ren'.")
    f.intel(Vector3(-15, 1.0, -15.5), "casino_invoices", "RED LOTUS INVOICES",
            "Monthly transfer to the Red Lotus club: 'archive services'. Signed G. Saito.")


## Floor 6 · VAULT · LOCKDOWN (40 × 36 m).
static func build_vault(f: ContractFloor, contract: YakuzaContract) -> void:
    var size := Vector2(40, 36)
    var steel := Color("4a4e52")
    f.room(size, Color("2e3034"), steel, Color("1a1c1e"))
    Levels.arrival(f, size)
    # entry corridor, deposit room (west) and gold room (east) beside it
    f.wall_z(-4.0, 10.0, 18.0, steel)
    f.wall_z(4.0, 10.0, 18.0, steel)
    f.wall_x(10.0, -20, 20, steel, [[-4, 4], [-18, -14], [14, 18]])
    f.shutter(Vector3(0, 0, 10.0), Vector3(8.0, ContractFloor.CEILING_Y, 0.4))
    # galleries | hall
    f.wall_z(-12.0, -14.0, 10.0, steel, [[-10, -6], [2, 6]])
    f.wall_z(12.0, -14.0, 10.0, steel, [[-10, -6], [2, 6]])
    # Saito's office (north centre) between two sealed strong rooms
    f.wall_x(-14.0, -12, 12, steel, [[-6, 6]])
    f.wall_z(-6.0, -18.0, -14.0, steel)
    f.wall_z(6.0, -18.0, -14.0, steel)
    f.solid(Vector3(-9, 0, -16), Vector3(6.0, ContractFloor.CEILING_Y, 4.0), Color("3a3c40"))
    f.solid(Vector3(9, 0, -16), Vector3(6.0, ContractFloor.CEILING_Y, 4.0), Color("3a3c40"))
    # pallets of cash and gold: cover clusters in the hall
    for at in [Vector3(-7, 0, 5), Vector3(7, 0, 5), Vector3(-3, 0, 0), Vector3(3, 0, -4), Vector3(-7, 0, -8),
            Vector3(7, 0, -8), Vector3(0, 0, -10.5)]:
        f.solid(at, Vector3(1.6, 1.1, 1.6), Color("5a6a3a") if int(at.x + at.z) % 2 == 0 else Color("8a7a2a"))
    # deposit box walls in the galleries
    for x in [-19.85, 19.85]:
        f.decor(Vector3(x, 1.6, -2.0), Vector3(0.05, 2.6, 22.0), Color("6a6e72"))
    for at in [Vector3(-12, 0, 14), Vector3(12, 0, 14)]:
        f.solid(at, Vector3(4.0, 1.0, 1.4), Color("6a6e72"))
    f.desk(Vector3(0, 0, -16.0), 0.0, "desk2_weathered")
    f.add_level_exit(Vector3(4.5, 0, -17.6), Vector3(2.4, 2.6, 0.4), "PRIVATE ELEVATOR")
    for spot in [Vector3(-16, 0, 0), Vector3(16, 0, 0), Vector3(-6, 0, 2), Vector3(6, 0, -6), Vector3(0, 0, 14),
            Vector3(-12, 0, 14), Vector3(12, 0, 14), Vector3(0, 0, -16), Vector3(-16, 0, -12), Vector3(16, 0, -12)]:
        f.fluorescent(spot, Color("e8ecf0"), 1.0)
    for text in [["VAULT", Vector3(0, 3.4, 10.2), 0.0], ["DEPOSITS", Vector3(-12, 2.9, 9.8), PI],
            ["GOLD", Vector3(12, 2.9, 9.8), PI], ["G. SAITO", Vector3(0, 3.2, -13.8), 0.0]]:
        f.add_sign(text[0], text[1], text[2], 34, GOLD)
    # before the lockdown: a quiet guard per room
    f.spawn_enemy(Levels.RANGED, [Vector3(-16, 0, 6), Vector3(-16, 0, -12)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(16, 0, -12), Vector3(16, 0, 6)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-12, 0, 16.5), Vector3(-12.2, 0, 16.5)])
    f.spawn_enemy(Levels.RANGED, [Vector3(8, 0, 12), Vector3(17, 0, 16)])
    var saito := f.spawn_enemy(Levels.SAITO, [Vector3(0, 0, -14.8), Vector3(0.3, 0, -14.8)])
    Levels.on_target_down(contract, saito, "His ledger: monthly payments to the RED LOTUS club for 'archive services'.")
    var panel := f.add_panel(Vector3(-3.7, 1.2, 14.0), Vector3.RIGHT)
    f.add_camera(Vector3(-11.6, 3.4, 9.6), Vector3(1, 0, -1), panel)
    var waves := {"second": false}
    f.trigger(Vector3(0, 0, -2.0), Vector3(23, 4, 17), func():
        f.set_shutters(true)
        f.set_blackout(true, [Vector3(-8, 3.6, 0), Vector3(8, 3.6, 0), Vector3(0, 3.6, -12)])
        contract.notice.emit("LOCKDOWN · the shutters drop · SAITO: 'The house always wins.'")
        var at := Levels.player_position(contract, f)
        if is_instance_valid(saito) and not saito.is_dead():
            saito.brain.set_general_alarm(at)
        var first := f.wave([[Levels.BOUNCER, [Vector3(-16, 0, -15.0)]], [Levels.RANGED, [Vector3(16, 0, -15.0)]],
                [Levels.BOUNCER, [Vector3(16, 0, -12.0)]]], at)
        Levels.when_cleared(first, func():
            if waves.second:
                return
            waves.second = true
            contract.notice.emit("SAITO: 'Double or nothing!' · more enforcers through the service doors")
            f.wave([[Levels.RANGED, [Vector3(-16, 0, -15.0)]], [Levels.RANGED, [Vector3(16, 0, -15.0)]],
                    [Levels.TANK, [Vector3(-16, 0, -11.0)]], [Levels.BOUNCER, [Vector3(16, 0, -11.0)]]],
                    Levels.player_position(contract, f))))
    saito.defeated.connect(func(_s: Enemy):
        f.set_shutters(false)
        f.set_blackout(false), CONNECT_ONE_SHOT)
    f.intel(Vector3(-12, 1.0, 14), "vault_deposit", "DEPOSIT BOX 113",
            "VHS tapes, labelled in a woman's hand: 'insurance — R.L.'")
    f.intel(Vector3(12, 1.0, 14), "vault_gold", "GOLD MANIFEST",
            "Gold bars moved to the tower every month. Receipt stamped by KURODA's office.")
