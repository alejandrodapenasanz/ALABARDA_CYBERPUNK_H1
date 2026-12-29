class_name HospitalLevel
extends RefCounted
## D-107 · Level 4 · CENTRAL HOSPITAL (index finger: wakagashira Ishida). The twist is the enemy: the clan's
## cyborgs (armoured, slow) and the NETRUNNERS, who jam the player's ultimate within 22 m while alive. Keep
## the public area of emergency, then the long ring of the wards, then the closed wing where Ishida builds
## his soldiers (CONTRACT_LEVEL_DESIGN §L4). Patients and staff are civilians: decoration, never targets.
##   floor 10 · emergency: waiting room (public), triage, pharmacy, on-call room with the doctor's keycard;
##              the service elevator needs that card
##   floor 11 · wards: ring corridor around the nurse station, patient rooms, operating theatre, morgue;
##              the closed-wing elevator needs the director's card (his office) OR the records-room hack
##   floor 12 · closed wing: pod hall; entering it wakes the cyborgs and two netrunners; when they fall the
##              theatre shutter lifts and Ishida fights; ambulance bay exit

const TILE := Color("c8ccc8")
const WALL := Color("9aa8a4")
const MINT := Color("6ab8a0")
const CEILING := Color("8a908c")
const CROSS := Color("ff4a4a")
const SICK := Color("7aff9a")


