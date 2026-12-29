class_name YakuzaContract
extends Node3D
## B6 · H19 · The Yakuza contract inside the F5 game, reached from the safehouse computer (CONTRACTS).
## It is built only while a contract session is active (Main.contract_session), in the same scene as the
## arena and safehouse (no parallel runtime), far east of them.
##
## D-107 · Five levels of about 30 minutes (docs/CONTRACT_LEVEL_DESIGN.md), one finger of Kuroda's hand each:
##   level 1 · THE BATHHOUSE     floors 1-3   bathhouse · service floor · dojo          target SENSEI KAGE
##   level 2 · THE CASINO        floors 4-6   gaming floor · back of house · vault      target GORO SAITO
##   level 3 · RED LOTUS         floors 7-9   club floor · backstage · archive          target MADAME REN
##   level 4 · CENTRAL HOSPITAL  floors 10-12 emergency · wards · closed wing           target ISHIDA
##   level 5 · THE TOWER         floors 13-16 lobby · offices · servers · boss arena    target KURODA (boss)
## An attempt builds ONLY its level (ContractRun.level): its floors are closed ContractFloors with their own
## SecurityNetwork, side by side in the world and "stacked" by the elevators, which only climb inside the
## level (P-013, D-055) and set energy to 150 without touching HP (D-024/D-027, SB-27). Floors not reached
## yet are hidden and frozen. The level's last floor has an exit that opens once the level target is down;
## using it completes the level (saved by Main) and the next attempt starts the next level. A death
## restarts the current level (D-107 replaces D-011's restart of the whole contract).
## D-003 · A general alarm cannot be undone in the attempt: the next floors of the same level start under it.
## Each level is a new building and starts calm.

signal floor_changed(floor_index: int, floor_title: String)
signal elevator_refused(floor_index: int)
signal objective_failed(objective_id: String)
signal boss_fight_started
## H20 · Boss defeated on an active run: the contract is WON (exactly once per attempt).
signal won(run: ContractRun)
## D-107 · The level target is down (a finger is cut).
signal target_down(display_name: String)
## D-107 · The level exit was used with the target down: the level is complete (Main saves and moves on).
signal level_completed(run: ContractRun)
## D-107 · HUD message from a floor (keys, doors, intel, set pieces).
signal notice(text: String)

const CONFIG_PATH := "res://resources/progress/contract_yakuza.tres"
## World origin of the n-th floor of a level (the same slots for every level: only one level exists at a time).
const FLOOR_SLOTS: Array[Vector3] = [Vector3(140, 0, 120), Vector3(140, 0, 0), Vector3(230, 0, 0), Vector3(320, 0, 0)]
const LEVEL_NAMES: Array[String] = ["THE BATHHOUSE", "THE CASINO", "RED LOTUS", "CENTRAL HOSPITAL", "THE TOWER"]
const TARGET_NAMES: Array[String] = ["SENSEI KAGE", "GORO SAITO", "MADAME REN", "WAKAGASHIRA ISHIDA", "KURODA"]
const FINGERS: Array[String] = ["LITTLE FINGER", "RING FINGER", "MIDDLE FINGER", "INDEX FINGER", "THUMB"]
const FLOOR_TITLES: Array[String] = [
    "BATHHOUSE · INFILTRATION", "SERVICE FLOOR · SECURITY", "DOJO · SENSEI KAGE",
    "GAMING FLOOR · BLEND IN", "BACK OF HOUSE · COUNT ROOM", "VAULT · LOCKDOWN",
    "CLUB FLOOR · BLEND IN", "BACKSTAGE · EYES EVERYWHERE", "ARCHIVE · AMBUSH",
    "EMERGENCY · NIGHT SHIFT", "WARDS · THE LOOP", "CLOSED WING · THE FACTORY",
    "LOBBY · CHECKPOINT", "OFFICES · INFILTRATION", "SERVERS · COMBAT", "ANTEROOM · YAKUZA BOSS",
]
## Short names of the secondary objectives (HUD); the economy data (H21) carries the full texts.
const OBJECTIVE_NAMES := {
    ContractRun.GHOST_FLOOR_1: "GHOST IN THE BATHHOUSE",
    ContractRun.NO_GENERAL_ALARM: "NO GENERAL ALARM",
    ContractRun.FLOOR_2_CLEARED: "FLOOR CLEARED",
    ContractRun.BOSS_NO_HEAL: "BOSS WITHOUT HEALING",
}
## Boss floor: the player crossing into the arena (local z below this) starts the boss fight.
const ARENA_ENTRY_Z := 5.0
## D-107 · Netrunners closer than this jam the player's ultimates (PROVISIONAL_VALUE).
const JAM_RADIUS_M := 22.0
## Optional intel files per level (two per floor, six per level; CONTRACT_LEVEL_DESIGN).
const INTEL_PER_LEVEL := 6

