class_name EnemyBrain
extends RefCounted
## H10/H11 · Deterministic enemy state machine, free of scene/physics so it can be unit tested with
## mocks. The owner (Enemy) feeds perception each tick and executes the movement/attack each state asks.
##
##   PATROL ──sight──▶ SUSPICIOUS ──awareness full──▶ COMBAT ──sight lost: memory──▶ SEARCH
##     ▲  ◀─arrived─ RETURN ◀── search over (alert level +1) / investigation found nothing ──┘
##     └─noise/clue──▶ INVESTIGATE (walk to the clue, look around) ──sight──▶ COMBAT
##
## Awareness 0..1 fills while the player is seen (faster when close and with a higher alert level) and
## decays slowly: there is no instant reset anywhere. COMBAT keeps the last known position for
## `memory_s` after losing sight and then searches around it; a new clue (noise, ally) cancels the
## search and starts a new investigation; seeing the player again during the search reacquires fast
## because awareness is still high. Each search that ends without contact raises the alert level
## ("conditioned patrol": later detections are faster). H12: a general alarm makes detection immediate
## for the rest of the attempt, so stealth cannot be recovered. Dead is absorbing.

signal state_changed(from: int, to: int)

enum State { PATROL, SUSPICIOUS, INVESTIGATE, COMBAT, SEARCH, RETURN, DEAD }
enum Clue { NOISE, ALLY, CORPSE, CAMERA, ALARM }

const NAMES := ["PATROL", "SUSPICIOUS", "INVESTIGATING", "COMBAT", "SEARCHING", "RETURNING", "DOWN"]
## Deterministic search pattern around the last known position (unit circle offsets).
const SEARCH_PATTERN: Array[Vector2] = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1),
        Vector2(0.7, -0.7), Vector2(-0.7, 0.7)]

var archetype: EnemyArchetype
var state: int = State.PATROL
var awareness := 0.0
var alert_level := 0
var sees_player := false
var has_last_known := false
var last_known_position := Vector3.ZERO
## Seconds the enemy keeps chasing the last known position after losing sight (COMBAT).
var memory_left := 0.0
var search_left := 0.0
var search_center := Vector3.ZERO
var search_index := 0
var investigate_target := Vector3.ZERO
## INVESTIGATE: true once at the clue, looking around for `look_left` seconds.
var looking := false
var look_left := 0.0
var last_clue: int = Clue.NOISE
## H12: set for the rest of the attempt by a general alarm.
var general_alarm := false
var state_time := 0.0
## Ordered log of transitions [from, to] for tests and debugging (bounded).
var history: Array[Vector2i] = []


func _init(data: EnemyArchetype = null) -> void:
    archetype = data if data != null else EnemyArchetype.new()


func state_name(value: int = state) -> String:
    return NAMES[value] if value >= 0 and value < NAMES.size() else "?"


func is_dead() -> bool:
    return state == State.DEAD


## Alerted = not calmly patrolling (drives the indicator over the head and stealth status).
func is_alerted() -> bool:
    return state != State.PATROL and state != State.RETURN and state != State.DEAD


## Awareness gained per second of sight at `distance`.
func detection_rate(distance: float) -> float:
    var rate := 1.0 / maxf(0.01, archetype.detect_time_at(distance))
    return rate * (1.0 + archetype.alert_detect_bonus * float(alert_level))


## One AI step. `seen`: the player is visible this tick at `player_position`/`distance`.
func tick(dt: float, seen: bool, player_position: Vector3 = Vector3.ZERO, distance: float = 0.0) -> void:
    if state == State.DEAD or not is_finite(dt) or dt <= 0.0:
        return
    state_time += dt
    sees_player = seen
    if seen:
        _remember(player_position)
        awareness = 1.0 if general_alarm else minf(1.0, awareness + dt * detection_rate(distance))
        if state == State.COMBAT:
            memory_left = archetype.memory_s
        elif awareness >= 1.0:
            _enter(State.COMBAT)
        elif state == State.PATROL or state == State.RETURN:
            _enter(State.SUSPICIOUS)
        return
    match state:
        State.COMBAT:
            memory_left -= dt
            if memory_left <= 0.0:
                _start_search(last_known_position)
            return
        State.SUSPICIOUS:
            _decay(dt)
            if awareness <= 0.0:
                _enter(State.RETURN)
            elif state_time >= archetype.suspicious_investigate_after_s:
                _start_investigation(last_known_position, Clue.NOISE)
        State.INVESTIGATE:
            _decay(dt)
            if looking:
                look_left -= dt
                if look_left <= 0.0:
                    _end_alert()
        State.SEARCH:
            awareness = maxf(minf(awareness, archetype.search_awareness_floor),
                    awareness - dt * archetype.awareness_decay_per_s)
            search_left -= dt
            if search_left <= 0.0:
                alert_level = mini(alert_level + 1, archetype.max_alert_level)
                _end_alert()
        _:
            _decay(dt)


