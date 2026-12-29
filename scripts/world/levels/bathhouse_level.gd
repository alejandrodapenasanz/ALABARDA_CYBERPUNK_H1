class_name BathhouseLevel
extends RefCounted
## D-107 · Level 1 · THE BATHHOUSE (little finger: Sensei Kage). Teaches the toolkit of the contract: cameras
## and panels, steam that blinds the guards, a key that opens the way up, a hack as the noisy alternative,
## optional intel, and one loud set piece at the end (CONTRACT_LEVEL_DESIGN §L1).
##   floor 1 · bathhouse (D-090 layout) + staff keycard in the staff room, intel, one more guard
##   floor 2 · service floor: laundry, kitchen, boiler room in steam, clan lockers, security room, store;
##             the dojo stairs are locked: head of security's key OR the security room hack
##   floor 3 · dojo: genkan, night courtyard with koi pond, meditation room, armory, the great hall where five
##             ninjas kneel; the doors slam shut, and when three fall Sensei Kage comes out of the shrine

const PLASTER := Color("a89f8a")
const DARK_WOOD := Color("3a2a1e")
const SHOJI := Color("d9d2bd")
const TATAMI := Color("8a8456")


## Floor 1 · the D-090 bathhouse, with the elevator now locked by the staff keycard (towel shelf of the staff
## room, between both changing rooms: the central route has to be visited), two intel files and a patrol in
## the women's changing room, which had none.
static func augment_floor_1(f: ContractFloor, _contract: YakuzaContract) -> void:
    f.key_pickup(Vector3(-1.55, 1.8, -2.2), "staff_card")
    f.intel(Vector3(-1.8, 1.15, 10.3), "bath_ledger", "GUEST LEDGER",
            "Every Thursday the same names book the private bath upstairs: Kuroda's men train there.")
    f.intel(Vector3(19.6, 0.8, -1.5), "bath_note", "LOCKER NOTE",
            "'Sensei Kage does not forgive noise. Keep the dojo doors shut when he meditates.'")
    f.spawn_enemy(Levels.SQUISHY, [Vector3(14, 0, -1.5), Vector3(14, 0, 7.0)])