var run: ContractRun
## Attempt effects (difficulty + installed firmware), RefCounted for the same reason as InfiltrationSector.
var effects: RefCounted
var player: PlayerController
## Floors of THIS level only (ContractFloor.index keeps the global floor number).
var floors: Array[ContractFloor] = []
## H20 · Boss of the tower arena (level 5 only).
var boss: YakuzaBoss
## D-107 · Lieutenant of this level (levels 1-4).
var target: Enemy
## H21 · Economy of this contract (base pay, objectives and bonuses).
var config: ContractConfig


func _ready() -> void:
    name = "YakuzaContract"
    if config == null:
        config = load(CONFIG_PATH)
    if run == null:
        run = ContractRun.start(SaveData.DEFAULT_DIFFICULTY)
    var first := ContractRun.level_first_floor(run.level)
    for slot in range(ContractRun.LEVEL_FLOORS[run.level - 1]):
        var index := first + slot
        var new_floor := ContractFloor.new()
        new_floor.run = run
        new_floor.setup(index, FLOOR_TITLES[index - 1], FLOOR_SLOTS[slot], effects)
        add_child(new_floor)
        floors.append(new_floor)
        new_floor.elevator_requested.connect(_on_elevator_requested)
        new_floor.level_exit_requested.connect(func(_from: int): exit_level())
        new_floor.notice.connect(func(text: String): notice.emit(text))
    for built in floors:
        Levels.build(built, self)
    if run.level == ContractRun.LEVEL_COUNT:
        _spawn_boss(floor_node(ContractRun.BOSS_FLOOR))
    for built in floors:
        built.network.general_alarm_raised.connect(_on_general_alarm)
        built.network.alarm_ghosted.connect(_on_alarm_ghosted.bind(built))
    var ghost := floor_node(ContractRun.GHOST_FLOOR)
    if ghost != null:
        for enemy in ghost.enemies:
            enemy.state_changed.connect(func(_from: int, to: int):
                if to == EnemyBrain.State.COMBAT:
                    _detected_on(ContractRun.GHOST_FLOOR))
        for camera in ghost.cameras:
            camera.spotted.connect(func(_camera: SecurityCamera, _at: Vector3): _detected_on(ContractRun.GHOST_FLOOR))
    _activate(run.floor)


## Puts the player at the arrival elevator of the current floor.
func place_player(target_player: PlayerController = player) -> void:
    if target_player == null:
        return
    var floor_now := current_floor()
    target_player.global_position = floor_now.spawn_position()
    target_player.velocity = Vector3.ZERO
    target_player.rotation = Vector3(0, floor_now.spawn_yaw, 0)


func current_floor() -> ContractFloor:
    var found := floor_node(run.floor)
    return found if found != null else floors[0]


func current_network() -> SecurityNetwork:
    return current_floor().network


## Floor with the global number `floor_index`, if it belongs to the level built in this attempt.
func floor_node(floor_index: int) -> ContractFloor:
    for floor_now in floors:
        if floor_now.index == floor_index:
            return floor_now
    return null


func level_name() -> String:
    return LEVEL_NAMES[run.level - 1]


func target_name() -> String:
    return TARGET_NAMES[run.level - 1]


## D-107 · Marks `enemy` as the level target: its death cuts the finger and opens the level exit.
func set_target(enemy: Enemy) -> void:
    target = enemy
    enemy.defeated.connect(func(_fallen: Enemy):
        run.mark_target_down()
        target_down.emit(target_name()), CONNECT_ONE_SHOT)


## D-107 · Level exit (last floor, target down): the level is complete. Returns true the first time.
func exit_level() -> bool:
    if player == null or player.is_dead() or not run.complete_level():
        return false
    player.health.invulnerable = true  # nothing can turn the finished level into a defeat while it saves
    level_completed.emit(run)
    return true


