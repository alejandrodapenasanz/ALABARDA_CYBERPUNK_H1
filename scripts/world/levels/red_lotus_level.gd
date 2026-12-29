class_name RedLotusLevel
extends RefCounted
## D-107 · Level 3 · RED LOTUS (middle finger: Madame Ren). The public area again, now with a twist: the
## club watches everything. Dark booths hide the player (vision reduced like the steam), the backstage is
## full of hidden cameras feeding Ren's archive, and the level ends in an AMBUSH: the lights die, the music
## stops and her bodyguards close in (CONTRACT_LEVEL_DESIGN §L3). Dancers and customers are civilians:
## decoration, never targets. Nothing explicit (D-101 tone).
##   floor 7 · club floor: foyer, coat check, restrooms, stage with catwalk, dance floor, bar, dark booths;
##             the backstage door needs the pass from the manager's office (behind the bar's back door)
##   floor 8 · backstage: dressing rooms (Ren's has the penthouse code), costume storage, monitor room (hack
##             turns the hidden cameras off), VIP rooms with cameras, props room; the penthouse door needs
##             her code OR the lock hack
##   floor 9 · archive: lounge, terrace, tape shelves; walking into the archive kills the lights and sends
##             six bodyguards; when they fall the panic room lock fails and Ren fights

const WALL := Color("1e1424")
const FLOOR := Color("241a2a")
const PINK := Color("ff3aa0")
const PURPLE := Color("9a4aff")
const LACQUER := Color("7a1424")


