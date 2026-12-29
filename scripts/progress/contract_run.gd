class_name ContractRun
extends RefCounted
## B6 · H19/H21 · State of ONE attempt of the Yakuza contract. Like RunState it lives with the scene and
## is never serialized: death, retry or abandon reload the scene and start a fresh ContractRun on floor 1
## (D-011), so floors, alarms, objectives and the boss never leak between attempts.
##
## Floors only go up (P-013 resolved by D-055). D-090 · contract v2 (D-087): floor 1 is the bathhouse
## (scenario 1, infiltration); floors 2-4 are the office tower (scenario 2): 2 offices, 3 combat, 4 boss
## antechamber + arena. Every floor role has a constant (GHOST_FLOOR, OFFICE_FIRST_FLOOR, COMBAT_FLOOR,
## BOSS_FLOOR): code and tests use them, so the bathhouse floor 2 (part 4) only moves the numbers.
## Outcome is single and final: ACTIVE → WON (boss defeated) or FAILED (player died) or ABANDONED.
## Whatever happens first wins; later events change nothing (victory and death in the same frame
## cannot both count, and a won contract can never become a failure).
##
## H21 · Secondary objectives are measured here, never inferred from the save:
##   ghost_floor_1     GHOST_FLOOR (bathhouse floor 1) left without any enemy reaching COMBAT and without
##                     a camera spotting you
##   no_general_alarm  no general alarm raised on any floor (a firmware S4 cancellation does not count)
##   floor_2_cleared   every COMBAT_FLOOR enemy dead when its elevator is taken
##   boss_no_heal      boss defeated without manual healing (E) during the boss fight
## They are compatible with each other (stealth in the bathhouse, combat in the tower): no contradictory
## pairs. Ids never change (save keys, D-078); only the floor each one measures.
##
## D-107 · Five levels of about 30 minutes (CONTRACT_LEVEL_DESIGN): bathhouse, casino, Red Lotus club,
## hospital and tower. Floors keep one global number across the contract (1..FLOOR_COUNT) and each level
## owns a consecutive block of them. An attempt is ONE level: it starts on that level's first floor, the
## elevators only climb inside the level and the level's last floor has an exit that opens once the level
## target (the lieutenant, a finger of Kuroda's hand) is down. A death restarts the level, never the whole
## contract; a completed level is saved (GameState contract progress) and carries the contract-wide
## objective state (`carried_*`) into the next level's attempt. The tower (level 5) ends with the boss.

enum Outcome { ACTIVE, WON, FAILED, ABANDONED, LEVEL_COMPLETE }

const LEVEL_COUNT := 5
## Floors of each level, in order: bathhouse 3, casino 3, Red Lotus 3, hospital 3, tower 4.
const LEVEL_FLOORS: Array[int] = [3, 3, 3, 3, 4]
const FLOOR_COUNT := 16
## Floor measured by ghost_floor_1: the first floor of the bathhouse.
const GHOST_FLOOR := 1
## First floor of the tower (level 5): the attempt of the last level starts there.
const TOWER_FIRST_FLOOR := 13
## First floor of the office tower kept for the briefing and older callers: the tower's offices.
const OFFICE_FIRST_FLOOR := 14
## Floor measured by floor_2_cleared (the tower's combat floor, the servers).
const COMBAT_FLOOR := 15
## Antechamber and arena of the boss: always the last floor.
const BOSS_FLOOR := FLOOR_COUNT
const GHOST_FLOOR_1 := "ghost_floor_1"
const NO_GENERAL_ALARM := "no_general_alarm"
const FLOOR_2_CLEARED := "floor_2_cleared"
const BOSS_NO_HEAL := "boss_no_heal"
const OBJECTIVE_IDS: Array[String] = [GHOST_FLOOR_1, NO_GENERAL_ALARM, FLOOR_2_CLEARED, BOSS_NO_HEAL]

var attempt_id := ""
var contract_id := "yakuza"
var difficulty_id := SaveData.DEFAULT_DIFFICULTY
var floor := 1
var outcome: int = Outcome.ACTIVE
var started_msec := 0
var ended_msec := 0
var paused_msec := 0
var _paused_at := -1
var floor_1_detected := false
var general_alarm := false
var floor_2_cleared := false
var boss_fight_started := false
var boss_fight_healed := false
var kills := 0
## Order of floor arrivals inside the level: proves no floor was skipped or revisited.
var floor_history: Array[int] = [1]
## D-107 · Level of this attempt (1..LEVEL_COUNT).
var level := 1
## Keys picked up in this attempt (id → true): keycards that open doors and elevators.
var keys: Dictionary = {}
## Optional intel files read in this attempt (id → true).
var intel: Dictionary = {}
## The level target (lieutenant) is down: the level exit opens.
var target_down := false
## Contract-wide objective state carried from the levels already completed (saved progress).
var carried_general_alarm := false
var carried_ghost_failed := false
var carried_kills := 0
var carried_seconds := 0.0


static func start(difficulty: String, id: String = "", start_level: int = 1) -> ContractRun:
    var run := ContractRun.new()
    run.difficulty_id = difficulty if SaveData.DIFFICULTIES.has(difficulty) else SaveData.DEFAULT_DIFFICULTY
    run.started_msec = Time.get_ticks_msec()
    run.attempt_id = id if id != "" else "%d-%d-%d" % [Time.get_unix_time_from_system(), Time.get_ticks_usec(), randi()]
    run.level = clampi(start_level, 1, LEVEL_COUNT)
    run.floor = level_first_floor(run.level)
    run.floor_history = [run.floor]
    return run


static func level_first_floor(level_index: int) -> int:
    var first := 1
    for i in range(clampi(level_index, 1, LEVEL_COUNT) - 1):
        first += LEVEL_FLOORS[i]
    return first


