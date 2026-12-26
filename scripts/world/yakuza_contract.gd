class_name YakuzaContract
extends Node3D
## B6 · H19 · The Yakuza contract inside the F5 game, reached from the safehouse computer (CONTRATOS).
## It is built only while a contract session is active (Main.contract_session), in the same scene as the
## arena and safehouse (no parallel runtime), far east of them. D-090 · contract v2 (D-087): the
## bathhouse comes first, then the tower (ContractRun has a constant per floor role):
##   floor 1 · BATHHOUSE (infiltration) reception, changing rooms, steam baths (Bathhouse)
##   floor 2 · OFFICES (infiltration)   corporate offices, reception, open office, elevator lobby
##   floor 3 · SERVERS (combat)         server rows, six guards, little room to hide
##   floor 4 · ANTEROOM (boss)          two guards, then the boss arena (the boss itself is H20)
## Each floor is a closed ContractFloor with its own SecurityNetwork. Elevators go only up (P-013,
## D-055); riding one sets energy to 150 and never touches HP (D-024/D-027, SB-27). Floors not reached
## yet are hidden and frozen. A death reloads the scene: the contract restarts on floor 1 (D-011) with a
## new ContractRun, clean security and the same persistent progress.
## D-003 · A general alarm cannot be undone in the attempt: floors reached after one start under it
## (their guards know the arrival elevator), even though each floor has its own security network. The
## exception is the change of building (D-087 §6): the tower starts calm after a bathhouse alarm, while
## the no_general_alarm objective is already lost for the whole contract.

signal floor_changed(floor_index: int, floor_title: String)
signal elevator_refused(floor_index: int)
signal objective_failed(objective_id: String)
signal boss_fight_started
## H20 · Boss defeated on an active run: the contract is WON (exactly once per attempt).
signal won(run: ContractRun)

const CONFIG_PATH := "res://resources/progress/contract_yakuza.tres"
const FLOOR_ORIGINS: Array[Vector3] = [Vector3(140, 0, 120), Vector3(140, 0, 0), Vector3(220, 0, 0),
        Vector3(300, 0, 0)]
const FLOOR_TITLES: Array[String] = ["BATHHOUSE · INFILTRATION", "OFFICES · INFILTRATION", "SERVERS · COMBAT",
        "ANTEROOM · YAKUZA BOSS"]
## Short names of the secondary objectives (HUD); the economy data (H21) carries the full texts.
const OBJECTIVE_NAMES := {
    ContractRun.GHOST_FLOOR_1: "GHOST IN THE BATHHOUSE",
    ContractRun.NO_GENERAL_ALARM: "NO GENERAL ALARM",
    ContractRun.FLOOR_2_CLEARED: "FLOOR CLEARED",
    ContractRun.BOSS_NO_HEAL: "BOSS WITHOUT HEALING",
}
## Boss floor: the player crossing into the arena (local z below this) starts the boss fight.
const ARENA_ENTRY_Z := 5.0

var run: ContractRun
## Attempt effects (difficulty + installed firmware), RefCounted for the same reason as InfiltrationSector.
var effects: RefCounted
var player: PlayerController
var floors: Array[ContractFloor] = []
## H20 · Boss of the floor-3 arena.
var boss: YakuzaBoss
## H21 · Economy of this contract (base pay, objectives and bonuses).
var config: ContractConfig


func _ready() -> void:
    name = "YakuzaContract"
    if config == null:
        config = load(CONFIG_PATH)
    if run == null:
        run = ContractRun.start(SaveData.DEFAULT_DIFFICULTY)
    for i in range(FLOOR_ORIGINS.size()):
        var floor_node := ContractFloor.new()
        floor_node.setup(i + 1, FLOOR_TITLES[i], FLOOR_ORIGINS[i], effects)
        add_child(floor_node)
        floors.append(floor_node)
        floor_node.elevator_requested.connect(_on_elevator_requested)
    Bathhouse.build_floor_1(floors[0])
    _build_offices(floors[1])
    _build_servers(floors[2])
    _build_anteroom(floors[3])
    _spawn_boss(floors[ContractRun.BOSS_FLOOR - 1])
    for floor_node in floors:
        floor_node.network.general_alarm_raised.connect(_on_general_alarm)
        floor_node.network.alarm_ghosted.connect(_on_alarm_ghosted.bind(floor_node))
    var ghost := floors[ContractRun.GHOST_FLOOR - 1]
    for enemy in ghost.enemies:
        enemy.state_changed.connect(func(_from: int, to: int):
            if to == EnemyBrain.State.COMBAT:
                _detected_on(ContractRun.GHOST_FLOOR))
    for camera in ghost.cameras:
        camera.spotted.connect(func(_camera: SecurityCamera, _at: Vector3): _detected_on(ContractRun.GHOST_FLOOR))
    _activate(run.floor)