## Floor 7 · CLUB FLOOR (48 × 40 m).
static func build_club_floor(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(48, 40)
    f.room(size, FLOOR, WALL, Color("0e0a12"))
    Levels.arrival(f, size)
    f.public_zone(Vector3(0, 0, 5), Vector3(48, 4, 30))
    # foyer | club floor; coat check (west) and restrooms (east)
    f.wall_x(12.0, -24, 24, WALL, [[-3, 3]])
    f.wall_z(-6.0, 12.0, 20.0, WALL, [[14, 16]])
    f.wall_z(6.0, 12.0, 20.0, WALL, [[14, 16]])
    # restricted band: bar back door (open, guarded) and the backstage door (pass)
    f.wall_x(-10.0, -24, 24, WALL, [[-12, -10], [12, 14]])
    f.locked_door("backstage", Vector3(13, 0, -10.0), Vector3(2.0, 3.0, 0.3), "backstage_pass", "BACKSTAGE")
    f.wall_z(-14.0, -20.0, -10.0, WALL, [[-13, -11]])
    f.wall_z(-6.0, -20.0, -10.0, WALL)
    Levels.elevator_up(f, size, 10.0)
    # stage (raised) with the catwalk into the dance floor; performers are civilians
    f.solid(Vector3(0, 0, -7.0), Vector3(14.0, 0.6, 6.0), Color("2a1a22"))
    f.solid(Vector3(0, 0, 0.0), Vector3(2.0, 0.6, 8.0), Color("2a1a22"))
    f.decor(Vector3(0, 0.61, -7.0), Vector3(13.6, 0.02, 5.6), LACQUER)
    f.decor(Vector3(0, 3.0, -9.9), Vector3(14.0, 3.0, 0.08), Color("4a0a1a"), true)  # curtain
    for x in [-3.0, 3.0]:
        f.figure(Vector3(x, 0.6, -6.5), PI, Color("c81e3a"))
    f.floor_patch(Vector3(0, 0, 3.0), Vector2(16, 10), Color("3a1a4a"))
    for x in [-6.0, -2.0, 2.0, 6.0]:
        for z in [0.0, 4.0, 7.0]:
            f.decor(Vector3(x, 0.02, z), Vector3(1.8, 0.01, 1.8), PINK if int(x + z) % 2 == 0 else PURPLE, true)
    for at in [Vector3(-5, 0, 2), Vector3(4, 0, 5.5), Vector3(-3, 0, 7.5), Vector3(5.5, 0, 0.5), Vector3(-6.5, 0, 6)]:
        f.figure(at, randf_range(-PI, PI), Color("2a2a3a"))
    # bar (west), DJ booth, pillars with neon
    f.solid(Vector3(-17, 0, 1.0), Vector3(0.8, 1.1, 12.0), Color("1a1018"))
    f.decor(Vector3(-17, 1.12, 1.0), Vector3(0.95, 0.05, 12.1), PINK, true)
    f.solid(Vector3(-23.4, 0, 1.0), Vector3(0.6, 2.2, 12.0), Color("140c12"))
    f.figure(Vector3(-20, 0, 1.0), PI * 0.5, Color("e0e0e0"))
    for z in [-2.0, 2.5, 5.0]:
        f.figure(Vector3(-15.8, 0, z), -PI * 0.5, Color("3a1a2a"))
    f.solid(Vector3(-12, 0, -5.5), Vector3(3.0, 1.2, 1.5), Color("1a1a22"))
    f.decor(Vector3(-12, 1.25, -5.5), Vector3(2.6, 0.06, 1.0), Color("3affd0"), true)
    for at in [Vector3(-10, 0, -2), Vector3(10, 0, -2), Vector3(-10, 0, 7), Vector3(10, 0, 7)]:
        f.solid(at, Vector3(0.8, ContractFloor.CEILING_Y, 0.8), Color("1a1018"))
        f.decor(at + Vector3(0, 1.8, 0.41), Vector3(0.5, 2.6, 0.02), PURPLE, true)
    # dark booths (east): the dimness shortens the guards' sight like the steam
    for z in [-6.0, -1.0, 4.0, 9.0]:
        f.solid(Vector3(20, 0, z), Vector3(8.0, 1.4, 0.3), Color("2a1018"))
    for z in [-3.5, 1.5, 6.5]:
        f.solid(Vector3(22.8, 0, z), Vector3(1.6, 0.5, 3.6), LACQUER)
        f.figure(Vector3(22.6, 0, z + 0.8), -PI * 0.5, Color("2a2a2a"), true)
    f.steam(Vector3(20, 0, 1.5), Vector3(8, 4, 18), 0.55, false)
    # foyer, coat check, restrooms
    f.add_sign("PUBLIC AREA\nKEEP YOUR WEAPON HOLSTERED", Vector3(0, 2.8, 12.2), 0.0, 28, Color("ffcf6a"))
    f.add_sign("RED LOTUS", Vector3(0, 3.75, 12.2), 0.0, 56, PINK)
    f.solid(Vector3(-15, 0, 13.0), Vector3(8.0, 1.1, 0.6), Color("1a1018"))
    f.figure(Vector3(-15, 0, 14.2), PI, Color("1a1a1a"))
    for x in [10.0, 13.0, 16.0, 19.0, 22.0]:
        f.solid(Vector3(x, 0, 18.4), Vector3(0.1, 2.0, 3.0), Color("6a5a6a"))
    # manager's office (pass + intel) and the storeroom behind the bar's back door
    f.desk(Vector3(-19, 0, -16.0), 0.0)
    f.key_pickup(Vector3(-19.6, 0.76, -16.2), "backstage_pass")
    f.furniture("couch_red", Vector3(-23.0, 0, -12.5), PI * 0.5)
    for at in [Vector3(-11, 0, -18.5), Vector3(-8, 0, -18.5), Vector3(-8, 0, -14.5)]:
        f.solid(at, Vector3(1.6, 1.4, 1.6), Color("3a2a2a"))
    # backstage: wings behind the stage, a corridor to Ren's private elevator
    for at in [Vector3(-3, 0, -15), Vector3(3, 0, -17)]:
        f.solid(at, Vector3(1.0, 2.2, 3.0), Color("2a1a2a"))
    for spot in [Vector3(-15, 3.4, 16), Vector3(16, 3.4, 16), Vector3(-17, 3.4, 1), Vector3(20, 3.4, 1)]:
        f.lamp(spot, PINK, 0.9, 9.0)
    for spot in [Vector3(0, 3.6, -6), Vector3(0, 3.6, 3), Vector3(-8, 3.6, -4), Vector3(8, 3.6, 8)]:
        f.lamp(spot, PURPLE, 1.0, 10.0)
    for spot in [Vector3(-19, 0, -15), Vector3(-10, 0, -15), Vector3(8, 0, -15), Vector3(18, 0, -15)]:
        f.fluorescent(spot, Color("e8d8e0"), 0.8)
    for text in [["BAR", Vector3(-17, 3.3, 1.0), PI * 0.5], ["VIP BOOTHS", Vector3(20, 3.2, -9.8), 0.0],
            ["COAT CHECK", Vector3(-5.8, 3.0, 15), PI * 0.5], ["RESTROOMS", Vector3(5.8, 3.0, 15), -PI * 0.5],
            ["STAFF", Vector3(-11, 3.0, -9.8), 0.0], ["BACKSTAGE", Vector3(13, 3.3, -9.8), 0.0]]:
        f.add_sign(text[0], text[1], text[2], 30, PINK)
    # guards
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-2.5, 0, 13.2), Vector3(-2.7, 0, 13.2)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(2.5, 0, 13.2), Vector3(2.7, 0, 13.2)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-8, 0, 9.5), Vector3(8, 0, 9.5), Vector3(8, 0, -3.5), Vector3(-8, 0, -3.5)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(14, 0, -8), Vector3(14, 0, 10)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-11, 0, -8.6), Vector3(-11.2, 0, -8.6)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-22, 0, -17), Vector3(-16, 0, -12)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-12, 0, -16), Vector3(-9.5, 0, -12)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-1, 0, -12.5), Vector3(18, 0, -12.5)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(20, 0, -12), Vector3(22, 0, -18)])
    var staff_panel := f.add_panel(Vector3(-23.6, 1.2, -18.0), Vector3.RIGHT)
    var back_panel := f.add_panel(Vector3(23.6, 1.2, -14.0), Vector3.LEFT)
    f.add_camera(Vector3(23.5, 3.4, 11.5), Vector3(-1, 0, -1), staff_panel)
    f.add_camera(Vector3(-5.6, 3.4, -11.0), Vector3(1, 0, -0.6), back_panel)
    f.intel(Vector3(-15, 1.1, 13.0), "lotus_coats", "VIP GUEST LIST",
            "Inspector Mori, Judge Hayashi, Dr. Sato of Central Hospital. Booth 3, every Friday.")
    f.intel(Vector3(-8, 1.4, -18.5), "lotus_crate", "DELIVERY NOTE",
            "Blank tapes, two hundred a week. 'Madame says the cameras never sleep.'")