static func level_last_floor(level_index: int) -> int:
    return level_first_floor(level_index) + LEVEL_FLOORS[clampi(level_index, 1, LEVEL_COUNT) - 1] - 1


static func level_of(floor_index: int) -> int:
    for level_index in range(1, LEVEL_COUNT + 1):
        if floor_index <= level_last_floor(level_index):
            return level_index
    return LEVEL_COUNT


## Applies the saved progress of the contract (levels already completed) to this attempt.
func carry(progress: Dictionary) -> void:
    carried_general_alarm = bool(progress.get("general_alarm", false))
    carried_ghost_failed = bool(progress.get("ghost_failed", false))
    carried_kills = int(progress.get("kills", 0))
    carried_seconds = float(progress.get("seconds", 0.0))


## Progress to save when this level is complete: the next level and the contract-wide state so far.
func progress_after_level() -> Dictionary:
    return {"level": level + 1, "difficulty": difficulty_id,
            "general_alarm": general_alarm or carried_general_alarm,
            "ghost_failed": carried_ghost_failed or (level == level_of(GHOST_FLOOR) and floor_1_detected),
            "kills": carried_kills + kills, "seconds": carried_seconds + elapsed_s()}


func is_last_floor_of_level() -> bool:
    return floor == level_last_floor(level)


## The exit of the level's last floor (not the tower: the boss ends it). Needs the target down.
func complete_level() -> bool:
    if not is_active() or level >= LEVEL_COUNT or not is_last_floor_of_level() or not target_down:
        return false
    outcome = Outcome.LEVEL_COMPLETE
    ended_msec = Time.get_ticks_msec()
    return true


func mark_target_down() -> void:
    if is_active():
        target_down = true


func has_key(id: String) -> bool:
    return keys.has(id)


func add_key(id: String) -> void:
    if is_active():
        keys[id] = true


func add_intel(id: String) -> bool:
    if not is_active() or intel.has(id):
        return false
    intel[id] = true
    return true


func is_active() -> bool:
    return outcome == Outcome.ACTIVE


## Next floor reachable by the elevator of the current floor (0 = none: the last floor has no elevator up).
func next_floor() -> int:
    return floor + 1 if floor < level_last_floor(level) else 0


## Elevator ride: only to the next floor up (P-013, D-055). Returns false (nothing changes) otherwise.
## `combat_enemies_alive` is read when leaving COMBAT_FLOOR (objective floor_2_cleared).
func ride_elevator(to_floor: int, combat_enemies_alive: int = -1) -> bool:
    if not is_active() or next_floor() == 0 or to_floor != next_floor():
        return false
    if floor == COMBAT_FLOOR:
        floor_2_cleared = combat_enemies_alive == 0
    floor = to_floor
    floor_history.append(to_floor)
    return true


## Enemy combat / camera spot on GHOST_FLOOR (only counts while still on it).
func mark_detected(on_floor: int) -> void:
    if is_active() and on_floor == GHOST_FLOOR and floor == GHOST_FLOOR:
        floor_1_detected = true


func mark_general_alarm() -> void:
    if is_active():
        general_alarm = true


func start_boss_fight() -> void:
    if is_active() and floor == BOSS_FLOOR:
        boss_fight_started = true


## Called every frame the player heals with E while the boss fight is on.
func mark_boss_heal() -> void:
    if is_active() and boss_fight_started:
        boss_fight_healed = true


func add_kill() -> void:
    if is_active():
        kills += 1


## Boss defeated. Only from ACTIVE and only on the last floor. Returns true the first time.
func win() -> bool:
    if not is_active() or floor != BOSS_FLOOR:
        return false
    outcome = Outcome.WON
    ended_msec = Time.get_ticks_msec()
    return true


func fail() -> bool:
    if not is_active():
        return false
    outcome = Outcome.FAILED
    ended_msec = Time.get_ticks_msec()
    return true


func abandon() -> bool:
    if not is_active():
        return false
    outcome = Outcome.ABANDONED
    ended_msec = Time.get_ticks_msec()
    return true


## Contract time, without the time spent in the pause menu (H22).
func elapsed_s() -> float:
    var end := ended_msec if ended_msec > 0 else Time.get_ticks_msec()
    var paused := paused_msec + (Time.get_ticks_msec() - _paused_at if _paused_at >= 0 else 0)
    return maxf(0.0, (end - started_msec - paused) / 1000.0)


func pause_clock() -> void:
    if _paused_at < 0 and is_active():
        _paused_at = Time.get_ticks_msec()


func resume_clock() -> void:
    if _paused_at >= 0:
        paused_msec += Time.get_ticks_msec() - _paused_at
        _paused_at = -1


## Status of one objective: "done", "failed" or "pending" (still achievable).
func objective_status(id: String) -> String:
    match id:
        GHOST_FLOOR_1:
            if floor_1_detected or carried_ghost_failed:
                return "failed"
            return "done" if floor > GHOST_FLOOR else "pending"
        NO_GENERAL_ALARM:
            if general_alarm or carried_general_alarm:
                return "failed"
            return "done" if outcome == Outcome.WON else "pending"
        FLOOR_2_CLEARED:
            if floor > COMBAT_FLOOR:
                return "done" if floor_2_cleared else "failed"
            return "pending"
        BOSS_NO_HEAL:
            if boss_fight_healed:
                return "failed"
            return "done" if outcome == Outcome.WON else "pending"
    return "failed"


## Objectives achieved. Only meaningful (and only ever paid) after a victory.
func completed_objectives() -> Array[String]:
    var result: Array[String] = []
    if outcome != Outcome.WON:
        return result
    for id in OBJECTIVE_IDS:
        if objective_status(id) == "done":
            result.append(id)
    return result