## A heard noise at `origin` (the owner already checked radius/occlusion).
func hear(origin: Vector3) -> void:
    notify(origin, Clue.NOISE)


## A clue from outside the eyes: noise, an ally's alert, a corpse, a camera or an alarm (H12).
## In combat without sight it refreshes the memory; otherwise it (re)starts an investigation,
## which also cancels a running search.
func notify(origin: Vector3, clue: int = Clue.NOISE) -> void:
    if state == State.DEAD or not origin.is_finite():
        return
    last_clue = clue
    if clue == Clue.CORPSE:
        alert_level = mini(alert_level + 1, archetype.max_alert_level)
    if state == State.COMBAT:
        if not sees_player:
            _remember(origin)
            memory_left = archetype.memory_s
        return
    _remember(origin)
    _start_investigation(origin, clue)


## H12 · General alarm: stealth cannot be recovered during this attempt. Detection becomes immediate
## and the enemy hunts toward `origin` unless already fighting.
func set_general_alarm(origin: Vector3) -> void:
    if state == State.DEAD:
        return
    general_alarm = true
    alert_level = archetype.max_alert_level
    if state != State.COMBAT and origin.is_finite():
        _remember(origin)
        _start_search(origin)


## Damage from an attacker reveals it: full awareness and combat toward that point.
func on_damaged(attacker_position: Vector3) -> void:
    if state == State.DEAD:
        return
    _remember(attacker_position)
    awareness = 1.0
    if state != State.COMBAT:
        _enter(State.COMBAT)
    memory_left = archetype.memory_s


## The owner reached the goal of the current state.
func on_arrived() -> void:
    match state:
        State.RETURN:
            _enter(State.PATROL)
        State.COMBAT:
            if not sees_player:
                _start_search(last_known_position)
        State.INVESTIGATE:
            if not looking:
                looking = true
                look_left = archetype.investigate_look_s
        State.SEARCH:
            search_index += 1


## The owner could not find a route to the goal of the current state.
func on_route_failed() -> void:
    match state:
        State.RETURN:
            _enter(State.PATROL)
        State.INVESTIGATE:
            if not looking:
                looking = true
                look_left = archetype.investigate_look_s
        State.SEARCH:
            search_index += 1


## Current point to walk to while searching (deterministic pattern around the search centre).
func search_point() -> Vector3:
    var offset: Vector2 = SEARCH_PATTERN[search_index % SEARCH_PATTERN.size()] * archetype.search_radius_m
    return search_center + Vector3(offset.x, 0.0, offset.y)


func kill() -> void:
    if state != State.DEAD:
        sees_player = false
        looking = false
        _enter(State.DEAD)


func _remember(point: Vector3) -> void:
    last_known_position = point
    has_last_known = true


func _decay(dt: float) -> void:
    awareness = maxf(0.0, awareness - dt * archetype.awareness_decay_per_s)


func _start_investigation(origin: Vector3, clue: int) -> void:
    investigate_target = origin
    looking = false
    look_left = 0.0
    last_clue = clue
    if state == State.INVESTIGATE:
        state_time = 0.0  # a new clue restarts the same state with the new target
        return
    _enter(State.INVESTIGATE)


func _start_search(center: Vector3) -> void:
    search_center = center
    search_index = 0
    search_left = archetype.search_s
    _enter(State.SEARCH)


## Investigation or search finished without contact: back to the patrol route (alert level kept).
## After a general alarm the enemy never calms down: it searches again around the last known point.
func _end_alert() -> void:
    looking = false
    if general_alarm:
        _start_search(last_known_position)
        state_time = 0.0
        return
    _enter(State.RETURN)


func _enter(next: int) -> void:
    if next == state:
        return
    var previous := state
    state = next
    state_time = 0.0
    if next == State.COMBAT:
        awareness = 1.0
        memory_left = archetype.memory_s
        looking = false
    history.append(Vector2i(previous, next))
    if history.size() > 64:
        history.remove_at(0)
    state_changed.emit(previous, next)