## Floor 8 · BACKSTAGE · EYES EVERYWHERE (44 × 36 m).
static func build_backstage(f: ContractFloor, _contract: YakuzaContract) -> void:
    var size := Vector2(44, 36)
    f.room(size, Color("2a2028"), Color("3a2a34"), Color("140e12"))
    Levels.arrival(f, size)
    var wall := Color("3a2a34")
    # south band: dressing rooms (west, two), arrival, costume storage (east)
    f.wall_x(12.0, -22, -5, wall, [[-14, -12]])
    f.wall_z(-5.0, 6.0, 18.0, wall, [[8, 10], [14, 16]])
    f.wall_z(5.0, 6.0, 18.0, wall, [[8, 10]])
    f.wall_x(6.0, -22, 22, wall, [[-12, -10], [-2, 2], [14, 16]])
    # middle band: props room | monitor room | VIP lounge with three private rooms
    f.wall_x(2.0, -22, 22, wall, [[-16, -14], [-2, 2], [10, 12]])
    f.wall_z(-6.0, -12.0, 2.0, wall, [[-4, -2]])
    f.wall_z(6.0, -12.0, 2.0, wall, [[-9, -7]])
    f.wall_z(16.0, -12.0, 2.0, wall, [[-11, -9], [-6.5, -4.5], [-2, 0]])
    f.wall_x(-7.5, 16, 22, wall)
    f.wall_x(-3.0, 16, 22, wall)
    # north: Ren's private elevator behind the penthouse door
    f.wall_x(-12.0, -22, 22, wall, [[-2, 2]])
    f.wall_z(-5.0, -18.0, -12.0, wall)
    f.wall_z(5.0, -18.0, -12.0, wall)
    f.solid(Vector3(-13.5, 0, -15), Vector3(17.0, ContractFloor.CEILING_Y, 6.0), Color("241c22"))
    f.solid(Vector3(13.5, 0, -15), Vector3(17.0, ContractFloor.CEILING_Y, 6.0), Color("241c22"))
    f.locked_door("penthouse", Vector3(0, 0, -12.0), Vector3(4.0, 3.0, 0.3), "ren_code", "PENTHOUSE")
    Levels.elevator_up(f, size)
    # dressing rooms: mirrors with bulbs, costume racks; Ren's room keeps the penthouse code
    for z in [16.5, 9.0]:
        f.solid(Vector3(-21.4, 0, z), Vector3(1.0, 0.8, 4.0), Color("d8c8c0"))
        f.decor(Vector3(-21.95, 1.6, z), Vector3(0.04, 0.9, 3.6), Color("e8f0f8"), true)
        f.solid(Vector3(-12, 0, z - 1.0), Vector3(4.0, 1.6, 0.5), Color("5a2a3a"))
    f.key_pickup(Vector3(-21.4, 0.8, 17.6), "ren_code")
    f.add_sign("MADAME REN", Vector3(-13, 3.0, 11.8), PI, 28, Color("ffcf6a"))
    for at in [Vector3(9, 0, 14), Vector3(13, 0, 10), Vector3(17, 0, 14), Vector3(20, 0, 9)]:
        f.solid(at, Vector3(2.4, 1.7, 0.6), Color("4a2a4a"))
    f.add_sign("COSTUMES", Vector3(13.5, 3.0, 5.8), PI, 28, Color("efde99"))
    # monitor room: walls of screens, the hidden cameras' hack, the penthouse lock hack
    for x in [-5.85, 5.85]:
        f.decor(Vector3(x, 2.2, -5.0), Vector3(0.05, 1.6, 10.0), Color("ff6ab0"), true)
    f.desk(Vector3(0, 0, -4.0), PI)
    f.hack(Vector3(-3.5, 0, 0.5), PI, "MONITOR ROOM", 12.0, func(): f.disable_cameras())
    f.hack(Vector3(3.5, 0, -10.6), PI, "PENTHOUSE LOCK", 18.0, func(): f.open_door("penthouse"))
    f.add_sign("MONITORS", Vector3(0, 3.0, 2.2), 0.0, 28, PINK)
    # VIP lounge and private rooms (each with a hidden camera on the sofa)
    f.furniture("couch_large_red", Vector3(11, 0, -11.4), 0.0)
    for z in [-10.0, -5.3, -1.0]:
        f.solid(Vector3(20.6, 0, z), Vector3(2.4, 0.5, 2.0), LACQUER)
    f.add_sign("VIP ROOMS", Vector3(11, 3.0, 2.2), 0.0, 28, PINK)
    # props room: crates, flats and racks (cover)
    for at in [Vector3(-19, 0, -9), Vector3(-15, 0, -5), Vector3(-10, 0, -9), Vector3(-19, 0, -1), Vector3(-11, 0, -2)]:
        f.solid(at, Vector3(2.0, 1.8, 1.2), Color("4a3a2a"))
    f.add_sign("PROPS", Vector3(-15, 3.0, 2.2), 0.0, 28, Color("efde99"))
    for spot in [Vector3(-13, 0, 15), Vector3(-13, 0, 9), Vector3(0, 0, 12), Vector3(13, 0, 12), Vector3(-12, 0, 4),
            Vector3(12, 0, 4), Vector3(-14, 0, -5), Vector3(0, 0, -5), Vector3(11, 0, -5), Vector3(0, 0, -15)]:
        f.fluorescent(spot, Color("f0d8e8"), 0.85)
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-19, 0, 14.5), Vector3(-8, 0, 14.5)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-19, 0, 8), Vector3(-8, 0, 7.5)])
    f.spawn_enemy(Levels.RANGED, [Vector3(8, 0, 11), Vector3(20, 0, 16)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-20, 0, 4), Vector3(20, 0, 4)])
    f.spawn_enemy(Levels.RANGED, [Vector3(-4, 0, -8.5), Vector3(4, 0, -8.5)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(8, 0, -9.5), Vector3(14, 0, 0)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(12, 0, -9.2), Vector3(12.2, 0, -9.2)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(-20, 0, -11), Vector3(-13, 0, 0)])
    f.spawn_enemy(Levels.BOUNCER, [Vector3(-8, 0, -11), Vector3(-17, 0, -3.5)])
    f.spawn_enemy(Levels.TANK, [Vector3(0, 0, -14), Vector3(0.3, 0, -14)])
    var corridor_panel := f.add_panel(Vector3(-21.6, 1.2, 3.0), Vector3.RIGHT)
    var lounge_panel := f.add_panel(Vector3(9.0, 1.2, -11.75), Vector3.BACK)
    f.add_camera(Vector3(21.6, 3.4, 4.0), Vector3(-1, 0, 0), corridor_panel)
    f.add_camera(Vector3(-21.6, 3.4, 5.6), Vector3(1, 0, 0.2), corridor_panel)
    for z in [-11.5, -6.8, -2.6]:
        f.add_camera(Vector3(21.6, 3.4, z), Vector3(-1, 0, 0.3), lounge_panel)
    f.intel(Vector3(-19, 1.8, -9), "lotus_index", "TAPE INDEX",
            "Shelf C: the judges. Shelf H: Central Hospital, wing 4. Copies upstairs, originals in the panic room.")
    f.intel(Vector3(20.6, 0.5, -5.3), "lotus_card", "CLIENT CARD",
            "Dr. Sato, director, Central Hospital. 'Wing 4 is closed for works. Do not ask.'")


