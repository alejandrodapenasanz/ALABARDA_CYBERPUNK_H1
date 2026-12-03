class_name RunState
extends RefCounted
## H13 · State of ONE attempt, separated from persistent progress (SaveData). It is created when the
## game scene starts and dies with it: a death/retry reloads the scene, so HP, energy, damage, corpses,
## alarms, stealth, enemy memory and pickups all restart clean. It is never serialized (no to_dict on
## purpose); GameState/SaveData never reference it.
## It freezes what this attempt was started with, so changing the difficulty or installing firmware
## mid-attempt only applies to the NEXT attempt (single application point, no partial buffs).

var difficulty_id := SaveData.DEFAULT_DIFFICULTY
var effects: ProgressEffects
var started_msec := 0


static func start(state: GameState) -> RunState:
    var run := RunState.new()
    run.difficulty_id = state.data.difficulty
    run.effects = state.build_effects()
    run.started_msec = Time.get_ticks_msec()
    return run