## Floor 10 · EMERGENCY (48 × 40 m).
static func build_emergency(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(48, 40)
    f.room(size, TILE, WALL, CEILING)
    Levels.arrival(f, size)
    f.public_zone(Vector3(0, 0, 13), Vector3(48, 4, 14))
    # waiting room (south) | treatment band: triage (west), corridor, pharmacy (east)
    f.wall_x(6.0, -24, 24, WALL, [[-16, -14], [-2, 2], [14, 16]])
    f.wall_z(-8.0, -10.0, 6.0, WALL, [[-2, 0]])
    f.wall_z(8.0, -10.0, 6.0, WALL, [[-6, -4]])
    # staff band (north): on-call room (west), supply (centre), service elevator lobby (east)
    f.wall_x(-10.0, -24, 24, WALL, [[-17, -15], [-2, 2], [15, 17]])
    f.wall_z(-6.0, -20.0, -10.0, WALL)
    f.wall_z(6.0, -20.0, -10.0, WALL)
    Levels.elevator_up(f, size, 15.0, "doctor_card")
    # waiting room: rows of chairs with patients, reception counter, vending machine
    for z in [12.0, 15.0]:
        for x in [-18.0, -12.0, 12.0, 18.0]:
            f.solid(Vector3(x, 0, z), Vector3(4.0, 0.5, 0.6), Color("4a6a8a"))
    for at in [Vector3(-19, 0, 12.4), Vector3(-11, 0, 15.4), Vector3(13, 0, 12.4), Vector3(18.5, 0, 15.4)]:
        f.figure(at, PI, Color("7a8aa0"), true)
    f.solid(Vector3(0, 0, 8.5), Vector3(8.0, 1.1, 0.8), Color("e0e0dc"))
    f.figure(Vector3(-1.5, 0, 7.4), 0.0, Color("e8f0f0"))
    f.furniture("water_cooler_bottle_attached", Vector3(-22.5, 0, 18.0))
    f.furniture("coffee_machine", Vector3(22.5, 0, 18.3))
    f.add_sign("EMERGENCY\nWAITING ROOM", Vector3(-12, 3.2, 19.6), PI, 34, CROSS)
    f.add_sign("PLEASE KEEP CALM", Vector3(0, 2.6, 6.2), 0.0, 24, Color("2a4a6a"))
    # triage: curtained bays with beds
    for z in [3.0, -1.0, -5.0]:
        f.solid(Vector3(-20.5, 0, z), Vector3(2.0, 0.7, 1.0), Color("e8e8e8"))
        f.decor(Vector3(-17.5, 1.6, z - 1.8), Vector3(5.0, 2.2, 0.05), Color("8ac8c0"))
        f.figure(Vector3(-20.5, 0.4, z), 0.0, Color("b0c0c8"), true)
    f.figure(Vector3(-13, 0, -2), PI * 0.5, Color("e8f0f0"))
    f.add_sign("TRIAGE", Vector3(-15, 3.0, 6.2), 0.0, 28, MINT)
    # corridor: gurneys as cover
    for at in [Vector3(-3, 0, 2), Vector3(4, 0, -4)]:
        f.solid(at, Vector3(0.8, 0.9, 2.0), Color("d0d0d0"))
    # pharmacy: shelves and counter, drug packs (health)
    for x in [12.0, 15.5, 19.0]:
        f.solid(Vector3(x, 0, -4.0), Vector3(1.0, 2.0, 6.0), Color("e0e4e0"))
    f.solid(Vector3(16, 0, 3.6), Vector3(8.0, 1.1, 0.6), Color("e0e0dc"))
    f.drug_packs(Vector3(15.8, 1.1, 3.6), 3, PI * 0.5)
    f.add_sign("PHARMACY", Vector3(15, 3.0, 6.2), 0.0, 28, MINT)
    # on-call room: bunks, the doctor's card on the bedside table; supply room; service elevator lobby
    for z in [-13.0, -17.5]:
        f.solid(Vector3(-21.5, 0, z), Vector3(2.0, 0.6, 1.0), Color("6a7a8a"))
    f.solid(Vector3(-17.5, 0, -18.5), Vector3(0.8, 0.7, 0.8), Color("6a5a4a"))
    f.key_pickup(Vector3(-17.5, 0.72, -18.5), "doctor_card")
    f.add_sign("ON CALL", Vector3(-16, 3.0, -9.8), 0.0, 26, MINT)
    for at in [Vector3(-3, 0, -18.5), Vector3(0, 0, -18.5), Vector3(3, 0, -18.5), Vector3(-3, 0, -14)]:
        f.solid(at, Vector3(1.6, 1.8, 1.0), Color("bfc6c0"))
    f.add_sign("SUPPLY", Vector3(0, 3.0, -9.8), 0.0, 26, MINT)
    f.add_sign("STAFF ELEVATOR", Vector3(15, 3.0, -9.8), 0.0, 26, Color("ffcf6a"))
    for spot in [Vector3(-12, 0, 13), Vector3(0, 0, 13), Vector3(12, 0, 13), Vector3(-16, 0, -1), Vector3(0, 0, 0),
            Vector3(16, 0, -1), Vector3(-16, 0, -15), Vector3(0, 0, -15), Vector3(15, 0, -15)]:
        f.fluorescent(spot, Color("eef8f4"), 1.1)
    # guards: plain clothes in the waiting room, then the clan's men in the treatment and staff bands
    f.spawn_enemy(Levels.RANGED, [Vector3(-6, 0, 10), Vector3(6, 0, 10)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(20, 0, 10), Vector3(20.2, 0, 10)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-12, 0, 4), Vector3(-12, 0, -8)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-1, 0, 4), Vector3(-1, 0, -8)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(10, 0, 5), Vector3(22, 0, 5), Vector3(22, 0, -8), Vector3(10, 0, -8)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-20, 0, -14.5), Vector3(-8, 0, -14.5)])
    f.spawn_enemy(Levels.TANK, [Vector3(-4, 0, -12), Vector3(4, 0, -12)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(9, 0, -12), Vector3(21, 0, -12)])
    f.spawn_enemy(Levels.CYBORG, [Vector3(15, 0, -14), Vector3(15.2, 0, -14)])
    var waiting_panel := f.add_panel(Vector3(23.6, 1.2, 9.0), Vector3.LEFT)
    var staff_panel := f.add_panel(Vector3(-5.6, 1.2, -12.0), Vector3.RIGHT)
    f.add_camera(Vector3(-23.5, 3.4, 7.0), Vector3(1, 0, 0.6), waiting_panel)
    f.add_camera(Vector3(23.5, 3.4, -11.0), Vector3(-1, 0, -0.5), staff_panel)
    f.add_camera(Vector3(-7.6, 3.4, -9.6), Vector3(1, 0, 1), staff_panel)
    f.intel(Vector3(1.5, 1.1, 8.5), "er_admissions", "ADMISSIONS LOG",
            "Patients transferred to wing 4 every night. None discharged. Signed: Dr. Sato, director.")
    f.intel(Vector3(-21.5, 0.6, -13.0), "er_note", "NURSE'S NOTE",
            "'The men in grey come with the director. Their arms hum. Do not look at them.'")