## Floor 2 · SERVICE FLOOR (44 × 36 m). South: laundry (west), arrival corridor, kitchen (east). A service
## corridor crosses the floor. Middle: boiler room in steam (west), clan lockers (centre), security room
## (east). North: store (west), the locked dojo stairs (centre), shrine hall (east). Routes: the corridor
## (camera), the steam of the boilers (slow and quiet), the kitchen and security room (guarded).
static func build_service(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(44, 36)
    f.room(size, Color("3d3a35"), PLASTER, Color("26231f"))
    Levels.arrival(f, size)
    # south band | corridor (laundry door, arrival, kitchen door); arrival corridor sides (laundry side door)
    f.wall_x(8.0, -22, 22, PLASTER, [[-14, -12], [-3, 3], [12, 14]])
    f.wall_z(-4.0, 8.0, 18.0, PLASTER, [[12, 14]])
    f.wall_z(4.0, 8.0, 18.0, PLASTER)
    # corridor | middle rooms (boilers, lockers, security)
    f.wall_x(4.0, -22, 22, PLASTER, [[-16, -14], [-1.5, 1.5], [14, 16]])
    f.wall_z(-6.0, -12.0, 4.0, PLASTER, [[-8, -6]])
    f.wall_z(6.0, -12.0, 4.0, PLASTER)
    # middle | north band: store (from the boilers), dojo stairs (locked, from the lockers), shrine hall
    f.wall_x(-12.0, -22, 22, PLASTER, [[-18, -16], [-2, 2], [16, 18]])
    f.wall_z(-6.0, -18.0, -12.0, PLASTER)
    f.wall_z(6.0, -18.0, -12.0, PLASTER)
    f.locked_door("dojo", Vector3(0, 0, -12.0), Vector3(4.0, 3.0, 0.3), "dojo_key", "DOJO STAIRS")
    Levels.elevator_up(f, size)
    _laundry(f)
    _kitchen(f)
    _boilers(f)
    _lockers(f)
    _security_room(f)
    _north(f)
    for spot in [Vector3(-13, 0, 13), Vector3(0, 0, 12), Vector3(13, 0, 13), Vector3(-15, 0, 6), Vector3(0, 0, 6),
            Vector3(15, 0, 6), Vector3(0, 0, -4), Vector3(14, 0, -4), Vector3(-14, 0, -15), Vector3(14, 0, -15),
            Vector3(0, 0, -15)]:
        f.fluorescent(spot, Color("e6ead8"), 0.95)
    # security: the head of security carries the dojo key on his rounds (corridor ↔ security room)
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-16, 0, 11), Vector3(-8, 0, 16)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(10, 0, 12.2), Vector3(10.2, 0, 12.2)])
    f.spawn_enemy(Levels.RANGED, [Vector3(7, 0, 15), Vector3(18, 0, 10)])
    f.spawn_enemy(Levels.NINJA, [Vector3(-19, 0, -5), Vector3(-9, 0, -5), Vector3(-9, 0, 2), Vector3(-19, 0, 2)])
    var chief := f.spawn_enemy(Levels.TANK, [Vector3(-17, 0, 6), Vector3(17, 0, 6), Vector3(15, 0, 0), Vector3(10, 0, -6),
            Vector3(15, 0, 0)])
    f.key_on(chief, "dojo_key")
    f.spawn_enemy(Levels.RANGED, [Vector3(9, 0, -10), Vector3(9, 0, 1)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-4.5, 0, 0), Vector3(4.5, 0, 0)])
    f.spawn_enemy(Levels.NINJA, [Vector3(0, 0, -9.2), Vector3(0.3, 0, -9.2)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-10, 0, -15), Vector3(-18, 0, -15)])
    f.spawn_enemy(Levels.NINJA, [Vector3(9, 0, -15), Vector3(20, 0, -15)])
    var corridor_panel := f.add_panel(Vector3(-19, 1.2, 7.75), Vector3.FORWARD)
    var security_panel := f.add_panel(Vector3(21.5, 1.2, -4.0), Vector3.LEFT)
    f.add_camera(Vector3(21.5, 3.4, 6.0), Vector3(-1, 0, 0.1), corridor_panel)
    f.add_camera(Vector3(5.6, 3.4, -11.4), Vector3(-1, 0, 0.6), security_panel)
    f.intel(Vector3(-12, 1.0, -16.5), "service_slip", "SHIPMENT SLIP",
            "Twelve blades for the dojo, paid in chips from the casino on Kabuki Street.")
    f.intel(Vector3(14.0, 0.7, -17.6), "service_shrine", "SHRINE OFFERING",
            "A folded letter: 'For the old oyabun, who gave his fingers and lost his clan.'")


static func _laundry(f: ContractFloor) -> void:
    for z in [9.6, 11.0, 12.4, 13.8, 15.2, 16.6]:
        f.solid(Vector3(-21.3, 0, z), Vector3(1.0, 1.1, 1.0), Color("c8ccc8"))
        f.decor(Vector3(-20.78, 0.6, z), Vector3(0.02, 0.45, 0.45), Color("5a6a70"))
    for z in [11.0, 15.0]:
        f.solid(Vector3(-12, 0, z), Vector3(3.0, 0.9, 1.2), Color("6a5440"))
    f.solid(Vector3(-7.5, 0, 13.0), Vector3(0.8, 0.7, 1.0), Color("8a8f86"))
    for z in [10.0, 12.6, 15.6]:
        for x in [-17.5, -15.0]:
            f.decor(Vector3(x, 1.7, z), Vector3(2.2, 1.3, 0.03), Color("ece8dc"))
    f.add_sign("LAUNDRY", Vector3(-13, 2.9, 7.8), PI, 34, Color("efde99"))