## Puts the player at the arrival elevator of the current floor.
func place_player(target: PlayerController = player) -> void:
    if target == null:
        return
    var floor_node := current_floor()
    target.global_position = floor_node.spawn_position()
    target.velocity = Vector3.ZERO
    target.rotation = Vector3(0, floor_node.spawn_yaw, 0)


func current_floor() -> ContractFloor:
    return floors[clampi(run.floor - 1, 0, floors.size() - 1)]


func current_network() -> SecurityNetwork:
    return current_floor().network


func floor_node(floor_index: int) -> ContractFloor:
    return floors[floor_index - 1] if floor_index >= 1 and floor_index <= floors.size() else null


## Elevator of `from_floor` (F on its panel): next floor up only, energy 150, HP untouched.
func use_elevator(from_floor: int) -> bool:
    if from_floor != run.floor or not run.is_active() or player == null or player.is_dead():
        elevator_refused.emit(from_floor)
        return false
    var to_floor := run.next_floor()
    var combat := ContractRun.COMBAT_FLOOR
    var alive := floors[combat - 1].alive_enemies() if from_floor == combat else -1
    if not run.ride_elevator(to_floor, alive):
        elevator_refused.emit(from_floor)
        return false
    if from_floor == combat and not run.floor_2_cleared:
        objective_failed.emit(ContractRun.FLOOR_2_CLEARED)
    player.refill_from_elevator()
    _activate(to_floor)
    place_player()
    if floor_node(from_floor).network.general_alarm and to_floor != ContractRun.OFFICE_FIRST_FLOOR:
        # D-003 · the building stays on general alarm: the new floor starts already alerted (a new
        # building, the tower, starts calm: D-087 §6).
        current_network().raise_general_alarm(current_floor().spawn_position())
    floor_changed.emit(to_floor, FLOOR_TITLES[to_floor - 1])
    return true


## D-087 · While the intro plays every floor stays hidden and frozen; releasing it wakes the current one.
func hold(on: bool) -> void:
    if on:
        for floor_node in floors:
            floor_node.set_active(false)
    else:
        _activate(run.floor)


func _on_elevator_requested(from_floor: int) -> void:
    use_elevator(from_floor)


func _activate(active_floor: int) -> void:
    for floor_node in floors:
        floor_node.set_active(floor_node.index == active_floor)


func _detected_on(floor_index: int) -> void:
    var before := run.floor_1_detected
    run.mark_detected(floor_index)
    if run.floor_1_detected and not before:
        objective_failed.emit(ContractRun.GHOST_FLOOR_1)


func _on_general_alarm(_origin: Vector3) -> void:
    var before := run.general_alarm
    run.mark_general_alarm()
    if run.general_alarm and not before:
        objective_failed.emit(ContractRun.NO_GENERAL_ALARM)


## Firmware S4 cancels the first general alarm of the ATTEMPT (B4): once used on one floor, the other
## floors lose their charge.
func _on_alarm_ghosted(_panel: AlarmPanel, source: ContractFloor) -> void:
    for floor_node in floors:
        if floor_node != source:
            floor_node.network.ghost_charges = 0


func _physics_process(_delta: float) -> void:
    if run == null or not run.is_active() or player == null:
        return
    if run.floor == ContractRun.BOSS_FLOOR and not run.boss_fight_started and in_arena(player.global_position):
        _start_boss_fight()
    if run.boss_fight_started and player.is_healing():
        var before := run.boss_fight_healed
        run.mark_boss_heal()
        if not before:
            objective_failed.emit(ContractRun.BOSS_NO_HEAL)


