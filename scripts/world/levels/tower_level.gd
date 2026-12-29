class_name TowerLevel
extends RefCounted
## D-107 · Level 5 · THE TOWER (thumb: Kuroda). Four floors: the lobby and garage (new, CONTRACT_LEVEL_DESIGN
## §L5), then the H19 floors kept from the previous contract: offices (infiltration), servers (combat floor of
## floor_2_cleared) and the antechamber with the boss arena (H20). The lobby builder lives with the other
## new floors (Levels); these three keep their H19/D-088 layout with a few D-107 additions.

## OFFICES (infiltration, second floor of the tower). 36 × 30 m. Reception south (arrival), open office in the middle with
## two side offices, elevator lobby north. Three routes: west office, open office, east office.
static func build_offices(f: ContractFloor) -> void:
    var wall := Color("4a5560")
    var partition := Color("6a6f68")
    f.room(Vector2(36, 30), Color("3b3f3a"), wall, Color("23282b"))
    f.spawn_local = Vector3(0, 1.0, 12.0)
    f.spawn_yaw = 0.0
    f.elevator_cabin(Vector3(0, 0, 13.4), Vector3(0, 0, -1), false)
    f.elevator_cabin(Vector3(0, 0, -13.4), Vector3(0, 0, 1), true, f.local_number() + 1)
    # partition z=1 (reception | open office): gaps west, centre and east
    for span in [[-18.0, -14.0], [-10.0, -2.0], [2.0, 10.0], [14.0, 18.0]]:
        f.block(Vector3((span[0] + span[1]) * 0.5, 1.5, 1.0), Vector3(span[1] - span[0], 3.0, 0.3), partition)
    # partition z=-7 (open office | lobby): gaps west, centre and east
    for span in [[-18.0, -16.0], [-13.0, -1.5], [1.5, 13.0], [16.0, 18.0]]:
        f.block(Vector3((span[0] + span[1]) * 0.5, 1.5, -7.0), Vector3(span[1] - span[0], 3.0, 0.3), partition)
    # side offices (x ±11) with a door in the middle
    for x in [-11.0, 11.0]:
        f.block(Vector3(x, 1.5, -5.5), Vector3(0.3, 3.0, 3.0), partition)
        f.block(Vector3(x, 1.5, -0.25), Vector3(0.3, 3.0, 2.5), partition)
    # D-088 · furniture from the OFFICE pack. Reception: two desks joined into a counter (drawers on the
    # receptionist's side), terminal, chair; waiting sofa by the arrival elevator; water cooler as cover.
    for x in [-1.1, 1.1]:
        f.furniture("desk2", Vector3(x, 0, 6.0), PI)
    f.furniture("computer_monitor", Vector3(-0.8, 0.89, 5.85), PI, 0.85, false)
    f.furniture("computer_keyboard", Vector3(-0.8, 0.89, 5.55), PI, 1.0, false)
    f.furniture("desk_phone_with_cable", Vector3(1.2, 0.89, 5.9), PI - 0.3, 1.0, false)
    f.furniture("paper_stack", Vector3(0.5, 0.89, 6.1), 0.4, 1.0, false)
    f.drug_packs(Vector3(-1.6, 0.89, 6.2), 2, 0.3)  # D-106
    f.furniture("office_chair_grey", Vector3(-0.8, 0, 4.9), PI + 0.1, 1.0, false)
    f.add_sign("RECEPTION", Vector3(0, 2.6, 0.8), PI, 40, Color("ffcf6a"))
    f.furniture("couch_pattern", Vector3(-14.0, 0, 12.6), PI)
    f.furniture("water_cooler_bottle_attached", Vector3(14.0, 0, 4.5))
    f.furniture("wall_clock", Vector3(-6.0, 2.6, 14.45), PI, 1.0, false)
    # open office: desks with CRTs in two rows, low wooden cubicle dividers between them
    for x in [-7.5, -3.5, 3.5, 7.5]:
        f.desk(Vector3(x, 0, -2.4))
        f.desk(Vector3(x, 0, -4.6), PI, "desk2_weathered" if x < 0 else "desk1_weathered")
    for x in [-5.5, 5.5]:
        f.furniture("divider_wood_low", Vector3(x, 0, -3.5), PI * 0.5)
    f.furniture("whiteboard", Vector3(-3.0, 0, 0.45), PI, 0.9)
    # west office: filing cabinets and a desk; east office: bookcases of binders
    for z in [-5.5, -2.5]:
        f.furniture("file_cabinet_largest", Vector3(-17.6, 0, z), PI * 0.5)
    f.desk(Vector3(-13.8, 0, -4.2), PI * 0.5, "desk2_weathered")
    for z in [-4.5, -1.0]:
        f.furniture("book_case_with_back", Vector3(17.75, 0, z), -PI * 0.5)
    # lobby: long sofa against the north wall and the vending machine
    f.furniture("couch_large_red", Vector3(-9.0, 0, -14.2))
    f.furniture("coffee_machine", Vector3(9.0, 0, -14.3))
    for text in [["TOWER · OFFICES", Vector3(0, 3.3, 14.4), PI], ["WEST OFFICE", Vector3(-14.5, 2.6, 0.8), PI],
            ["EAST OFFICE", Vector3(14.5, 2.6, 0.8), PI], ["ELEVATOR LOBBY", Vector3(0, 3.3, -6.8), PI]]:
        f.add_sign(text[0], text[1], text[2], 40)
    for spec in [Vector3(0, 0, 9), Vector3(-9, 0, 5), Vector3(9, 0, 5), Vector3(-6, 0, -3.5), Vector3(6, 0, -3.5),
            Vector3(-15, 0, -3.5), Vector3(15, 0, -3.5), Vector3(0, 0, -11)]:
        f.fluorescent(spec)
    # guards: reception (west side, out of the arrival view), tank loop in the open office, ranged in the
    # east office, squishy in the lobby
    f.spawn_enemy(InfiltrationSector.SQUISHY, [Vector3(-12, 0, 3.5), Vector3(-12, 0, 12)])
    f.spawn_enemy(InfiltrationSector.TANK, [Vector3(-8, 0, -0.6), Vector3(8, 0, -0.6), Vector3(8, 0, -6.2), Vector3(-8, 0, -6.2)])
    f.spawn_enemy(InfiltrationSector.RANGED, [Vector3(14.5, 0, -5.5), Vector3(14.5, 0, 9.0)])
    f.spawn_enemy(InfiltrationSector.NINJA, [Vector3(-8, 0, -10.5), Vector3(8, 0, -10.5)])
    var panel_a := f.add_panel(Vector3(-6, 1.2, -14.4), Vector3.BACK)
    var panel_b := f.add_panel(Vector3(-17.4, 1.2, -1.5), Vector3.RIGHT)
    f.add_camera(Vector3(16.6, 3.4, 13.6), Vector3(-1, 0, -1), panel_b)
    f.add_camera(Vector3(-17.4, 3.4, -11.0), Vector3(1, 0, 0.3), panel_a)