static func _kitchen(f: ContractFloor) -> void:
    f.solid(Vector3(21.3, 0, 13.0), Vector3(1.2, 0.95, 8.0), Color("8a8f86"))
    for z in [10.0, 12.0, 14.0, 16.0]:
        f.decor(Vector3(21.3, 0.97, z), Vector3(0.7, 0.04, 0.7), Color("2a2a2a"))
    f.solid(Vector3(15.0, 0, 15.8), Vector3(5.0, 0.95, 1.2), Color("9a9f96"))
    for x in [10.0, 16.0]:
        f.solid(Vector3(x, 0, 11.0), Vector3(2.4, 0.75, 1.0), Color("6a5440"))
        f.solid(Vector3(x, 0, 10.0), Vector3(2.4, 0.45, 0.35), Color("4a3a2c"))
    f.drug_packs(Vector3(16.0, 0.75, 11.0), 2, 0.2)
    f.add_sign("KITCHEN", Vector3(13, 2.9, 7.8), PI, 34, Color("efde99"))


static func _boilers(f: ContractFloor) -> void:
    for at in [Vector3(-18, 0, -1), Vector3(-12, 0, -1), Vector3(-15, 0, -8.5)]:
        f.solid(at, Vector3(2.6, 3.2, 2.6), Color("6a4a3a"))
        f.decor(at + Vector3(0, 3.6, 0), Vector3(0.5, 0.9, 0.5), Color("5a5048"))
        f.decor(at + Vector3(1.32, 1.4, 0), Vector3(0.04, 0.3, 0.3), Color("ff8a3a"), true)
    for z in [-10.5, 2.5]:
        f.decor(Vector3(-14, 3.7, z), Vector3(15.0, 0.25, 0.25), Color("7a6a5a"))
    f.steam(Vector3(-14, 0, -4), Vector3(15.5, 4.0, 15.5))
    f.lamp(Vector3(-15, 2.0, -4), Color("ff9a5a"), 0.9, 9.0)
    f.add_sign("BOILERS", Vector3(-15, 2.9, 3.8), PI, 34, Color("ffb080"))


static func _lockers(f: ContractFloor) -> void:
    for x in [-3.2, 3.2]:
        f.solid(Vector3(x, 0, -4.5), Vector3(0.5, 2.0, 6.0), Color("4a5a52"))
    for x in [-1.2, 1.2]:
        f.solid(Vector3(x, 0, 1.5), Vector3(0.45, 0.45, 2.5), Color("6a5440"))
    # irezumi posters: dragon and koi panels on the walls (own colours, no copied art)
    for z in [-9.0, -3.0]:
        f.decor(Vector3(-5.82, 1.9, z), Vector3(0.02, 1.4, 0.9), Color("2a6a8a"), true)
        f.decor(Vector3(5.82, 1.9, z), Vector3(0.02, 1.4, 0.9), Color("a03a2a"), true)
    f.add_sign("CLAN LOCKERS", Vector3(0, 3.0, 3.8), PI, 30, Color("efde99"))
    f.add_sign("DOJO ↑", Vector3(0, 3.4, -11.8), PI, 34, Color("ff8a6a"))


static func _security_room(f: ContractFloor) -> void:
    f.desk(Vector3(12, 0, -3.0), PI)
    f.desk(Vector3(12, 0, -7.5), PI, "desk2_weathered")
    for z in [-9.0, -6.5, -4.0, -1.5]:
        f.decor(Vector3(21.85, 2.2, z), Vector3(0.05, 1.0, 1.9), Color("3fd0a0"), true)
    f.furniture("file_cabinet_largest", Vector3(7.0, 0, 2.5), PI * 0.5)
    f.hack(Vector3(18.5, 0, -9.5), -PI * 0.5, "SECURITY DOOR CONTROL", 12.0, func(): f.open_door("dojo"))
    f.add_sign("SECURITY", Vector3(15, 2.9, 3.8), PI, 34, Color("7fd8ff"))