## Elevator of `from_floor` (F on its panel): next floor up only, energy 150, HP untouched.
func use_elevator(from_floor: int) -> bool:
    if from_floor != run.floor or not run.is_active() or player == null or player.is_dead():
        elevator_refused.emit(from_floor)
        return false
    var to_floor := run.next_floor()
    var combat := ContractRun.COMBAT_FLOOR
    var combat_floor := floor_node(combat)
    var alive := combat_floor.alive_enemies() if from_floor == combat and combat_floor != null else -1
    if not run.ride_elevator(to_floor, alive):
        elevator_refused.emit(from_floor)
        return false
    if from_floor == combat and not run.floor_2_cleared:
        objective_failed.emit(ContractRun.FLOOR_2_CLEARED)
    player.refill_from_elevator()
    _activate(to_floor)
    place_player()
    if floor_node(from_floor).network.general_alarm:
        # D-003 · the building stays on general alarm: the new floor starts already alerted.
        current_network().raise_general_alarm(current_floor().spawn_position())
    floor_changed.emit(to_floor, FLOOR_TITLES[to_floor - 1])
    return true


## D-087 · While the intro plays every floor stays hidden and frozen; releasing it wakes the current one.
func hold(on: bool) -> void:
    if on:
        for floor_now in floors:
            floor_now.set_active(false)
    else:
        _activate(run.floor)


func _on_elevator_requested(from_floor: int) -> void:
    use_elevator(from_floor)


func _activate(active_floor: int) -> void:
    for floor_now in floors:
        floor_now.set_active(floor_now.index == active_floor)


func _detected_on(floor_index: int) -> void:
    var before := run.floor_1_detected
    run.mark_detected(floor_index)
    if run.floor_1_detected and not before:
        objective_failed.emit(ContractRun.GHOST_FLOOR_1)


func _on_general_alarm(_origin: Vector3) -> void:
    var before := run.general_alarm or run.carried_general_alarm
    run.mark_general_alarm()
    if run.general_alarm and not before:
        objective_failed.emit(ContractRun.NO_GENERAL_ALARM)


## Firmware S4 cancels the first general alarm of the ATTEMPT (B4): once used on one floor, the other
## floors lose their charge.
func _on_alarm_ghosted(_panel: AlarmPanel, source: ContractFloor) -> void:
    for floor_now in floors:
        if floor_now != source:
            floor_now.network.ghost_charges = 0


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
    if player.ultimate != null:
        player.ultimate.jammed = jammer_near(player.global_position)


## D-107 · True while a living netrunner of the current floor is within JAM_RADIUS_M of `point`.
func jammer_near(point: Vector3) -> bool:
    for enemy in current_floor().enemies:
        if is_instance_valid(enemy) and not enemy.is_dead() and enemy.archetype != null \
                and enemy.archetype.id == &"netrunner" and enemy.global_position.distance_to(point) <= JAM_RADIUS_M:
            return true
    return false


## HUD block: contract, level, floor, time, the level target, keys, intel, an active hack and the state of
## every secondary objective.
func hud_text() -> String:
    if run == null:
        return ""
    var seconds := int(run.elapsed_s())
    var first := ContractRun.level_first_floor(run.level)
    var lines := PackedStringArray(["YAKUZA CONTRACT · LEVEL %d/%d · %s" % [run.level, ContractRun.LEVEL_COUNT, level_name()],
            "FLOOR %d/%d · %s · %02d:%02d" % [run.floor - first + 1, ContractRun.LEVEL_FLOORS[run.level - 1],
            FLOOR_TITLES[run.floor - 1], seconds / 60, seconds % 60]])
    var down := run.target_down or (run.level == ContractRun.LEVEL_COUNT and run.outcome == ContractRun.Outcome.WON)
    lines.append("%s TARGET: %s (%s)" % ["[OK]" if down else "[  ]", target_name(), FINGERS[run.level - 1]])
    if not run.keys.is_empty():
        var names := PackedStringArray()
        for id in run.keys:
            names.append(ContractFloor.KEY_NAMES.get(id, id))
        lines.append("KEYS: " + ", ".join(names))
    lines.append("INTEL %d/%d" % [run.intel.size(), INTEL_PER_LEVEL])
    for hack in current_floor().hacks:
        if is_instance_valid(hack) and hack.running:
            lines.append("HACK %s %d%%%s" % [hack.label, int(hack.progress * 100.0), "" if hack.in_range() else " · PAUSED"])
    if player != null and player.ultimate != null and player.ultimate.jammed:
        lines.append("ULTIMATES JAMMED · kill the netrunner")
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
    var boss_floor := floor_node(ContractRun.BOSS_FLOOR)
    if boss_floor == null:
        return false
    var local := world_pos - boss_floor.position
    return local.z < ARENA_ENTRY_Z and local.z > -25.0 and absf(local.x) < 14.5 and local.y > -2.0 and local.y < 8.0