## Floor 3 · SERVERS (combat). 40 × 32 m of server rows: long sight lines down the aisles, six guards.
static func build_servers(f: ContractFloor) -> void:
    var wall := Color("2e3a44")
    f.room(Vector2(40, 32), Color("2a2f33"), wall, Color("161b1f"))
    f.spawn_local = Vector3(0, 1.0, 13.0)
    f.spawn_yaw = 0.0
    f.elevator_cabin(Vector3(0, 0, 14.4), Vector3(0, 0, -1), false)
    f.elevator_cabin(Vector3(0, 0, -14.4), Vector3(0, 0, 1), true, f.local_number() + 1)
    for x in [-14.0, -8.0, 8.0, 14.0]:
        f.rack(Vector3(x, 0, -6.5), Vector3(1.0, 2.4, 5.0))
        f.rack(Vector3(x, 0, 4.5), Vector3(1.0, 2.4, 5.0))
    # central aisle: cable trays and low cooling units (half cover)
    for z in [-9.5, -1.0, 7.5]:
        f.block(Vector3(0, 0.55, z), Vector3(2.2, 1.1, 1.2), Color("46545a"))
    f.block(Vector3(-17.5, 1.1, -12.5), Vector3(2.0, 2.2, 2.0), Color("3a464c"))
    f.block(Vector3(17.5, 1.1, 10.5), Vector3(2.0, 2.2, 2.0), Color("3a464c"))
    for text in [["TOWER · SERVERS", Vector3(0, 3.3, 15.4), PI], ["COLD ROOM", Vector3(-11, 3.2, 15.4), PI],
            ["DATA CORE", Vector3(11, 3.2, 15.4), PI]]:
        f.add_sign(text[0], text[1], text[2], 40, Color("7fd8ff"))
    for spec in [Vector3(-11, 0, -9), Vector3(11, 0, -9), Vector3(-11, 0, 2), Vector3(11, 0, 2), Vector3(0, 0, -5),
            Vector3(0, 0, 9), Vector3(-17, 0, 0), Vector3(17, 0, 0)]:
        f.fluorescent(spec, Color("a8d8ff"), 1.1)
    f.spawn_enemy(InfiltrationSector.RANGED, [Vector3(-11, 0, -12), Vector3(-11, 0, 9)])
    f.spawn_enemy(InfiltrationSector.RANGED, [Vector3(11, 0, 9), Vector3(11, 0, -12)])
    f.spawn_enemy(InfiltrationSector.TANK, [Vector3(0, 0, 4.5), Vector3(0, 0, -5.5)])
    f.spawn_enemy(InfiltrationSector.TANK, [Vector3(-5, 0, -12.5), Vector3(5, 0, -12.5)])
    f.spawn_enemy(InfiltrationSector.SQUISHY, [Vector3(-17.5, 0, -9), Vector3(-17.5, 0, 8)])
    f.spawn_enemy(InfiltrationSector.NINJA, [Vector3(17.5, 0, 7), Vector3(17.5, 0, -10)])
    var panel := f.add_panel(Vector3(19.4, 1.2, -6.0), Vector3.LEFT)
    f.add_camera(Vector3(19.4, 3.4, 12.0), Vector3(-1, 0, -0.6), panel)