static func _north(f: ContractFloor) -> void:
    for at in [Vector3(-19, 0, -16.5), Vector3(-16.5, 0, -16.5), Vector3(-12, 0, -16.5), Vector3(-9, 0, -14.0)]:
        f.solid(at, Vector3(1.6, 1.0, 1.6), Color("6a5440"))
    f.decor(Vector3(-21.8, 1.8, -15), Vector3(0.05, 0.08, 2.4), Color("8a8a8a"))
    f.add_sign("STORE", Vector3(-17, 2.9, -11.8), PI, 30, Color("efde99"))
    # small shrine: red posts, lintel and an offering table
    for x in [12.6, 15.4]:
        f.solid(Vector3(x, 0, -17.2), Vector3(0.25, 2.4, 0.25), Color("a8282a"))
    f.decor(Vector3(14.0, 2.5, -17.2), Vector3(3.6, 0.2, 0.35), Color("a8282a"))
    f.solid(Vector3(14.0, 0, -17.6), Vector3(1.4, 0.7, 0.6), Color("3a2a1e"))
    f.lamp(Vector3(14.0, 1.6, -16.5), Color("ffb060"), 0.8, 5.0)


## Floor 3 · DOJO (44 × 40 m). Genkan (south), tea room (west) and guard room (east); a night courtyard with
## a koi pond in the middle, a meditation room (west) and an armory (east) beside it; the great hall (north)
## with the shrine. Five ninjas kneel in the hall; walking in slams the shoji shut and wakes them; when three
## fall, Sensei Kage comes out of the shrine. The roof stairs (level exit) are in the hall.
static func build_dojo(f: ContractFloor, contract: YakuzaContract) -> void:
    var size := Vector2(44, 40)
    f.room(size, Color("4a3a2a"), DARK_WOOD, Color("121624"))
    Levels.arrival(f, size)
    f.floor_patch(Vector3(0, 0, -13), Vector2(44, 14), TATAMI)
    f.floor_patch(Vector3(0, 0, 3), Vector2(24, 18), Color("3a4234"))
    # south band: genkan | tea room / guard room
    f.wall_x(12.0, -22, 22, DARK_WOOD, [[-2, 2], [-20, -18], [18, 20]])
    f.wall_z(-8.0, 12.0, 20.0, SHOJI, [[14, 16]])
    f.wall_z(8.0, 12.0, 20.0, SHOJI, [[14, 16]])
    # courtyard sides (shoji) with doors into the meditation room and the armory
    f.wall_z(-12.0, -6.0, 12.0, SHOJI, [[2, 4]])
    f.wall_z(12.0, -6.0, 12.0, SHOJI, [[2, 4]])
    f.wall_x(4.0, -22, -12, SHOJI, [[-20, -18]])
    f.wall_x(4.0, 12, 22, SHOJI, [[18, 20]])
    # great hall wall with three entrances, each with a shoji shutter for the set piece
    f.wall_x(-6.0, -22, 22, DARK_WOOD, [[-3, 3], [-20, -18], [18, 20]])
    for gap in [Vector3(0, 0, -6), Vector3(-19, 0, -6), Vector3(19, 0, -6)]:
        f.shutter(gap, Vector3(6.0 if gap.x == 0 else 2.0, ContractFloor.CEILING_Y, 0.3))
    _genkan(f)
    _courtyard(f)
    _hall(f)
    # wings
    f.solid(Vector3(-15, 0, 16), Vector3(2.0, 0.35, 1.2), Color("5a4632"))  # tea table
    f.solid(Vector3(15, 0, 17.5), Vector3(3.0, 0.9, 0.8), Color("5a4632"))  # guard room bench table
    for z in [-4.5, -2.0, 0.5]:
        f.solid(Vector3(21.3, 0, z), Vector3(0.6, 2.0, 1.8), Color("3a2a1e"))  # armory racks
        f.decor(Vector3(20.95, 1.4, z), Vector3(0.04, 0.06, 1.6), Color("c8c8c8"))
    f.solid(Vector3(-17, 0, -3.5), Vector3(1.0, 0.1, 1.0), Color("6a2a2a"))  # meditation cushion
    for spot in [Vector3(-15, 0, 16), Vector3(15, 0, 16), Vector3(0, 0, 16), Vector3(-17, 0, -1), Vector3(17, 0, -1)]:
        f.fluorescent(spot, Color("ffd8a8"), 0.8, 7.0)
    for text in [["TEA ROOM", Vector3(-15, 2.9, 11.8), PI], ["GUARD ROOM", Vector3(15, 2.9, 11.8), PI],
            ["MEDITATION", Vector3(-17, 2.9, 3.8), PI], ["ARMORY", Vector3(17, 2.9, 3.8), PI],
            ["DOJO", Vector3(0, 3.3, -5.8), PI]]:
        f.add_sign(text[0], text[1], text[2], 32, Color("ffcf6a"))
    # guards outside the hall
    f.spawn_enemy(Levels.NINJA, [Vector3(-4, 0, 13.5), Vector3(4, 0, 13.5)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(12, 0, 16), Vector3(19, 0, 16)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-19, 0, 16), Vector3(-11, 0, 14)])
    f.spawn_enemy(Levels.NINJA, [Vector3(-8, 0, 9), Vector3(8, 0, 9), Vector3(8, 0, -3), Vector3(-8, 0, -3)])
    f.spawn_enemy(Levels.RANGED, [Vector3(10, 0, -4), Vector3(10, 0, 10)])
    f.spawn_enemy(Levels.NINJA, [Vector3(-17, 0, -1.5), Vector3(-17.2, 0, -1.5)])
    f.spawn_enemy(Levels.TANK, [Vector3(14, 0, -3), Vector3(18, 0, 1.5)])
    var panel := f.add_panel(Vector3(7.7, 1.2, 18.0), Vector3.LEFT)
    f.add_camera(Vector3(-7.6, 3.4, 12.4), Vector3(1, 0, -0.4), panel)
    # the five shadows of the hall, kneeling towards the shrine
    var five: Array[Enemy] = []
    for at in [Vector3(-6, 0, -11.5), Vector3(-3, 0, -13.5), Vector3(0, 0, -11.5), Vector3(3, 0, -13.5), Vector3(6, 0, -11.5)]:
        five.append(f.spawn_enemy(Levels.NINJA, [at, at + Vector3(0, 0, -0.25)]))
    var state := {"kage": null, "fallen": 0}
    var spawn_kage := func():
        if state.kage != null:
            return
        var kage: Enemy = f.wave([[Levels.KAGE, [Vector3(0, 0, -18.0), Vector3(0, 0, -15.0)]]], Levels.player_position(contract, f))[0]
        state.kage = kage
        contract.notice.emit("SENSEI KAGE: 'You walk loudly for a shadow.'")
        Levels.on_target_down(contract, kage, "His phone rings: 'The books are ready. — Saito, Kabuki Street casino.'")
        kage.defeated.connect(func(_k: Enemy): f.set_shutters(false), CONNECT_ONE_SHOT)
    for ninja in five:
        ninja.defeated.connect(func(_n: Enemy):
            state.fallen += 1
            if state.fallen >= 3:
                spawn_kage.call(), CONNECT_ONE_SHOT)
    f.trigger(Vector3(0, 0, -13.5), Vector3(40, 4, 10), func():
        f.set_shutters(true)
        contract.notice.emit("THE SHOJI SLAM SHUT · the five shadows rise")
        var at := Levels.player_position(contract, f)
        for ninja in five:
            if is_instance_valid(ninja) and not ninja.is_dead():
                ninja.brain.set_general_alarm(at)
        if state.fallen >= 3:
            spawn_kage.call())
    f.add_level_exit(Vector3(-19, 0, -19.6), Vector3(2.4, 2.6, 0.4), "ROOF STAIRS")
    f.intel(Vector3(-15, 0.35, 16), "dojo_scroll", "TEA ROOM SCROLL",
            "Kage trained Kuroda's shadows himself. Five of them never leave the great hall.")
    f.intel(Vector3(21.0, 2.05, -2.0), "dojo_armory", "ARMORY LIST",
            "Casino enforcers borrow our blades on collection nights. Saito pays in ivory chips.")