## Floor 9 · ARCHIVE · AMBUSH (40 × 36 m).
static func build_archive(f: ContractFloor, contract: YakuzaContract) -> void:
    var size := Vector2(40, 36)
    var wall := Color("2a1a22")
    f.room(size, Color("2a2026"), wall, Color("120c10"))
    Levels.arrival(f, size)
    # foyer | lounge (west) and terrace (east)
    f.wall_z(-5.0, 8.0, 18.0, wall, [[10, 12]])
    f.wall_z(5.0, 8.0, 18.0, wall, [[10, 12]])
    f.wall_x(8.0, -20, 20, wall, [[-16, -14], [-2, 2], [14, 16]])
    # archive hall | Ren's office band, with the panic room in the middle
    f.wall_x(-10.0, -20, 20, wall, [[-12, -8], [8, 12]])
    f.wall_z(-4.0, -18.0, -14.0, wall)
    f.wall_z(4.0, -18.0, -14.0, wall)
    f.wall_x(-14.0, -4, 4, wall, [[-1.5, 1.5]])
    f.locked_door("panic", Vector3(0, 0, -14.0), Vector3(3.0, 3.0, 0.3), "", "PANIC ROOM")
    # tape shelves (tall cover) and reading desks on the central aisle
    for x in [-15.0, -11.0, -7.0, 7.0, 11.0, 15.0]:
        f.solid(Vector3(x, 0, -1.0), Vector3(1.0, 2.6, 10.0), Color("1a1418"))
        for y in [0.6, 1.2, 1.8, 2.4]:
            f.decor(Vector3(x + 0.51, y, -1.0), Vector3(0.02, 0.18, 9.6), Color("2a2a3a"))
            f.decor(Vector3(x - 0.51, y, -1.0), Vector3(0.02, 0.18, 9.6), Color("3a2a2a"))
    for z in [2.5, -4.5]:
        f.solid(Vector3(0, 0, z), Vector3(3.0, 0.8, 1.2), Color("3a2418"))
    # lounge and terrace (flanks), Ren's office desk
    f.furniture("couch_red", Vector3(-17, 0, 16.6), PI)
    f.furniture("couch_red", Vector3(-11, 0, 9.4), 0.0)
    for at in [Vector3(9, 0, 15), Vector3(16, 0, 11), Vector3(12, 0, 17)]:
        f.solid(at, Vector3(1.2, 0.9, 1.2), Color("3a4a2a"))
        f.decor(at + Vector3(0, 1.3, 0), Vector3(1.0, 0.8, 1.0), Color("2a5a2a"))
    f.desk(Vector3(-12, 0, -15.5), 0.0, "desk2_weathered")
    f.furniture("book_case_with_back", Vector3(14, 0, -17.6))
    f.solid(Vector3(0, 0, -17.0), Vector3(2.0, 1.0, 1.0), Color("4a3a3a"))  # the originals, in the panic room
    f.add_level_exit(Vector3(19.6, 0, -16.0), Vector3(0.4, 2.6, 2.4), "FIRE ESCAPE")
    for spot in [Vector3(-12, 0, 13), Vector3(0, 0, 13), Vector3(12, 0, 13), Vector3(-9, 0, 2), Vector3(9, 0, 2),
            Vector3(0, 0, -3), Vector3(-9, 0, -6), Vector3(9, 0, -6), Vector3(-14, 0, -14), Vector3(14, 0, -14)]:
        f.fluorescent(spot, Color("ffe0d0"), 0.9)
    for spot in [Vector3(-12, 3.4, 13), Vector3(12, 3.4, 13)]:
        f.lamp(spot, PINK, 0.8, 8.0)
    for text in [["ARCHIVE", Vector3(0, 3.4, 8.2), 0.0], ["LOUNGE", Vector3(-12, 2.9, 7.8), PI],
            ["TERRACE", Vector3(12, 2.9, 7.8), PI], ["PANIC ROOM", Vector3(0, 3.4, -13.8), 0.0]]:
        f.add_sign(text[0], text[1], text[2], 32, PINK)
    f.spawn_enemy(Levels.RANGED, [Vector3(-18, 0, 13), Vector3(-8, 0, 13)])
    f.spawn_enemy(Levels.SQUISHY, [Vector3(8, 0, 13), Vector3(18, 0, 13.5)])
    f.spawn_enemy(Levels.BODYGUARD, [Vector3(-16, 0, -12.5), Vector3(16, 0, -12.5)])
    var ren := f.spawn_enemy(Levels.REN, [Vector3(0, 0, -16.0), Vector3(0.3, 0, -16.0)])
    Levels.on_target_down(contract, ren, "The originals: Dr. Sato, director of Central Hospital, and a wing 'closed for works'.")
    var panel := f.add_panel(Vector3(-4.7, 1.2, 15.0), Vector3.RIGHT)
    f.add_camera(Vector3(4.6, 3.4, 8.6), Vector3(-1, 0, -1), panel)
    f.trigger(Vector3(0, 0, -2.0), Vector3(36, 4, 10), func():
        f.set_blackout(true, [Vector3(-10, 3.6, -2), Vector3(10, 3.6, -2), Vector3(0, 3.6, 12), Vector3(0, 3.6, -12)])
        contract.notice.emit("BLACKOUT · the music dies · REN: 'You took the bait, darling.'")
        var at := Levels.player_position(contract, f)
        var ambush := f.wave([[Levels.BODYGUARD, [Vector3(-16, 0, -14.0)]], [Levels.BODYGUARD, [Vector3(16, 0, -14.0)]],
                [Levels.BODYGUARD, [Vector3(-10, 0, -16.5)]], [Levels.BODYGUARD, [Vector3(10, 0, -16.5)]],
                [Levels.BODYGUARD, [Vector3(-16, 0, 12.0)]], [Levels.BODYGUARD, [Vector3(16, 0, 15.0)]]], at)
        Levels.when_cleared(ambush, func():
            f.open_door("panic")
            contract.notice.emit("The panic room lock fails in the blackout · MADAME REN comes out shooting")
            if is_instance_valid(ren) and not ren.is_dead():
                ren.brain.set_general_alarm(Levels.player_position(contract, f))))
    f.intel(Vector3(-11, 0.5, 9.4), "lotus_diary", "REN'S DIARY",
            "'Kuroda thinks the tapes protect him. They protect me. Ishida is the one I fear.'")
    f.intel(Vector3(-12.4, 0.76, -15.5), "lotus_plans", "WING 4 PLANS",
            "Central Hospital, wing 4: pods, an operating theatre, power for forty units.")