## Floor 4 · ANTECHAMBER + BOSS ARENA. Antechamber 20 × 12 m with two guards; a gate (x -2..2) opens into
## the 28 × 30 m arena with four pillars that block shurikens. Crossing the gate starts the boss fight.
static func build_anteroom(f: ContractFloor) -> void:
    var wall := Color("3a2a2a")
    var lacquer := Color("6a1f22")
    var floor_color := Color("2c2523")
    var ceiling := Color("1a1414")
    # antechamber (local z 6..18)
    f.block(Vector3(0, -0.5, 12), Vector3(20, 1, 12), floor_color)
    f.block(Vector3(-10.5, ContractFloor.CEILING_Y * 0.5, 12), Vector3(1, ContractFloor.CEILING_Y, 12), wall)
    f.block(Vector3(10.5, ContractFloor.CEILING_Y * 0.5, 12), Vector3(1, ContractFloor.CEILING_Y, 12), wall)
    f.block(Vector3(0, ContractFloor.CEILING_Y * 0.5, 18.5), Vector3(22, ContractFloor.CEILING_Y, 1), wall)
    f.block(Vector3(0, ContractFloor.CEILING_Y + 0.15, 12), Vector3(22, 0.3, 13), ceiling, false)
    # arena (local z -24..6), wider than the antechamber
    f.block(Vector3(0, -0.5, -9), Vector3(28, 1, 30), floor_color)
    f.block(Vector3(-14.5, ContractFloor.CEILING_Y, -9), Vector3(1, ContractFloor.CEILING_Y * 2, 32), wall)
    f.block(Vector3(14.5, ContractFloor.CEILING_Y, -9), Vector3(1, ContractFloor.CEILING_Y * 2, 32), wall)
    f.block(Vector3(0, ContractFloor.CEILING_Y, -24.5), Vector3(30, ContractFloor.CEILING_Y * 2, 1), wall)
    f.block(Vector3(0, ContractFloor.CEILING_Y * 2 + 0.15, -9), Vector3(30, 0.3, 32), ceiling, false)
    # dividing wall z=6 with the gate x -2..2 (lintel above it)
    f.block(Vector3(-8.25, ContractFloor.CEILING_Y, 6.0), Vector3(12.5, ContractFloor.CEILING_Y * 2, 0.6), wall)
    f.block(Vector3(8.25, ContractFloor.CEILING_Y, 6.0), Vector3(12.5, ContractFloor.CEILING_Y * 2, 0.6), wall)
    f.block(Vector3(0, ContractFloor.CEILING_Y + 1.6, 6.0), Vector3(4.0, ContractFloor.CEILING_Y * 2 - 3.2, 0.6), wall)
    f.decor(Vector3(0, 3.35, 5.65), Vector3(4.2, 0.3, 0.1), lacquer, true)
    f.spawn_local = Vector3(0, 1.0, 15.5)
    f.spawn_yaw = 0.0
    f.elevator_cabin(Vector3(0, 0, 16.9), Vector3(0, 0, -1), false)
    # antechamber: red leather sofas facing each other, bookcases and armchairs (D-088, OFFICE pack),
    # and two lantern posts as cover
    for x in [-6.5, 6.5]:
        f.furniture("couch_red", Vector3(x, 0, 11.0), PI * 0.5 * signf(-x))
        f.furniture("book_case_with_back", Vector3(signf(x) * 9.75, 0, 14.5), -PI * 0.5 * signf(x))
        f.furniture("armchair_red", Vector3(signf(x) * 8.6, 0, 17.0), PI + signf(x) * 0.6)
        f.block(Vector3(x, 1.0, 8.0), Vector3(0.5, 2.0, 0.5), Color("2a1a1a"))
        f.decor(Vector3(x, 2.15, 8.0), Vector3(0.6, 0.4, 0.6), Color("ffb060"), true)
    # arena: four pillars (full cover; shurikens stop on them) and the boss dais
    for x in [-7.0, 7.0]:
        for z in [-4.0, -15.0]:
            f.block(Vector3(x, ContractFloor.CEILING_Y, z), Vector3(1.6, ContractFloor.CEILING_Y * 2, 1.6), Color("2a1a1a"))
            f.decor(Vector3(x, 2.4, z + 0.81), Vector3(0.9, 1.4, 0.02), lacquer, true)
    f.block(Vector3(0, 0.15, -19.5), Vector3(8.0, 0.3, 4.0), Color("3a2c28"))
    # the boss's office at the back of the hall: conference desk, his chair, bookcases, sofas on the sides
    f.furniture("conference_desk", Vector3(0, 0, -22.6), 0.0, 0.9)
    f.furniture("office_chair_fancy", Vector3(0, 0, -23.35), PI, 1.05, false)
    f.furniture("desk_phone_with_cable", Vector3(1.3, 0.79, -22.4), -0.3, 1.0, false)
    f.furniture("paper_stack", Vector3(-0.9, 0.79, -22.3), 0.2, 1.0, false)
    f.drug_packs(Vector3(-0.1, 0.79, -22.5), 4, 0.0)  # D-106 · the boss's stock on his desk
    for x in [-9.0, 9.0]:
        f.furniture("book_case_with_back", Vector3(x, 0, -23.73))
        f.furniture("couch_large_red", Vector3(signf(x) * 13.3, 0, -9.0), -PI * 0.5 * signf(x))
    for text in [["TOWER · ANTEROOM", Vector3(0, 3.3, 17.9), PI], ["BOSS ROOM", Vector3(0, 3.0, 6.4), PI],
            ["BOSS ROOM", Vector3(0, 6.4, -23.9), 0.0]]:
        f.add_sign(text[0], text[1], text[2], 44, Color("ff8a6a"))
    for spec in [Vector3(-5, 0, 12), Vector3(5, 0, 12)]:
        f.fluorescent(spec, Color("ffd2a0"), 1.0)
    for spec in [Vector3(-8, 0, -9), Vector3(8, 0, -9), Vector3(0, 0, -2), Vector3(0, 0, -17)]:
        var light := OmniLight3D.new()
        light.position = Vector3(spec.x, 5.5, spec.z)
        light.light_color = Color("ff9a7a")
        light.light_energy = 1.6
        light.omni_range = 13.0
        f.add_child(light)
    f.spawn_enemy(InfiltrationSector.NINJA, [Vector3(-7.5, 0, 9.2), Vector3(7.5, 0, 9.2)])
    f.spawn_enemy(InfiltrationSector.RANGED, [Vector3(8.0, 0, 14.0), Vector3(8.0, 0, 9.5)])