static func _genkan(f: ContractFloor) -> void:
    for x in [-6.0, 6.0]:
        f.solid(Vector3(x, 0, 16.5), Vector3(0.5, 1.6, 3.0), DARK_WOOD)
    f.floor_patch(Vector3(0, 0, 17), Vector2(16, 6), Color("5a5048"))
    for x in [-1.2, 1.2]:
        f.decor(Vector3(x, 3.4, 12.2), Vector3(2.0, 1.2, 0.04), Color("1f2a44"))  # noren
    f.lamp(Vector3(0, 3.2, 15), Color("ffcf9a"), 0.9, 8.0)


static func _courtyard(f: ContractFloor) -> void:
    Bathhouse.pool(f, Vector3(0, 0, 3.5), Vector2(8.0, 4.0), Bathhouse.WATER, "KoiPond")
    for at in [Vector3(-6.5, 0, 9), Vector3(6.5, 0, 9), Vector3(-6.5, 0, -3.5), Vector3(6.5, 0, -3.5)]:
        f.solid(at, Vector3(0.6, 1.4, 0.6), Color("7a7a72"))
        f.decor(at + Vector3(0, 1.2, 0), Vector3(0.45, 0.3, 0.45), Color("ffd890"), true)
    f.solid(Vector3(-4.5, 0, -1.5), Vector3(1.6, 0.8, 1.2), Color("5e605a"))
    f.solid(Vector3(5.0, 0, 0.0), Vector3(1.2, 1.0, 1.4), Color("5e605a"))
    f.solid(Vector3(-9.0, 0, 6.0), Vector3(0.4, 2.2, 0.4), Color("4a3424"))
    f.decor(Vector3(-9.0, 2.6, 6.0), Vector3(2.0, 1.0, 2.0), Color("2a4a2a"))
    for at in [Vector3(-6, 3.6, 3), Vector3(6, 3.6, 3)]:
        f.lamp(at, Color("8aa8ff"), 0.7, 11.0)