## HUD block: contract, floor, time and the state of every secondary objective.
func hud_text() -> String:
    if run == null:
        return ""
    var seconds := int(run.elapsed_s())
    var lines := PackedStringArray(["YAKUZA CONTRACT · FLOOR %d/%d · %s · %02d:%02d" % [run.floor,
            ContractRun.FLOOR_COUNT, FLOOR_TITLES[run.floor - 1], seconds / 60, seconds % 60]])
    for id in ContractRun.OBJECTIVE_IDS:
        var mark: String = {"done": "[OK]", "failed": "[X] ", "pending": "[  ]"}[run.objective_status(id)]
        lines.append("%s %s" % [mark, objective_name(id)])
    return "\n".join(lines)


func objective_name(id: String) -> String:
    var entry := config.objective(id) if config != null else null
    return entry.display_name if entry != null else OBJECTIVE_NAMES.get(id, id)


## H20 · The fight starts when the player crosses the gate (or hits the boss from the antechamber).
func _start_boss_fight() -> void:
    if run.boss_fight_started or run.floor != ContractRun.BOSS_FLOOR:
        return
    run.start_boss_fight()
    if boss != null:
        boss.activate(player)
    boss_fight_started.emit()


func _spawn_boss(f: ContractFloor) -> void:
    boss = YakuzaBoss.new()
    boss.name = "YakuzaBoss"
    var data: Resource = YakuzaBoss.DEFAULT_CONFIG
    boss.config = effects.boss(data) if effects != null else data
    boss.target = player
    boss.position = Vector3(0, 0.1, -18.5)
    f.add_child(boss)
    for local in [Vector3(0, 0, -18.5), Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(-10, 0, -20), Vector3(10, 0, -20)]:
        boss.anchors.append(f.to_world(local))
    boss.activated.connect(_start_boss_fight)
    boss.defeated.connect(_on_boss_defeated)


## Boss down: the contract is won once (a player death afterwards changes nothing, ContractRun).
func _on_boss_defeated(_boss: YakuzaBoss) -> void:
    if run.win():
        if player != null and not player.is_dead():
            player.health.invulnerable = true  # nothing left can turn the victory into a defeat
        won.emit(run)


func in_arena(world_pos: Vector3) -> bool:
    var local := world_pos - floors[ContractRun.BOSS_FLOOR - 1].position
    return local.z < ARENA_ENTRY_Z and local.z > -25.0 and absf(local.x) < 14.5 and local.y > -2.0 and local.y < 8.0


# --- Floors ---------------------------------------------------------------------------------------

## Floor 2 · OFFICES (infiltration, first floor of the tower). 36 × 30 m. Reception south (arrival), open office in the middle with
## two side offices, elevator lobby north. Three routes: west office, open office, east office.
func _build_offices(f: ContractFloor) -> void:
    var wall := Color("4a5560")
    var partition := Color("6a6f68")
    f.room(Vector2(36, 30), Color("3b3f3a"), wall, Color("23282b"))
    f.spawn_local = Vector3(0, 1.0, 12.0)
    f.spawn_yaw = 0.0
    f.elevator_cabin(Vector3(0, 0, 13.4), Vector3(0, 0, -1), false)
    f.elevator_cabin(Vector3(0, 0, -13.4), Vector3(0, 0, 1), true, f.index + 1)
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
func _build_servers(f: ContractFloor) -> void:
    var wall := Color("2e3a44")
    f.room(Vector2(40, 32), Color("2a2f33"), wall, Color("161b1f"))
    f.spawn_local = Vector3(0, 1.0, 13.0)
    f.spawn_yaw = 0.0
    f.elevator_cabin(Vector3(0, 0, 14.4), Vector3(0, 0, -1), false)
    f.elevator_cabin(Vector3(0, 0, -14.4), Vector3(0, 0, 1), true, f.index + 1)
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
func _build_anteroom(f: ContractFloor) -> void:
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
