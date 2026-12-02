class_name EnemyBrain
extends RefCounted
## H10 · Deterministic enemy state machine, free of scene/physics so it can be unit tested with mocks.
## The owner (Enemy) feeds perception each tick and executes the movement/attack that each state asks.
##
## H10 states: PATROL → SUSPICIOUS (partial awareness) → COMBAT (awareness full) → RETURN → PATROL.
## Awareness 0..1 fills while the player is seen (faster when close) and decays slowly when not:
## losing sight never resets it instantly. Being damaged reveals the attacker (straight to COMBAT).
## Dead is absorbing: no input changes it.

signal state_changed(from: int, to: int)

enum State { PATROL, SUSPICIOUS, INVESTIGATE, COMBAT, SEARCH, RETURN, DEAD }

const NAMES := ["PATRULLA", "SOSPECHA", "INVESTIGA", "COMBATE", "BÚSQUEDA", "RETORNO", "ABATIDO"]

var archetype: EnemyArchetype
var state: int = State.PATROL
var awareness := 0.0
var alert_level := 0
var sees_player := false
var has_last_known := false
var last_known_position := Vector3.ZERO
## Seconds the enemy keeps chasing the last known position after losing sight (COMBAT).
var memory_left := 0.0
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
        last_known_position = player_position
        has_last_known = true
        awareness = minf(1.0, awareness + dt * detection_rate(distance))
        if state == State.COMBAT:
            memory_left = archetype.memory_s
        elif awareness >= 1.0:
            _enter(State.COMBAT)
        elif state == State.PATROL or state == State.RETURN:
            _enter(State.SUSPICIOUS)
        return
    if state == State.COMBAT:
        memory_left -= dt
        if memory_left <= 0.0:
            _lose_contact()
        return
    awareness = maxf(0.0, awareness - dt * archetype.awareness_decay_per_s)
    if state == State.SUSPICIOUS and awareness <= 0.0:
        _enter(State.RETURN)


## Damage from an attacker reveals it: full awareness and combat toward that point.
func on_damaged(attacker_position: Vector3) -> void:
    if state == State.DEAD:
        return
    last_known_position = attacker_position
    has_last_known = true
    awareness = 1.0
    if state != State.COMBAT:
        _enter(State.COMBAT)
    memory_left = archetype.memory_s


## The owner reached the goal of the current state.
func on_arrived() -> void:
    if state == State.RETURN:
        _enter(State.PATROL)


## The owner could not find a route to the goal of the current state.
func on_route_failed() -> void:
    if state == State.RETURN:
        _enter(State.PATROL)


func kill() -> void:
    if state != State.DEAD:
        sees_player = false
        _enter(State.DEAD)


func _lose_contact() -> void:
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
    history.append(Vector2i(previous, next))
    if history.size() > 64:
        history.remove_at(0)
    state_changed.emit(previous, next)