## Floor 11 · WARDS (44 × 36 m): a ring corridor around the nurse station.
static func build_wards(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(44, 36)
    f.room(size, TILE, WALL, CEILING)
    Levels.arrival(f, size)
    # the core (nurse station + records + director's office) in the middle of the ring: x -10..10, z -6..8
    f.wall_x(8.0, -10, 10, WALL, [[-2, 2]])
    f.wall_x(-6.0, -10, 10, WALL, [[-6, -4], [5, 7]])
    f.wall_z(-10.0, -6.0, 8.0, WALL, [[-3, -1]])
    f.wall_z(10.0, -6.0, 8.0, WALL, [[3, 5]])
    f.wall_x(1.0, -10, 10, WALL, [[-4, -2], [2, 4]])
    f.wall_z(0.0, -6.0, 1.0, WALL)
    # outer rooms: patient rooms (west and east), operating theatre and morgue (north), closed-wing door
    f.wall_z(-16.0, -18.0, 14.0, WALL, [[-12, -10], [-2, 0], [8, 10]])
    f.wall_z(16.0, -18.0, 14.0, WALL, [[-12, -10], [-2, 0], [8, 10]])
    f.wall_x(-4.0, -22, -16, WALL)
    f.wall_x(4.0, -22, -16, WALL)
    f.wall_x(-4.0, 16, 22, WALL)
    f.wall_x(4.0, 16, 22, WALL)
    f.wall_x(-12.0, -16, 16, WALL, [[-11, -9], [-1.5, 1.5], [9, 11]])
    f.wall_z(-4.0, -18.0, -12.0, WALL)
    f.wall_z(4.0, -18.0, -12.0, WALL)
    f.wall_x(14.0, -16, -5, WALL, [[-11, -9]])
    f.wall_x(14.0, 5, 16, WALL, [[9, 11]])
    f.locked_door("wing", Vector3(0, 0, -12.0), Vector3(3.0, 3.0, 0.3), "wing_card", "WING 4")
    # south side rooms by the arrival: linen (west) and a family waiting corner (east)
    for at in [Vector3(-14, 0, 16.8), Vector3(-7, 0, 16.8)]:
        f.solid(at, Vector3(2.4, 1.8, 0.8), Color("d0d4d0"))
    f.solid(Vector3(10, 0, 17.2), Vector3(4.0, 0.5, 0.6), Color("4a6a8a"))
    f.figure(Vector3(9, 0, 17.0), PI, Color("8a7a6a"), true)
    Levels.elevator_up(f, size)
    # patient rooms: beds with patients
    for x in [-19.0, 19.0]:
        for z in [-14.0, -8.0, 0.0, 8.0]:
            f.solid(Vector3(x, 0, z), Vector3(2.0, 0.7, 1.0), Color("e8e8e8"))
            f.figure(Vector3(x, 0.4, z), 0.0, Color("b0c0c8"), true)
    # nurse station (south of the core), records room (north-west), director's office (north-east)
    f.solid(Vector3(0, 0, 5.0), Vector3(8.0, 1.1, 0.6), Color("e0e0dc"))
    f.figure(Vector3(-2, 0, 3.8), 0.0, Color("e8f0f0"))
    f.figure(Vector3(2.5, 0, 3.8), 0.0, Color("e8f0f0"))
    f.add_sign("NURSES", Vector3(0, 3.0, 8.2), 0.0, 30, MINT)
    for at in [Vector3(-8.5, 0, 0.4), Vector3(-6.5, 0, 0.4), Vector3(-8.8, 0, -5.2)]:
        f.furniture("file_cabinet_largest", at, PI)
    f.hack(Vector3(-2.0, 0, -1.0), PI, "RECORDS ACCESS", 14.0, func(): f.open_door("wing"))
    f.add_sign("RECORDS", Vector3(-3, 3.0, 1.2), 0.0, 26, MINT)
    f.desk(Vector3(6, 0, -3.5), PI, "desk2_weathered")
    f.key_pickup(Vector3(5.4, 0.76, -3.6), "wing_card")
    f.furniture("book_case_with_back", Vector3(8.0, 0, -5.6))
    f.add_sign("DIRECTOR", Vector3(3, 3.0, 1.2), 0.0, 26, Color("ffcf6a"))
    # operating theatre (north-west) and morgue (north-east, dark)
    f.solid(Vector3(-8, 0, -15.0), Vector3(1.0, 0.9, 2.2), Color("d0d8d8"))
    f.lamp(Vector3(-8, 3.2, -15.0), Color("ffffff"), 1.6, 6.0)
    f.add_sign("THEATRE", Vector3(-8, 3.0, -11.8), 0.0, 26, MINT)
    for x in [6.0, 8.5, 11.0, 13.5]:
        f.solid(Vector3(x, 0, -17.2), Vector3(1.6, 1.6, 1.4), Color("8a9090"))
    f.solid(Vector3(12.5, 0, -14.8), Vector3(2.0, 0.9, 0.8), Color("b0b8b8"))
    f.steam(Vector3(9.5, 0, -15.0), Vector3(12, 4, 6), 0.6, false)
    f.add_sign("MORGUE", Vector3(10, 3.0, -11.8), 0.0, 26, Color("8ab0ff"))
    f.add_sign("WING 4 · CLOSED FOR WORKS", Vector3(0, 3.3, -11.8), 0.0, 26, CROSS)
    for spot in [Vector3(-13, 0, 11), Vector3(13, 0, 11), Vector3(-13, 0, -2), Vector3(13, 0, -2),
            Vector3(-13, 0, -9), Vector3(13, 0, -9), Vector3(0, 0, 11), Vector3(0, 0, 4.5), Vector3(-5, 0, -3),
            Vector3(5, 0, -3), Vector3(0, 0, -9), Vector3(-19, 0, 4), Vector3(19, 0, 4), Vector3(-19, 0, -10),
            Vector3(19, 0, -10)]:
        f.fluorescent(spot, Color("eef8f4"), 1.0)
    # guards: the ring is patrolled both ways; first netrunner in the records room; a cyborg at the wing
    f.spawn_enemy(Levels.RANGED, [Vector3(-13, 0, 11), Vector3(13, 0, 11), Vector3(13, 0, -9.5), Vector3(-13, 0, -9.5)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(13, 0, -9.5), Vector3(-13, 0, -9.5), Vector3(-13, 0, 11), Vector3(13, 0, 11)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-17, 0, -16), Vector3(-17, 0, -6)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(17, 0, 13), Vector3(17, 0, 6)])
    f.spawn_enemy(Levels.NETRUNNER, [Vector3(-7, 0, -4.5), Vector3(-7.2, 0, -4.5)])
    f.spawn_enemy(Levels.RANGED, [Vector3(4, 0, -1.5), Vector3(8, 0, -1.5)])
    f.spawn_enemy(Levels.TANK, [Vector3(-10, 0, -16), Vector3(-5, 0, -14)])
    f.spawn_enemy(Levels.CYBORG, [Vector3(2.8, 0, -13.4), Vector3(2.9, 0, -13.4)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(7, 0, -14), Vector3(14, 0, -14)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-6, 0, 12), Vector3(6, 0, 12)])
    var ring_panel := f.add_panel(Vector3(-15.6, 1.2, 6.0), Vector3.RIGHT)
    var north_panel := f.add_panel(Vector3(15.6, 1.2, -6.0), Vector3.LEFT)
    f.add_camera(Vector3(-15.6, 3.4, -11.6), Vector3(1, 0, 1), ring_panel)
    f.add_camera(Vector3(15.6, 3.4, 13.6), Vector3(-1, 0, -1), north_panel)
    f.add_camera(Vector3(15.6, 3.4, -11.6), Vector3(-1, 0, 1), north_panel)
    f.intel(Vector3(6.6, 0.76, -3.6), "wards_ledger", "DIRECTOR'S LEDGER",
            "Ishida pays per unit. Forty units by spring. Kuroda signs off on the tower's security contract.")
    f.intel(Vector3(-8, 0.9, -15.0), "wards_chart", "SURGICAL CHART",
            "Neural lace + subdermal plating. 'Subject obeys any voice with the clan code.'")