## Floor 13 · LOBBY + GARAGE (48 × 40 m). The player comes up the garage service lift. Two ways into the
## atrium: the public plaza (holstered = visitor) and the checkpoint gate, opened by the override in the
## security booth (stealth), or the garage ramp straight into the atrium's east wing past its guards (loud).
## Ishida's chip already carries the TOWER CODES for the executive lift.
static func build_lobby(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(48, 40)
    var stone := Color("5a5a5e")
    var glass := Color("6a8a9a")
    f.room(size, Color("3e3e42"), stone, Color("202024"))
    Levels.arrival(f, size, 18.0)
    if f.run != null and not f.run.has_key("tower_codes"):
        f.run.add_key("tower_codes")
    f.public_zone(Vector3(0, 0, 14), Vector3(24, 4, 12))
    # plaza (x -12..12, z 8..20) | security booth (west) | garage (east, z -4..20)
    f.wall_z(-12.0, 8.0, 20.0, stone, [[12, 14]])
    f.wall_z(12.0, -4.0, 20.0, stone, [[14, 16]])
    f.wall_x(8.0, -24, 12, stone, [[-2, 2]])
    f.locked_door("checkpoint", Vector3(0, 0, 8.0), Vector3(4.0, 3.0, 0.3), "", "CHECKPOINT")
    f.wall_x(-4.0, 12, 24, stone, [[16, 20]])
    # north band: mail room | executive lift lobby | guard post
    f.wall_x(-10.0, -24, 24, stone, [[-16, -14], [-2, 2], [14, 16]])
    f.wall_z(-6.0, -20.0, -10.0, stone)
    f.wall_z(6.0, -20.0, -10.0, stone)
    Levels.elevator_up(f, size, 0.0, "tower_codes")
    # plaza: revolving doors (decor), visitors queueing at the checkpoint, detector frames, planters
    for x in [-8.0, -4.0]:
        f.decor(Vector3(x, 1.4, 19.85), Vector3(2.4, 2.8, 0.05), glass, true)
    for x in [-1.0, 1.0]:
        f.solid(Vector3(x - 0.75, 0, 10.0), Vector3(0.15, 2.3, 0.6), Color("8a8a90"))
        f.solid(Vector3(x + 0.75, 0, 10.0), Vector3(0.15, 2.3, 0.6), Color("8a8a90"))
        f.decor(Vector3(x, 2.35, 10.0), Vector3(1.65, 0.15, 0.6), Color("3fd0ff"), true)
    for at in [Vector3(-1, 0, 11.8), Vector3(1, 0, 12.6), Vector3(-1, 0, 13.4), Vector3(-6, 0, 16), Vector3(7, 0, 12)]:
        f.figure(at, PI, Color("3a3a4a"))
    for at in [Vector3(-10, 0, 10), Vector3(10, 0, 10)]:
        f.solid(at, Vector3(1.4, 0.9, 1.4), Color("4a4a3a"))
        f.decor(at + Vector3(0, 1.4, 0), Vector3(1.2, 1.0, 1.2), Color("2a5a2a"))
    f.add_sign("KURODA HOLDINGS", Vector3(0, 3.6, 8.2), 0.0, 44, Color("ffcf6a"))
    f.add_sign("PUBLIC AREA\nVISITORS PLEASE QUEUE", Vector3(0, 2.8, 8.2), 0.0, 24, Color("efde99"))
    # security booth: monitor wall, desk, the checkpoint override
    for z in [11.0, 13.5, 16.0, 18.5]:
        f.decor(Vector3(-23.85, 2.2, z), Vector3(0.05, 1.0, 2.0), Color("3fd0a0"), true)
    f.desk(Vector3(-17, 0, 16.0), PI)
    f.hack(Vector3(-20.0, 0, 9.0), 0.0, "CHECKPOINT OVERRIDE", 12.0, func(): f.open_door("checkpoint"))
    f.add_sign("SECURITY", Vector3(-11.8, 3.0, 13), PI * 0.5, 28, Color("7fd8ff"))
    # garage: parked cars and pillars (cover), ramp marking
    for at in [Vector3(15, 0, 9), Vector3(21, 0, 9), Vector3(15, 0, 2), Vector3(21, 0, 2)]:
        f.solid(at, Vector3(2.0, 1.3, 4.4), Color("2a2e34") if at.x < 18 else Color("6a1a1a"))
    for at in [Vector3(18, 0, 13), Vector3(18, 0, 5.5), Vector3(18, 0, -1.5)]:
        f.solid(at, Vector3(0.9, ContractFloor.CEILING_Y, 0.9), Color("6a6a6a"))
    f.floor_patch(Vector3(18, 0, 7), Vector2(1.0, 20), Color("c8a020"))
    f.add_sign("GARAGE · LEVEL 0", Vector3(18, 3.4, 19.6), PI, 30, Color("ffcf6a"))
    # atrium: fountain with Kuroda's statue, pillars, reception, benches
    f.solid(Vector3(0, 0, -1.0), Vector3(6.0, 0.6, 6.0), Color("6a6a70"))
    f.decor(Vector3(0, 0.62, -1.0), Vector3(5.4, 0.02, 5.4), Color("2a6aaa"), true)
    f.solid(Vector3(0, 0, -1.0), Vector3(1.0, 3.0, 1.0), Color("8a7a4a"))
    f.lamp(Vector3(0, 3.6, -1.0), Color("6ab0ff"), 1.0, 10.0)
    for x in [-18.0, -8.0, 8.0]:
        for z in [4.0, -6.0]:
            f.solid(Vector3(x, 0, z), Vector3(1.2, ContractFloor.CEILING_Y, 1.2), stone.darkened(0.2))
    f.solid(Vector3(-15, 0, -1.0), Vector3(0.8, 1.1, 5.0), Color("2a2a2e"))
    for at in [Vector3(-5, 0, 6), Vector3(5, 0, 6)]:
        f.solid(at, Vector3(3.0, 0.45, 0.8), Color("3a2a1a"))
    f.add_sign("EXECUTIVE LIFT", Vector3(0, 3.4, -9.8), 0.0, 32, Color("ffcf6a"))
    f.add_sign("MAIL", Vector3(-15, 3.0, -9.8), 0.0, 28, Color("efde99"))
    f.add_sign("GUARDS", Vector3(15, 3.0, -9.8), 0.0, 28, Color("efde99"))
    # mail room: sorting shelves; guard post: lockers and a table
    for x in [-21.0, -17.0, -13.0]:
        f.solid(Vector3(x, 0, -16.0), Vector3(1.0, 1.8, 4.0), Color("5a4a3a"))
    for x in [20.0, 22.0]:
        f.solid(Vector3(x, 0, -19.4), Vector3(1.6, 2.0, 0.6), Color("4a5a52"))
    f.solid(Vector3(12, 0, -15.0), Vector3(2.4, 0.75, 1.2), Color("5a4a3a"))
    for spot in [Vector3(0, 0, 15), Vector3(-18, 0, 14), Vector3(18, 0, 15), Vector3(18, 0, 3), Vector3(-12, 0, 0),
            Vector3(12, 0, -7), Vector3(-18, 0, -14), Vector3(0, 0, -15), Vector3(15, 0, -15), Vector3(0, 0, 4)]:
        f.fluorescent(spot, Color("e8ecf0"), 1.0)
    # guards
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-3.2, 0, 9.0), Vector3(-3.4, 0, 9.0)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(3.2, 0, 9.0), Vector3(3.4, 0, 9.0)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-8, 0, 14), Vector3(8, 0, 14)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-17, 0, 14.8), Vector3(-17.2, 0, 14.8)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-22, 0, 18), Vector3(-14, 0, 11)])
    f.spawn_enemy(Levels.TANK, [Vector3(13.5, 0, 13), Vector3(13.5, 0, -2)])
    f.spawn_enemy(Levels.CYBORG, [Vector3(18, 0, -3), Vector3(23, 0, -3)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(23, 0, 13), Vector3(23, 0, 0)])
    f.spawn_enemy(Levels.NETRUNNER, [Vector3(-4, 0, -7.5), Vector3(4, 0, -7.5)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-5, 0, 3), Vector3(5, 0, 3), Vector3(5, 0, -5), Vector3(-5, 0, -5)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-21, 0, 6), Vector3(-21, 0, -8)])
    f.spawn_enemy(Levels.CYBORG, [Vector3(14, 0, -7), Vector3(22, 0, -7)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-19, 0, -12.5), Vector3(-11, 0, -12.5)])
    f.spawn_enemy(Levels.RANGED, [Vector3(9, 0, -17), Vector3(18, 0, -13)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-3, 0, -12.5), Vector3(3, 0, -12.5)])
    var booth_panel := f.add_panel(Vector3(-12.4, 1.2, 18.0), Vector3.LEFT)
    var atrium_panel := f.add_panel(Vector3(-23.6, 1.2, -2.0), Vector3.RIGHT)
    f.add_camera(Vector3(11.6, 3.4, 19.6), Vector3(-1, 0, -1), booth_panel)
    f.add_camera(Vector3(23.6, 3.4, -9.6), Vector3(-1, 0, 1), atrium_panel)
    f.add_camera(Vector3(-23.6, 3.4, -9.6), Vector3(1, 0, 1), atrium_panel)
    f.intel(Vector3(-16.6, 0.76, 16.0), "tower_visitors", "VISITOR LOG",
            "Tonight: no visitors. 'The old man's lawyer' turned away at the door twice this week.")
    f.intel(Vector3(-13, 1.8, -16.0), "tower_mail", "UNSENT LETTER",
            "Kuroda to the old oyabun: 'You gave me the clan. Now give me your silence.'")