static func _hall(f: ContractFloor) -> void:
    f.solid(Vector3(0, 0, -17.8), Vector3(7.0, 0.3, 3.0), Color("5a4632"))  # dais
    f.decor(Vector3(0, 2.6, -19.9), Vector3(5.0, 1.6, 0.1), Color("a8282a"), true)  # shrine (kamidana)
    f.decor(Vector3(0, 3.6, -19.85), Vector3(6.0, 0.25, 0.2), Color("2a1a12"))
    for x in [-8.0, 8.0]:
        for z in [-9.5, -16.0]:
            f.solid(Vector3(x, 0, z), Vector3(0.6, ContractFloor.CEILING_Y, 0.6), DARK_WOOD)
    for x in [-15.0, -12.0, 12.0, 15.0]:
        f.solid(Vector3(x, 0, -14.0), Vector3(0.4, 1.7, 0.4), Color("8a7a5a"))  # training dummies
    for x in [-21.8, 21.8]:
        f.decor(Vector3(x, 2.0, -13.0), Vector3(0.05, 0.08, 6.0), Color("c8c8c8"))  # weapon racks
    for spot in [Vector3(-10, 3.6, -13), Vector3(10, 3.6, -13), Vector3(0, 3.6, -10), Vector3(0, 3.6, -17)]:
        f.lamp(spot, Color("ffb070"), 1.1, 12.0)