## Floor 12 · CLOSED WING · PODS (44 × 40 m).
static func build_closed_wing(f: ContractFloor, contract: YakuzaContract) -> void:
    var size := Vector2(44, 40)
    var dark_wall := Color("4a5654")
    f.room(size, Color("5a6460"), dark_wall, Color("2a302e"))
    Levels.arrival(f, size)
    # decontamination corridor (south) | pod hall | theatre (north) behind a shutter
    f.wall_x(10.0, -22, 22, dark_wall, [[-2, 2], [-18, -16], [16, 18]])
    f.wall_z(-4.0, 10.0, 20.0, dark_wall)
    f.wall_z(4.0, 10.0, 20.0, dark_wall)
    f.wall_x(-10.0, -22, 22, dark_wall, [[-4, 4]])
    f.shutter(Vector3(0, 0, -10.0), Vector3(8.0, ContractFloor.CEILING_Y, 0.4))
    # labs flanking the decon corridor (west: equipment, east: storage)
    for at in [Vector3(-14, 0, 16), Vector3(-9, 0, 13), Vector3(12, 0, 16), Vector3(17, 0, 13)]:
        f.solid(at, Vector3(2.4, 1.0, 1.2), Color("7a8484"))
    # pods: glass tubes with bodies inside, in rows (cover with gaps)
    for x in [-15.0, -10.0, -5.0, 5.0, 10.0, 15.0]:
        for z in [5.0, -3.0]:
            f.solid(Vector3(x, 0, z), Vector3(1.4, 2.4, 1.4), Color("3a5a5a"))
            f.decor(Vector3(x, 1.4, z + 0.71), Vector3(1.0, 1.6, 0.02), SICK, true)
    f.floor_patch(Vector3(0, 0, 1.0), Vector2(4, 18), Color("3a4442"))
    # theatre: Ishida's operating table and machines, ambulance bay exit
    f.solid(Vector3(0, 0, -15.0), Vector3(1.2, 0.9, 2.4), Color("b8c0c0"))
    for x in [-6.0, 6.0]:
        f.solid(Vector3(x, 0, -14.0), Vector3(2.0, 2.2, 1.6), Color("5a6464"))
    f.lamp(Vector3(0, 3.4, -15.0), Color("ffffff"), 1.8, 8.0)
    f.add_level_exit(Vector3(-21.6, 0, -16.0), Vector3(0.4, 2.6, 2.4), "AMBULANCE BAY")
    for spot in [Vector3(-12, 0, 15), Vector3(0, 0, 15), Vector3(12, 0, 15), Vector3(-12, 0, 1), Vector3(12, 0, 1),
            Vector3(0, 0, 1), Vector3(-12, 0, -15), Vector3(12, 0, -15)]:
        f.fluorescent(spot, Color("c8ffd8"), 0.9)
    for text in [["DECONTAMINATION", Vector3(0, 3.7, 10.2), 0.0], ["WING 4", Vector3(0, 3.1, 10.2), 0.0],
            ["THEATRE", Vector3(0, 3.4, -9.6), 0.0]]:
        f.add_sign(text[0], text[1], text[2], 30, SICK)
    # quiet before the trigger
    f.spawn_enemy(Levels.RANGED, [Vector3(-15, 0, 17), Vector3(-8, 0, 12)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(15, 0, 17), Vector3(8, 0, 12)])
    f.spawn_enemy(Levels.CYBORG, [Vector3(-19, 0, 1), Vector3(-19, 0, -7)])
    f.spawn_enemy(Levels.NETRUNNER, [Vector3(19, 0, -7), Vector3(19, 0, 7)])
    var ishida := f.spawn_enemy(Levels.ISHIDA, [Vector3(0, 0, -18.0), Vector3(0.3, 0, -18.0)])
    Levels.on_target_down(contract, ishida, "In his arm, a chip: the access codes of KURODA TOWER.")
    var panel := f.add_panel(Vector3(-3.7, 1.2, 14.0), Vector3.RIGHT)
    f.add_camera(Vector3(-21.6, 3.4, 9.6), Vector3(1, 0, -1), panel)
    f.add_camera(Vector3(21.6, 3.4, 9.6), Vector3(-1, 0, -1), panel)
    f.trigger(Vector3(0, 0, 1.0), Vector3(30, 4, 14), func():
        contract.notice.emit("THE PODS OPEN · ISHIDA: 'Meet my children.'")
        var at := Levels.player_position(contract, f)
        var pods := f.wave([[Levels.CYBORG, [Vector3(-15, 0, 2.0)]], [Levels.CYBORG, [Vector3(15, 0, 2.0)]],
                [Levels.CYBORG, [Vector3(-10, 0, -6.5)]], [Levels.NETRUNNER, [Vector3(-19, 0, -8.0)]],
                [Levels.NETRUNNER, [Vector3(19, 0, -8.0)]], [Levels.BODYGUARD, [Vector3(10, 0, -6.5)]]], at)
        Levels.when_cleared(pods, func():
            f.set_shutters(false)
            contract.notice.emit("The theatre shutter lifts · ISHIDA steps off the table")
            if is_instance_valid(ishida) and not ishida.is_dead():
                ishida.brain.set_general_alarm(Levels.player_position(contract, f))))
    f.set_shutters(true)
    f.intel(Vector3(-14, 1.0, 16), "wing_manifest", "UNIT MANIFEST",
            "Units 1-12 delivered to KURODA TOWER security. Units 13-40 'pending the old man's silence'.")
    f.intel(Vector3(17, 1.0, 13), "wing_voice", "VOICE MEMO",
            "Ishida: 'When the boss is gone the clan is mine. Ren's tapes die with her.'")