## D-107 · offices: the clan's new steel joins the H19 guards, and two intel files.
static func augment_offices(f: ContractFloor) -> void:
    f.spawn_enemy(Levels.NETRUNNER, [Vector3(-15.5, 0, -0.5), Vector3(-15.3, 0, -0.5)])
    f.spawn_enemy(Levels.CYBORG, [Vector3(10, 0, 10), Vector3(10, 0, 3)])
    f.intel(Vector3(-13.8, 0.8, -4.2), "tower_contracts", "SECURITY CONTRACT",
            "Central Hospital supplies 'twelve units' for the tower. Signed Kuroda. Countersigned Ishida.")
    f.intel(Vector3(0.6, 0.89, 6.1), "tower_agenda", "KURODA'S AGENDA",
            "Midnight: 'the old man'. Crossed out, then written again in red.")


## D-107 · servers: a cyborg among the racks, a bodyguard on the central aisle and two intel files.
static func augment_servers(f: ContractFloor) -> void:
    f.spawn_enemy(Levels.CYBORG, [Vector3(11, 0, -13.5), Vector3(17, 0, -13.5)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-14, 0, -1), Vector3(14, 0, -1)])
    f.intel(Vector3(0, 1.1, -9.5), "tower_backup", "BACKUP LOG",
            "Nightly copy of Ren's tapes to an offsite drive. Owner of the drive: unknown, paid in cash.")
    f.intel(Vector3(0, 1.1, 7.5), "tower_cameras", "CAMERA FEED",
            "Lobby feed, 03:12. A man with missing fingers watches the tower from across the street.")
